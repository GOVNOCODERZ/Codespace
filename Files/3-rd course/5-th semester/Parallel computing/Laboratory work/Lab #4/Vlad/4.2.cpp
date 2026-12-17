// Использование: 4.2 [runs] (по умолчанию 15)
// Прогоняет сетку Таблицы 4.2 по input_1.bmp .. input_3.bmp (Ksize = 5, 9, 13),
// сохраняет output_X_seq.bmp / output_X_omp.bmp / output_X_tbb.bmp и results_4_2.csv.
//
// Реализованные механизмы:
//   - Сортировка окна: быстрая 3-сторонняя сортировка (QuickSort + вставки на <= 12,
//     на базе быстрой сортировки из лаб. 3) + планарное хранение каналов RGB (memcpy).
//   - Распараллеливание (внешний цикл по строкам y): seq,
//     OpenMP parallel for (schedule(dynamic, 8)), oneTBB parallel_for (blocked_range, лямбда).

#include <iostream>
#include <fstream>
#include <vector>
#include <string>
#include <functional>
#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <cmath>
#include <omp.h>
#include <tbb/tbb.h>
#include "bmp.h"

using namespace std;

// MARK: Планарное представление RGB (раздельные каналы для быстрого memcpy)
struct PlanarRGB {
    int W = 0, H = 0;
    vector<uint8_t> r, g, b;

    void Alloc(int w, int h) {
        W = w; H = h;
        size_t sz = (size_t)w * h;
        r.resize(sz); g.resize(sz); b.resize(sz);
    }

    void Clear() {
        fill(r.begin(), r.end(), 0);
        fill(g.begin(), g.end(), 0);
        fill(b.begin(), b.end(), 0);
    }

    void FromBMP(RGBTRIPLE** src, int w, int h) {
        Alloc(w, h);
        for (int y = 0; y < h; y++) {
            const RGBTRIPLE* row = src[y];
            size_t base = (size_t)y * w;
            for (int x = 0; x < w; x++) {
                r[base + x] = row[x].rgbtRed;
                g[base + x] = row[x].rgbtGreen;
                b[base + x] = row[x].rgbtBlue;
            }
        }
    }

    void ToBMP(RGBTRIPLE** dst) const {
        for (int y = 0; y < H; y++) {
            RGBTRIPLE* row = dst[y];
            size_t base = (size_t)y * W;
            for (int x = 0; x < W; x++) {
                row[x].rgbtRed   = r[base + x];
                row[x].rgbtGreen = g[base + x];
                row[x].rgbtBlue  = b[base + x];
            }
        }
    }

    bool Equals(const PlanarRGB& o) const {
        return W == o.W && H == o.H && r == o.r && g == o.g && b == o.b;
    }
};

// MARK: 3-сторонняя быстрая сортировка для окна (25..169 байт)
static inline void QuickSort3Way(uint8_t* __restrict a, int lo, int hi) {
    while (lo < hi) {
        if (hi - lo <= 12) {
            for (int i = lo + 1; i <= hi; i++) {
                uint8_t key = a[i];
                int j = i - 1;
                while (j >= lo && a[j] > key) {
                    a[j + 1] = a[j];
                    j--;
                }
                a[j + 1] = key;
            }
            return;
        }
        uint8_t pivot = a[lo + ((hi - lo) >> 1)];
        int lt = lo, i = lo, gt = hi;
        while (i <= gt) {
            if (a[i] < pivot)      { swap(a[lt++], a[i++]); }
            else if (a[i] > pivot) { swap(a[i], a[gt--]); }
            else                   { i++; }
        }
        if (lt - lo < hi - gt) {
            QuickSort3Way(a, lo, lt - 1);
            lo = gt + 1;
        } else {
            QuickSort3Way(a, gt + 1, hi);
            hi = lt - 1;
        }
    }
}

// MARK: Медианная фильтрация одной строки одного канала и всех 3 каналов
static inline void MedianRowChannel(const uint8_t* inCh, uint8_t* outCh, int W, int H, int R, int y) {
    const int K = 2 * R + 1;
    const int N = K * K;
    const int mid = N / 2;

    const uint8_t* rows[16];
    for (int dy = -R; dy <= R; dy++) {
        int ky = y + dy;
        if (ky < 0) ky = 0;
        if (ky > H - 1) ky = H - 1;
        rows[dy + R] = inCh + (size_t)ky * W;
    }

    uint8_t buf[256];
    uint8_t* dst = outCh + (size_t)y * W;

    for (int x = 0; x < W; x++) {
        if (x >= R && x < W - R) {
            uint8_t* ptr = buf;
            int x0 = x - R;
            for (int ry = 0; ry < K; ry++) {
                memcpy(ptr, rows[ry] + x0, (size_t)K);
                ptr += K;
            }
        } else {
            int m = 0;
            for (int ry = 0; ry < K; ry++) {
                const uint8_t* row = rows[ry];
                for (int dx = -R; dx <= R; dx++) {
                    int kx = x + dx;
                    if (kx < 0) kx = 0;
                    if (kx > W - 1) kx = W - 1;
                    buf[m++] = row[kx];
                }
            }
        }
        QuickSort3Way(buf, 0, N - 1);
        dst[x] = buf[mid];
    }
}

static inline void MedianRow(const PlanarRGB& src, PlanarRGB& dst, int R, int y) {
    MedianRowChannel(src.r.data(), dst.r.data(), src.W, src.H, R, y);
    MedianRowChannel(src.g.data(), dst.g.data(), src.W, src.H, R, y);
    MedianRowChannel(src.b.data(), dst.b.data(), src.W, src.H, R, y);
}

// MARK: Реализации фильтра (распараллеливается только внешний цикл по строкам y)
static void MedianSeq(const PlanarRGB& src, PlanarRGB& dst, int R) {
    for (int y = 0; y < src.H; y++)
        MedianRow(src, dst, R, y);
}

static void MedianOmp(const PlanarRGB& src, PlanarRGB& dst, int R) {
#pragma omp parallel for schedule(dynamic, 8)
    for (int y = 0; y < src.H; y++)
        MedianRow(src, dst, R, y);
}

static void MedianTbb(const PlanarRGB& src, PlanarRGB& dst, int R) {
    tbb::parallel_for(tbb::blocked_range<int>(0, src.H, 8), [&](const tbb::blocked_range<int>& r) {
        for (int y = r.begin(); y < r.end(); y++)
            MedianRow(src, dst, R, y);
    });
}

// MARK: Статистика замеров
static double AvgTrustedIntervalMED(vector<double> t) {
    if (t.size() < 2) return t.empty() ? 0.0 : t[0];
    sort(t.begin(), t.end());
    int cnt = (int)t.size();
    double avg = 0.0;
    for (double v : t) avg += v;
    avg /= cnt;
    double med = t[cnt / 2], sd = 0.0, res = 0.0;
    for (double v : t) sd += (v - avg) * (v - avg);
    sd = sqrt(sd / (cnt - 1.0));
    int n = 0;
    for (double v : t)
        if (fabs(v - med) <= sd) { res += v; n++; }
    return n ? res / n : avg;
}

enum class Backend { Seq, Omp, Tbb };

static double Measure(Backend bk, int th, int runs, const function<void()>& fn) {
    vector<double> times;
    times.reserve(runs);
    if (bk == Backend::Seq) {
        for (int r = 0; r < runs; r++) {
            double t0 = omp_get_wtime();
            fn();
            times.push_back((omp_get_wtime() - t0) * 1000.0);
            cout << "+" << flush;
        }
    } else if (bk == Backend::Omp) {
        omp_set_num_threads(th);
#pragma omp parallel
        {}
        for (int r = 0; r < runs; r++) {
            double t0 = omp_get_wtime();
            fn();
            times.push_back((omp_get_wtime() - t0) * 1000.0);
            cout << "+" << flush;
        }
    } else {
        tbb::global_control gc(tbb::global_control::max_allowed_parallelism, th);
        tbb::task_arena arena(th);
        arena.execute([&] {
            tbb::parallel_for(0, th * 4, [](int) {});
            for (int r = 0; r < runs; r++) {
                double t0 = omp_get_wtime();
                fn();
                times.push_back((omp_get_wtime() - t0) * 1000.0);
                cout << "+" << flush;
            }
        });
    }
    cout << endl;
    return AvgTrustedIntervalMED(times);
}

// MARK: Тестирование
struct FilterImpl {
    string code;
    string name;
    Backend bk;
    void (*fn)(const PlanarRGB&, PlanarRGB&, int);
};

static void RunDataset(int ds, const string& inPath, int runs, ofstream& csv) {
    if (!ifstream(inPath, ios::binary)) {
        cout << "\n[SKIP] Dataset " << ds << ": " << inPath << " not found" << endl;
        return;
    }

    RGBTRIPLE** raw = nullptr;
    BITMAPFILEHEADER fh;
    BITMAPINFOHEADER ih;
    BMPRead(raw, fh, ih, inPath.c_str());
    const int W = ih.biWidth, H = ih.biHeight;
    if (W <= 0 || H <= 0 || ih.biBitCount != 24) {
        cerr << "Unsupported image: " << inPath << endl;
        FreeImage(raw);
        return;
    }

    const string resStr = to_string(W) + "x" + to_string(H);
    cout << "\n=== Dataset " << ds << ": " << inPath << " (" << resStr << ") ===" << endl;

    PlanarRGB src, dst, refs[3];
    src.FromBMP(raw, W, H);
    dst.Alloc(W, H);

    // По методичке: Ksize = 5, 9, 13 (R = 2, 4, 6)
    const int radii[3] = { 2, 4, 6 };
    const FilterImpl impls[3] = {
        { "seq", "Median Quick (seq)",  Backend::Seq, MedianSeq },
        { "omp", "Median Quick OpenMP", Backend::Omp, MedianOmp },
        { "tbb", "Median Quick oneTBB", Backend::Tbb, MedianTbb }
    };

    double tSeq[3] = { 0.0, 0.0, 0.0 };

    for (const auto& impl : impls) {
        int thMin = (impl.bk == Backend::Seq) ? 1 : 2;
        int thMax = (impl.bk == Backend::Seq) ? 1 : 4;
        for (int th = thMin; th <= thMax; th++) {
            for (int ri = 0; ri < 3; ri++) {
                int R = radii[ri], Ksize = 2 * R + 1;
                dst.Clear();

                cout << impl.name;
                if (th > 1) cout << " [" << th << " threads]";
                cout << " Ksize=" << Ksize << "\t" << flush;

                double avg = Measure(impl.bk, th, runs, [&] { impl.fn(src, dst, R); });

                bool ok = true;
                if (impl.bk == Backend::Seq) {
                    tSeq[ri] = avg;
                    refs[ri] = dst;
                } else if (!dst.Equals(refs[ri])) {
                    ok = false;
                }
                double sp = (avg > 0.0) ? (tSeq[ri] / avg) : 0.0;

                // Сохраняем выходной файл output_X_alg.bmp для Ksize = 9 (ri == 1)
                if (ri == 1 && (th == 1 || th == 4)) {
                    dst.ToBMP(raw);
                    string outPath = "output_" + to_string(ds) + "_" + impl.code + ".bmp";
                    BMPWrite(raw, W, H, outPath.c_str());
                    cout << "  saved: " << outPath << endl;
                }

                cout << "  avg: " << avg << " ms, Sp: " << sp << (ok ? "" : "  <-- MISMATCH") << endl;
                csv << ds << ',' << '"' << inPath << '"' << ',' << '"' << resStr << '"' << ','
                    << '"' << impl.name << '"' << ',' << th << ',' << Ksize << ','
                    << avg << ',' << sp << ',' << (ok ? "OK" : "FAIL") << '\n';
                csv.flush();
            }
        }
    }

    FreeImage(raw);
}

int main(int argc, char** argv) {
    int runs = (argc > 1) ? atoi(argv[1]) : 15;
    if (runs < 1) runs = 1;

    ofstream csv("results_4_2.csv");
    if (!csv.is_open()) {
        cerr << "Cannot open results_4_2.csv" << endl;
        return 1;
    }
    csv << "Dataset,Image,Resolution,Algorithm,Threads,Ksize,Time_ms,Speedup,Check\n";

    cout << "Runs: " << runs << ", OpenMP max threads: " << omp_get_max_threads()
         << ", oneTBB default threads: " << tbb::info::default_concurrency() << endl;

    for (int ds = 1; ds <= 3; ds++)
        RunDataset(ds, "input_" + to_string(ds) + ".bmp", runs, csv);

    csv.close();
    cout << "\nResults written to results_4_2.csv" << endl;
    return 0;
}
