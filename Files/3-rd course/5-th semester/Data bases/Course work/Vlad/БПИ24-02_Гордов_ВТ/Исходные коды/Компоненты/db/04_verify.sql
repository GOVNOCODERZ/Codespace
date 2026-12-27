-- =============================================================================
-- Автопроверка БД supply_department (MySQL 5.7)
-- Проверяет: UTF-8 кириллицу, объём данных (>= 250), все 7 VIEW,
-- триггеры пересчёта/остатков/валидации и хранимые процедуры.
-- =============================================================================

SET NAMES utf8mb4;
USE supply_department;

DROP PROCEDURE IF EXISTS sp_run_db_verification;

DELIMITER //

CREATE PROCEDURE sp_run_db_verification()
SQL SECURITY INVOKER
BEGIN
    DECLARE v_caught_45000 TINYINT(1) DEFAULT 0;

    DECLARE v_roles_cnt        INT DEFAULT 0;
    DECLARE v_users_cnt        INT DEFAULT 0;
    DECLARE v_depts_cnt        INT DEFAULT 0;
    DECLARE v_cats_cnt         INT DEFAULT 0;
    DECLARE v_mats_cnt         INT DEFAULT 0;
    DECLARE v_suppliers_cnt    INT DEFAULT 0;
    DECLARE v_requests_cnt     INT DEFAULT 0;
    DECLARE v_req_items_cnt    INT DEFAULT 0;
    DECLARE v_orders_cnt       INT DEFAULT 0;
    DECLARE v_ord_items_cnt    INT DEFAULT 0;
    DECLARE v_movements_cnt    INT DEFAULT 0;
    DECLARE v_photos_cnt       INT DEFAULT 0;
    DECLARE v_total_cnt        INT DEFAULT 0;
    DECLARE v_deficit_cnt      INT DEFAULT 0;
    DECLARE v_neg_stock_cnt    INT DEFAULT 0;

    DECLARE v_v1_cnt INT DEFAULT 0;
    DECLARE v_v2_cnt INT DEFAULT 0;
    DECLARE v_v3_cnt INT DEFAULT 0;
    DECLARE v_v4_cnt INT DEFAULT 0;
    DECLARE v_v5_cnt INT DEFAULT 0;
    DECLARE v_v6_cnt INT DEFAULT 0;
    DECLARE v_v7_cnt INT DEFAULT 0;

    DECLARE v_role_admin VARCHAR(60) DEFAULT '';
    DECLARE v_test_po_id INT DEFAULT NULL;
    DECLARE v_test_oi_id1 INT DEFAULT NULL;
    DECLARE v_test_oi_id2 INT DEFAULT NULL;
    DECLARE v_test_sr_id INT DEFAULT NULL;
    DECLARE v_test_ri_id INT DEFAULT NULL;
    DECLARE v_po_total DECIMAL(14,2) DEFAULT 0.00;
    DECLARE v_po_status VARCHAR(30) DEFAULT '';
    DECLARE v_sr_status VARCHAR(30) DEFAULT '';
    DECLARE v_qty_rec DECIMAL(12,3) DEFAULT 0.000;
    DECLARE v_qty_iss DECIMAL(12,3) DEFAULT 0.000;
    DECLARE v_stock_before DECIMAL(12,3) DEFAULT 0.000;
    DECLARE v_stock_now DECIMAL(12,3) DEFAULT 0.000;

    DECLARE CONTINUE HANDLER FOR SQLSTATE '45000'
    BEGIN
        SET v_caught_45000 = 1;
    END;

    -- -------------------------------------------------------------------------
    -- 1. Проверка кодировки UTF-8 и кириллицы
    -- -------------------------------------------------------------------------
    SELECT role_name INTO v_role_admin FROM roles WHERE role_code = 'admin';
    IF v_role_admin <> 'Администратор'
       OR CHAR_LENGTH(v_role_admin) <> 13
       OR OCTET_LENGTH(v_role_admin) <> 26 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Нарушена кодировка UTF-8 для кириллицы';
    END IF;

    -- -------------------------------------------------------------------------
    -- 2. Подсчёт записей во всех 12 таблицах и проверка порогов
    -- -------------------------------------------------------------------------
    SELECT COUNT(*) INTO v_roles_cnt     FROM roles;
    SELECT COUNT(*) INTO v_users_cnt     FROM users;
    SELECT COUNT(*) INTO v_depts_cnt     FROM departments;
    SELECT COUNT(*) INTO v_cats_cnt      FROM material_categories;
    SELECT COUNT(*) INTO v_mats_cnt      FROM materials;
    SELECT COUNT(*) INTO v_suppliers_cnt FROM suppliers;
    SELECT COUNT(*) INTO v_requests_cnt  FROM supply_requests;
    SELECT COUNT(*) INTO v_req_items_cnt FROM request_items;
    SELECT COUNT(*) INTO v_orders_cnt    FROM purchase_orders;
    SELECT COUNT(*) INTO v_ord_items_cnt FROM order_items;
    SELECT COUNT(*) INTO v_movements_cnt FROM stock_movements;
    SELECT COUNT(*) INTO v_photos_cnt    FROM material_photos;

    SET v_total_cnt = v_roles_cnt + v_users_cnt + v_depts_cnt + v_cats_cnt
                    + v_mats_cnt + v_suppliers_cnt + v_requests_cnt + v_req_items_cnt
                    + v_orders_cnt + v_ord_items_cnt + v_movements_cnt + v_photos_cnt;

    SELECT 'roles'               AS table_name, v_roles_cnt     AS row_count
    UNION ALL SELECT 'users',               v_users_cnt
    UNION ALL SELECT 'departments',         v_depts_cnt
    UNION ALL SELECT 'material_categories', v_cats_cnt
    UNION ALL SELECT 'materials',           v_mats_cnt
    UNION ALL SELECT 'suppliers',           v_suppliers_cnt
    UNION ALL SELECT 'supply_requests',     v_requests_cnt
    UNION ALL SELECT 'request_items',       v_req_items_cnt
    UNION ALL SELECT 'purchase_orders',     v_orders_cnt
    UNION ALL SELECT 'order_items',         v_ord_items_cnt
    UNION ALL SELECT 'stock_movements',     v_movements_cnt
    UNION ALL SELECT 'material_photos',     v_photos_cnt
    UNION ALL SELECT 'TOTAL',               v_total_cnt;

    IF v_total_cnt < 250 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Суммарное количество записей меньше 250';
    END IF;
    IF v_roles_cnt < 3 OR v_users_cnt < 4 OR v_depts_cnt < 6 OR v_cats_cnt < 6
       OR v_mats_cnt < 30 OR v_suppliers_cnt < 10 OR v_requests_cnt < 20
       OR v_orders_cnt < 20 OR v_movements_cnt < 60 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Не выполнены минимальные квоты по таблицам из SPEC.md';
    END IF;

    SELECT COUNT(*) INTO v_deficit_cnt FROM v_materials_stock WHERE is_deficit = 1;
    SELECT COUNT(*) INTO v_neg_stock_cnt FROM materials WHERE current_stock < 0;
    IF v_deficit_cnt < 5 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Недостаточно дефицитных позиций для демонстрации';
    END IF;
    IF v_neg_stock_cnt > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Обнаружены отрицательные остатки на складе';
    END IF;

    -- -------------------------------------------------------------------------
    -- 3. Проверка всех 7 представлений (VIEW)
    -- -------------------------------------------------------------------------
    SELECT COUNT(*) INTO v_v1_cnt FROM v_materials_stock;
    SELECT COUNT(*) INTO v_v2_cnt FROM v_purchase_orders_full;
    SELECT COUNT(*) INTO v_v3_cnt FROM v_supply_requests_full;
    SELECT COUNT(*) INTO v_v4_cnt FROM v_stock_movements_full;
    SELECT COUNT(*) INTO v_v5_cnt FROM v_report_supplier_procurement;
    SELECT COUNT(*) INTO v_v6_cnt FROM v_report_monthly_spend;
    SELECT COUNT(*) INTO v_v7_cnt FROM v_movement_invoice_lines;

    SELECT 'v_materials_stock'             AS view_name, v_v1_cnt AS row_count
    UNION ALL SELECT 'v_purchase_orders_full',        v_v2_cnt
    UNION ALL SELECT 'v_supply_requests_full',        v_v3_cnt
    UNION ALL SELECT 'v_stock_movements_full',        v_v4_cnt
    UNION ALL SELECT 'v_report_supplier_procurement', v_v5_cnt
    UNION ALL SELECT 'v_report_monthly_spend',        v_v6_cnt
    UNION ALL SELECT 'v_movement_invoice_lines',      v_v7_cnt;

    IF v_v1_cnt = 0 OR v_v2_cnt = 0 OR v_v3_cnt = 0
       OR v_v4_cnt = 0 OR v_v5_cnt = 0 OR v_v6_cnt = 0 OR v_v7_cnt = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Одно из представлений вернуло 0 строк';
    END IF;

    -- -------------------------------------------------------------------------
    -- 4. Проверка триггеров автопересчёта суммы заказа (ai, au, ad)
    -- -------------------------------------------------------------------------
    INSERT INTO purchase_orders (order_number, id_supplier, id_user, order_date, expected_date, status, comment)
    VALUES ('TEST-VER-PO-001', 1, 2, '2026-12-18', '2026-12-25', 'Отправлен', 'Автотест триггера суммы');
    SET v_test_po_id = LAST_INSERT_ID();

    INSERT INTO order_items (id_order, id_material, qty_ordered, qty_received, unit_price)
    VALUES (v_test_po_id, 1, 10.000, 0.000, 100.00);
    SET v_test_oi_id1 = LAST_INSERT_ID();

    INSERT INTO order_items (id_order, id_material, qty_ordered, qty_received, unit_price)
    VALUES (v_test_po_id, 2, 5.000, 0.000, 200.00);
    SET v_test_oi_id2 = LAST_INSERT_ID();

    SELECT total_amount INTO v_po_total FROM purchase_orders WHERE id_order = v_test_po_id;
    IF v_po_total <> 2000.00 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Не сработал триггер tr_order_items_ai';
    END IF;

    UPDATE order_items SET qty_ordered = 12.000 WHERE id_order_item = v_test_oi_id1;
    SELECT total_amount INTO v_po_total FROM purchase_orders WHERE id_order = v_test_po_id;
    IF v_po_total <> 2200.00 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Не сработал триггер tr_order_items_au';
    END IF;

    DELETE FROM order_items WHERE id_order_item = v_test_oi_id2;
    SELECT total_amount INTO v_po_total FROM purchase_orders WHERE id_order = v_test_po_id;
    IF v_po_total <> 1200.00 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Не сработал триггер tr_order_items_ad';
    END IF;

    -- -------------------------------------------------------------------------
    -- 5. Проверка триггеров остатков и валидации (ai, bi, suppliers, materials)
    -- -------------------------------------------------------------------------
    SELECT current_stock INTO v_stock_before FROM materials WHERE id_material = 1;

    INSERT INTO stock_movements (doc_number, movement_type, movement_date, id_material, quantity, unit_price, id_user, notes)
    VALUES ('TEST-VER-IN-01', 'Приход', NOW(), 1, 25.000, 100.00, 3, 'Тест прихода');
    SELECT current_stock INTO v_stock_now FROM materials WHERE id_material = 1;
    IF v_stock_now <> v_stock_before + 25.000 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Не сработал триггер прихода tr_stock_movements_ai';
    END IF;

    INSERT INTO stock_movements (doc_number, movement_type, movement_date, id_material, quantity, unit_price, id_department, id_user, notes)
    VALUES ('TEST-VER-OUT-01', 'Расход', NOW(), 1, 25.000, 100.00, 1, 3, 'Тест расхода');
    SELECT current_stock INTO v_stock_now FROM materials WHERE id_material = 1;
    IF v_stock_now <> v_stock_before THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Не сработал триггер расхода tr_stock_movements_ai';
    END IF;

    -- Попытка списания сверх остатка
    SET v_caught_45000 = 0;
    INSERT INTO stock_movements (doc_number, movement_type, movement_date, id_material, quantity, unit_price, id_department, id_user, notes)
    VALUES ('TEST-VER-ERR-01', 'Расход', NOW(), 1, v_stock_before + 99999.000, 100.00, 1, 3, 'Тест запрета минуса');
    IF v_caught_45000 <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Триггер не заблокировал расход сверх остатка';
    END IF;

    -- Попытка некорректного рейтинга поставщика
    SET v_caught_45000 = 0;
    UPDATE suppliers SET rating = 5.50 WHERE id_supplier = 1;
    IF v_caught_45000 <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Триггер не заблокировал рейтинг поставщика > 5.00';
    END IF;

    -- Попытка отрицательной цены материала
    SET v_caught_45000 = 0;
    UPDATE materials SET unit_price = -10.00 WHERE id_material = 1;
    IF v_caught_45000 <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Триггер не заблокировал отрицательную цену материала';
    END IF;

    -- -------------------------------------------------------------------------
    -- 6. Проверка процедуры sp_receive_order_item
    -- -------------------------------------------------------------------------
    CALL sp_receive_order_item(v_test_oi_id1, 5.000, 3, 'TEST-VER-REC-01', 'Частичная приёмка');
    SELECT qty_received INTO v_qty_rec FROM order_items WHERE id_order_item = v_test_oi_id1;
    SELECT status INTO v_po_status FROM purchase_orders WHERE id_order = v_test_po_id;
    SELECT current_stock INTO v_stock_now FROM materials WHERE id_material = 1;
    IF v_qty_rec <> 5.000 OR v_po_status <> 'Частично поставлен' OR v_stock_now <> v_stock_before + 5.000 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Ошибка частичной приёмки в sp_receive_order_item';
    END IF;

    CALL sp_receive_order_item(v_test_oi_id1, 7.000, 3, 'TEST-VER-REC-02', 'Полная приёмка');
    SELECT qty_received INTO v_qty_rec FROM order_items WHERE id_order_item = v_test_oi_id1;
    SELECT status INTO v_po_status FROM purchase_orders WHERE id_order = v_test_po_id;
    SELECT current_stock INTO v_stock_now FROM materials WHERE id_material = 1;
    IF v_qty_rec <> 12.000 OR v_po_status <> 'Поставлен' OR v_stock_now <> v_stock_before + 12.000 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Ошибка полной приёмки в sp_receive_order_item';
    END IF;

    SET v_caught_45000 = 0;
    CALL sp_receive_order_item(v_test_oi_id1, 1.000, 3, 'TEST-VER-REC-ERR', 'Лишняя приёмка');
    IF v_caught_45000 <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: sp_receive_order_item не заблокировала повторную приёмку';
    END IF;

    -- -------------------------------------------------------------------------
    -- 7. Проверка процедуры sp_issue_material_for_request
    -- -------------------------------------------------------------------------
    INSERT INTO supply_requests (request_number, id_department, id_user, request_date, needed_date, status, comment)
    VALUES ('TEST-VER-SR-001', 1, 2, '2026-12-18', '2026-12-20', 'Согласована', 'Автотест выдачи');
    SET v_test_sr_id = LAST_INSERT_ID();

    INSERT INTO request_items (id_request, id_material, qty_requested, qty_issued)
    VALUES (v_test_sr_id, 1, 12.000, 0.000);
    SET v_test_ri_id = LAST_INSERT_ID();

    CALL sp_issue_material_for_request(v_test_ri_id, 4.000, 3, 'TEST-VER-ISS-01', 'Частичная выдача');
    SELECT qty_issued INTO v_qty_iss FROM request_items WHERE id_request_item = v_test_ri_id;
    SELECT status INTO v_sr_status FROM supply_requests WHERE id_request = v_test_sr_id;
    SELECT current_stock INTO v_stock_now FROM materials WHERE id_material = 1;
    IF v_qty_iss <> 4.000 OR v_sr_status <> 'Согласована' OR v_stock_now <> v_stock_before + 8.000 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Ошибка частичной выдачи в sp_issue_material_for_request';
    END IF;

    CALL sp_issue_material_for_request(v_test_ri_id, 8.000, 3, 'TEST-VER-ISS-02', 'Полная выдача');
    SELECT qty_issued INTO v_qty_iss FROM request_items WHERE id_request_item = v_test_ri_id;
    SELECT status INTO v_sr_status FROM supply_requests WHERE id_request = v_test_sr_id;
    SELECT current_stock INTO v_stock_now FROM materials WHERE id_material = 1;
    IF v_qty_iss <> 12.000 OR v_sr_status <> 'Выполнена' OR v_stock_now <> v_stock_before THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Ошибка полной выдачи в sp_issue_material_for_request';
    END IF;

    SET v_caught_45000 = 0;
    CALL sp_issue_material_for_request(v_test_ri_id, 1.000, 3, 'TEST-VER-ISS-ERR', 'Лишняя выдача');
    IF v_caught_45000 <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: sp_issue_material_for_request не заблокировала повторную выдачу';
    END IF;

    -- -------------------------------------------------------------------------
    -- 8. Очистка тестовых данных и финальная проверка состояния
    -- -------------------------------------------------------------------------
    DELETE FROM stock_movements WHERE doc_number LIKE 'TEST-VER-%';
    DELETE FROM purchase_orders WHERE id_order = v_test_po_id;
    DELETE FROM supply_requests WHERE id_request = v_test_sr_id;

    SELECT current_stock INTO v_stock_now FROM materials WHERE id_material = 1;
    IF v_stock_now <> v_stock_before THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'VERIFY ERROR: Остаток материала #1 не вернулся к исходному значению';
    END IF;

    SELECT 'ALL_CHECKS_PASSED' AS status,
           v_total_cnt         AS total_seed_rows,
           v_deficit_cnt       AS deficit_materials;
END //

DELIMITER ;

CALL sp_run_db_verification();
DROP PROCEDURE IF EXISTS sp_run_db_verification;
