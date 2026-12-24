-- =============================================================================
-- База данных: supply_department («Отдел снабжения»)
-- Целевая СУБД: MySQL 5.7 (InnoDB, utf8mb4, utf8mb4_unicode_ci)
-- =============================================================================

SET NAMES utf8mb4;

DROP DATABASE IF EXISTS supply_department;
CREATE DATABASE supply_department
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE supply_department;

-- 1. Роли пользователей (RBAC)
CREATE TABLE roles (
    id_role     INT          NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор роли',
    role_code   VARCHAR(30)  NOT NULL COMMENT 'Системный код роли (admin, manager, storekeeper)',
    role_name   VARCHAR(60)  NOT NULL COMMENT 'Наименование роли',
    description VARCHAR(255) NULL     COMMENT 'Описание полномочий роли',
    PRIMARY KEY (id_role),
    UNIQUE KEY uq_roles_code (role_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Роли пользователей системы';

-- 2. Пользователи системы
CREATE TABLE users (
    id_user       INT          NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор пользователя',
    login         VARCHAR(50)  NOT NULL COMMENT 'Логин для входа',
    password_hash VARCHAR(128) NOT NULL COMMENT 'SHA-256 хеш пароля',
    full_name     VARCHAR(120) NOT NULL COMMENT 'ФИО пользователя',
    id_role       INT          NOT NULL COMMENT 'Ссылка на роль',
    is_active     TINYINT(1)   NOT NULL DEFAULT 1 COMMENT 'Признак активности (1 - активен, 0 - заблокирован)',
    created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Дата и время создания учётной записи',
    PRIMARY KEY (id_user),
    UNIQUE KEY uq_users_login (login),
    KEY idx_users_role (id_role),
    CONSTRAINT fk_users_role FOREIGN KEY (id_role)
        REFERENCES roles (id_role) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Пользователи системы';

-- 3. Подразделения предприятия (заказчики ТМЦ)
CREATE TABLE departments (
    id_department  INT           NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор подразделения',
    dept_name      VARCHAR(100)  NOT NULL COMMENT 'Наименование подразделения',
    head_name      VARCHAR(120)  NOT NULL COMMENT 'ФИО руководителя подразделения',
    phone          VARCHAR(30)   NULL     COMMENT 'Контактный телефон',
    monthly_budget DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Месячный бюджет на снабжение, руб.',
    PRIMARY KEY (id_department),
    UNIQUE KEY uq_departments_name (dept_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Подразделения предприятия';

-- 4. Категории товарно-материальных ценностей (ТМЦ)
CREATE TABLE material_categories (
    id_category   INT          NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор категории',
    category_name VARCHAR(80)  NOT NULL COMMENT 'Наименование категории ТМЦ',
    description   VARCHAR(255) NULL     COMMENT 'Описание категории',
    PRIMARY KEY (id_category),
    UNIQUE KEY uq_categories_name (category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Категории ТМЦ';

-- 5. Номенклатура ТМЦ и текущие остатки на складе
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

-- 6. Поставщики
CREATE TABLE suppliers (
    id_supplier    INT          NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор поставщика',
    supplier_name  VARCHAR(150) NOT NULL COMMENT 'Наименование организации-поставщика',
    inn            VARCHAR(12)  NOT NULL COMMENT 'ИНН поставщика (10 или 12 цифр)',
    address        VARCHAR(200) NULL     COMMENT 'Юридический/фактический адрес',
    phone          VARCHAR(30)  NULL     COMMENT 'Телефон',
    email          VARCHAR(100) NULL     COMMENT 'Электронная почта',
    contact_person VARCHAR(120) NULL     COMMENT 'Контактное лицо',
    rating         DECIMAL(3,2) NOT NULL DEFAULT 5.00 COMMENT 'Рейтинг надёжности (1.00 - 5.00)',
    PRIMARY KEY (id_supplier),
    UNIQUE KEY uq_suppliers_name (supplier_name),
    UNIQUE KEY uq_suppliers_inn (inn)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Поставщики ТМЦ';

-- 7. Внутренние заявки подразделений на снабжение
CREATE TABLE supply_requests (
    id_request     INT          NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор заявки',
    request_number VARCHAR(30)  NOT NULL COMMENT 'Регистрационный номер заявки',
    id_department  INT          NOT NULL COMMENT 'Подразделение-заказчик',
    id_user        INT          NOT NULL COMMENT 'Пользователь, оформивший заявку',
    request_date   DATE         NOT NULL COMMENT 'Дата создания заявки',
    needed_date    DATE         NOT NULL COMMENT 'Требуемая дата поставки/выдачи',
    status         ENUM('Новая','Согласована','В закупке','Выполнена','Отклонена')
                                NOT NULL DEFAULT 'Новая' COMMENT 'Статус заявки',
    comment        VARCHAR(255) NULL     COMMENT 'Примечание к заявке',
    PRIMARY KEY (id_request),
    UNIQUE KEY uq_requests_number (request_number),
    KEY idx_sr_dept (id_department),
    KEY idx_sr_user (id_user),
    KEY idx_sr_date_status (request_date, status),
    CONSTRAINT fk_sr_department FOREIGN KEY (id_department)
        REFERENCES departments (id_department) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_sr_user FOREIGN KEY (id_user)
        REFERENCES users (id_user) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Внутренние заявки подразделений';

-- 8. Позиции заявки подразделения (связь M:N)
CREATE TABLE request_items (
    id_request_item INT           NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор позиции заявки',
    id_request      INT           NOT NULL COMMENT 'Ссылка на заявку',
    id_material     INT           NOT NULL COMMENT 'Ссылка на материал',
    qty_requested   DECIMAL(12,3) NOT NULL COMMENT 'Запрошенное количество',
    qty_issued      DECIMAL(12,3) NOT NULL DEFAULT 0.000 COMMENT 'Фактически выданное количество',
    PRIMARY KEY (id_request_item),
    UNIQUE KEY uq_request_material (id_request, id_material),
    KEY idx_ri_material (id_material),
    CONSTRAINT fk_ri_request FOREIGN KEY (id_request)
        REFERENCES supply_requests (id_request) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ri_material FOREIGN KEY (id_material)
        REFERENCES materials (id_material) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Позиции заявок подразделений';

-- 9. Заказы на закупку поставщикам
CREATE TABLE purchase_orders (
    id_order      INT           NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор заказа поставщику',
    order_number  VARCHAR(30)   NOT NULL COMMENT 'Номер заказа поставщику',
    id_supplier   INT           NOT NULL COMMENT 'Ссылка на поставщика',
    id_user       INT           NOT NULL COMMENT 'Ответственный менеджер',
    order_date    DATE          NOT NULL COMMENT 'Дата оформления заказа',
    expected_date DATE          NOT NULL COMMENT 'Плановая дата поставки',
    status        ENUM('Черновик','Отправлен','Частично поставлен','Поставлен','Отменён')
                                NOT NULL DEFAULT 'Черновик' COMMENT 'Статус заказа',
    total_amount  DECIMAL(14,2) NOT NULL DEFAULT 0.00 COMMENT 'Общая сумма заказа, руб.',
    comment       VARCHAR(255)  NULL     COMMENT 'Примечание к заказу',
    PRIMARY KEY (id_order),
    UNIQUE KEY uq_orders_number (order_number),
    KEY idx_po_supplier (id_supplier),
    KEY idx_po_user (id_user),
    KEY idx_po_date_status (order_date, status),
    CONSTRAINT fk_po_supplier FOREIGN KEY (id_supplier)
        REFERENCES suppliers (id_supplier) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_po_user FOREIGN KEY (id_user)
        REFERENCES users (id_user) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Заказы на закупку поставщикам';

-- 10. Позиции заказа поставщику (связь M:N)
CREATE TABLE order_items (
    id_order_item INT           NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор позиции заказа',
    id_order      INT           NOT NULL COMMENT 'Ссылка на заказ поставщику',
    id_material   INT           NOT NULL COMMENT 'Ссылка на материал',
    qty_ordered   DECIMAL(12,3) NOT NULL COMMENT 'Заказанное количество',
    qty_received  DECIMAL(12,3) NOT NULL DEFAULT 0.000 COMMENT 'Принятое на склад количество',
    unit_price    DECIMAL(12,2) NOT NULL COMMENT 'Закупочная цена за единицу, руб.',
    PRIMARY KEY (id_order_item),
    UNIQUE KEY uq_order_material (id_order, id_material),
    KEY idx_oi_material (id_material),
    CONSTRAINT fk_oi_order FOREIGN KEY (id_order)
        REFERENCES purchase_orders (id_order) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_oi_material FOREIGN KEY (id_material)
        REFERENCES materials (id_material) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Позиции заказов поставщикам';

-- 11. Журнал движения ТМЦ на складе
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
    KEY idx_sm_order (id_order),
    KEY idx_sm_department (id_department),
    KEY idx_sm_request (id_request),
    KEY idx_sm_user (id_user),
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

-- 12. Галерея фотографий ТМЦ (файлы — во внешнем каталоге MaterialPhotos рядом с exe; в БД — относительные пути и метаданные)
CREATE TABLE material_photos (
    id_photo      INT          NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор фотографии',
    id_material   INT          NOT NULL COMMENT 'Ссылка на материал',
    file_path     VARCHAR(255) NOT NULL COMMENT 'Относительный путь к файлу внутри каталога хранилища фото',
    original_name VARCHAR(255) NULL     COMMENT 'Исходное имя загруженного файла',
    mime_type     VARCHAR(50)  NOT NULL COMMENT 'MIME-тип (image/jpeg, image/png)',
    file_size     INT          NOT NULL DEFAULT 0 COMMENT 'Размер сохранённого файла, байт',
    width_px      INT          NULL     COMMENT 'Ширина, px',
    height_px     INT          NULL     COMMENT 'Высота, px',
    caption       VARCHAR(150) NULL     COMMENT 'Подпись к фото',
    sort_order    INT          NOT NULL DEFAULT 0 COMMENT 'Порядок в галерее',
    is_primary    TINYINT(1)   NOT NULL DEFAULT 0 COMMENT 'Главное фото (обложка карточки)',
    uploaded_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Дата и время загрузки',
    id_user       INT          NULL     COMMENT 'Пользователь, загрузивший фото',
    PRIMARY KEY (id_photo),
    UNIQUE KEY uq_material_photos_path (file_path),
    KEY idx_mp_material_order (id_material, sort_order),
    KEY idx_mp_user (id_user),
    CONSTRAINT fk_mp_material FOREIGN KEY (id_material)
        REFERENCES materials (id_material) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_mp_user FOREIGN KEY (id_user)
        REFERENCES users (id_user) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Галерея фотографий ТМЦ (метаданные и относительные пути)';
