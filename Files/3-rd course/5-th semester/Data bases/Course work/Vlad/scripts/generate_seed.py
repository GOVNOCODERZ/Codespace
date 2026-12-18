#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Генератор реалистичных русскоязычных данных для БД supply_department (MySQL 5.7).
Создаёт файл db/03_seed.sql в кодировке UTF-8 (без BOM).
"""

import hashlib
import os
import random
from datetime import date, datetime, timedelta
from decimal import Decimal, ROUND_HALF_UP


def sha256_hex(password: str) -> str:
    """Хеширование пароля SHA-256 в нижнем регистре (совместимо с PasswordHelper.cs)."""
    return hashlib.sha256(password.encode("utf-8")).hexdigest()


def sql_str(value: str | None) -> str:
    if value is None:
        return "NULL"
    escaped = value.replace("\\", "\\\\").replace("'", "''")
    return f"'{escaped}'"


def dec3(val: Decimal) -> str:
    return f"{val.quantize(Decimal('0.001'), rounding=ROUND_HALF_UP):.3f}"


def dec2(val: Decimal) -> str:
    return f"{val.quantize(Decimal('0.01'), rounding=ROUND_HALF_UP):.2f}"


def main() -> None:
    rng = random.Random(42)

    base_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    out_path = os.path.join(base_dir, "db", "03_seed.sql")
    os.makedirs(os.path.dirname(out_path), exist_ok=True)

    # 1. Роли (3)
    roles = [
        (1, "admin", "Администратор", "Полный доступ: управление пользователями, ролями, справочниками и резервным копированием БД"),
        (2, "manager", "Менеджер по снабжению", "Ведение номенклатуры, поставщиков, заявок подразделений, заказов на закупку и отчётности"),
        (3, "storekeeper", "Кладовщик", "Приёмка поставок от поставщиков, выдача ТМЦ по заявкам, ведение складского учёта"),
    ]

    # 2. Пользователи (5)
    users_raw = [
        (1, "admin", "admin123", "Гордов Владислав Тарасович", 1, 1, "2026-04-20 09:00:00"),
        (2, "manager", "manager123", "Соколова Елена Викторовна", 2, 1, "2026-04-20 09:15:00"),
        (3, "storekeeper", "store123", "Кузнецов Андрей Петрович", 3, 1, "2026-04-20 09:30:00"),
        (4, "manager2", "manager234", "Морозов Дмитрий Сергеевич", 2, 1, "2026-05-05 10:00:00"),
        (5, "storekeeper2", "store234", "Новикова Ольга Ивановна", 3, 1, "2026-05-10 11:20:00"),
    ]

    # 3. Подразделения (8)
    departments = [
        (1, "Механический цех № 1", "Волков Игорь Николаевич", "+7 (391) 245-11-01", Decimal("450000.00")),
        (2, "Сборочный цех № 2", "Лебедев Павел Андреевич", "+7 (391) 245-11-02", Decimal("380000.00")),
        (3, "Электромонтажный участок", "Зайцев Максим Олегович", "+7 (391) 245-11-03", Decimal("290000.00")),
        (4, "Ремонтно-механический отдел", "Фёдоров Сергей Васильевич", "+7 (391) 245-11-04", Decimal("210000.00")),
        (5, "Участок упаковки и логистики", "Козлова Наталья Борисовна", "+7 (391) 245-11-05", Decimal("165000.00")),
        (6, "Отдел главного энергетика", "Семёнов Виктор Геннадьевич", "+7 (391) 245-11-06", Decimal("240000.00")),
        (7, "Служба охраны труда и ТБ", "Белова Ирина Алексеевна", "+7 (391) 245-11-07", Decimal("140000.00")),
        (8, "Инструментальный цех", "Егоров Алексей Дмитриевич", "+7 (391) 245-11-08", Decimal("320000.00")),
    ]

    # 4. Категории ТМЦ (7)
    categories = [
        (1, "Металлопрокат", "Листовой, сортовой и трубный прокат из углеродистых и легированных сталей"),
        (2, "Электрокомпоненты", "Кабельно-проводниковая продукция, автоматические выключатели, датчики и реле"),
        (3, "Крепёжные изделия", "Болты, гайки, шайбы, винты, анкеры по ГОСТ и DIN"),
        (4, "Упаковочные материалы", "Стрейч-плёнка, гофротара, полипропиленовая лента, скотч и поддоны"),
        (5, "Спецодежда и СИЗ", "Защитные костюмы, перчатки, каски, очки, респираторы и спецобувь"),
        (6, "Расходные материалы", "Сварочные электроды, отрезные круги, СОЖ, смазочные материалы и ветошь"),
        (7, "Инструмент и оснастка", "Свёрла, фрезы, резцы, измерительный и слесарно-монтажный инструмент"),
    ]

    # 5. Материалы (35 = 5 x 7 категорий)
    # (id, sku, name, id_cat, unit, min_stock, unit_price, desc)
    materials_data = [
        # Металлопрокат (1)
        (1, "МЕТ-001", "Лист стальной г/к 4 мм Ст3сп", 1, "кг", Decimal("250.000"), Decimal("84.50"), "ГОСТ 19903-2015, раскрой 1500х6000"),
        (2, "МЕТ-002", "Труба профильная 40х40х3 мм", 1, "м", Decimal("120.000"), Decimal("310.00"), "ГОСТ 30245-2003, сталь Ст3"),
        (3, "МЕТ-003", "Круг калиброванный d20 мм Ст45", 1, "кг", Decimal("150.000"), Decimal("112.00"), "ГОСТ 7417-75"),
        (4, "МЕТ-004", "Уголок стальной 50х50х5 мм", 1, "м", Decimal("80.000"), Decimal("295.00"), "ГОСТ 8509-93"),
        (5, "МЕТ-005", "Лист алюминиевый АМг2 2 мм", 1, "кг", Decimal("60.000"), Decimal("460.00"), "ГОСТ 21631-76"),
        # Электрокомпоненты (2)
        (6, "ЭЛК-001", "Кабель ВВГнг(А)-LS 3х2,5", 2, "м", Decimal("200.000"), Decimal("118.00"), "Медный силовой кабель, 660 В"),
        (7, "ЭЛК-002", "Автомат выкл. 3П 16А ВА47-29", 2, "шт", Decimal("25.000"), Decimal("490.00"), "Характеристика C, 4.5 кА"),
        (8, "ЭЛК-003", "Реле промежуточное 24В DC 4CO", 2, "шт", Decimal("20.000"), Decimal("640.00"), "С цоколем на DIN-рейку"),
        (9, "ЭЛК-004", "Датчик индуктивный М12 PNP NO", 2, "шт", Decimal("15.000"), Decimal("1450.00"), "Дистанция срабатывания 4 мм, IP67"),
        (10, "ЭЛК-005", "Пускатель магнитный ПМЛ-1100 10А", 2, "шт", Decimal("12.000"), Decimal("1280.00"), "Катушка 220В AC"),
        # Крепёжные изделия (3)
        (11, "КРП-001", "Болт М10х40 кл.пр. 8.8 оцинк.", 3, "шт", Decimal("500.000"), Decimal("9.50"), "ГОСТ 7798-70 / DIN 933"),
        (12, "КРП-002", "Гайка шестигранная М10 оцинк.", 3, "шт", Decimal("500.000"), Decimal("4.20"), "ГОСТ 5915-70 / DIN 934"),
        (13, "КРП-003", "Шайба плоская М10 усиленная", 3, "шт", Decimal("600.000"), Decimal("2.80"), "ГОСТ 6958-78"),
        (14, "КРП-004", "Винт с внутр. шестигр. М6х20", 3, "шт", Decimal("400.000"), Decimal("5.40"), "DIN 912, класс прочности 12.9"),
        (15, "КРП-005", "Анкер-болт с гайкой М12х100", 3, "шт", Decimal("100.000"), Decimal("38.00"), "Для бетона и полнотелого кирпича"),
        # Упаковочные материалы (4)
        (16, "УПК-001", "Плёнка стрейч паллетная 500мм 23мкм", 4, "шт", Decimal("30.000"), Decimal("420.00"), "Рулон 2.2 кг, прозрачная"),
        (17, "УПК-002", "Короб гофрокартонный 400х300х250", 4, "шт", Decimal("150.000"), Decimal("68.00"), "Трёхслойный картон Т-23"),
        (18, "УПК-003", "Лента упаковочная ПП 12х0,6 мм", 4, "м", Decimal("1000.000"), Decimal("3.50"), "Бухта 2000 м, белая"),
        (19, "УПК-004", "Скотч упаковочный 48ммх66м прозр.", 4, "шт", Decimal("80.000"), Decimal("75.00"), "Акриловый клей, 45 мкм"),
        (20, "УПК-005", "Поддон деревянный 1200х800 мм", 4, "шт", Decimal("25.000"), Decimal("540.00"), "Стандарт EUR, 2 сорт"),
        # Спецодежда и СИЗ (5)
        (21, "СИЗ-001", "Перчатки ХБ с ПВХ-точкой 5 нитей", 5, "уп", Decimal("40.000"), Decimal("260.00"), "Упаковка 10 пар, класс 10"),
        (22, "СИЗ-002", "Костюм рабочий летний смесовый", 5, "шт", Decimal("15.000"), Decimal("2350.00"), "Ткань Грета 210 г/м2"),
        (23, "СИЗ-003", "Очки защитные открытые поликарб.", 5, "шт", Decimal("25.000"), Decimal("210.00"), "Покрытие от царапин и запотевания"),
        (24, "СИЗ-004", "Каска защитная белая с храповиком", 5, "шт", Decimal("12.000"), Decimal("590.00"), "ГОСТ EN 397-2012"),
        (25, "СИЗ-005", "Респиратор фильтрующий FFP2 с клапаном", 5, "шт", Decimal("60.000"), Decimal("95.00"), "Защита до 12 ПДК"),
        # Расходные материалы (6)
        (26, "РСХ-001", "Электроды сварочные УОНИ-13/55 d3 мм", 6, "уп", Decimal("20.000"), Decimal("920.00"), "Пачка 5 кг"),
        (27, "РСХ-002", "Круг отрезной по металлу 125х1,2х22", 6, "шт", Decimal("100.000"), Decimal("48.00"), "Для УШМ, усиленная сетка"),
        (28, "РСХ-003", "СОЖ полусинтетическая концентрат", 6, "л", Decimal("60.000"), Decimal("340.00"), "Канистра 20 л"),
        (29, "РСХ-004", "Ветошь обтирочная х/б трикотаж", 6, "кг", Decimal("50.000"), Decimal("135.00"), "Брикет прессованный 10 кг"),
        (30, "РСХ-005", "Смазка литиевая Литол-24", 6, "кг", Decimal("18.000"), Decimal("410.00"), "Ведро 18 кг"),
        # Инструмент и оснастка (7)
        (31, "ИНС-001", "Сверло спиральное d8 мм Р6М5", 7, "шт", Decimal("30.000"), Decimal("195.00"), "ГОСТ 10902-77, цилиндр. хвостовик"),
        (32, "ИНС-002", "Фреза концевая тв.сплав d10 мм", 7, "шт", Decimal("10.000"), Decimal("1850.00"), "4 зуба, покрытие TiAlN"),
        (33, "ИНС-003", "Штангенциркуль цифровой 0-150 мм", 7, "шт", Decimal("6.000"), Decimal("2400.00"), "Точность 0.01 мм, IP54"),
        (34, "ИНС-004", "Набор ключей комбинированных 6-24 мм", 7, "уп", Decimal("5.000"), Decimal("3650.00"), "18 предметов, Cr-V сталь"),
        (35, "ИНС-005", "Метчик машинно-ручной М10 Р6М5", 7, "шт", Decimal("15.000"), Decimal("390.00"), "Комплект №1+№2, ГОСТ 3266-81"),
    ]

    # Материалы, которые в финале должны оказаться в дефиците (current_stock <= min_stock)
    # Включаем 2 материала с нулевым остатком (0.000) и 6 с остатком <= min_stock
    deficit_target_ids = {2, 7, 9, 14, 19, 25, 27, 32}

    # 6. Поставщики (12)
    suppliers = [
        (1, "ООО «СибМеталлКомплект»", "2465112340", "г. Красноярск, ул. Северное шоссе, д. 17", "+7 (391) 290-14-20", "sales@sibmetkom.ru", "Тимофеев Олег Игоревич", Decimal("4.90")),
        (2, "АО «КрасноярскЭлектроСнаб»", "2460098712", "г. Красноярск, ул. Калинина, д. 84", "+7 (391) 277-45-10", "info@kraselsnab.ru", "Громова Марина Сергеевна", Decimal("4.80")),
        (3, "ООО «ЕнисейКрепёж»", "2463045678", "г. Красноярск, ул. Пограничников, д. 40", "+7 (391) 255-88-33", "zakaz@eniseykrepezh.ru", "Баранов Виктор Алексеевич", Decimal("4.65")),
        (4, "ООО «ПакСервис-Сибирь»", "2464078911", "г. Красноярск, ул. Гайдашовка, д. 3", "+7 (391) 219-30-45", "order@pakservice-sib.ru", "Мельникова Анна Павловна", Decimal("4.50")),
        (5, "ЗАО «ВостокСпецЗащита»", "2466123456", "г. Красноярск, пр. им. газеты Красноярский рабочий, д. 27", "+7 (391) 264-12-90", "corp@vostoksz.ru", "Ильин Роман Викторович", Decimal("4.95")),
        (6, "ООО «ТехноРасходник»", "2462054321", "г. Красноярск, ул. Маерчака, д. 53", "+7 (391) 233-71-18", "sales@technorashod.ru", "Попова Татьяна Юрьевна", Decimal("4.40")),
        (7, "ООО «СтанкоИнструмент-М»", "5406187654", "г. Новосибирск, ул. Станционная, д. 38", "+7 (383) 340-55-60", "snab@stankoinst.ru", "Киселёв Артём Николаевич", Decimal("4.85")),
        (8, "ООО «УралСтальПром»", "6670234567", "г. Екатеринбург, ул. Машиностроителей, д. 19", "+7 (343) 310-22-40", "opt@uralstalprom.ru", "Гаврилов Денис Олегович", Decimal("4.70")),
        (9, "ООО «ПромАвтоматика»", "5408298765", "г. Новосибирск, пр. Лаврентьева, д. 15", "+7 (383) 330-91-05", "b2b@promavt.ru", "Орлова Светлана Ивановна", Decimal("4.60")),
        (10, "ИП Ковалёв С.В.", "246501122334", "г. Красноярск, ул. Тамбовская, д. 5", "+7 (902) 940-18-77", "kovalev.snab@mail.ru", "Ковалёв Сергей Владимирович", Decimal("3.95")),
        (11, "ООО «СибХимОйл»", "2461033445", "г. Красноярск, ул. 60 лет Октября, д. 111", "+7 (391) 261-80-14", "trade@sibhimoil.ru", "Жуков Владимир Петрович", Decimal("4.30")),
        (12, "ООО «АльфаТара»", "3811044556", "г. Иркутск, ул. Трактовая, д. 22", "+7 (3952) 48-90-12", "sales@alfatara38.ru", "Чернова Дарья Андреевна", Decimal("4.15")),
    ]

    # Маппинг категорий на предпочтительных поставщиков
    cat_suppliers = {
        1: [1, 8],
        2: [2, 9],
        3: [3, 10],
        4: [4, 12],
        5: [5, 10],
        6: [6, 11],
        7: [7, 1],
    }

    # 7. Заказы на закупку (24 заказа за 8 месяцев: 2026-05 .. 2026-12)
    months = [
        (2026, 5), (2026, 6), (2026, 7), (2026, 8),
        (2026, 9), (2026, 10), (2026, 11), (2026, 12),
    ]

    purchase_orders = []
    order_items = []
    order_id = 1
    order_item_id = 1

    for m_idx, (yr, mo) in enumerate(months):
        for slot in range(3):
            day = 4 + slot * 8  # 4, 12, 20
            if yr == 2026 and mo == 12 and day > 17:
                day = 15 + slot  # не позже 17.12.2026
            o_date = date(yr, mo, day)
            exp_date = o_date + timedelta(days=rng.randint(5, 14))

            # Статусы: ранние месяцы в основном Поставлен, последние — смешанные
            if m_idx < 5:
                status = "Отменён" if (m_idx == 2 and slot == 2) else "Поставлен"
            elif m_idx == 5:
                status = "Частично поставлен" if slot == 2 else "Поставлен"
            elif m_idx == 6:
                status = ["Поставлен", "Частично поставлен", "Отправлен"][slot]
            else:
                status = ["Частично поставлен", "Отправлен", "Черновик"][slot]

            cat_id = ((m_idx * 3 + slot) % 7) + 1
            supplier_id = rng.choice(cat_suppliers[cat_id])
            manager_id = 2 if (order_id % 2 == 1) else 4
            order_number = f"ЗК-{yr}-{order_id:04d}"
            comment = f"Плановая закупка ТМЦ ({categories[cat_id - 1][1].lower()})"

            purchase_orders.append((
                order_id, order_number, supplier_id, manager_id,
                o_date.isoformat(), exp_date.isoformat(), status, Decimal("0.00"), comment
            ))

            # 3 уникальные позиции в каждом заказе
            cat_mats = [m for m in materials_data if m[3] == cat_id]
            other_mats = [m for m in materials_data if m[3] != cat_id]
            chosen = rng.sample(cat_mats, 2) + rng.sample(other_mats, 1)

            for pos_idx, mat in enumerate(chosen):
                mat_id = mat[0]
                min_s = mat[5]
                base_price = mat[6]

                # Реалистичное количество относительно min_stock
                mult = Decimal(rng.choice([1, 2, 3]))
                qty_ord = (min_s * mult / Decimal("2")).quantize(Decimal("1"), rounding=ROUND_HALF_UP)
                if qty_ord < Decimal("5"):
                    qty_ord = Decimal("10")

                price_factor = Decimal(str(rng.uniform(0.95, 1.05)))
                u_price = (base_price * price_factor).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)

                if status == "Поставлен":
                    qty_rec = qty_ord
                elif status == "Частично поставлен":
                    qty_rec = (qty_ord * Decimal("0.5")).quantize(Decimal("1"), rounding=ROUND_HALF_UP) if pos_idx < 2 else Decimal("0.000")
                else:
                    qty_rec = Decimal("0.000")

                order_items.append((
                    order_item_id, order_id, mat_id, qty_ord, qty_rec, u_price, o_date, supplier_id
                ))
                order_item_id += 1

            order_id += 1

    # 8. Внутренние заявки подразделений (24 заявки за 2026-05 .. 2026-12)
    supply_requests = []
    request_items = []
    req_id = 1
    req_item_id = 1

    for m_idx, (yr, mo) in enumerate(months):
        for slot in range(3):
            day = 3 + slot * 9  # 3, 12, 21
            if yr == 2026 and mo == 12 and day > 17:
                day = 14 + slot
            r_date = date(yr, mo, day)
            n_date = r_date + timedelta(days=rng.randint(3, 10))

            if m_idx < 5:
                status = "Отклонена" if (m_idx == 3 and slot == 1) else "Выполнена"
            elif m_idx == 5:
                status = "Выполнена" if slot < 2 else "Согласована"
            elif m_idx == 6:
                status = ["Выполнена", "Согласована", "В закупке"][slot]
            else:
                status = ["Согласована", "В закупке", "Новая"][slot]

            dept_id = ((m_idx * 3 + slot) % 8) + 1
            author_id = rng.choice([2, 4, 3])
            req_number = f"ЗВ-{yr}-{req_id:04d}"
            comment = f"Обеспечение текущей производственной программы ({departments[dept_id - 1][1]})"

            supply_requests.append((
                req_id, req_number, dept_id, author_id,
                r_date.isoformat(), n_date.isoformat(), status, comment
            ))

            chosen = rng.sample(materials_data, 3 if (req_id % 2 == 1) else 2)
            for pos_idx, mat in enumerate(chosen):
                mat_id = mat[0]
                min_s = mat[5]
                qty_req = (min_s * Decimal("0.4")).quantize(Decimal("1"), rounding=ROUND_HALF_UP)
                if qty_req < Decimal("2"):
                    qty_req = Decimal("4")

                if status == "Выполнена":
                    qty_iss = qty_req
                elif status == "Согласована" and pos_idx == 0:
                    qty_iss = (qty_req * Decimal("0.5")).quantize(Decimal("1"), rounding=ROUND_HALF_UP)
                else:
                    qty_iss = Decimal("0.000")

                request_items.append((
                    req_item_id, req_id, mat_id, qty_req, qty_iss, r_date, dept_id, mat[6]
                ))
                req_item_id += 1

            req_id += 1

    # 9. Движения склада (stock_movements)
    # Считаем суммарный расход из заявок по каждому материалу, чтобы стартовый приход
    # гарантировал отсутствие отрицательного остатка на любой момент времени.
    req_out_by_mat = {m[0]: Decimal("0.000") for m in materials_data}
    for ri in request_items:
        req_out_by_mat[ri[2]] += ri[4]

    ord_in_by_mat = {m[0]: Decimal("0.000") for m in materials_data}
    for oi in order_items:
        ord_in_by_mat[oi[2]] += oi[4]

    movements = []  # (sort_dt, priority, doc_number, m_type, dt_str, mat_id, qty, price, id_order, id_dept, id_req, id_user, notes)

    # 9a. Начальный ввод остатков (01.05.2026) — покрывает весь будущий расход + запас
    for mat in materials_data:
        mat_id, sku, _, _, _, min_s, u_price, _ = mat
        needed_buffer = req_out_by_mat[mat_id] + min_s * Decimal("2.2")
        open_qty = max(min_s * Decimal("2.5"), needed_buffer).quantize(Decimal("1"), rounding=ROUND_HALF_UP)
        dt = datetime(2026, 5, 1, 9, 0, 0) + timedelta(minutes=mat_id * 5)
        movements.append((
            dt, 0,
            f"ПН-НАЧ-{mat_id:03d}", "Приход", dt.strftime("%Y-%m-%d %H:%M:%S"),
            mat_id, open_qty, u_price,
            None, None, None, 3, "Ввод начальных остатков склада"
        ))

    # 9b. Приход по заказам поставщикам (где qty_received > 0)
    for oi in order_items:
        oi_id, o_id, mat_id, qty_ord, qty_rec, u_price, o_date, _ = oi
        if qty_rec > 0:
            rec_dt = datetime.combine(o_date + timedelta(days=rng.randint(3, 8)), datetime.min.time()) + timedelta(hours=10, minutes=(oi_id % 50))
            if rec_dt > datetime(2026, 12, 17, 17, 0, 0):
                rec_dt = datetime(2026, 12, 17, 11, (oi_id % 50), 0)
            movements.append((
                rec_dt, 1,
                f"ПН-{o_date.year}-{oi_id:04d}", "Приход", rec_dt.strftime("%Y-%m-%d %H:%M:%S"),
                mat_id, qty_rec, u_price,
                o_id, None, None, 3 if (oi_id % 2 == 1) else 5,
                f"Приёмка ТМЦ по заказу ЗК-{o_date.year}-{o_id:04d}"
            ))

    # 9c. Расход по заявкам подразделений (где qty_issued > 0)
    for ri in request_items:
        ri_id, r_id, mat_id, qty_req, qty_iss, r_date, dept_id, u_price = ri
        if qty_iss > 0:
            iss_dt = datetime.combine(r_date + timedelta(days=rng.randint(1, 4)), datetime.min.time()) + timedelta(hours=14, minutes=(ri_id % 50))
            if iss_dt > datetime(2026, 12, 17, 18, 0, 0):
                iss_dt = datetime(2026, 12, 17, 15, (ri_id % 50), 0)
            movements.append((
                iss_dt, 2,
                f"РН-{r_date.year}-{ri_id:04d}", "Расход", iss_dt.strftime("%Y-%m-%d %H:%M:%S"),
                mat_id, qty_iss, u_price,
                None, dept_id, r_id, 3 if (ri_id % 2 == 0) else 5,
                f"Выдача подразделению по заявке ЗВ-{r_date.year}-{r_id:04d}"
            ))

    # Просчитаем промежуточные остатки после 9a + 9b + 9c
    temp_stock = {m[0]: Decimal("0.000") for m in materials_data}
    for mv in sorted(movements, key=lambda x: (x[0], x[1])):
        if mv[3] == "Приход":
            temp_stock[mv[5]] += mv[6]
        else:
            temp_stock[mv[5]] -= mv[6]

    # 9d. Дополнительные цеховые выдачи в декабре 2026 для формирования реалистичного дефицита
    # по выбранным позициям (deficit_target_ids) и планового расхода по остальным
    extra_idx = 1
    for mat in materials_data:
        mat_id, _, _, _, _, min_s, u_price, _ = mat
        cur = temp_stock[mat_id]
        if mat_id in deficit_target_ids:
            # Сведём 2 позиции к 0.000, остальные к 30%-70% от min_stock
            if mat_id in (7, 25):
                target_final = Decimal("0.000")
            else:
                target_final = (min_s * Decimal(str(rng.uniform(0.35, 0.75)))).quantize(Decimal("1"), rounding=ROUND_HALF_UP)
            out_qty = cur - target_final
            if out_qty > 0:
                dt = datetime(2026, 12, 16, 10, 0, 0) + timedelta(minutes=extra_idx * 7)
                dept_id = ((mat_id - 1) % 8) + 1
                movements.append((
                    dt, 3,
                    f"РН-ЦЕХ-{extra_idx:03d}", "Расход", dt.strftime("%Y-%m-%d %H:%M:%S"),
                    mat_id, out_qty, u_price,
                    None, dept_id, None, 3,
                    "Плановый отпуск в производство"
                ))
                extra_idx += 1
        elif cur > min_s * Decimal("2.0") and mat_id % 2 == 0:
            # Умеренный расход без захода в дефицит
            out_qty = ((cur - min_s * Decimal("1.5")) * Decimal("0.5")).quantize(Decimal("1"), rounding=ROUND_HALF_UP)
            if out_qty >= Decimal("2"):
                dt = datetime(2026, 12, 15, 11, 0, 0) + timedelta(minutes=extra_idx * 7)
                dept_id = ((mat_id - 1) % 8) + 1
                movements.append((
                    dt, 3,
                    f"РН-ЦЕХ-{extra_idx:03d}", "Расход", dt.strftime("%Y-%m-%d %H:%M:%S"),
                    mat_id, out_qty, u_price,
                    None, dept_id, None, 5,
                    "Отпуск по лимитно-заборной карте"
                ))
                extra_idx += 1

    # Хронологическая сортировка и строгая проверка остатков перед генерацией SQL
    movements.sort(key=lambda x: (x[0], x[1], x[2]))
    running_stock = {m[0]: Decimal("0.000") for m in materials_data}
    for mv in movements:
        mat_id = mv[5]
        qty = mv[6]
        if mv[3] == "Приход":
            running_stock[mat_id] += qty
        else:
            if running_stock[mat_id] < qty:
                raise RuntimeError(
                    f"Отрицательный остаток при генерации для material_id={mat_id}: "
                    f"stock={running_stock[mat_id]} < qty={qty} (doc={mv[2]})"
                )
            running_stock[mat_id] -= qty

    deficit_count = sum(1 for m in materials_data if running_stock[m[0]] <= m[5])

    # Сборка SQL-файла
    lines = [
        "-- =============================================================================",
        "-- Наполнение БД supply_department реалистичными тестовыми данными",
        "-- Сгенерировано автоматически скриптом scripts/generate_seed.py",
        "-- Демо-учётные записи (SHA-256 хеш пароля):",
        "--   admin        / admin123   (Администратор)",
        "--   manager      / manager123 (Менеджер по снабжению)",
        "--   storekeeper  / store123   (Кладовщик)",
        "--   manager2     / manager234 (Менеджер по снабжению)",
        "--   storekeeper2 / store234   (Кладовщик)",
        "-- =============================================================================",
        "",
        "SET NAMES utf8mb4;",
        "USE supply_department;",
        "",
        "-- 1. Роли",
        "INSERT INTO roles (id_role, role_code, role_name, description) VALUES",
    ]
    for i, r in enumerate(roles):
        sep = ";" if i == len(roles) - 1 else ","
        lines.append(f"    ({r[0]}, {sql_str(r[1])}, {sql_str(r[2])}, {sql_str(r[3])}){sep}")

    lines.extend(["", "-- 2. Пользователи", "INSERT INTO users (id_user, login, password_hash, full_name, id_role, is_active, created_at) VALUES"])
    for i, u in enumerate(users_raw):
        sep = ";" if i == len(users_raw) - 1 else ","
        p_hash = sha256_hex(u[2])
        lines.append(f"    ({u[0]}, {sql_str(u[1])}, {sql_str(p_hash)}, {sql_str(u[3])}, {u[4]}, {u[5]}, {sql_str(u[6])}){sep}")

    lines.extend(["", "-- 3. Подразделения", "INSERT INTO departments (id_department, dept_name, head_name, phone, monthly_budget) VALUES"])
    for i, d in enumerate(departments):
        sep = ";" if i == len(departments) - 1 else ","
        lines.append(f"    ({d[0]}, {sql_str(d[1])}, {sql_str(d[2])}, {sql_str(d[3])}, {dec2(d[4])}){sep}")

    lines.extend(["", "-- 4. Категории ТМЦ", "INSERT INTO material_categories (id_category, category_name, description) VALUES"])
    for i, c in enumerate(categories):
        sep = ";" if i == len(categories) - 1 else ","
        lines.append(f"    ({c[0]}, {sql_str(c[1])}, {sql_str(c[2])}){sep}")

    lines.extend(["", "-- 5. Материалы (current_stock=0.000, заполняется триггером tr_stock_movements_ai)", "INSERT INTO materials (id_material, sku, material_name, id_category, unit, min_stock, current_stock, unit_price, description) VALUES"])
    for i, m in enumerate(materials_data):
        sep = ";" if i == len(materials_data) - 1 else ","
        lines.append(f"    ({m[0]}, {sql_str(m[1])}, {sql_str(m[2])}, {m[3]}, {sql_str(m[4])}, {dec3(m[5])}, 0.000, {dec2(m[6])}, {sql_str(m[7])}){sep}")

    lines.extend(["", "-- 6. Поставщики", "INSERT INTO suppliers (id_supplier, supplier_name, inn, address, phone, email, contact_person, rating) VALUES"])
    for i, s in enumerate(suppliers):
        sep = ";" if i == len(suppliers) - 1 else ","
        lines.append(f"    ({s[0]}, {sql_str(s[1])}, {sql_str(s[2])}, {sql_str(s[3])}, {sql_str(s[4])}, {sql_str(s[5])}, {sql_str(s[6])}, {dec2(s[7])}){sep}")

    lines.extend(["", "-- 7. Заказы поставщикам (total_amount=0.00, пересчитывается триггером tr_order_items_ai)", "INSERT INTO purchase_orders (id_order, order_number, id_supplier, id_user, order_date, expected_date, status, total_amount, comment) VALUES"])
    for i, po in enumerate(purchase_orders):
        sep = ";" if i == len(purchase_orders) - 1 else ","
        lines.append(f"    ({po[0]}, {sql_str(po[1])}, {po[2]}, {po[3]}, {sql_str(po[4])}, {sql_str(po[5])}, {sql_str(po[6])}, {dec2(po[7])}, {sql_str(po[8])}){sep}")

    lines.extend(["", "-- 8. Позиции заказов поставщикам", "INSERT INTO order_items (id_order_item, id_order, id_material, qty_ordered, qty_received, unit_price) VALUES"])
    for i, oi in enumerate(order_items):
        sep = ";" if i == len(order_items) - 1 else ","
        lines.append(f"    ({oi[0]}, {oi[1]}, {oi[2]}, {dec3(oi[3])}, {dec3(oi[4])}, {dec2(oi[5])}){sep}")

    lines.extend(["", "-- 9. Заявки подразделений", "INSERT INTO supply_requests (id_request, request_number, id_department, id_user, request_date, needed_date, status, comment) VALUES"])
    for i, sr in enumerate(supply_requests):
        sep = ";" if i == len(supply_requests) - 1 else ","
        lines.append(f"    ({sr[0]}, {sql_str(sr[1])}, {sr[2]}, {sr[3]}, {sql_str(sr[4])}, {sql_str(sr[5])}, {sql_str(sr[6])}, {sql_str(sr[7])}){sep}")

    lines.extend(["", "-- 10. Позиции заявок подразделений", "INSERT INTO request_items (id_request_item, id_request, id_material, qty_requested, qty_issued) VALUES"])
    for i, ri in enumerate(request_items):
        sep = ";" if i == len(request_items) - 1 else ","
        lines.append(f"    ({ri[0]}, {ri[1]}, {ri[2]}, {dec3(ri[3])}, {dec3(ri[4])}){sep}")

    lines.extend(["", "-- 11. Журнал движения ТМЦ", "INSERT INTO stock_movements (id_movement, doc_number, movement_type, movement_date, id_material, quantity, unit_price, id_order, id_department, id_request, id_user, notes) VALUES"])
    for i, mv in enumerate(movements):
        sep = ";" if i == len(movements) - 1 else ","
        id_ord = str(mv[8]) if mv[8] is not None else "NULL"
        id_dep = str(mv[9]) if mv[9] is not None else "NULL"
        id_req = str(mv[10]) if mv[10] is not None else "NULL"
        lines.append(
            f"    ({i + 1}, {sql_str(mv[2])}, {sql_str(mv[3])}, {sql_str(mv[4])}, "
            f"{mv[5]}, {dec3(mv[6])}, {dec2(mv[7])}, {id_ord}, {id_dep}, {id_req}, {mv[11]}, {sql_str(mv[12])}){sep}"
        )

    lines.append("")

    with open(out_path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))

    counts = {
        "roles": len(roles),
        "users": len(users_raw),
        "departments": len(departments),
        "material_categories": len(categories),
        "materials": len(materials_data),
        "suppliers": len(suppliers),
        "purchase_orders": len(purchase_orders),
        "order_items": len(order_items),
        "supply_requests": len(supply_requests),
        "request_items": len(request_items),
        "stock_movements": len(movements),
    }
    total = sum(counts.values())

    assert total >= 250, f"Ожидалось >= 250 записей, получено {total}"
    assert deficit_count >= 6, f"Ожидалось >= 6 дефицитных материалов, получено {deficit_count}"

    print(f"Generated {out_path}")
    for k, v in counts.items():
        print(f"  {k:22s}: {v}")
    print(f"  {'TOTAL':22s}: {total}")
    print(f"  Deficit materials     : {deficit_count}")


if __name__ == "__main__":
    main()
