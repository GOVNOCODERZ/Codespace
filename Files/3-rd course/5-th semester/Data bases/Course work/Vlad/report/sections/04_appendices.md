# ПРИЛОЖЕНИЕ А

**Техническое задание на разработку базы данных и приложения «Отдел снабжения»**

**1. Общие сведения**
Наименование системы: автоматизированная информационная система «Отдел снабжения».
Заказчик: кафедра ИВТ ФГБОУ ВО «СибГУ им. М.Ф. Решетнева» (учебный проект).
Исполнитель: студент группы БПИ24-02 Гордов В.Т.
Основание для разработки: задание на курсовую работу по дисциплине «Базы данных».

**2. Назначение и цели создания системы**
Система предназначена для автоматизации процессов материально-технического снабжения производственного предприятия: учёта номенклатуры ТМЦ и складских остатков, обработки внутренних заявок подразделений, формирования и контроля заказов поставщикам, регистрации приходных и расходных складских накладных, а также получения управленческой отчётности и аналитических графиков.

**3. Требования к системе и базе данных**
3.1. База данных *supply_department* должна функционировать под управлением *MySQL 5.7* (*ENGINE=InnoDB*, кодировка *utf8mb4*, сравнение *utf8mb4_unicode_ci*), включать не менее 8 нормализованных до 3НФ сущностей и не менее 80 записей тестового наполнения.
3.2. Бизнес-правила целостности остатков, валидации числовых значений, пересчёта суммы заказов, приёмки поставок и выдачи ТМЦ должны быть реализованы на уровне СУБД (триггеры и хранимые процедуры).
3.3. Клиентское приложение должно быть разработано на платформе *.NET 10* (*C# Windows Forms*) с поддержкой ролевого разграничения доступа (*RBAC*) для трёх ролей (*admin*, *manager*, *storekeeper*), многокритериального поиска и фильтрации, формирования не менее 3 печатных отчётов и 3 аналитических графиков.

**4. Этапы и сроки выполнения работ**
Этапы разработки и сроки их выполнения регламентированы календарным планом-графиком, представленным в таблице А.1.

Таблица А.1 – Календарный план-график выполнения курсовой работы

| № этапа | Наименование этапа работ | Срок выполнения | Отчётный документ / результат |
|---:|---|---|---|
| 1 | Анализ предметной области и существующих аналогов ПО | 1–2 неделя | Раздел 1.1 ПЗ |
| 2 | Концептуальное и логическое проектирование БД (3НФ) | 3–4 неделя | ER-диаграмма, разделы 1.2–1.3 ПЗ |
| 3 | Выбор СУБД, физическое проектирование и наполнение БД | 5–6 неделя | Скрипты `01_schema.sql`, `02_routines_triggers.sql`, `03_seed.sql` |
| 4 | Разработка клиентского приложения *C# WinForms* и *RBAC* | 7–10 неделя | Проект *SupplyDepartment.App* |
| 5 | Реализация отчётов, графиков и резервного копирования | 11–12 неделя | Сервисы отчётов, *ScottPlot*, дамп БД |
| 6 | Комплексное тестирование и оформление пояснительной записки | 13–14 неделя | Скрипт `04_verify.sql`, тесты *xUnit*, ПЗ |

Представленный в таблице А.1 календарный план-график определяет последовательность и контрольные точки проектирования, программной реализации, тестирования и документирования системы.

# ПРИЛОЖЕНИЕ Б

**Ключевые SQL-листинги создания схемы и программных объектов базы данных**

Для документирования физической реализации базы данных *supply_department* ниже приведены ключевые фрагменты *SQL*-скриптов: создание основных таблиц и индексов из файла `db/01_schema.sql` (листинг Б.1), а также определение хранимой процедуры выдачи материалов по заявке *sp_issue_material_for_request* и аналитических представлений из файла `db/02_routines_triggers.sql` (листинг Б.2).

Листинг Б.1 – Фрагмент скрипта `db/01_schema.sql` (создание БД и ключевых таблиц)

```sql
CREATE DATABASE supply_department
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE supply_department;

CREATE TABLE materials (
    id_material   INT           NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор материала',
    sku           VARCHAR(30)   NOT NULL COMMENT 'Артикул (уникальный код ТМЦ)',
    material_name VARCHAR(150)  NOT NULL COMMENT 'Наименование материала',
    id_category   INT           NOT NULL COMMENT 'Ссылка на категорию ТМЦ',
    unit          VARCHAR(20)   NOT NULL COMMENT 'Единица измерения (шт, кг, м, л, уп)',
    min_stock     DECIMAL(12,3) NOT NULL DEFAULT 0.000 COMMENT 'Минимальный неснижаемый остаток',
    current_stock DECIMAL(12,3) NOT NULL DEFAULT 0.000 COMMENT 'Текущий остаток на складе',
    unit_price    DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Учётная цена за единицу, руб.',
    description   VARCHAR(255)  NULL     COMMENT 'Техническое описание / ГОСТ',
    PRIMARY KEY (id_material),
    UNIQUE KEY uq_materials_sku (sku),
    KEY idx_materials_name (material_name),
    KEY idx_materials_cat_name (id_category, material_name),
    CONSTRAINT fk_materials_category FOREIGN KEY (id_category)
        REFERENCES material_categories (id_category) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Номенклатура ТМЦ и остатки';

CREATE TABLE stock_movements (
    id_movement   INT           NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор складской операции',
    doc_number    VARCHAR(40)   NOT NULL COMMENT 'Номер первичного документа (накладной)',
    movement_type ENUM('Приход','Расход') NOT NULL COMMENT 'Тип операции (Приход / Расход)',
    movement_date DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Дата и время операции',
    id_material   INT           NOT NULL COMMENT 'Ссылка на материал',
    quantity      DECIMAL(12,3) NOT NULL COMMENT 'Количество по операции',
    unit_price    DECIMAL(12,2) NOT NULL COMMENT 'Цена единицы по документу, руб.',
    id_order      INT           NULL     COMMENT 'Ссылка на заказ поставщику (для прихода)',
    id_department INT           NULL     COMMENT 'Ссылка на подразделение (для расхода)',
    id_request    INT           NULL     COMMENT 'Ссылка на заявку подразделения (опционально)',
    id_user       INT           NOT NULL COMMENT 'Сотрудник, оформивший операцию',
    notes         VARCHAR(255)  NULL     COMMENT 'Примечание к операции',
    PRIMARY KEY (id_movement),
    KEY idx_sm_date_type (movement_date, movement_type),
    KEY idx_sm_material (id_material),
    CONSTRAINT fk_sm_material FOREIGN KEY (id_material)
        REFERENCES materials (id_material) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_sm_order FOREIGN KEY (id_order)
        REFERENCES purchase_orders (id_order) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_sm_department FOREIGN KEY (id_department)
        REFERENCES departments (id_department) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_sm_request FOREIGN KEY (id_request)
        REFERENCES supply_requests (id_request) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_sm_user FOREIGN KEY (id_user)
        REFERENCES users (id_user) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Журнал движения ТМЦ на складе';
```

Приведённый в листинге Б.1 код демонстрирует применение движка *InnoDB*, составных индексов и политик ссылочной целостности *RESTRICT* и *SET NULL* для сохранения истории складских операций.

Листинг Б.2 – Хранимая процедура *sp_issue_material_for_request* и аналитические представления (`db/02_routines_triggers.sql`)

```sql
CREATE PROCEDURE sp_issue_material_for_request(
    IN p_id_request_item INT,
    IN p_qty             DECIMAL(12,3),
    IN p_id_user         INT,
    IN p_doc_number      VARCHAR(40),
    IN p_notes           VARCHAR(255)
)
SQL SECURITY INVOKER
BEGIN
    DECLARE v_id_request     INT           DEFAULT NULL;
    DECLARE v_id_department  INT           DEFAULT NULL;
    DECLARE v_id_material    INT           DEFAULT NULL;
    DECLARE v_qty_requested  DECIMAL(12,3) DEFAULT 0.000;
    DECLARE v_qty_issued     DECIMAL(12,3) DEFAULT 0.000;
    DECLARE v_unit_price     DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_request_status VARCHAR(30)   DEFAULT NULL;
    DECLARE v_unissued_cnt   INT           DEFAULT 0;
    DECLARE v_doc_number     VARCHAR(40);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_qty IS NULL OR p_qty <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Выдаваемое количество должно быть больше нуля';
    END IF;

    SET v_doc_number = IF(p_doc_number IS NULL OR TRIM(p_doc_number) = '',
                          CONCAT('РН-', DATE_FORMAT(NOW(), '%Y%m%d-%H%i%s')),
                          TRIM(p_doc_number));

    START TRANSACTION;

    SELECT ri.id_request, sr.id_department, ri.id_material,
           ri.qty_requested, ri.qty_issued, m.unit_price, sr.status
      INTO v_id_request, v_id_department, v_id_material,
           v_qty_requested, v_qty_issued, v_unit_price, v_request_status
      FROM request_items ri
      INNER JOIN supply_requests sr ON sr.id_request = ri.id_request
      INNER JOIN materials m ON m.id_material = ri.id_material
     WHERE ri.id_request_item = p_id_request_item
       FOR UPDATE;

    IF v_request_status IN ('Отклонена', 'Выполнена') OR v_request_status = 'Новая' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Заявка должна быть согласована и не закрыта';
    END IF;

    IF v_qty_issued + p_qty > v_qty_requested THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Выдаваемое количество превышает остаток по позиции заявки';
    END IF;

    INSERT INTO stock_movements (
        doc_number, movement_type, movement_date, id_material,
        quantity, unit_price, id_order, id_department, id_request, id_user, notes
    ) VALUES (
        v_doc_number, 'Расход', NOW(), v_id_material,
        p_qty, v_unit_price, NULL, v_id_department, v_id_request, p_id_user,
        COALESCE(NULLIF(TRIM(p_notes), ''), 'Выдача ТМЦ по заявке подразделения')
    );

    UPDATE request_items SET qty_issued = qty_issued + p_qty WHERE id_request_item = p_id_request_item;

    SELECT COUNT(*) INTO v_unissued_cnt
      FROM request_items WHERE id_request = v_id_request AND qty_issued < qty_requested;

    IF v_unissued_cnt = 0 THEN
        UPDATE supply_requests SET status = 'Выполнена' WHERE id_request = v_id_request;
    END IF;

    COMMIT;
END //

CREATE SQL SECURITY INVOKER VIEW v_report_monthly_spend AS
SELECT
    DATE_FORMAT(po.order_date, '%Y-%m') AS month_key,
    YEAR(po.order_date) AS order_year,
    MONTH(po.order_date) AS order_month,
    COUNT(po.id_order) AS orders_count,
    COUNT(DISTINCT po.id_supplier) AS suppliers_count,
    COALESCE(SUM(po.total_amount), 0.00) AS total_spend,
    COALESCE(ROUND(AVG(po.total_amount), 2), 0.00) AS avg_order_amount
FROM purchase_orders po
WHERE po.status <> 'Отменён'
GROUP BY DATE_FORMAT(po.order_date, '%Y-%m'), YEAR(po.order_date), MONTH(po.order_date);
```

Использование опции *SQL SECURITY INVOKER* и строгой транзакционной обработки в листинге Б.2 обеспечивает переносимость скрипта и гарантирует целостность данных при параллельной работе пользователей.

# ПРИЛОЖЕНИЕ В

**Примеры формируемых отчётов и аналитических графиков**

Для иллюстрации аналитических возможностей разработанного приложения ниже представлены образцы печатных отчётов и графиков, экспортированных непосредственно из программы.

Образец печатного *HTML*-отчёта «Закупки по поставщикам за период» приведён на рисунке В.1.

![Образец печатного HTML-отчёта](../../diagram/img/report_sample.png)

Рисунок В.1 – Образец печатного *HTML*-отчёта «Закупки по поставщикам за период»

Как видно из рисунка В.1, печатный отчёт содержит заголовок, дату формирования, ФИО ответственного сотрудника, структурированную таблицу показателей по каждому поставщику и итоговую строку сумм.

Столбчатая диаграмма объёма закупок по поставщикам в рублях, построенная средствами *ScottPlot.WinForms*, представлена на рисунке В.2.

![Диаграмма объёма закупок по поставщикам](../../diagram/img/chart_01_supplier_procurement.png)

Рисунок В.2 – Столбчатая диаграмма «Объём закупок по поставщикам (руб.)»

Диаграмма на рисунке В.2 позволяет оперативно оценить долю крупнейших контрагентов в общем объёме закупок предприятия.

График динамики затрат на закупки по месяцам показан на рисунке В.3.

![График динамики затрат по месяцам](../../diagram/img/chart_02_monthly_spend.png)

Рисунок В.3 – График «Динамика затрат на закупки по месяцам»

График динамики затрат (рисунок В.3) отображает изменение ежемесячных расходов на закупку ТМЦ за анализируемый период, что упрощает контроль исполнения бюджетов.

Круговая диаграмма распределения стоимости складских запасов по категориям ТМЦ представлена на рисунке В.4.

![Диаграмма распределения запасов по категориям](../../diagram/img/chart_03_stock_by_category.png)

Рисунок В.4 – Круговая диаграмма «Распределение стоимости складских запасов по категориям ТМЦ»

Круговая диаграмма на рисунке В.4 наглядно показывает структуру замороженных оборотных средств на складе в разрезе категорий номенклатуры.
