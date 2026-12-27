-- =============================================================================
-- Триггеры, хранимые процедуры и представления для БД supply_department
-- Совместимость: MySQL 5.7 (ONLY_FULL_GROUP_BY, STRICT_TRANS_TABLES, без DEFINER)
-- =============================================================================

SET NAMES utf8mb4;
USE supply_department;

-- -----------------------------------------------------------------------------
-- Очистка существующих объектов для идемпотентного наката
-- -----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS tr_departments_bi;
DROP TRIGGER IF EXISTS tr_departments_bu;
DROP TRIGGER IF EXISTS tr_materials_bi;
DROP TRIGGER IF EXISTS tr_materials_bu;
DROP TRIGGER IF EXISTS tr_suppliers_bi;
DROP TRIGGER IF EXISTS tr_suppliers_bu;
DROP TRIGGER IF EXISTS tr_request_items_bi;
DROP TRIGGER IF EXISTS tr_request_items_bu;
DROP TRIGGER IF EXISTS tr_order_items_bi;
DROP TRIGGER IF EXISTS tr_order_items_bu;
DROP TRIGGER IF EXISTS tr_order_items_ai;
DROP TRIGGER IF EXISTS tr_order_items_au;
DROP TRIGGER IF EXISTS tr_order_items_ad;
DROP TRIGGER IF EXISTS tr_stock_movements_bi;
DROP TRIGGER IF EXISTS tr_stock_movements_ai;
DROP TRIGGER IF EXISTS tr_material_photos_bi;
DROP TRIGGER IF EXISTS tr_material_photos_bu;

DROP PROCEDURE IF EXISTS sp_receive_order_item;
DROP PROCEDURE IF EXISTS sp_issue_material_for_request;
DROP PROCEDURE IF EXISTS sp_set_primary_material_photo;

DROP VIEW IF EXISTS v_materials_stock;
DROP VIEW IF EXISTS v_purchase_orders_full;
DROP VIEW IF EXISTS v_supply_requests_full;
DROP VIEW IF EXISTS v_stock_movements_full;
DROP VIEW IF EXISTS v_report_supplier_procurement;
DROP VIEW IF EXISTS v_report_monthly_spend;
DROP VIEW IF EXISTS v_movement_invoice_lines;

DELIMITER //

-- =============================================================================
-- 1. Триггеры валидации данных (BEFORE INSERT / BEFORE UPDATE)
-- =============================================================================

CREATE TRIGGER tr_departments_bi
BEFORE INSERT ON departments
FOR EACH ROW
BEGIN
    IF NEW.monthly_budget < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Месячный бюджет подразделения не может быть отрицательным';
    END IF;
END //

CREATE TRIGGER tr_departments_bu
BEFORE UPDATE ON departments
FOR EACH ROW
BEGIN
    IF NEW.monthly_budget < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Месячный бюджет подразделения не может быть отрицательным';
    END IF;
END //

CREATE TRIGGER tr_materials_bi
BEFORE INSERT ON materials
FOR EACH ROW
BEGIN
    IF NEW.unit_price < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Цена материала не может быть отрицательной';
    END IF;
    IF NEW.min_stock < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Минимальный остаток не может быть отрицательным';
    END IF;
    IF NEW.current_stock < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Текущий остаток материала не может быть отрицательным';
    END IF;
END //

CREATE TRIGGER tr_materials_bu
BEFORE UPDATE ON materials
FOR EACH ROW
BEGIN
    IF NEW.unit_price < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Цена материала не может быть отрицательной';
    END IF;
    IF NEW.min_stock < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Минимальный остаток не может быть отрицательным';
    END IF;
    IF NEW.current_stock < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Текущий остаток материала не может быть отрицательным';
    END IF;
END //

CREATE TRIGGER tr_suppliers_bi
BEFORE INSERT ON suppliers
FOR EACH ROW
BEGIN
    IF NEW.rating < 1.00 OR NEW.rating > 5.00 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Рейтинг поставщика должен быть в диапазоне от 1.00 до 5.00';
    END IF;
END //

CREATE TRIGGER tr_suppliers_bu
BEFORE UPDATE ON suppliers
FOR EACH ROW
BEGIN
    IF NEW.rating < 1.00 OR NEW.rating > 5.00 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Рейтинг поставщика должен быть в диапазоне от 1.00 до 5.00';
    END IF;
END //

CREATE TRIGGER tr_request_items_bi
BEFORE INSERT ON request_items
FOR EACH ROW
BEGIN
    IF NEW.qty_requested <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Запрашиваемое количество должно быть больше нуля';
    END IF;
    IF NEW.qty_issued < 0 OR NEW.qty_issued > NEW.qty_requested THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Выданное количество не может быть отрицательным или превышать запрошенное';
    END IF;
END //

CREATE TRIGGER tr_request_items_bu
BEFORE UPDATE ON request_items
FOR EACH ROW
BEGIN
    IF NEW.qty_requested <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Запрашиваемое количество должно быть больше нуля';
    END IF;
    IF NEW.qty_issued < 0 OR NEW.qty_issued > NEW.qty_requested THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Выданное количество не может быть отрицательным или превышать запрошенное';
    END IF;
END //

CREATE TRIGGER tr_order_items_bi
BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN
    IF NEW.qty_ordered <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Заказываемое количество должно быть больше нуля';
    END IF;
    IF NEW.unit_price <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Цена позиции заказа должна быть больше нуля';
    END IF;
    IF NEW.qty_received < 0 OR NEW.qty_received > NEW.qty_ordered THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Принятое количество должно быть от 0 до заказанного';
    END IF;
END //

CREATE TRIGGER tr_order_items_bu
BEFORE UPDATE ON order_items
FOR EACH ROW
BEGIN
    IF NEW.qty_ordered <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Заказываемое количество должно быть больше нуля';
    END IF;
    IF NEW.unit_price <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Цена позиции заказа должна быть больше нуля';
    END IF;
    IF NEW.qty_received < 0 OR NEW.qty_received > NEW.qty_ordered THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Принятое количество должно быть от 0 до заказанного';
    END IF;
END //

CREATE TRIGGER tr_stock_movements_bi
BEFORE INSERT ON stock_movements
FOR EACH ROW
BEGIN
    DECLARE v_stock DECIMAL(12,3) DEFAULT NULL;

    IF NEW.quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Количество по складской операции должно быть больше нуля';
    END IF;
    IF NEW.unit_price < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Цена по складской операции не может быть отрицательной';
    END IF;

    IF NEW.movement_type = 'Расход' THEN
        SELECT current_stock
          INTO v_stock
          FROM materials
         WHERE id_material = NEW.id_material;

        IF v_stock IS NULL OR v_stock < NEW.quantity THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Недостаточно остатка на складе';
        END IF;
    END IF;
END //

CREATE TRIGGER tr_material_photos_bi
BEFORE INSERT ON material_photos
FOR EACH ROW
BEGIN
    IF NEW.file_path IS NULL OR TRIM(NEW.file_path) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Путь к файлу фотографии не может быть пустым';
    END IF;
    IF LEFT(NEW.file_path, 1) IN ('/', '\\')
       OR SUBSTRING(NEW.file_path, 2, 1) = ':'
       OR LOCATE('..', NEW.file_path) > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'В БД допускается только относительный путь к фото внутри каталога хранилища';
    END IF;
    IF NEW.mime_type NOT LIKE 'image/%' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Допускаются только файлы изображений (MIME image/*)';
    END IF;
    IF NEW.file_size < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Размер файла не может быть отрицательным';
    END IF;
END //

CREATE TRIGGER tr_material_photos_bu
BEFORE UPDATE ON material_photos
FOR EACH ROW
BEGIN
    IF NEW.file_path IS NULL OR TRIM(NEW.file_path) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Путь к файлу фотографии не может быть пустым';
    END IF;
    IF LEFT(NEW.file_path, 1) IN ('/', '\\')
       OR SUBSTRING(NEW.file_path, 2, 1) = ':'
       OR LOCATE('..', NEW.file_path) > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'В БД допускается только относительный путь к фото внутри каталога хранилища';
    END IF;
    IF NEW.mime_type NOT LIKE 'image/%' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Допускаются только файлы изображений (MIME image/*)';
    END IF;
    IF NEW.file_size < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Размер файла не может быть отрицательным';
    END IF;
END //

-- =============================================================================
-- 2. Триггеры пересчёта суммы заказа и обновления остатков
-- =============================================================================

CREATE TRIGGER tr_order_items_ai
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE purchase_orders
       SET total_amount = (
           SELECT COALESCE(SUM(qty_ordered * unit_price), 0.00)
             FROM order_items
            WHERE id_order = NEW.id_order
       )
     WHERE id_order = NEW.id_order;
END //

CREATE TRIGGER tr_order_items_au
AFTER UPDATE ON order_items
FOR EACH ROW
BEGIN
    UPDATE purchase_orders
       SET total_amount = (
           SELECT COALESCE(SUM(qty_ordered * unit_price), 0.00)
             FROM order_items
            WHERE id_order = NEW.id_order
       )
     WHERE id_order = NEW.id_order;

    IF OLD.id_order <> NEW.id_order THEN
        UPDATE purchase_orders
           SET total_amount = (
               SELECT COALESCE(SUM(qty_ordered * unit_price), 0.00)
                 FROM order_items
                WHERE id_order = OLD.id_order
           )
         WHERE id_order = OLD.id_order;
    END IF;
END //

CREATE TRIGGER tr_order_items_ad
AFTER DELETE ON order_items
FOR EACH ROW
BEGIN
    UPDATE purchase_orders
       SET total_amount = (
           SELECT COALESCE(SUM(qty_ordered * unit_price), 0.00)
             FROM order_items
            WHERE id_order = OLD.id_order
       )
     WHERE id_order = OLD.id_order;
END //

CREATE TRIGGER tr_stock_movements_ai
AFTER INSERT ON stock_movements
FOR EACH ROW
BEGIN
    IF NEW.movement_type = 'Приход' THEN
        UPDATE materials
           SET current_stock = current_stock + NEW.quantity
         WHERE id_material = NEW.id_material;
    ELSE
        UPDATE materials
           SET current_stock = current_stock - NEW.quantity
         WHERE id_material = NEW.id_material;
    END IF;
END //

-- =============================================================================
-- 3. Хранимые процедуры (транзакционная приёмка и выдача ТМЦ)
-- =============================================================================

CREATE PROCEDURE sp_receive_order_item(
    IN p_id_order_item INT,
    IN p_qty           DECIMAL(12,3),
    IN p_id_user       INT,
    IN p_doc_number    VARCHAR(40),
    IN p_notes         VARCHAR(255)
)
SQL SECURITY INVOKER
BEGIN
    DECLARE v_id_order       INT           DEFAULT NULL;
    DECLARE v_id_material    INT           DEFAULT NULL;
    DECLARE v_qty_ordered    DECIMAL(12,3) DEFAULT 0.000;
    DECLARE v_qty_received   DECIMAL(12,3) DEFAULT 0.000;
    DECLARE v_unit_price     DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_order_status   VARCHAR(30)   DEFAULT NULL;
    DECLARE v_unreceived_cnt INT           DEFAULT 0;
    DECLARE v_doc_number     VARCHAR(40);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_qty IS NULL OR p_qty <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Принимаемое количество должно быть больше нуля';
    END IF;

    IF p_doc_number IS NULL OR TRIM(p_doc_number) = '' THEN
        SET v_doc_number = CONCAT('ПН-', DATE_FORMAT(NOW(), '%Y%m%d-%H%i%s'));
    ELSE
        SET v_doc_number = TRIM(p_doc_number);
    END IF;

    START TRANSACTION;

    SELECT oi.id_order, oi.id_material, oi.qty_ordered, oi.qty_received, oi.unit_price, po.status
      INTO v_id_order, v_id_material, v_qty_ordered, v_qty_received, v_unit_price, v_order_status
      FROM order_items oi
      INNER JOIN purchase_orders po ON po.id_order = oi.id_order
     WHERE oi.id_order_item = p_id_order_item
       FOR UPDATE;

    IF v_id_order IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Позиция заказа не найдена';
    END IF;

    IF v_order_status = 'Отменён' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Нельзя принять поставку по отменённому заказу';
    END IF;

    IF v_order_status = 'Поставлен' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Заказ уже полностью поставлен';
    END IF;

    IF v_qty_received + p_qty > v_qty_ordered THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Принимаемое количество превышает остаток к поставке по позиции заказа';
    END IF;

    UPDATE order_items
       SET qty_received = qty_received + p_qty
     WHERE id_order_item = p_id_order_item;

    INSERT INTO stock_movements (
        doc_number, movement_type, movement_date, id_material,
        quantity, unit_price, id_order, id_department, id_request, id_user, notes
    ) VALUES (
        v_doc_number, 'Приход', NOW(), v_id_material,
        p_qty, v_unit_price, v_id_order, NULL, NULL, p_id_user,
        COALESCE(NULLIF(TRIM(p_notes), ''), 'Приёмка поставки по заказу')
    );

    SELECT COUNT(*)
      INTO v_unreceived_cnt
      FROM order_items
     WHERE id_order = v_id_order
       AND qty_received < qty_ordered;

    IF v_unreceived_cnt = 0 THEN
        UPDATE purchase_orders
           SET status = 'Поставлен'
         WHERE id_order = v_id_order;
    ELSE
        UPDATE purchase_orders
           SET status = 'Частично поставлен'
         WHERE id_order = v_id_order;
    END IF;

    COMMIT;
END //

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

    IF p_doc_number IS NULL OR TRIM(p_doc_number) = '' THEN
        SET v_doc_number = CONCAT('РН-', DATE_FORMAT(NOW(), '%Y%m%d-%H%i%s'));
    ELSE
        SET v_doc_number = TRIM(p_doc_number);
    END IF;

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

    IF v_id_request IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Позиция заявки не найдена';
    END IF;

    IF v_request_status IN ('Отклонена', 'Выполнена') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Нельзя выдать материалы по закрытой или отклонённой заявке';
    END IF;

    IF v_request_status = 'Новая' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Заявка должна быть предварительно согласована';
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

    UPDATE request_items
       SET qty_issued = qty_issued + p_qty
     WHERE id_request_item = p_id_request_item;

    SELECT COUNT(*)
      INTO v_unissued_cnt
      FROM request_items
     WHERE id_request = v_id_request
       AND qty_issued < qty_requested;

    IF v_unissued_cnt = 0 THEN
        UPDATE supply_requests
           SET status = 'Выполнена'
         WHERE id_request = v_id_request;
    END IF;

    COMMIT;
END //

CREATE PROCEDURE sp_set_primary_material_photo(
    IN p_id_photo INT
)
SQL SECURITY INVOKER
BEGIN
    DECLARE v_id_material INT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT id_material
      INTO v_id_material
      FROM material_photos
     WHERE id_photo = p_id_photo
       FOR UPDATE;

    IF v_id_material IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Фотография не найдена';
    END IF;

    UPDATE material_photos
       SET is_primary = CASE WHEN id_photo = p_id_photo THEN 1 ELSE 0 END
     WHERE id_material = v_id_material;

    COMMIT;
END //

DELIMITER ;

-- =============================================================================
-- 4. Представления (VIEW) для интерфейса, отчётов и графиков
-- =============================================================================

CREATE SQL SECURITY INVOKER VIEW v_materials_stock AS
SELECT
    m.id_material,
    m.sku,
    m.material_name,
    m.id_category,
    mc.category_name,
    m.unit,
    m.min_stock,
    m.current_stock,
    m.unit_price,
    ROUND(m.current_stock * m.unit_price, 2) AS stock_value,
    CASE WHEN m.current_stock <= m.min_stock THEN 1 ELSE 0 END AS is_deficit,
    GREATEST(m.min_stock - m.current_stock, 0.000) AS deficit_qty,
    m.description,
    (SELECT COUNT(*) FROM material_photos mp WHERE mp.id_material = m.id_material) AS photos_count,
    (SELECT mp.file_path
       FROM material_photos mp
      WHERE mp.id_material = m.id_material
      ORDER BY mp.is_primary DESC, mp.sort_order, mp.id_photo
      LIMIT 1) AS primary_photo_path
FROM materials m
INNER JOIN material_categories mc ON mc.id_category = m.id_category;

CREATE SQL SECURITY INVOKER VIEW v_purchase_orders_full AS
SELECT
    po.id_order,
    po.order_number,
    po.id_supplier,
    s.supplier_name,
    s.inn AS supplier_inn,
    po.id_user,
    u.full_name AS manager_name,
    po.order_date,
    po.expected_date,
    po.status,
    po.total_amount,
    COUNT(oi.id_order_item) AS items_count,
    COALESCE(SUM(oi.qty_ordered), 0.000) AS total_qty_ordered,
    COALESCE(SUM(oi.qty_received), 0.000) AS total_qty_received,
    CASE
        WHEN COALESCE(SUM(oi.qty_ordered), 0) = 0 THEN 0.00
        ELSE ROUND(COALESCE(SUM(oi.qty_received), 0) * 100.0 / SUM(oi.qty_ordered), 2)
    END AS delivery_percent,
    po.comment
FROM purchase_orders po
INNER JOIN suppliers s ON s.id_supplier = po.id_supplier
INNER JOIN users u ON u.id_user = po.id_user
LEFT JOIN order_items oi ON oi.id_order = po.id_order
GROUP BY
    po.id_order,
    po.order_number,
    po.id_supplier,
    s.supplier_name,
    s.inn,
    po.id_user,
    u.full_name,
    po.order_date,
    po.expected_date,
    po.status,
    po.total_amount,
    po.comment;

CREATE SQL SECURITY INVOKER VIEW v_supply_requests_full AS
SELECT
    sr.id_request,
    sr.request_number,
    sr.id_department,
    d.dept_name,
    sr.id_user,
    u.full_name AS author_name,
    sr.request_date,
    sr.needed_date,
    sr.status,
    COUNT(ri.id_request_item) AS items_count,
    COALESCE(SUM(ri.qty_requested), 0.000) AS total_qty_requested,
    COALESCE(SUM(ri.qty_issued), 0.000) AS total_qty_issued,
    CASE
        WHEN COALESCE(SUM(ri.qty_requested), 0) = 0 THEN 0.00
        ELSE ROUND(COALESCE(SUM(ri.qty_issued), 0) * 100.0 / SUM(ri.qty_requested), 2)
    END AS fulfillment_percent,
    sr.comment
FROM supply_requests sr
INNER JOIN departments d ON d.id_department = sr.id_department
INNER JOIN users u ON u.id_user = sr.id_user
LEFT JOIN request_items ri ON ri.id_request = sr.id_request
GROUP BY
    sr.id_request,
    sr.request_number,
    sr.id_department,
    d.dept_name,
    sr.id_user,
    u.full_name,
    sr.request_date,
    sr.needed_date,
    sr.status,
    sr.comment;

CREATE SQL SECURITY INVOKER VIEW v_stock_movements_full AS
SELECT
    sm.id_movement,
    sm.doc_number,
    sm.movement_type,
    sm.movement_date,
    sm.id_material,
    m.sku,
    m.material_name,
    mc.category_name,
    m.unit,
    sm.quantity,
    sm.unit_price,
    ROUND(sm.quantity * sm.unit_price, 2) AS line_amount,
    sm.id_order,
    po.order_number,
    s.supplier_name,
    sm.id_department,
    d.dept_name,
    sm.id_request,
    sr.request_number,
    COALESCE(s.supplier_name, d.dept_name, 'Складская операция') AS counterparty_name,
    sm.id_user,
    u.full_name AS user_name,
    sm.notes
FROM stock_movements sm
INNER JOIN materials m ON m.id_material = sm.id_material
INNER JOIN material_categories mc ON mc.id_category = m.id_category
INNER JOIN users u ON u.id_user = sm.id_user
LEFT JOIN purchase_orders po ON po.id_order = sm.id_order
LEFT JOIN suppliers s ON s.id_supplier = po.id_supplier
LEFT JOIN departments d ON d.id_department = sm.id_department
LEFT JOIN supply_requests sr ON sr.id_request = sm.id_request;

CREATE SQL SECURITY INVOKER VIEW v_report_supplier_procurement AS
SELECT
    s.id_supplier,
    s.supplier_name,
    s.inn,
    s.rating,
    COUNT(po.id_order) AS orders_count,
    SUM(CASE WHEN po.status = 'Поставлен' THEN 1 ELSE 0 END) AS completed_orders_count,
    COALESCE(SUM(po.total_amount), 0.00) AS total_procurement_amount,
    COALESCE(ROUND(AVG(po.total_amount), 2), 0.00) AS avg_order_amount,
    MAX(po.order_date) AS last_order_date
FROM suppliers s
LEFT JOIN purchase_orders po
    ON po.id_supplier = s.id_supplier
   AND po.status <> 'Отменён'
GROUP BY
    s.id_supplier,
    s.supplier_name,
    s.inn,
    s.rating;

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
GROUP BY
    DATE_FORMAT(po.order_date, '%Y-%m'),
    YEAR(po.order_date),
    MONTH(po.order_date);

CREATE SQL SECURITY INVOKER VIEW v_movement_invoice_lines AS
SELECT
    sm.id_movement,
    sm.doc_number,
    sm.movement_type,
    sm.movement_date,
    sm.id_material,
    m.sku,
    m.material_name,
    m.unit,
    sm.quantity,
    sm.unit_price,
    ROUND(sm.quantity * sm.unit_price, 2) AS line_amount,
    sm.id_order,
    po.order_number,
    po.order_date,
    s.supplier_name,
    s.inn AS supplier_inn,
    s.address AS supplier_address,
    s.phone AS supplier_phone,
    sm.id_department,
    d.dept_name,
    d.head_name AS dept_head_name,
    sm.id_request,
    sr.request_number,
    sr.request_date,
    sm.id_user,
    u.full_name AS user_name,
    sm.notes
FROM stock_movements sm
INNER JOIN materials m ON m.id_material = sm.id_material
INNER JOIN users u ON u.id_user = sm.id_user
LEFT JOIN purchase_orders po ON po.id_order = sm.id_order
LEFT JOIN suppliers s ON s.id_supplier = po.id_supplier
LEFT JOIN departments d ON d.id_department = sm.id_department
LEFT JOIN supply_requests sr ON sr.id_request = sm.id_request;
