// Лабораторная работа №3. Архитектура периферийных устройств ЭВМ.
// Тема: Моделирование взаимодействия с периферийными устройствами на языке C++.
// Устройство: UART (последовательный приёмник байтов).
//
// Реализовано по методичке (l3.docx):
//   1. Работа с регистрами устройства с применением ключевого слова volatile.
//   2. Кольцевой буфер (RingBuffer) для асинхронного обмена данными.
//   3. Модель устройства ввода данных (UART с отдельным аппаратным потоком).
//   4. Два способа взаимодействия с устройством:
//        - активный опрос состояния (Polling);
//        - обработка событий через прерывания (Interrupts / callback).
//   5. Сравнение эффективности подходов: время отклика и загрузка ЦП.
//
// Сборка (MinGW / MSYS2):
//   g++ -std=c++17 -O2 -Wall -Wextra main.cpp -o lab3.exe
// Сборка (MSVC):
//   cl /EHsc /O2 /std:c++17 /utf-8 main.cpp /Fe:lab3.exe

#include <algorithm>
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <cstdint>
#include <cstring>
#include <functional>
#include <iomanip>
#include <iostream>
#include <limits>
#include <mutex>
#include <sstream>
#include <string>
#include <thread>
#include <vector>

#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#else
#include <time.h>
#endif

using SteadyClock = std::chrono::steady_clock;

// ---------------------------------------------------------------------------
// Измерение процессорного времени процесса (в секундах)
// ---------------------------------------------------------------------------
static double getProcessCpuSeconds() {
#ifdef _WIN32
    FILETIME createTime{}, exitTime{}, kernelTime{}, userTime{};
    if (!GetProcessTimes(GetCurrentProcess(), &createTime, &exitTime, &kernelTime, &userTime)) {
        return 0.0;
    }
    auto toSec = [](FILETIME ft) -> double {
        uint64_t ticks = (static_cast<uint64_t>(ft.dwHighDateTime) << 32) | ft.dwLowDateTime;
        return static_cast<double>(ticks) * 1e-7; // интервалы по 100 нс
    };
    return toSec(kernelTime) + toSec(userTime);
#else
    timespec ts{};
    clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &ts);
    return static_cast<double>(ts.tv_sec) + static_cast<double>(ts.tv_nsec) * 1e-9;
#endif
}

// Процессорное время текущего потока (в секундах) — позволяет оценить нагрузку
// именно основного потока CPU (без учёта фонового потока-эмулятора UART).
static double getCurrentThreadCpuSeconds() {
#ifdef _WIN32
    FILETIME createTime{}, exitTime{}, kernelTime{}, userTime{};
    if (!GetThreadTimes(GetCurrentThread(), &createTime, &exitTime, &kernelTime, &userTime)) {
        return 0.0;
    }
    auto toSec = [](FILETIME ft) -> double {
        uint64_t ticks = (static_cast<uint64_t>(ft.dwHighDateTime) << 32) | ft.dwLowDateTime;
        return static_cast<double>(ticks) * 1e-7;
    };
    return toSec(kernelTime) + toSec(userTime);
#else
    timespec ts{};
    clock_gettime(CLOCK_THREAD_CPUTIME_ID, &ts);
    return static_cast<double>(ts.tv_sec) + static_cast<double>(ts.tv_nsec) * 1e-9;
#endif
}

// ---------------------------------------------------------------------------
// 1. Модель аппаратных регистров UART с ключевым словом volatile
// ---------------------------------------------------------------------------
// Биты регистра состояния (STATUS)
constexpr uint32_t UART_STAT_RX_READY = 1u << 0; // в DATA есть непрочитанный байт
constexpr uint32_t UART_STAT_OVERRUN  = 1u << 1; // переполнение: байт затёрт до чтения
constexpr uint32_t UART_STAT_ACTIVE   = 1u << 2; // контроллер активен (идёт приём)

// Биты регистра управления (CONTROL)
constexpr uint32_t UART_CTRL_ENABLE   = 1u << 0; // включение приёмника UART
constexpr uint32_t UART_CTRL_IRQ_EN   = 1u << 1; // разрешение прерывания по RX_READY

// Все регистры объявлены как volatile:
// компилятор не имеет права кэшировать их значения в регистрах процессора или
// выносить повторные чтения за пределы цикла опроса при оптимизации (-O2).
struct UartRegisters {
    volatile uint32_t CONTROL;   // регистр управления
    volatile uint32_t STATUS;    // регистр состояния
    volatile uint32_t DATA;      // регистр принятых данных (младшие 8 бит)
    volatile uint32_t PERIOD_US; // период прихода байтов (мкс)
};

// ---------------------------------------------------------------------------
// 2. Кольцевой буфер (Ring Buffer) для асинхронного обмена данными
// ---------------------------------------------------------------------------
// Однопроизводительский / однопотребительский (SPSC) потокобезопасный
// кольцевой буфер фиксированной ёмкости. Вместимость полезных элементов:
// Capacity - 1 (одна ячейка разделяет состояния "пуст" и "полон").
template <typename T, size_t Capacity>
class RingBuffer {
    static_assert(Capacity >= 2, "Capacity must be at least 2");
    T buffer_[Capacity]{};
    std::atomic<size_t> head_{0}; // индекс записи (producer / ISR)
    std::atomic<size_t> tail_{0}; // индекс чтения (consumer / main loop)
    std::atomic<size_t> dropped_{0};
    std::atomic<size_t> maxUsed_{0};

public:
    bool push(const T& item) {
        size_t h = head_.load(std::memory_order_relaxed);
        size_t next = (h + 1) % Capacity;
        size_t t = tail_.load(std::memory_order_acquire);
        if (next == t) {
            dropped_.fetch_add(1, std::memory_order_relaxed);
            return false; // буфер переполнен
        }
        buffer_[h] = item;
        head_.store(next, std::memory_order_release);

        size_t used = (next >= t) ? (next - t) : (Capacity - t + next);
        size_t prevMax = maxUsed_.load(std::memory_order_relaxed);
        while (used > prevMax && !maxUsed_.compare_exchange_weak(prevMax, used, std::memory_order_relaxed)) {
        }
        return true;
    }

    bool pop(T& out) {
        size_t t = tail_.load(std::memory_order_relaxed);
        size_t h = head_.load(std::memory_order_acquire);
        if (t == h) {
            return false; // буфер пуст
        }
        out = buffer_[t];
        tail_.store((t + 1) % Capacity, std::memory_order_release);
        return true;
    }

    bool empty() const {
        return head_.load(std::memory_order_acquire) == tail_.load(std::memory_order_acquire);
    }

    bool full() const {
        size_t next = (head_.load(std::memory_order_acquire) + 1) % Capacity;
        return next == tail_.load(std::memory_order_acquire);
    }

    size_t size() const {
        size_t h = head_.load(std::memory_order_acquire);
        size_t t = tail_.load(std::memory_order_acquire);
        return (h >= t) ? (h - t) : (Capacity - t + h);
    }

    static constexpr size_t maxCapacity() { return Capacity - 1; }
    size_t headIndex() const { return head_.load(std::memory_order_acquire); }
    size_t tailIndex() const { return tail_.load(std::memory_order_acquire); }
    size_t dropped() const { return dropped_.load(std::memory_order_relaxed); }
    size_t maxUsed() const { return maxUsed_.load(std::memory_order_relaxed); }

    void clear() {
        head_.store(0, std::memory_order_release);
        tail_.store(0, std::memory_order_release);
        dropped_.store(0, std::memory_order_relaxed);
        maxUsed_.store(0, std::memory_order_relaxed);
    }
};

// Элемент, передаваемый через кольцевой буфер
struct UartRxFrame {
    uint8_t byte = 0;
    uint32_t seq = 0;
    SteadyClock::time_point hwTimestamp{};
    double isrLatencyUs = 0.0; // задержка до чтения регистра DATA (мкс)
};

// ---------------------------------------------------------------------------
// 3. Модель периферийного устройства UART
// ---------------------------------------------------------------------------
class SimulatedUart {
    UartRegisters regs_{0, 0, 0, 10000};
    std::mutex regBusMutex_; // арбитраж шины при изменении регистров (запись/сброс флагов)
    std::function<void()> irqCallback_;
    std::thread hwThread_;
    std::atomic<bool> running_{false};
    std::atomic<uint32_t> produced_{0};
    std::atomic<uint32_t> hwOverruns_{0};

    // Метаданные текущего готового байта (для точного измерения задержки отклика)
    std::atomic<int64_t> lastReadyNs_{0};
    std::atomic<uint32_t> lastSeq_{0};

    static int64_t toNs(SteadyClock::time_point tp) {
        return std::chrono::duration_cast<std::chrono::nanoseconds>(tp.time_since_epoch()).count();
    }

    static SteadyClock::time_point fromNs(int64_t ns) {
        return SteadyClock::time_point(std::chrono::nanoseconds(ns));
    }

public:
    ~SimulatedUart() { stop(); }

    UartRegisters& regs() { return regs_; }

    void reset() {
        stop();
        std::lock_guard<std::mutex> lk(regBusMutex_);
        regs_.CONTROL = 0;
        regs_.STATUS = 0;
        regs_.DATA = 0;
        produced_.store(0, std::memory_order_relaxed);
        hwOverruns_.store(0, std::memory_order_relaxed);
        lastReadyNs_.store(0, std::memory_order_relaxed);
        lastSeq_.store(0, std::memory_order_relaxed);
    }

    void setIrqCallback(std::function<void()> cb) {
        irqCallback_ = std::move(cb);
    }

    // Безопасное чтение байта из volatile-регистра DATA с очисткой флага RX_READY
    bool readByteRegister(uint8_t& outByte, uint32_t& outSeq, SteadyClock::time_point& outHwTime) {
        std::lock_guard<std::mutex> lk(regBusMutex_);
        uint32_t st = regs_.STATUS;
        if ((st & UART_STAT_RX_READY) == 0) {
            return false;
        }
        outByte = static_cast<uint8_t>(regs_.DATA & 0xFFu);
        outSeq = lastSeq_.load(std::memory_order_relaxed);
        outHwTime = fromNs(lastReadyNs_.load(std::memory_order_relaxed));

        // Сбрасываем флаг RX_READY в volatile-регистре STATUS
        regs_.STATUS = st & ~UART_STAT_RX_READY;
        return true;
    }

    void startTransmission(const std::string& pattern, size_t totalBytes, uint32_t periodMs, bool enableIrq) {
        stop();
        {
            std::lock_guard<std::mutex> lk(regBusMutex_);
            regs_.STATUS = UART_STAT_ACTIVE;
            regs_.DATA = 0;
            regs_.PERIOD_US = periodMs * 1000u;
            regs_.CONTROL = UART_CTRL_ENABLE | (enableIrq ? UART_CTRL_IRQ_EN : 0u);
        }
        produced_.store(0, std::memory_order_relaxed);
        hwOverruns_.store(0, std::memory_order_relaxed);
        running_.store(true, std::memory_order_release);

        std::string payload = pattern.empty() ? std::string("UART_DATA_") : pattern;

        hwThread_ = std::thread([this, payload, totalBytes, periodMs]() {
            for (size_t i = 0; i < totalBytes && running_.load(std::memory_order_acquire); ++i) {
                std::this_thread::sleep_for(std::chrono::milliseconds(periodMs));

                bool fireIrq = false;
                {
                    std::lock_guard<std::mutex> lk(regBusMutex_);
                    if ((regs_.CONTROL & UART_CTRL_ENABLE) == 0) {
                        break;
                    }

                    // Проверка переполнения регистра приёма
                    uint32_t st = regs_.STATUS;
                    if (st & UART_STAT_RX_READY) {
                        regs_.STATUS = st | UART_STAT_OVERRUN;
                        hwOverruns_.fetch_add(1, std::memory_order_relaxed);
                    }

                    uint8_t b = static_cast<uint8_t>(payload[i % payload.size()]);
                    auto now = SteadyClock::now();

                    // Запись в аппаратные volatile-регистры устройства
                    regs_.DATA = static_cast<uint32_t>(b);
                    lastSeq_.store(static_cast<uint32_t>(i + 1), std::memory_order_relaxed);
                    lastReadyNs_.store(toNs(now), std::memory_order_relaxed);
                    std::atomic_thread_fence(std::memory_order_release);

                    regs_.STATUS = (regs_.STATUS | UART_STAT_RX_READY | UART_STAT_ACTIVE);
                    fireIrq = ((regs_.CONTROL & UART_CTRL_IRQ_EN) != 0);
                }

                produced_.fetch_add(1, std::memory_order_relaxed);

                // Если прерывания разрешены в регистре CONTROL, генерируем IRQ (callback)
                if (fireIrq && irqCallback_) {
                    irqCallback_();
                }
            }
            {
                std::lock_guard<std::mutex> lk(regBusMutex_);
                regs_.STATUS = regs_.STATUS & ~UART_STAT_ACTIVE;
            }
            running_.store(false, std::memory_order_release);
        });
    }

    void stop() {
        running_.store(false, std::memory_order_release);
        if (hwThread_.joinable()) {
            hwThread_.join();
        }
    }

    bool isRunning() const { return running_.load(std::memory_order_acquire); }
    uint32_t produced() const { return produced_.load(std::memory_order_relaxed); }
    uint32_t hwOverruns() const { return hwOverruns_.load(std::memory_order_relaxed); }
};

// ---------------------------------------------------------------------------
// Статистика запуска
// ---------------------------------------------------------------------------
struct RunStats {
    std::string modeName;
    size_t expectedBytes = 0;
    size_t receivedBytes = 0;
    uint32_t hwOverruns = 0;
    size_t bufDropped = 0;
    size_t bufMaxUsed = 0;
    uint64_t pollChecks = 0;
    uint64_t irqCalls = 0;
    double wallTimeMs = 0.0;
    double processCpuMs = 0.0;
    double hostThreadCpuMs = 0.0;
    double processCpuPercentOneCore = 0.0;
    double hostCpuPercentOneCore = 0.0;
    double minLatencyUs = 0.0;
    double avgLatencyUs = 0.0;
    double maxLatencyUs = 0.0;
    double avgDeliveryUs = 0.0;
    std::string preview;
};

static void computeLatencyStats(const std::vector<double>& lats,
                                double& minOut, double& avgOut, double& maxOut) {
    if (lats.empty()) {
        minOut = avgOut = maxOut = 0.0;
        return;
    }
    minOut = *std::min_element(lats.begin(), lats.end());
    maxOut = *std::max_element(lats.begin(), lats.end());
    double sum = 0.0;
    for (double v : lats) sum += v;
    avgOut = sum / static_cast<double>(lats.size());
}

// ---------------------------------------------------------------------------
// 4a. Способ 1: Опрос состояния (Polling)
// ---------------------------------------------------------------------------
static RunStats runPollingMode(size_t totalBytes, uint32_t periodMs, const std::string& pattern) {
    SimulatedUart uart;
    RingBuffer<UartRxFrame, 256> rxBuf;

    std::vector<double> latenciesUs;
    latenciesUs.reserve(totalBytes);
    std::string receivedText;
    receivedText.reserve(totalBytes);

    uint64_t pollChecks = 0;

    double procCpu0 = getProcessCpuSeconds();
    double thrCpu0 = getCurrentThreadCpuSeconds();
    auto wallStart = SteadyClock::now();

    uart.startTransmission(pattern, totalBytes, periodMs, /*enableIrq=*/false);

    // Цикл активного опроса (busy-wait polling) volatile-регистра STATUS
    while (receivedText.size() < totalBytes) {
        ++pollChecks;
        // Прямое обращение к volatile-регистру состояния
        uint32_t status = uart.regs().STATUS;
        if (status & UART_STAT_RX_READY) {
            uint8_t byte = 0;
            uint32_t seq = 0;
            SteadyClock::time_point hwTime{};
            if (uart.readByteRegister(byte, seq, hwTime)) {
                auto readTime = SteadyClock::now();
                double latUs = std::chrono::duration<double, std::micro>(readTime - hwTime).count();
                UartRxFrame frame{byte, seq, hwTime, latUs};
                rxBuf.push(frame);
            }
        }

        // Извлечение принятых данных из кольцевого буфера
        UartRxFrame out{};
        while (rxBuf.pop(out)) {
            latenciesUs.push_back(out.isrLatencyUs);
            receivedText.push_back(static_cast<char>(out.byte));
        }

        // Защита от зависания, если устройство уже остановилось (например, при overrun)
        if (!uart.isRunning() && (uart.regs().STATUS & UART_STAT_RX_READY) == 0 && rxBuf.empty()) {
            break;
        }
    }

    uart.stop();

    auto wallEnd = SteadyClock::now();
    double thrCpu1 = getCurrentThreadCpuSeconds();
    double procCpu1 = getProcessCpuSeconds();

    RunStats st;
    st.modeName = "Polling (активный опрос)";
    st.expectedBytes = totalBytes;
    st.receivedBytes = receivedText.size();
    st.hwOverruns = uart.hwOverruns();
    st.bufDropped = rxBuf.dropped();
    st.bufMaxUsed = rxBuf.maxUsed();
    st.pollChecks = pollChecks;
    st.wallTimeMs = std::chrono::duration<double, std::milli>(wallEnd - wallStart).count();
    st.processCpuMs = (procCpu1 - procCpu0) * 1000.0;
    st.hostThreadCpuMs = (thrCpu1 - thrCpu0) * 1000.0;
    if (st.wallTimeMs > 0.0) {
        st.processCpuPercentOneCore = (st.processCpuMs / st.wallTimeMs) * 100.0;
        st.hostCpuPercentOneCore = (st.hostThreadCpuMs / st.wallTimeMs) * 100.0;
    }
    computeLatencyStats(latenciesUs, st.minLatencyUs, st.avgLatencyUs, st.maxLatencyUs);
    st.avgDeliveryUs = st.avgLatencyUs;
    st.preview = receivedText.substr(0, 40);
    return st;
}

// ---------------------------------------------------------------------------
// 4b. Способ 2: Обработка событий через «прерывания» (Interrupts / callback)
// ---------------------------------------------------------------------------
static RunStats runInterruptMode(size_t totalBytes, uint32_t periodMs, const std::string& pattern) {
    SimulatedUart uart;
    RingBuffer<UartRxFrame, 256> rxBuf;

    std::mutex cvMutex;
    std::condition_variable cv;
    std::atomic<uint64_t> irqCalls{0};
    std::atomic<bool> doneSignal{false};

    // Обработчик прерывания (ISR callback):
    // выполняется мгновенно при приходе байта, быстро считывает volatile-регистр
    // и кладёт данные в кольцевой буфер, после чего будит основной поток.
    uart.setIrqCallback([&]() {
        irqCalls.fetch_add(1, std::memory_order_relaxed);
        uint8_t byte = 0;
        uint32_t seq = 0;
        SteadyClock::time_point hwTime{};
        if (uart.readByteRegister(byte, seq, hwTime)) {
            auto isrTime = SteadyClock::now();
            double isrLatUs = std::chrono::duration<double, std::micro>(isrTime - hwTime).count();
            rxBuf.push(UartRxFrame{byte, seq, hwTime, isrLatUs});
            {
                std::lock_guard<std::mutex> lk(cvMutex);
                if (seq >= totalBytes) {
                    doneSignal.store(true, std::memory_order_release);
                }
            }
            cv.notify_one();
        }
    });

    std::vector<double> isrLatenciesUs;
    std::vector<double> deliveryLatenciesUs;
    isrLatenciesUs.reserve(totalBytes);
    deliveryLatenciesUs.reserve(totalBytes);
    std::string receivedText;
    receivedText.reserve(totalBytes);

    double procCpu0 = getProcessCpuSeconds();
    double thrCpu0 = getCurrentThreadCpuSeconds();
    auto wallStart = SteadyClock::now();

    uart.startTransmission(pattern, totalBytes, periodMs, /*enableIrq=*/true);

    // Основной поток «спит» (аналог HLT/WFI) до уведомления от ISR, не расходуя ЦП
    while (receivedText.size() < totalBytes) {
        std::unique_lock<std::mutex> lk(cvMutex);
        cv.wait_for(lk, std::chrono::milliseconds(50), [&]() {
            return !rxBuf.empty() || doneSignal.load(std::memory_order_acquire) || !uart.isRunning();
        });
        lk.unlock();

        UartRxFrame out{};
        while (rxBuf.pop(out)) {
            auto consumerTime = SteadyClock::now();
            double delivUs = std::chrono::duration<double, std::micro>(consumerTime - out.hwTimestamp).count();
            isrLatenciesUs.push_back(out.isrLatencyUs);
            deliveryLatenciesUs.push_back(delivUs);
            receivedText.push_back(static_cast<char>(out.byte));
        }

        if (!uart.isRunning() && rxBuf.empty()) {
            break;
        }
    }

    uart.stop();

    auto wallEnd = SteadyClock::now();
    double thrCpu1 = getCurrentThreadCpuSeconds();
    double procCpu1 = getProcessCpuSeconds();

    RunStats st;
    st.modeName = "Interrupts (callback)";
    st.expectedBytes = totalBytes;
    st.receivedBytes = receivedText.size();
    st.hwOverruns = uart.hwOverruns();
    st.bufDropped = rxBuf.dropped();
    st.bufMaxUsed = rxBuf.maxUsed();
    st.irqCalls = irqCalls.load(std::memory_order_relaxed);
    st.wallTimeMs = std::chrono::duration<double, std::milli>(wallEnd - wallStart).count();
    st.processCpuMs = (procCpu1 - procCpu0) * 1000.0;
    st.hostThreadCpuMs = (thrCpu1 - thrCpu0) * 1000.0;
    if (st.wallTimeMs > 0.0) {
        st.processCpuPercentOneCore = (st.processCpuMs / st.wallTimeMs) * 100.0;
        st.hostCpuPercentOneCore = (st.hostThreadCpuMs / st.wallTimeMs) * 100.0;
    }
    computeLatencyStats(isrLatenciesUs, st.minLatencyUs, st.avgLatencyUs, st.maxLatencyUs);
    double dummyMin = 0.0, dummyMax = 0.0;
    computeLatencyStats(deliveryLatenciesUs, dummyMin, st.avgDeliveryUs, dummyMax);
    st.preview = receivedText.substr(0, 40);
    return st;
}

// ---------------------------------------------------------------------------
// Вспомогательные функции вывода
// ---------------------------------------------------------------------------
static void printSingleStats(const RunStats& s) {
    unsigned int cores = std::thread::hardware_concurrency();
    if (cores == 0) cores = 1;

    std::cout << "\n--- Результаты: " << s.modeName << " ---\n";
    std::cout << std::fixed << std::setprecision(2);
    std::cout << "  Принято байт:                  " << s.receivedBytes << " / " << s.expectedBytes << "\n";
    std::cout << "  Аппаратные переполнения (OVR): " << s.hwOverruns << "\n";
    std::cout << "  Потери в кольцевом буфере:     " << s.bufDropped
              << " (макс. заполнение: " << s.bufMaxUsed << " / 255)\n";
    if (s.pollChecks > 0) {
        std::cout << "  Количество проверок STATUS:    " << s.pollChecks << "\n";
    }
    if (s.irqCalls > 0) {
        std::cout << "  Срабатываний прерывания (ISR): " << s.irqCalls << "\n";
    }
    std::cout << "  Общее время теста:             " << s.wallTimeMs << " мс\n";
    std::cout << "  Время отклика (чтение DATA):   мин = " << s.minLatencyUs
              << " мкс, сред = " << s.avgLatencyUs
              << " мкс, макс = " << s.maxLatencyUs << " мкс\n";
    if (s.irqCalls > 0) {
        std::cout << "  Доставка до main (через буфер): сред = " << s.avgDeliveryUs << " мкс\n";
    }
    std::cout << "  Процессорное время (поток ЦП): " << s.hostThreadCpuMs << " мс ("
              << s.hostCpuPercentOneCore << "% от 1 ядра)\n";
    std::cout << "  Процессорное время (процесс):  " << s.processCpuMs << " мс ("
              << s.processCpuPercentOneCore << "% от 1 ядра; "
              << (s.processCpuPercentOneCore / cores) << "% от всех " << cores << " ядер)\n";
    std::cout << "  Фрагмент принятых данных:      \"" << s.preview << "\"\n";
}

static size_t utf8Len(const std::string& s) {
    size_t count = 0;
    for (unsigned char c : s) {
        if ((c & 0xC0u) != 0x80u) ++count;
    }
    return count;
}

static std::string padLeft(const std::string& s, size_t width) {
    size_t len = utf8Len(s);
    if (len >= width) return s;
    return std::string(width - len, ' ') + s;
}

static std::string padRight(const std::string& s, size_t width) {
    size_t len = utf8Len(s);
    if (len >= width) return s;
    return s + std::string(width - len, ' ');
}

static void printComparison(const RunStats& poll, const RunStats& irq) {
    unsigned int cores = std::thread::hardware_concurrency();
    if (cores == 0) cores = 1;

    std::cout << "\n===========================================================================\n";
    std::cout << "             СРАВНЕНИЕ ЭФФЕКТИВНОСТИ: POLLING vs INTERRUPTS\n";
    std::cout << "===========================================================================\n";
    std::cout << padRight("Показатель", 35)
              << padLeft("Polling", 18)
              << padLeft("Interrupts (ISR)", 22) << "\n";
    std::cout << "---------------------------------------------------------------------------\n";

    auto rowStr = [](const std::string& label, const std::string& a, const std::string& b) {
        std::cout << padRight(label, 35)
                  << padLeft(a, 18)
                  << padLeft(b, 22) << "\n";
    };

    auto fmtDouble = [](double v, const std::string& unit) {
        std::ostringstream oss;
        oss << std::fixed << std::setprecision(2) << v << " " << unit;
        return oss.str();
    };

    rowStr("Принято / ожидалось байт",
           std::to_string(poll.receivedBytes) + "/" + std::to_string(poll.expectedBytes),
           std::to_string(irq.receivedBytes) + "/" + std::to_string(irq.expectedBytes));
    rowStr("Аппаратные потери (OVERRUN)",
           std::to_string(poll.hwOverruns),
           std::to_string(irq.hwOverruns));
    rowStr("Потери кольцевого буфера",
           std::to_string(poll.bufDropped),
           std::to_string(irq.bufDropped));
    rowStr("Общее время эксперимента",
           fmtDouble(poll.wallTimeMs, "мс"),
           fmtDouble(irq.wallTimeMs, "мс"));
    rowStr("Среднее время отклика (DATA)",
           fmtDouble(poll.avgLatencyUs, "мкс"),
           fmtDouble(irq.avgLatencyUs, "мкс"));
    rowStr("Макс. время отклика (DATA)",
           fmtDouble(poll.maxLatencyUs, "мкс"),
           fmtDouble(irq.maxLatencyUs, "мкс"));
    rowStr("Средняя доставка до main",
           fmtDouble(poll.avgDeliveryUs, "мкс"),
           fmtDouble(irq.avgDeliveryUs, "мкс"));
    rowStr("Итерации опроса / вызовы ISR",
           std::to_string(poll.pollChecks),
           std::to_string(irq.irqCalls));
    rowStr("CPU-время потока обработчика",
           fmtDouble(poll.hostThreadCpuMs, "мс"),
           fmtDouble(irq.hostThreadCpuMs, "мс"));
    rowStr("Загрузка 1 ядра (поток ЦП)",
           fmtDouble(poll.hostCpuPercentOneCore, "%"),
           fmtDouble(irq.hostCpuPercentOneCore, "%"));
    rowStr("CPU-время всего процесса",
           fmtDouble(poll.processCpuMs, "мс"),
           fmtDouble(irq.processCpuMs, "мс"));
    rowStr("Загрузка 1 ядра (процесс)",
           fmtDouble(poll.processCpuPercentOneCore, "%"),
           fmtDouble(irq.processCpuPercentOneCore, "%"));
    rowStr("Загрузка всех ядер (" + std::to_string(cores) + " шт.)",
           fmtDouble(poll.processCpuPercentOneCore / cores, "%"),
           fmtDouble(irq.processCpuPercentOneCore / cores, "%"));
    std::cout << "===========================================================================\n";
    std::cout << "Вывод:\n"
              << "  - Polling обеспечивает минимальную задержку реакции на готовый байт,\n"
              << "    но полностью нагружает ядро ЦП бесполезным ожиданием в цикле опроса.\n"
              << "  - Interrupts (callback) + кольцевой буфер сохраняют малое время отклика\n"
              << "    обработчика ISR и при этом практически не нагружают ЦП между событиями.\n";
}

// ---------------------------------------------------------------------------
// Демонстрация volatile-регистров и кольцевого буфера
// ---------------------------------------------------------------------------
static void demoVolatileAndRingBuffer() {
    std::cout << "\n=== 1. Демонстрация volatile-регистров UART ===\n";
    UartRegisters regs{0, 0, 0, 5000};
    regs.CONTROL = UART_CTRL_ENABLE;

    std::cout << "Начальные регистры: CONTROL=0x" << std::hex << std::uppercase << regs.CONTROL
              << ", STATUS=0x" << regs.STATUS << ", DATA=0x" << regs.DATA << std::dec << "\n";
    std::cout << "Запускаем фоновый поток, который через 30 мс запишет байт 'Z' (0x5A) в volatile DATA\n"
              << "и поднимет флаг RX_READY в volatile STATUS...\n";

    std::thread dev([&regs]() {
        std::this_thread::sleep_for(std::chrono::milliseconds(30));
        regs.DATA = static_cast<uint32_t>('Z');
        std::atomic_thread_fence(std::memory_order_release);
        regs.STATUS = UART_STAT_RX_READY;
    });

    uint64_t spins = 0;
    // Без ключевого слова volatile оптимизатор (-O2) мог бы вынести чтение regs.STATUS
    // за цикл и превратить ожидание в бесконечный цикл.
    while ((regs.STATUS & UART_STAT_RX_READY) == 0) {
        ++spins;
    }
    std::atomic_thread_fence(std::memory_order_acquire);
    uint8_t val = static_cast<uint8_t>(regs.DATA & 0xFFu);
    regs.STATUS = regs.STATUS & ~UART_STAT_RX_READY;
    dev.join();

    std::cout << "Цикл опроса volatile STATUS завершился за " << spins << " итераций.\n";
    std::cout << "Прочитано из DATA: '" << static_cast<char>(val) << "' (0x"
              << std::hex << std::uppercase << static_cast<int>(val) << std::dec
              << "), STATUS после сброса=0x" << std::hex << regs.STATUS << std::dec << "\n";

    std::cout << "\n=== 2. Демонстрация кольцевого буфера (ёмкость = 4 байта) ===\n";
    RingBuffer<char, 5> rb; // Capacity=5 => хранит до 4 элементов
    const std::string input = "ABCDE";
    for (char c : input) {
        bool ok = rb.push(c);
        std::cout << "  push('" << c << "') -> " << (ok ? "OK" : "ПЕРЕПОЛНЕНИЕ")
                  << " | size=" << rb.size() << "/" << rb.maxCapacity()
                  << " (head=" << rb.headIndex() << ", tail=" << rb.tailIndex() << ")\n";
    }
    for (int i = 0; i < 2; ++i) {
        char c = 0;
        rb.pop(c);
        std::cout << "  pop() -> '" << c << "' | size=" << rb.size()
                  << " (head=" << rb.headIndex() << ", tail=" << rb.tailIndex() << ")\n";
    }
    for (char c : std::string("XY")) {
        bool ok = rb.push(c);
        std::cout << "  push('" << c << "') (заворот индекса!) -> " << (ok ? "OK" : "ПЕРЕПОЛНЕНИЕ")
                  << " | size=" << rb.size()
                  << " (head=" << rb.headIndex() << ", tail=" << rb.tailIndex() << ")\n";
    }
    std::cout << "  Остаток в буфере (FIFO): ";
    char c = 0;
    while (rb.pop(c)) {
        std::cout << c;
    }
    std::cout << " | всего потеряно при переполнении: " << rb.dropped() << "\n";
}

// ---------------------------------------------------------------------------
// Утилиты ввода
// ---------------------------------------------------------------------------
static bool readLineTrimmed(std::string& out) {
    if (!std::getline(std::cin, out)) return false;
    while (!out.empty() && (out.back() == '\r' || out.back() == '\n' || out.back() == ' ' || out.back() == '\t')) {
        out.pop_back();
    }
    size_t start = 0;
    while (start < out.size() && (out[start] == ' ' || out[start] == '\t')) ++start;
    out = out.substr(start);
    return true;
}

static bool parsePositiveSize(const std::string& s, size_t minV, size_t maxV, size_t& out) {
    try {
        size_t pos = 0;
        unsigned long long v = std::stoull(s, &pos, 10);
        if (pos != s.size() || v < minV || v > maxV) return false;
        out = static_cast<size_t>(v);
        return true;
    } catch (...) {
        return false;
    }
}

int main(int argc, char* argv[]) {
#ifdef _WIN32
    SetConsoleOutputCP(CP_UTF8);
    SetConsoleCP(CP_UTF8);
#endif

    size_t totalBytes = 60;
    uint32_t periodMs = 10;
    std::string pattern = "UART_TEST_DATA_12345_";

    // Поддержка неинтерактивного запуска: lab3.exe --compare [байт] [период_мс]
    if (argc >= 2 && std::string(argv[1]) == "--compare") {
        if (argc >= 3) {
            size_t b = 0;
            if (parsePositiveSize(argv[2], 1, 10000, b)) totalBytes = b;
        }
        if (argc >= 4) {
            size_t p = 0;
            if (parsePositiveSize(argv[3], 1, 1000, p)) periodMs = static_cast<uint32_t>(p);
        }
        demoVolatileAndRingBuffer();
        std::cout << "\nЗапуск сравнения: байт = " << totalBytes << ", период = " << periodMs << " мс...\n";
        RunStats poll = runPollingMode(totalBytes, periodMs, pattern);
        RunStats irq  = runInterruptMode(totalBytes, periodMs, pattern);
        printSingleStats(poll);
        printSingleStats(irq);
        printComparison(poll, irq);
        return 0;
    }

    while (true) {
        std::cout << "\n======================================================\n"
                  << " Лабораторная работа №3: Моделирование UART (C++)\n"
                  << " Параметры: байт = " << totalBytes
                  << ", период = " << periodMs << " мс"
                  << ", шаблон = \"" << pattern << "\"\n"
                  << "======================================================\n"
                  << "1. Демонстрация volatile-регистров и кольцевого буфера\n"
                  << "2. Ввод от UART: режим опроса (Polling)\n"
                  << "3. Ввод от UART: режим прерываний (Interrupts / callback)\n"
                  << "4. Сравнить Polling и Interrupts (отклик и загрузка ЦП)\n"
                  << "5. Изменить параметры моделирования\n"
                  << "0. Выход\n"
                  << "Выберите пункт: " << std::flush;

        std::string choice;
        if (!readLineTrimmed(choice)) break;

        if (choice == "0") {
            std::cout << "Завершение работы.\n";
            break;
        } else if (choice == "1") {
            demoVolatileAndRingBuffer();
        } else if (choice == "2") {
            std::cout << "Запуск Polling (" << totalBytes << " байт, период " << periodMs << " мс)...\n";
            RunStats s = runPollingMode(totalBytes, periodMs, pattern);
            printSingleStats(s);
        } else if (choice == "3") {
            std::cout << "Запуск Interrupts (" << totalBytes << " байт, период " << periodMs << " мс)...\n";
            RunStats s = runInterruptMode(totalBytes, periodMs, pattern);
            printSingleStats(s);
        } else if (choice == "4") {
            std::cout << "Выполняется сравнение (" << totalBytes << " байт, период " << periodMs << " мс)...\n";
            std::cout << "[1/2] Тестирование Polling...\n";
            RunStats poll = runPollingMode(totalBytes, periodMs, pattern);
            std::cout << "[2/2] Тестирование Interrupts (callback)...\n";
            RunStats irq = runInterruptMode(totalBytes, periodMs, pattern);
            printSingleStats(poll);
            printSingleStats(irq);
            printComparison(poll, irq);
        } else if (choice == "5") {
            std::string buf;
            std::cout << "Количество байт (1..5000, сейчас " << totalBytes << "): " << std::flush;
            if (readLineTrimmed(buf) && !buf.empty()) {
                size_t v = 0;
                if (parsePositiveSize(buf, 1, 5000, v)) totalBytes = v;
                else std::cout << "Ошибка: введите целое число от 1 до 5000.\n";
            }
            std::cout << "Период прихода байта в мс (1..500, сейчас " << periodMs << "): " << std::flush;
            if (readLineTrimmed(buf) && !buf.empty()) {
                size_t v = 0;
                if (parsePositiveSize(buf, 1, 500, v)) periodMs = static_cast<uint32_t>(v);
                else std::cout << "Ошибка: введите целое число от 1 до 500.\n";
            }
            std::cout << "Шаблон передаваемой строки (Enter — оставить без изменений): " << std::flush;
            if (readLineTrimmed(buf) && !buf.empty()) {
                pattern = buf;
            }
            std::cout << "Параметры обновлены.\n";
        } else {
            std::cout << "Некорректный пункт меню. Введите число от 0 до 5.\n";
        }
    }

    return 0;
}
