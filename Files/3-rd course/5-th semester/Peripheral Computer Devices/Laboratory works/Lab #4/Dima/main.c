/*
 * Лабораторные работы № 4-5.
 * Моделирование защищённого режима, возврата в реальный режим и вывода на экран.
 * Язык: C (C11).
 *
 * Сборка (MinGW / MSYS2 GCC):
 *   gcc -std=c11 -O2 -Wall -Wextra main.c -o lab4_5.exe
 * Сборка (MSVC):
 *   cl /W4 /O2 /utf-8 main.c /Fe:lab4_5.exe
 */

#include <ctype.h>
#include <errno.h>
#include <inttypes.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#endif

/* ---------------------------------------------------------------------------
 * Константы модели памяти, GDT и текстового экрана VGA
 * ------------------------------------------------------------------------- */
#define MEM_SIZE      0x110000u  /* 1 114 112 байт (0x00000 .. 0x10FFFF) */
#define VGA_BASE      0xB8000u
#define VGA_ROWS      25
#define VGA_COLS      80
#define VGA_REAL_SEG  0xB800u
#define VGA_PROT_SEL  0x0020u

typedef enum {
    MODE_REAL = 0,
    MODE_PROTECTED = 1
} CpuMode;

/* Структура дескриптора сегмента по методичке */
typedef struct {
    uint32_t base;       /* базовый адрес */
    uint32_t limit;      /* последнее допустимое смещение (включительно) */
    bool present;        /* признак присутствия */
    bool writable;       /* разрешение записи */
    const char *purpose; /* назначение записи GDT */
} SegmentDescriptor;

/* Глобальная модель памяти (начальные значения — 0x00) */
static uint8_t memory[MEM_SIZE];

/* Начальный режим — REAL */
static CpuMode current_mode = MODE_REAL;

/* Таблица дескрипторов GDT (строго по таблице из методички) */
static const SegmentDescriptor gdt[] = {
    { 0x00000u, 0x0000u, false, false, "Нулевая запись" }, /* индекс 0, селектор 00 */
    { 0x01000u, 0x00FFu, true,  true,  "Данные A"       }, /* индекс 1, селектор 08 */
    { 0x02000u, 0x00FFu, true,  true,  "Данные B"       }, /* индекс 2, селектор 10 */
    { 0x03000u, 0x000Fu, true,  false, "Только чтение"  }, /* индекс 3, селектор 18 */
    { 0xB8000u, 0x0F9Fu, true,  true,  "Модель экрана"  }  /* индекс 4, селектор 20 */
};

#define GDT_COUNT (sizeof(gdt) / sizeof(gdt[0]))

/* ---------------------------------------------------------------------------
 * Безопасный ввод строк и разбор чисел (без аварийного завершения)
 * ------------------------------------------------------------------------- */
static bool read_line(char *buf, size_t size) {
    if (!fgets(buf, (int)size, stdin)) {
        return false;
    }
    /* Если строка не поместилась в буфер — дочитываем остаток до '\n' */
    size_t len = strlen(buf);
    if (len > 0 && buf[len - 1] != '\n') {
        int ch;
        while ((ch = getchar()) != '\n' && ch != EOF) {
            /* пропускаем остаток длинной строки */
        }
    }
    return true;
}

static char *trim_whitespace(char *s) {
    while (*s && isspace((unsigned char)*s)) {
        s++;
    }
    size_t len = strlen(s);
    while (len > 0 && isspace((unsigned char)s[len - 1])) {
        s[--len] = '\0';
    }
    return s;
}

static bool parse_hex_u32(const char *str, uint32_t min_val, uint32_t max_val, uint32_t *out) {
    if (!str || *str == '\0') {
        return false;
    }
    const char *p = str;
    if (*p == '+' || *p == '-') {
        return false;
    }
    if (p[0] == '0' && (p[1] == 'x' || p[1] == 'X')) {
        p += 2;
    }
    if (*p == '\0') {
        return false;
    }
    for (const char *q = p; *q != '\0'; ++q) {
        if (!isxdigit((unsigned char)*q)) {
            return false;
        }
    }
    errno = 0;
    char *end = NULL;
    unsigned long long val = strtoull(p, &end, 16);
    if (errno == ERANGE || !end || *end != '\0') {
        return false;
    }
    if (val < min_val || val > max_val) {
        return false;
    }
    *out = (uint32_t)val;
    return true;
}

static bool parse_dec_int(const char *str, int *out) {
    if (!str || *str == '\0') {
        return false;
    }
    const char *p = str;
    if (*p == '+' || *p == '-') {
        p++;
    }
    if (*p == '\0') {
        return false;
    }
    for (const char *q = p; *q != '\0'; ++q) {
        if (!isdigit((unsigned char)*q)) {
            return false;
        }
    }
    errno = 0;
    char *end = NULL;
    long val = strtol(str, &end, 10);
    if (errno == ERANGE || !end || *end != '\0') {
        return false;
    }
    *out = (int)val;
    return true;
}

static bool prompt_hex(const char *prompt, uint32_t min_val, uint32_t max_val, uint32_t *out) {
    char line[128];
    printf("%s", prompt);
    fflush(stdout);
    if (!read_line(line, sizeof(line))) {
        return false;
    }
    char *trimmed = trim_whitespace(line);
    if (!parse_hex_u32(trimmed, min_val, max_val, out)) {
        printf("Ошибка ввода: ожидается шестнадцатеричное число в диапазоне 0x%X..0x%X (введено: \"%s\").\n",
               min_val, max_val, trimmed);
        return false;
    }
    return true;
}

static bool prompt_dec(const char *prompt, int *out) {
    char line[128];
    printf("%s", prompt);
    fflush(stdout);
    if (!read_line(line, sizeof(line))) {
        return false;
    }
    char *trimmed = trim_whitespace(line);
    if (!parse_dec_int(trimmed, out)) {
        printf("Ошибка ввода: ожидается десятичное целое число (введено: \"%s\").\n", trimmed);
        return false;
    }
    return true;
}

static int utf8_display_width(const char *s) {
    int count = 0;
    for (; *s; ++s) {
        if (((unsigned char)*s & 0xC0u) != 0x80u) {
            count++;
        }
    }
    return count;
}

static void print_padded(const char *s, int width) {
    int len = utf8_display_width(s);
    fputs(s, stdout);
    for (int i = len; i < width; ++i) {
        putchar(' ');
    }
}

/* ---------------------------------------------------------------------------
 * 1. Отображение таблицы GDT
 * ------------------------------------------------------------------------- */
static void show_gdt(void) {
    printf("\nТаблица дескрипторов GDT (размер модели памяти: 0x%X байт):\n", MEM_SIZE);
    printf("+--------+----------+---------+--------+--------------+--------+-----------------+\n");
    printf("| Индекс | Селектор |  База   | Лимит  | Присутствует | Запись | Назначение      |\n");
    printf("+--------+----------+---------+--------+--------------+--------+-----------------+\n");
    for (size_t i = 0; i < GDT_COUNT; ++i) {
        uint32_t selector = (uint32_t)(i << 3);
        const SegmentDescriptor *d = &gdt[i];
        if (i == 0) {
            printf("| %6zu |   0x%02X   |    -    |   -    | ", i, selector);
        } else {
            printf("| %6zu |   0x%02X   | 0x%05X | 0x%04X | ", i, selector, d->base, d->limit);
        }
        print_padded(d->present ? "Да" : "Нет", 12);
        printf(" | ");
        print_padded(d->writable ? "Да" : "Нет", 6);
        printf(" | ");
        print_padded(d->purpose, 15);
        printf(" |\n");
    }
    printf("+--------+----------+---------+--------+--------------+--------+-----------------+\n");
    printf("Примечание: лимит включается в допустимый диапазон смещений (0x0000..лимит).\n");
}

/* ---------------------------------------------------------------------------
 * 2 и 3. Переключение режимов REAL <-> PROTECTED
 * ------------------------------------------------------------------------- */
static void switch_to_protected(void) {
    if (current_mode == MODE_PROTECTED) {
        printf("Модель уже находится в защищённом режиме (PROTECTED).\n");
        return;
    }
    current_mode = MODE_PROTECTED;
    printf("Переход в защищённый режим (PROTECTED) выполнен.\n");
    printf("Далее для вычисления адресов и проверки прав используется таблица GDT.\n");
    printf("Содержимое памяти и таблицы GDT сохранено.\n");
}

static void switch_to_real(void) {
    if (current_mode == MODE_REAL) {
        printf("Модель уже находится в реальном режиме (REAL).\n");
        return;
    }
    current_mode = MODE_REAL;
    printf("Возврат в реальный режим (REAL) выполнен.\n");
    printf("Теперь адрес вычисляется по формуле: сегмент * 0x10 + смещение.\n");
    printf("Таблица GDT в режиме REAL не используется; память и GDT сохранены.\n");
}

/* ---------------------------------------------------------------------------
 * Вычисление и проверка адресов в режиме REAL
 * ------------------------------------------------------------------------- */
static bool translate_real(uint32_t segment, uint32_t offset, uint32_t *out_addr) {
    uint64_t addr = (uint64_t)segment * 0x10ull + (uint64_t)offset;
    printf("  [REAL] Формула: сегмент * 0x10 + смещение\n");
    printf("  [REAL] Расчёт:  0x%04X * 0x10 + 0x%04X = 0x%" PRIX64 "\n",
           segment, offset, addr);
    if (addr >= MEM_SIZE) {
        printf("  Отказ: вычисленный адрес 0x%" PRIX64 " выходит за пределы модели памяти (0x00000..0x%X).\n",
               addr, MEM_SIZE - 1u);
        return false;
    }
    printf("  Проверка границ памяти: 0x%" PRIX64 " < 0x%X -> OK\n", addr, MEM_SIZE);
    *out_addr = (uint32_t)addr;
    return true;
}

static bool read_byte_real(uint32_t segment, uint32_t offset, uint8_t *out_val) {
    uint32_t addr = 0;
    if (!translate_real(segment, offset, &addr)) {
        return false;
    }
    *out_val = memory[addr];
    printf("  Результат чтения: memory[0x%X] = 0x%02X\n", addr, *out_val);
    return true;
}

static bool write_byte_real(uint32_t segment, uint32_t offset, uint8_t value) {
    uint32_t addr = 0;
    if (!translate_real(segment, offset, &addr)) {
        printf("  Память не изменена.\n");
        return false;
    }
    memory[addr] = value;
    printf("  Результат записи: memory[0x%X] <- 0x%02X\n", addr, value);
    return true;
}

/* ---------------------------------------------------------------------------
 * Вычисление и 6 последовательных проверок в режиме PROTECTED
 * ------------------------------------------------------------------------- */
static bool translate_protected(uint32_t selector, uint32_t offset, bool is_write, uint32_t *out_addr) {
    printf("  [PROTECTED] Селектор = 0x%02X, смещение = 0x%X, операция = %s\n",
           selector, offset, is_write ? "ЗАПИСЬ" : "ЧТЕНИЕ");

    /* Проверка 1: поддерживается ли вариант селектора (три младших бита == 0) */
    if ((selector & 0x7u) != 0u) {
        printf("  1. Формат селектора: ОШИБКА — Этот вариант селектора не поддерживается учебной моделью.\n");
        return false;
    }
    printf("  1. Формат селектора (младшие 3 бита = 0): OK\n");

    /* Проверка 2: не является ли селектор нулевым */
    if (selector == 0u) {
        printf("  2. Нулевой селектор: ОШИБКА — селектор 0x00 является нулевым, обращение запрещено.\n");
        return false;
    }
    printf("  2. Ненулевой селектор: OK\n");

    /* Проверка 3: существует ли запись GDT и присутствует ли сегмент */
    uint32_t index = selector >> 3;
    printf("  3. Индекс записи GDT: 0x%02X >> 3 = %u -> ", selector, index);
    if (index >= GDT_COUNT) {
        printf("ОШИБКА — запись с индексом %u отсутствует в GDT (всего записей: %zu).\n",
               index, GDT_COUNT);
        return false;
    }
    const SegmentDescriptor *desc = &gdt[index];
    if (!desc->present) {
        printf("ОШИБКА — сегмент с индексом %u не присутствует (present = Нет).\n", index);
        return false;
    }
    printf("OK (база = 0x%X, лимит = 0x%X, запись = %s, \"%s\")\n",
           desc->base, desc->limit, desc->writable ? "Да" : "Нет", desc->purpose);

    /* Проверка 4: не превышает ли смещение лимит (лимит включён) */
    if (offset > desc->limit) {
        printf("  4. Проверка лимита: ОШИБКА — смещение 0x%X превышает лимит 0x%X.\n",
               offset, desc->limit);
        return false;
    }
    printf("  4. Проверка лимита: смещение 0x%X <= лимита 0x%X -> OK\n", offset, desc->limit);

    /* Проверка 5: разрешена ли запись, если выполняется запись */
    if (is_write) {
        if (!desc->writable) {
            printf("  5. Право записи: ОШИБКА — запись запрещена (сегмент \"%s\" только для чтения).\n",
                   desc->purpose);
            return false;
        }
        printf("  5. Право записи: разрешено -> OK\n");
    } else {
        printf("  5. Право чтения: разрешено -> OK\n");
    }

    /* Проверка 6: попадает ли итоговый адрес в массив памяти */
    uint64_t addr = (uint64_t)desc->base + (uint64_t)offset;
    if (addr >= MEM_SIZE) {
        printf("  6. Границы памяти: ОШИБКА — адрес 0x%X + 0x%X = 0x%" PRIX64
               " выходит за границы памяти (0x%X).\n",
               desc->base, offset, addr, MEM_SIZE);
        return false;
    }
    printf("  6. Границы памяти: адрес = 0x%X + 0x%X = 0x%" PRIX64 " (< 0x%X) -> OK\n",
           desc->base, offset, addr, MEM_SIZE);

    *out_addr = (uint32_t)addr;
    return true;
}

static bool read_byte_protected(uint32_t selector, uint32_t offset, uint8_t *out_val) {
    uint32_t addr = 0;
    if (!translate_protected(selector, offset, false, &addr)) {
        return false;
    }
    *out_val = memory[addr];
    printf("  Результат чтения: memory[0x%X] = 0x%02X\n", addr, *out_val);
    return true;
}

static bool write_byte_protected(uint32_t selector, uint32_t offset, uint8_t value) {
    uint32_t addr = 0;
    if (!translate_protected(selector, offset, true, &addr)) {
        printf("  Память не изменена.\n");
        return false;
    }
    memory[addr] = value;
    printf("  Результат записи: memory[0x%X] <- 0x%02X\n", addr, value);
    return true;
}

/* ---------------------------------------------------------------------------
 * 4 и 5. Обработчики пунктов меню "Прочитать байт" и "Записать байт"
 * ------------------------------------------------------------------------- */
static void handle_read_byte(void) {
    uint8_t val = 0;
    if (current_mode == MODE_REAL) {
        uint32_t seg = 0, off = 0;
        if (!prompt_hex("Введите сегмент (hex, 0000..FFFF): ", 0x0000u, 0xFFFFu, &seg)) return;
        if (!prompt_hex("Введите смещение (hex, 0000..FFFF): ", 0x0000u, 0xFFFFu, &off)) return;
        read_byte_real(seg, off, &val);
    } else {
        uint32_t sel = 0, off = 0;
        if (!prompt_hex("Введите селектор (hex, 0000..FFFF): ", 0x0000u, 0xFFFFu, &sel)) return;
        if (!prompt_hex("Введите смещение (hex, 0..FFFFFFFF): ", 0x0000u, 0xFFFFFFFFu, &off)) return;
        read_byte_protected(sel, off, &val);
    }
}

static void handle_write_byte(void) {
    if (current_mode == MODE_REAL) {
        uint32_t seg = 0, off = 0, val = 0;
        if (!prompt_hex("Введите сегмент (hex, 0000..FFFF): ", 0x0000u, 0xFFFFu, &seg)) return;
        if (!prompt_hex("Введите смещение (hex, 0000..FFFF): ", 0x0000u, 0xFFFFu, &off)) return;
        if (!prompt_hex("Введите значение байта (hex, 00..FF): ", 0x00u, 0xFFu, &val)) return;
        write_byte_real(seg, off, (uint8_t)val);
    } else {
        uint32_t sel = 0, off = 0, val = 0;
        if (!prompt_hex("Введите селектор (hex, 0000..FFFF): ", 0x0000u, 0xFFFFu, &sel)) return;
        if (!prompt_hex("Введите смещение (hex, 0..FFFFFFFF): ", 0x0000u, 0xFFFFFFFFu, &off)) return;
        if (!prompt_hex("Введите значение байта (hex, 00..FF): ", 0x00u, 0xFFu, &val)) return;
        write_byte_protected(sel, off, (uint8_t)val);
    }
}

/* ---------------------------------------------------------------------------
 * 6. Запись символа в модель текстового экрана VGA (0xB8000, 80x25)
 * ------------------------------------------------------------------------- */
static void handle_write_screen_char(void) {
    int row = 0, col = 0;
    if (!prompt_dec("Введите строку (десятичная, 0..24): ", &row)) return;
    if (row < 0 || row >= VGA_ROWS) {
        printf("Ошибка: некорректный номер строки %d (допустимый диапазон: 0..%d). Память не изменена.\n",
               row, VGA_ROWS - 1);
        return;
    }

    if (!prompt_dec("Введите столбец (десятичный, 0..79): ", &col)) return;
    if (col < 0 || col >= VGA_COLS) {
        printf("Ошибка: некорректный номер столбца %d (допустимый диапазон: 0..%d). Память не изменена.\n",
               col, VGA_COLS - 1);
        return;
    }

    char line[128];
    printf("Введите символ (латинская буква, цифра или знак ASCII): ");
    fflush(stdout);
    if (!read_line(line, sizeof(line))) return;
    /* Убираем только перевод строки, чтобы можно было ввести и пробел ' ' */
    size_t len = strlen(line);
    while (len > 0 && (line[len - 1] == '\n' || line[len - 1] == '\r')) {
        line[--len] = '\0';
    }
    if (len != 1) {
        printf("Ошибка: введите ровно один символ ASCII (получено символов: %zu). Память не изменена.\n", len);
        return;
    }
    unsigned char ch = (unsigned char)line[0];
    if (ch < 0x20u || ch > 0x7Eu) {
        printf("Ошибка: допускаются только печатные символы ASCII (0x20..0x7E). Память не изменена.\n");
        return;
    }

    uint32_t attr = 0;
    if (!prompt_hex("Введите атрибут цвета (hex, 00..FF, например 0C): ", 0x00u, 0xFFu, &attr)) return;

    uint32_t offset = 2u * ((uint32_t)row * (uint32_t)VGA_COLS + (uint32_t)col);
    uint32_t char_addr = VGA_BASE + offset;
    uint32_t attr_addr = char_addr + 1u;

    printf("\nРасчёт видеопамяти VGA (строка=%d, столбец=%d):\n", row, col);
    printf("  смещение       = 2 * (%d * 80 + %d) = %u (0x%04X)\n", row, col, offset, offset);
    printf("  адрес символа  = 0x%X + 0x%04X = 0x%X\n", VGA_BASE, offset, char_addr);
    printf("  адрес атрибута = 0x%X + 1 = 0x%X\n", char_addr, attr_addr);

    bool ok1 = false, ok2 = false;
    if (current_mode == MODE_REAL) {
        printf("\nЗапись байта символа (режим REAL, сегмент 0x%04X, смещение 0x%04X):\n",
               VGA_REAL_SEG, offset);
        ok1 = write_byte_real(VGA_REAL_SEG, offset, (uint8_t)ch);
        if (ok1) {
            printf("Запись байта атрибута (режим REAL, сегмент 0x%04X, смещение 0x%04X):\n",
                   VGA_REAL_SEG, offset + 1u);
            ok2 = write_byte_real(VGA_REAL_SEG, offset + 1u, (uint8_t)attr);
        }
    } else {
        printf("\nЗапись байта символа (режим PROTECTED, селектор 0x%02X, смещение 0x%04X):\n",
               VGA_PROT_SEL, offset);
        ok1 = write_byte_protected(VGA_PROT_SEL, offset, (uint8_t)ch);
        if (ok1) {
            printf("Запись байта атрибута (режим PROTECTED, селектор 0x%02X, смещение 0x%04X):\n",
                   VGA_PROT_SEL, offset + 1u);
            ok2 = write_byte_protected(VGA_PROT_SEL, offset + 1u, (uint8_t)attr);
        }
    }

    if (ok1 && ok2) {
        printf("\nИтог: записано '%c' (код 0x%02X) по адресу 0x%X и атрибут 0x%02X по адресу 0x%X.\n",
               (char)ch, (unsigned int)ch, char_addr, (unsigned int)attr, attr_addr);
    }
}

/* ---------------------------------------------------------------------------
 * 7. Показ модели текстового экрана VGA (80x25)
 * ------------------------------------------------------------------------- */
static void show_screen_model(void) {
    printf("\nМодель текстового экрана VGA (80x25, база 0x%X):\n", VGA_BASE);

    /* Линейка десятков и единиц столбцов */
    printf("    ");
    for (int c = 0; c < VGA_COLS; ++c) {
        putchar((c % 10 == 0) ? ('0' + (c / 10)) : ' ');
    }
    putchar('\n');
    printf("    ");
    for (int c = 0; c < VGA_COLS; ++c) {
        putchar('0' + (c % 10));
    }
    putchar('\n');

    printf("   +");
    for (int c = 0; c < VGA_COLS; ++c) putchar('-');
    printf("+\n");

    for (int r = 0; r < VGA_ROWS; ++r) {
        printf("%02d |", r);
        for (int c = 0; c < VGA_COLS; ++c) {
            uint32_t addr = VGA_BASE + 2u * ((uint32_t)r * (uint32_t)VGA_COLS + (uint32_t)c);
            uint8_t ch = memory[addr];
            if (ch >= 0x20u && ch <= 0x7Eu) {
                putchar((char)ch);
            } else {
                putchar(' ');
            }
        }
        printf("|\n");
    }

    printf("   +");
    for (int c = 0; c < VGA_COLS; ++c) putchar('-');
    printf("+\n");

    /* Сводка непустых ячеек видеопамяти (с байтами атрибутов) */
    int non_empty = 0;
    for (int r = 0; r < VGA_ROWS; ++r) {
        for (int c = 0; c < VGA_COLS; ++c) {
            uint32_t off = 2u * ((uint32_t)r * (uint32_t)VGA_COLS + (uint32_t)c);
            uint32_t addr = VGA_BASE + off;
            uint8_t ch = memory[addr];
            uint8_t attr = memory[addr + 1u];
            if (ch != 0u || attr != 0u) {
                if (non_empty == 0) {
                    printf("Заполненные ячейки видеопамяти:\n");
                }
                char printable = (ch >= 0x20u && ch <= 0x7Eu) ? (char)ch : '.';
                printf("  (строка %2d, столбец %2d) | смещение 0x%04X | символ '%c' (0x%02X) @ 0x%X | атрибут 0x%02X @ 0x%X\n",
                       r, c, off, printable, ch, addr, attr, addr + 1u);
                non_empty++;
            }
        }
    }
    if (non_empty == 0) {
        printf("Видеопамять экрана пуста (все ячейки содержат 0x00).\n");
    }
}

/* ---------------------------------------------------------------------------
 * Главный цикл меню (строго по методичке)
 * ------------------------------------------------------------------------- */
static void print_menu(void) {
    printf("\nТекущий режим: %s\n", current_mode == MODE_REAL ? "REAL" : "PROTECTED");
    printf("1. Показать GDT\n");
    printf("2. Перейти в защищённый режим\n");
    printf("3. Вернуться в реальный режим\n");
    printf("4. Прочитать байт\n");
    printf("5. Записать байт\n");
    printf("6. Записать символ в модель экрана\n");
    printf("7. Показать модель экрана\n");
    printf("0. Выход\n");
    printf("Выберите пункт: ");
    fflush(stdout);
}

int main(void) {
#ifdef _WIN32
    SetConsoleOutputCP(CP_UTF8);
    SetConsoleCP(CP_UTF8);
#endif

    char line[128];
    while (true) {
        print_menu();
        if (!read_line(line, sizeof(line))) {
            break;
        }
        char *trimmed = trim_whitespace(line);
        int choice = -1;
        if (!parse_dec_int(trimmed, &choice)) {
            printf("Ошибка ввода: выберите номер пункта от 0 до 7.\n");
            continue;
        }

        switch (choice) {
            case 1:
                show_gdt();
                break;
            case 2:
                switch_to_protected();
                break;
            case 3:
                switch_to_real();
                break;
            case 4:
                handle_read_byte();
                break;
            case 5:
                handle_write_byte();
                break;
            case 6:
                handle_write_screen_char();
                break;
            case 7:
                show_screen_model();
                break;
            case 0:
                printf("Выход из программы.\n");
                return 0;
            default:
                printf("Ошибка: неизвестный пункт меню (%d). Введите число от 0 до 7.\n", choice);
                break;
        }
    }

    return 0;
}
