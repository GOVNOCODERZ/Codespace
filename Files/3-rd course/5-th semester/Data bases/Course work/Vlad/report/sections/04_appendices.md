# ПРИЛОЖЕНИЕ А

**ТЕХНИЧЕСКОЕ ЗАДАНИЕ НА РАЗРАБОТКУ**

### Общие положения и назначение

Информационная система «Отдел снабжения» (ИС «Отдел снабжения») — клиент-серверное настольное приложение для *Windows*, разработанное по учебному плану СибГУ им. М.Ф. Решетнева с учётом ГОСТ 34.602–2020 [2] (сроки: 1–14 недели осеннего семестра 2026 г.). Назначение: централизованный учёт, поиск, фильтрация, редактирование и анализ данных о материалах, остатках, цехах, поставщиках, заявках, заказах и складских операциях.

### Требования к программе и условиям эксплуатации

*Функциональные требования.* Серверная реляционная БД должна содержать ≥ 8 сущностей и ≥ 80 записей. Программа должна обеспечивать:
– авторизацию с разграничением прав администратора, менеджера и кладовщика;
– поиск по ≥ 3 полям, фильтрацию по ≥ 3 параметрам и *CRUD*-операции с контролем целостности;
– подсветку дефицита, автозаказ поставщику, фотогалерею ТМЦ и печать накладных;
– не менее 3 графиков, 3 отчётов и резервное копирование БД.

*Надёжность, совместимость и приёмка.* Валидация выполняется на клиенте и сервере БД, пароли хешируются *SHA-256*. Среда: *Windows 10/11*, ОЗУ ≥ 4 ГБ, 300 МБ на диске, *MySQL 5.7*, *.NET 10*, браузер; экспорт в *CSV* (*UTF-8 BOM*), *HTML*/*PDF* и *SQL*-дамп. Приёмка включает проверку дампа, компиляции исходников, ролей, триггеров, процедур, отчётов, графиков и накладных.

### Состав и содержание работ по выполнению курсовой работы

Календарный план-график выполнения этапов приведён в таблице А.1.

Таблица А.1 – Календарный план-график выполнения стадий и этапов разработки

<!-- cols: 12.8, 4.2 -->
| Наименование работ | Сроки выполнения |
|---|---|
| Анализ предметной области и обзор программного обеспечения | 1–2 неделя |
| Концептуальное и логическое проектирование базы данных | 3–4 неделя |
| Выбор СУБД, физическое проектирование и наполнение БД | 5–7 неделя |
| Разработка архитектуры и интерфейса приложения на *C#* | 8–9 неделя |
| Реализация заявок, заказов, галереи фото и накладных | 10–11 неделя |
| Реализация отчётов, графиков и резервного копирования | 12 неделя |
| Тестирование и оформление пояснительной записки | 13–14 неделя |

Этапы календарного плана (таблица А.1) выполнены полностью и в срок.

# ПРИЛОЖЕНИЕ Б

**Образцы листингов схемы, представлений и конфигурации**

Ниже приведены фрагмент создания таблиц *materials* и *material_photos* (листинг Б.1), а также представление *v_movement_invoice_lines* и конфигурация `appsettings.json` (листинг Б.2).

Листинг Б.1 – Фрагмент скрипта создания таблиц *materials* и *material_photos*

```sql
CREATE TABLE materials (
    id_material INT NOT NULL AUTO_INCREMENT, sku VARCHAR(30) NOT NULL,
    material_name VARCHAR(150) NOT NULL, id_category INT NOT NULL,
    unit VARCHAR(20) NOT NULL, min_stock DECIMAL(12,3) NOT NULL DEFAULT 0.000,
    current_stock DECIMAL(12,3) NOT NULL DEFAULT 0.000,
    unit_price DECIMAL(12,2) NOT NULL DEFAULT 0.00, description VARCHAR(255) NULL,
    PRIMARY KEY (id_material), UNIQUE KEY uq_materials_sku (sku),
    KEY idx_materials_name (material_name), KEY idx_materials_cat_name (id_category, material_name),
    CONSTRAINT fk_materials_category FOREIGN KEY (id_category)
        REFERENCES material_categories (id_category) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE material_photos (
    id_photo INT NOT NULL AUTO_INCREMENT, id_material INT NOT NULL,
    file_path VARCHAR(255) NOT NULL, mime_type VARCHAR(50) NOT NULL,
    file_size INT NOT NULL DEFAULT 0, caption VARCHAR(150) NULL,
    sort_order INT NOT NULL DEFAULT 0, is_primary TINYINT(1) NOT NULL DEFAULT 0,
    uploaded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, id_user INT NULL,
    PRIMARY KEY (id_photo), UNIQUE KEY uq_material_photos_path (file_path),
    KEY idx_mp_material_order (id_material, sort_order),
    CONSTRAINT fk_mp_material FOREIGN KEY (id_material)
        REFERENCES materials (id_material) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_mp_user FOREIGN KEY (id_user)
        REFERENCES users (id_user) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

Определения таблиц (листинг Б.1) иллюстрируют ключи, составные индексы и политики *CASCADE*, *RESTRICT* и *SET NULL*.

Листинг Б.2 – Представление *v_movement_invoice_lines* и файл `appsettings.json`

```sql
CREATE SQL SECURITY INVOKER VIEW v_movement_invoice_lines AS
SELECT sm.id_movement, sm.doc_number, sm.movement_type, sm.movement_date,
       m.sku, m.material_name, m.unit, sm.quantity, sm.unit_price,
       ROUND(sm.quantity * sm.unit_price, 2) AS line_amount,
       po.order_number, s.supplier_name, s.inn AS supplier_inn,
       d.dept_name, d.head_name AS dept_head_name, sr.request_number, u.full_name AS user_name
  FROM stock_movements sm
  INNER JOIN materials m ON m.id_material = sm.id_material
  INNER JOIN users u ON u.id_user = sm.id_user
  LEFT JOIN purchase_orders po ON po.id_order = sm.id_order
  LEFT JOIN suppliers s ON s.id_supplier = po.id_supplier
  LEFT JOIN departments d ON d.id_department = sm.id_department
  LEFT JOIN supply_requests sr ON sr.id_request = sm.id_request;
```

```json
{"ConnectionStrings":{"DefaultConnection":"Server=localhost;Port=3306;Database=supply_department;User ID=root;Password=;CharSet=utf8mb4;"}}
```

Представление (листинг Б.2) используется классом *InvoiceBuilderService* для печати накладных с суммой прописью, а `appsettings.json` хранит строку подключения. Полный дамп БД (445 записей) включён в комплект программы.

# ПРИЛОЖЕНИЕ В

**Примеры формируемых отчётов и аналитических графиков**

Образец печатного *HTML*-отчёта «Закупки по поставщикам за период» показан на рисунке В.1, а столбчатая диаграмма объёма закупок по поставщикам — на рисунке В.2.

<!-- img: max_w=17.0, max_h=4.0 -->
![Образец печатного HTML-отчёта](../../diagram/img/report_sample.png)

Рисунок В.1 – Образец печатного *HTML*-отчёта «Закупки по поставщикам за период»

<!-- img: max_w=17.0, max_h=9.6 -->
![Диаграмма объёма закупок по поставщикам](../../diagram/img/chart_01_supplier_procurement.png)

Рисунок В.2 – Столбчатая диаграмма «Объём закупок по поставщикам»

Печатный отчёт (рисунок В.1) включает заголовок, период, дату формирования, ФИО ответственного, таблицу показателей, итог и поле подписи; диаграмма (рисунок В.2) наглядно выделяет основных поставщиков.

График динамики ежемесячных затрат представлен на рисунке В.3, а круговая диаграмма распределения стоимости складских запасов по категориям материалов — на рисунке В.4.

<!-- img: max_w=17.0, max_h=9.6 -->
![График динамики затрат по месяцам](../../diagram/img/chart_02_monthly_spend.png)

Рисунок В.3 – График «Динамика затрат на закупки по месяцам»

<!-- img: max_w=17.0, max_h=9.6 -->
![Диаграмма распределения запасов по категориям](../../diagram/img/chart_03_stock_by_category.png)

Рисунок В.4 – Круговая диаграмма «Распределение стоимости складских запасов по категориям»

Представленные на рисунках В.3 и В.4 диаграммы строятся по актуальным данным базы и экспортируются в *PNG*.

Пример накладной по операции в *HTML*-виде «Расходная накладная РН-ЦЕХ-021» показан на рисунке В.5.

<!-- img: max_w=16.8, max_h=14.4 -->
![Образец накладной по движению товара в HTML-виде](../../diagram/img/invoice_sample.png)

Рисунок В.5 – Образец накладной по движению товара в *HTML*-виде

Накладная (рисунок В.5) формируется автоматически по данным складской операции и включает номер, дату, отправителя, получателя, основание, табличную часть, сумму прописью, поля для подписей и кнопку печати в *PDF*.

# ПРИЛОЖЕНИЕ Г

**Проверка на оригинальность**

Проверка осуществлялась с помощью сервиса https://ap-vuz.ru.

<!-- img: max_w=17.0, max_h=12.0 -->
![Отчёт о проверке на заимствования](../../diagram/img/antiplagiat_report.png)
