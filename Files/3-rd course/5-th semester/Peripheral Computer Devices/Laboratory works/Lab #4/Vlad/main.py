"""Моделирование реального и защищённого режимов работы процессора и текстовой видеопамяти.

Лабораторные работы № 4–5 по дисциплине «Периферийные компьютерные устройства».
"""

from dataclasses import dataclass
import sys


MEMORY_SIZE = 0x110000
SCREEN_BASE = 0xB8000
SCREEN_ROWS = 25
SCREEN_COLS = 80
SCREEN_REAL_SEGMENT = 0xB800
SCREEN_SELECTOR = 0x20


@dataclass
class SegmentDescriptor:
    """Дескриптор сегмента таблицы GDT."""

    base: int
    limit: int
    present: bool
    writable: bool


GDT_PURPOSES = [
    "Нулевая запись",
    "Данные A",
    "Данные B",
    "Только чтение",
    "Модель экрана",
]


def create_initial_gdt() -> list[SegmentDescriptor]:
    """Создать начальную таблицу GDT по условию задания."""
    return [
        SegmentDescriptor(base=0x0000, limit=0x0000, present=False, writable=False),
        SegmentDescriptor(base=0x1000, limit=0x00FF, present=True, writable=True),
        SegmentDescriptor(base=0x2000, limit=0x00FF, present=True, writable=True),
        SegmentDescriptor(base=0x3000, limit=0x000F, present=True, writable=False),
        SegmentDescriptor(base=0xB8000, limit=0x0F9F, present=True, writable=True),
    ]


class CpuMemoryModel:
    """Учебная модель памяти, режимов адресации (REAL/PROTECTED) и экрана VGA."""

    def __init__(self) -> None:
        self.memory = bytearray(MEMORY_SIZE)
        self.mode = "REAL"
        self.gdt = create_initial_gdt()

    def switch_to_protected(self) -> str:
        """Переключить модель в защищённый режим (память и GDT сохраняются)."""
        if self.mode == "PROTECTED":
            return "Модель уже находится в защищённом режиме (PROTECTED). Память и GDT сохранены."
        self.mode = "PROTECTED"
        return (
            "Выполнен переход в режим PROTECTED. "
            "Далее для вычисления и проверки адресов используется таблица GDT; "
            "содержимое памяти и GDT сохранены."
        )

    def switch_to_real(self) -> str:
        """Вернуть модель в реальный режим (память и GDT сохраняются)."""
        if self.mode == "REAL":
            return "Модель уже находится в реальном режиме (REAL). Память и GDT сохранены."
        self.mode = "REAL"
        return (
            "Выполнен возврат в режим REAL. "
            "Теперь адрес вычисляется по формуле: сегмент * 0x10 + смещение "
            "(таблица GDT не используется); содержимое памяти и GDT сохранены."
        )

    def resolve_real(self, segment: int, offset: int) -> tuple[bool, int, list[str]]:
        """Вычислить и проверить адрес в реальном режиме."""
        logs: list[str] = []
        if not (0 <= segment <= 0xFFFF):
            logs.append(f"[ОТКАЗ] Сегмент 0x{segment:X} вне диапазона 0000..FFFF.")
            return False, -1, logs
        if not (0 <= offset <= 0xFFFF):
            logs.append(f"[ОТКАЗ] Смещение 0x{offset:X} вне диапазона 0000..FFFF.")
            return False, -1, logs

        addr = segment * 0x10 + offset
        logs.append(
            f"Формула REAL: 0x{segment:04X} * 0x10 + 0x{offset:04X} = 0x{addr:X}"
        )
        if not (0 <= addr < MEMORY_SIZE):
            logs.append(
                f"[ОТКАЗ] Адрес 0x{addr:X} выходит за границы памяти (0x000000..0x{MEMORY_SIZE - 1:06X})."
            )
            return False, -1, logs

        logs.append(f"[OK] Адрес 0x{addr:X} находится в пределах модели памяти.")
        return True, addr, logs

    def resolve_protected(
        self, selector: int, offset: int, for_write: bool
    ) -> tuple[bool, int, list[str]]:
        """Проверить обращение через GDT и вычислить адрес в защищённом режиме."""
        logs: list[str] = []

        # 1. Поддерживается ли введённый вариант селектора
        if not (0 <= selector <= 0xFFFF):
            logs.append(f"[ОТКАЗ] Селектор 0x{selector:X} вне допустимого диапазона 0000..FFFF.")
            return False, -1, logs
        if (selector & 0x07) != 0:
            logs.append("[ОТКАЗ] Этот вариант селектора не поддерживается учебной моделью.")
            return False, -1, logs
        logs.append(f"[OK] Вариант селектора 0x{selector:02X} поддерживается (младшие 3 бита = 000).")

        # 2. Не является ли селектор нулевым
        if selector == 0:
            logs.append("[ОТКАЗ] Использован нулевой селектор (00): обращение к памяти запрещено.")
            return False, -1, logs
        logs.append(f"[OK] Селектор 0x{selector:02X} ненулевой.")

        # 3. Существует ли выбранная запись GDT и присутствует ли сегмент
        index = selector >> 3
        if index >= len(self.gdt):
            logs.append(
                f"[ОТКАЗ] Индекс {index} (селектор 0x{selector:02X} >> 3): "
                f"запись в GDT не существует (всего записей: {len(self.gdt)})."
            )
            return False, -1, logs

        desc = self.gdt[index]
        purpose = GDT_PURPOSES[index] if index < len(GDT_PURPOSES) else "Пользовательский"
        logs.append(
            f"Селектор 0x{selector:02X} -> индекс {index} ({purpose}): "
            f"база = 0x{desc.base:X}, лимит = 0x{desc.limit:04X}"
        )

        if not desc.present:
            logs.append(f"[ОТКАЗ] Сегмент с индексом {index} не присутствует в памяти (present = Нет).")
            return False, -1, logs
        logs.append("[OK] Сегмент присутствует (present = Да).")

        # 4. Не превышает ли смещение лимит
        if offset < 0 or offset > desc.limit:
            logs.append(
                f"[ОТКАЗ] Смещение 0x{offset:X} превышает лимит 0x{desc.limit:04X} "
                f"(допустимо 0x00..0x{desc.limit:X})."
            )
            return False, -1, logs
        logs.append(f"[OK] Смещение 0x{offset:X} <= лимита 0x{desc.limit:04X}.")

        # 5. Разрешена ли запись, если выполняется запись
        if for_write:
            if not desc.writable:
                logs.append("[ОТКАЗ] Запись запрещена: сегмент доступен только для чтения (writable = Нет).")
                return False, -1, logs
            logs.append("[OK] Запись в сегмент разрешена (writable = Да).")
        else:
            logs.append("[OK] Чтение из сегмента разрешено.")

        # 6. Попадает ли полученный адрес в массив памяти
        addr = desc.base + offset
        if not (0 <= addr < MEMORY_SIZE):
            logs.append(
                f"[ОТКАЗ] Итоговый адрес 0x{addr:X} выходит за границы памяти "
                f"(0x000000..0x{MEMORY_SIZE - 1:06X})."
            )
            return False, -1, logs

        logs.append(
            f"[OK] Итоговый адрес 0x{desc.base:X} + 0x{offset:X} = 0x{addr:X} "
            f"в пределах массива памяти."
        )
        return True, addr, logs

    def read_byte(self, first: int, offset: int) -> tuple[bool, int, list[str]]:
        """Прочитать байт в текущем режиме (first — сегмент в REAL или селектор в PROTECTED)."""
        if self.mode == "REAL":
            ok, addr, logs = self.resolve_real(first, offset)
        else:
            ok, addr, logs = self.resolve_protected(first, offset, for_write=False)

        if not ok:
            return False, 0, logs
        return True, self.memory[addr], logs

    def write_byte(self, first: int, offset: int, value: int) -> tuple[bool, int, list[str]]:
        """Записать байт в текущем режиме с проверкой всех ограничений."""
        if not (0 <= value <= 0xFF):
            return False, -1, [f"[ОТКАЗ] Значение байта 0x{value:X} вне диапазона 00..FF."]

        if self.mode == "REAL":
            ok, addr, logs = self.resolve_real(first, offset)
        else:
            ok, addr, logs = self.resolve_protected(first, offset, for_write=True)

        if not ok:
            return False, -1, logs

        self.memory[addr] = value
        return True, addr, logs

    def write_screen_cell(
        self, row: int, col: int, ch: str, attr: int
    ) -> tuple[bool, list[str]]:
        """Записать символ и атрибут в модель текстового экрана (80x25 по адресу 0xB8000)."""
        logs: list[str] = []
        if not (0 <= row < SCREEN_ROWS):
            return False, [f"[ОТКАЗ] Неверная строка {row}: допустимый диапазон 0..{SCREEN_ROWS - 1}."]
        if not (0 <= col < SCREEN_COLS):
            return False, [f"[ОТКАЗ] Неверный столбец {col}: допустимый диапазон 0..{SCREEN_COLS - 1}."]
        if len(ch) != 1 or not (0x20 <= ord(ch) <= 0x7E):
            return False, ["[ОТКАЗ] Допустим один печатный ASCII-символ (код 0x20..0x7E)."]
        if not (0 <= attr <= 0xFF):
            return False, [f"[ОТКАЗ] Атрибут 0x{attr:X} вне диапазона 00..FF."]

        offset = 2 * (row * SCREEN_COLS + col)
        char_addr = SCREEN_BASE + offset
        attr_addr = char_addr + 1
        char_code = ord(ch)

        logs.append(f"Смещение = 2 * ({row} * {SCREEN_COLS} + {col}) = {offset} (0x{offset:04X})")
        logs.append(f"Адрес символа  = 0x{SCREEN_BASE:05X} + 0x{offset:04X} = 0x{char_addr:05X}")
        logs.append(f"Адрес атрибута = 0x{char_addr:05X} + 1 = 0x{attr_addr:05X}")

        first = SCREEN_REAL_SEGMENT if self.mode == "REAL" else SCREEN_SELECTOR
        resolver = self.resolve_real if self.mode == "REAL" else (
            lambda s, o: self.resolve_protected(s, o, for_write=True)
        )

        logs.append("--- Проверка записи байта символа ---")
        ok_char, resolved_char_addr, logs_char = resolver(first, offset)
        logs.extend(logs_char)
        if not ok_char:
            return False, logs

        logs.append("--- Проверка записи байта атрибута ---")
        ok_attr, resolved_attr_addr, logs_attr = resolver(first, offset + 1)
        logs.extend(logs_attr)
        if not ok_attr:
            return False, logs

        self.memory[resolved_char_addr] = char_code
        self.memory[resolved_attr_addr] = attr
        logs.append(
            f"Записано: символ '{ch}' (0x{char_code:02X}) по адресу 0x{resolved_char_addr:05X}, "
            f"атрибут 0x{attr:02X} по адресу 0x{resolved_attr_addr:05X}."
        )
        return True, logs


def parse_hex(raw: str, min_val: int, max_val: int, label: str) -> int | None:
    """Разобрать шестнадцатеричное число с проверкой формата и диапазона."""
    text = raw.strip()
    if text.lower().startswith("0x"):
        text = text[2:]
    if not text or any(c not in "0123456789abcdefABCDEF" for c in text):
        print(f"Ошибка ввода ({label}): ожидается шестнадцатеричное число.")
        return None
    val = int(text, 16)
    if not (min_val <= val <= max_val):
        print(
            f"Ошибка ввода ({label}): значение 0x{val:X} вне допустимого диапазона "
            f"0x{min_val:X}..0x{max_val:X}."
        )
        return None
    return val


def parse_dec(raw: str, min_val: int, max_val: int, label: str) -> int | None:
    """Разобрать десятичное число с проверкой формата и диапазона."""
    text = raw.strip()
    if not text or not text.isdigit():
        print(f"Ошибка ввода ({label}): ожидается десятичное целое число.")
        return None
    val = int(text, 10)
    if not (min_val <= val <= max_val):
        print(
            f"Ошибка ввода ({label}): значение {val} вне допустимого диапазона "
            f"{min_val}..{max_val}."
        )
        return None
    return val


def show_gdt(gdt: list[SegmentDescriptor]) -> None:
    """Вывести таблицу GDT в консоль."""
    print("\nТаблица GDT:")
    header = f"{'Индекс':<6} | {'Селектор':<8} | {'База':<8} | {'Лимит':<8} | {'Присутствует':<12} | {'Запись':<6} | Назначение"
    print(header)
    print("-" * len(header))
    for idx, desc in enumerate(gdt):
        selector = idx << 3
        purpose = GDT_PURPOSES[idx] if idx < len(GDT_PURPOSES) else "Пользовательский"
        base_str = "—" if idx == 0 else f"0x{desc.base:04X}"
        limit_str = "—" if idx == 0 else f"0x{desc.limit:04X}"
        pres_str = "Да" if desc.present else "Нет"
        writ_str = "Да" if desc.writable else "Нет"
        print(
            f"{idx:<6} | 0x{selector:02X}     | {base_str:<8} | {limit_str:<8} | "
            f"{pres_str:<12} | {writ_str:<6} | {purpose}"
        )


def show_screen(memory: bytearray) -> None:
    """Отобразить модель текстового экрана 80x25 и список непустых ячеек."""
    border = "+" + "-" * SCREEN_COLS + "+"
    print("\nМодель текстового экрана (80x25, база 0xB8000):")
    print(border)
    non_empty: list[tuple[int, int, int, int, int]] = []
    for row in range(SCREEN_ROWS):
        chars: list[str] = []
        for col in range(SCREEN_COLS):
            addr = SCREEN_BASE + 2 * (row * SCREEN_COLS + col)
            code = memory[addr]
            attr = memory[addr + 1]
            if code != 0 or attr != 0:
                non_empty.append((row, col, code, attr, addr))
            chars.append(chr(code) if 0x20 <= code <= 0x7E else " ")
        print("|" + "".join(chars) + "|")
    print(border)

    if non_empty:
        print("Заполненные ячейки экрана:")
        for row, col, code, attr, addr in non_empty:
            ch_repr = chr(code) if 0x20 <= code <= 0x7E else "."
            print(
                f"  строка {row:2d}, столбец {col:2d} -> '{ch_repr}' "
                f"(код 0x{code:02X}, атрибут 0x{attr:02X}, адрес символа 0x{addr:05X})"
            )
    else:
        print("Заполненных ячеек пока нет (вся видеопамять равна 00).")


def prompt_address_pair(mode: str) -> tuple[int, int] | None:
    """Запросить пару (сегмент/селектор, смещение) в зависимости от текущего режима."""
    if mode == "REAL":
        first = parse_hex(input("Сегмент (hex, 0000..FFFF): "), 0, 0xFFFF, "сегмент")
        if first is None:
            return None
        offset = parse_hex(input("Смещение (hex, 0000..FFFF): "), 0, 0xFFFF, "смещение")
        if offset is None:
            return None
        return first, offset

    first = parse_hex(input("Селектор (hex, например 08): "), 0, 0xFFFF, "селектор")
    if first is None:
        return None
    offset = parse_hex(input("Смещение (hex): "), 0, 0xFFFFFFFF, "смещение")
    if offset is None:
        return None
    return first, offset


def handle_read(model: CpuMemoryModel) -> None:
    """Обработка пункта меню «Прочитать байт»."""
    pair = prompt_address_pair(model.mode)
    if pair is None:
        return
    first, off = pair
    ok, val, logs = model.read_byte(first, off)

    for line in logs:
        print(line)
    if ok:
        print(f"Результат чтения: байт = 0x{val:02X}")


def handle_write(model: CpuMemoryModel) -> None:
    """Обработка пункта меню «Записать байт»."""
    pair = prompt_address_pair(model.mode)
    if pair is None:
        return
    first, off = pair
    val = parse_hex(input("Значение байта (hex, 00..FF): "), 0, 0xFF, "значение")
    if val is None:
        return
    ok, addr, logs = model.write_byte(first, off, val)

    for line in logs:
        print(line)
    if ok:
        print(f"Запись выполнена: по адресу 0x{addr:X} записан байт 0x{val:02X}")
    else:
        print("Память не изменена.")


def handle_write_screen(model: CpuMemoryModel) -> None:
    """Обработка пункта меню «Записать символ в модель экрана»."""
    row = parse_dec(input("Строка (десятичное, 0..24): "), 0, SCREEN_ROWS - 1, "строка")
    if row is None:
        return
    col = parse_dec(input("Столбец (десятичное, 0..79): "), 0, SCREEN_COLS - 1, "столбец")
    if col is None:
        return

    ch_raw = input("Символ (1 печатный символ ASCII): ")
    if len(ch_raw) != 1 or not (0x20 <= ord(ch_raw) <= 0x7E):
        print("Ошибка ввода (символ): введите ровно один печатный ASCII-символ (латиница, цифра, знак).")
        return

    attr_raw = input("Атрибут цвета (hex, 00..FF, Enter = 07): ").strip()
    if attr_raw == "":
        attr = 0x07
    else:
        attr = parse_hex(attr_raw, 0, 0xFF, "атрибут")
        if attr is None:
            return

    ok, logs = model.write_screen_cell(row, col, ch_raw, attr)
    for line in logs:
        print(line)
    if not ok:
        print("Видеопамять не изменена.")


def print_menu(mode: str) -> None:
    """Вывести главное меню программы."""
    print(f"\nТекущий режим: {mode}")
    print("1. Показать GDT")
    print("2. Перейти в защищённый режим")
    print("3. Вернуться в реальный режим")
    print("4. Прочитать байт")
    print("5. Записать байт")
    print("6. Записать символ в модель экрана")
    print("7. Показать модель экрана")
    print("0. Выход")


def main() -> None:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    if hasattr(sys.stdin, "reconfigure"):
        sys.stdin.reconfigure(encoding="utf-8")

    model = CpuMemoryModel()
    print("Учебная модель реального и защищённого режимов (ЛР № 4–5).")

    while True:
        print_menu(model.mode)
        try:
            choice = input("Выберите пункт меню: ").strip()
        except (EOFError, KeyboardInterrupt):
            print("\nЗавершение работы.")
            break

        try:
            if choice == "1":
                show_gdt(model.gdt)
            elif choice == "2":
                print(model.switch_to_protected())
            elif choice == "3":
                print(model.switch_to_real())
            elif choice == "4":
                handle_read(model)
            elif choice == "5":
                handle_write(model)
            elif choice == "6":
                handle_write_screen(model)
            elif choice == "7":
                show_screen(model.memory)
            elif choice == "0":
                print("Выход из программы.")
                break
            else:
                print("Неизвестный пункт меню. Выберите число от 0 до 7.")
        except (EOFError, KeyboardInterrupt):
            print("\nВвод прерван. Завершение работы.")
            break


if __name__ == "__main__":
    main()
