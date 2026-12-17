--
-- Скрипт создания и наполнения базы данных «Справочник по стрелковому оружию»
-- Целевая СУБД: MariaDB 10.4.32 / MySQL (dbForge Studio for MySQL)
-- Кодировка: utf8mb4
--

/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
SET NAMES 'utf8mb4';

CREATE DATABASE IF NOT EXISTS weapons_handbook
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;

USE weapons_handbook;

--
-- Удаление существующих представлений, процедур, триггеров и таблиц
--
DROP VIEW IF EXISTS view_report_manufacturers;
DROP VIEW IF EXISTS view_chart_by_decade;
DROP VIEW IF EXISTS view_chart_by_country;
DROP VIEW IF EXISTS view_chart_by_type;
DROP VIEW IF EXISTS view_users_roles;
DROP VIEW IF EXISTS view_weapon_operators;
DROP VIEW IF EXISTS view_weapon_modifications;
DROP VIEW IF EXISTS view_manufacturers;
DROP VIEW IF EXISTS view_weapons_catalog;

DROP PROCEDURE IF EXISTS sp_get_weapons_summary_by_type;
DROP PROCEDURE IF EXISTS sp_authenticate_user;

DROP TRIGGER IF EXISTS tr_users_before_delete;
DROP TRIGGER IF EXISTS tr_weapon_operators_before_insert;
DROP TRIGGER IF EXISTS tr_modifications_before_insert;
DROP TRIGGER IF EXISTS tr_weapons_before_update;
DROP TRIGGER IF EXISTS tr_weapons_before_insert;

DROP TABLE IF EXISTS weapon_operators;
DROP TABLE IF EXISTS modifications;
DROP TABLE IF EXISTS weapons;
DROP TABLE IF EXISTS manufacturers;
DROP TABLE IF EXISTS weapon_types;
DROP TABLE IF EXISTS countries;
DROP TABLE IF EXISTS calibers;
DROP TABLE IF EXISTS action_types;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS roles;

--
-- 1. Таблица типов стрелкового оружия (`weapon_types`)
--
CREATE TABLE weapon_types (
  IDwt int(11) NOT NULL AUTO_INCREMENT COMMENT 'Код типа оружия',
  wtName varchar(80) NOT NULL COMMENT 'Наименование типа оружия',
  wtDescription varchar(255) DEFAULT NULL COMMENT 'Краткое описание категории',
  PRIMARY KEY (IDwt)
)
ENGINE = INNODB,
AUTO_INCREMENT = 1,
CHARACTER SET utf8mb4,
COLLATE utf8mb4_general_ci,
COMMENT = 'Справочник типов стрелкового оружия',
ROW_FORMAT = DYNAMIC;

ALTER TABLE weapon_types
ADD UNIQUE INDEX UK_weapon_types_wtName (wtName);

--
-- 2. Таблица стран (`countries`)
--
CREATE TABLE countries (
  IDcountry int(11) NOT NULL AUTO_INCREMENT COMMENT 'Код страны',
  cName varchar(80) NOT NULL COMMENT 'Название страны',
  cCode varchar(3) NOT NULL COMMENT 'Трёхбуквенный код страны (ISO 3166-1 alpha-3)',
  PRIMARY KEY (IDcountry)
)
ENGINE = INNODB,
AUTO_INCREMENT = 1,
CHARACTER SET utf8mb4,
COLLATE utf8mb4_general_ci,
COMMENT = 'Справочник стран производства и эксплуатации',
ROW_FORMAT = DYNAMIC;

ALTER TABLE countries
ADD UNIQUE INDEX UK_countries_cName (cName);

ALTER TABLE countries
ADD UNIQUE INDEX UK_countries_cCode (cCode);

--
-- 3. Таблица производителей и КБ (`manufacturers`)
--
CREATE TABLE manufacturers (
  IDmfg int(11) NOT NULL AUTO_INCREMENT COMMENT 'Код производителя',
  mName varchar(100) NOT NULL COMMENT 'Название производителя или КБ',
  IDcountry int(11) NOT NULL COMMENT 'Код страны происхождения',
  mFoundedYear smallint(6) DEFAULT NULL COMMENT 'Год основания',
  mWebsite varchar(120) DEFAULT NULL COMMENT 'Официальный сайт',
  mDescription varchar(255) DEFAULT NULL COMMENT 'Краткая справка о предприятии',
  PRIMARY KEY (IDmfg)
)
ENGINE = INNODB,
AUTO_INCREMENT = 1,
CHARACTER SET utf8mb4,
COLLATE utf8mb4_general_ci,
COMMENT = 'Справочник производителей стрелкового оружия',
ROW_FORMAT = DYNAMIC;

ALTER TABLE manufacturers
ADD UNIQUE INDEX UK_manufacturers_mName (mName);

ALTER TABLE manufacturers
ADD INDEX IDX_manufacturers_IDcountry (IDcountry);

ALTER TABLE manufacturers
ADD CONSTRAINT FK_manufacturers_IDcountry FOREIGN KEY (IDcountry)
REFERENCES countries (IDcountry) ON DELETE RESTRICT;

--
-- 4. Таблица калибров и боеприпасов (`calibers`)
--
CREATE TABLE calibers (
  IDcaliber int(11) NOT NULL AUTO_INCREMENT COMMENT 'Код калибра',
  calName varchar(60) NOT NULL COMMENT 'Обозначение патрона / калибра',
  calBulletDia decimal(5, 2) NOT NULL COMMENT 'Диаметр пули, мм',
  calCaseLen decimal(5, 2) NOT NULL COMMENT 'Длина гильзы, мм',
  calMuzzleEnergy int(11) NOT NULL COMMENT 'Средняя дульная энергия, Дж',
  calCategory varchar(40) NOT NULL COMMENT 'Класс боеприпаса',
  PRIMARY KEY (IDcaliber)
)
ENGINE = INNODB,
AUTO_INCREMENT = 1,
CHARACTER SET utf8mb4,
COLLATE utf8mb4_general_ci,
COMMENT = 'Справочник калибров и применяемых боеприпасов',
ROW_FORMAT = DYNAMIC;

ALTER TABLE calibers
ADD UNIQUE INDEX UK_calibers_calName (calName);

--
-- 5. Таблица принципов работы автоматики (`action_types`)
--
CREATE TABLE action_types (
  IDaction int(11) NOT NULL AUTO_INCREMENT COMMENT 'Код принципа работы',
  aName varchar(90) NOT NULL COMMENT 'Наименование принципа работы автоматики',
  aDescription varchar(255) DEFAULT NULL COMMENT 'Описание схемы работы механизмов',
  PRIMARY KEY (IDaction)
)
ENGINE = INNODB,
AUTO_INCREMENT = 1,
CHARACTER SET utf8mb4,
COLLATE utf8mb4_general_ci,
COMMENT = 'Справочник принципов работы автоматики и перезарядки',
ROW_FORMAT = DYNAMIC;

ALTER TABLE action_types
ADD UNIQUE INDEX UK_action_types_aName (aName);

--
-- 6. Основная таблица образцов оружия (`weapons`)
--
CREATE TABLE weapons (
  IDweapon int(11) NOT NULL AUTO_INCREMENT COMMENT 'Код образца оружия',
  wName varchar(100) NOT NULL COMMENT 'Наименование образца',
  wIndex varchar(40) DEFAULT NULL COMMENT 'Индекс ГРАУ / армейское обозначение',
  IDwt int(11) NOT NULL COMMENT 'Код типа оружия',
  IDmfg int(11) NOT NULL COMMENT 'Код производителя',
  IDcaliber int(11) NOT NULL COMMENT 'Код основного калибра',
  IDaction int(11) NOT NULL COMMENT 'Код принципа работы автоматики',
  wYear smallint(6) NOT NULL COMMENT 'Год разработки или принятия на вооружение',
  wWeightKg decimal(6, 2) NOT NULL COMMENT 'Масса без патронов, кг',
  wLengthMm int(11) NOT NULL COMMENT 'Общая длина, мм',
  wBarrelMm int(11) NOT NULL COMMENT 'Длина ствола, мм',
  wRangeM int(11) NOT NULL COMMENT 'Прицельная дальность стрельбы, м',
  wFireRate int(11) NOT NULL DEFAULT 0 COMMENT 'Темп стрельбы, выстр/мин',
  wMagCapacity int(11) NOT NULL DEFAULT 0 COMMENT 'Ёмкость магазина / ленты, патронов',
  wInService tinyint(1) NOT NULL DEFAULT 1 COMMENT 'Статус эксплуатации (1 - на вооружении, 0 - снято)',
  wDescription text DEFAULT NULL COMMENT 'Подробное описание и особенности конструкции',
  wPhoto longblob DEFAULT NULL COMMENT 'Изображение образца оружия',
  PRIMARY KEY (IDweapon)
)
ENGINE = INNODB,
AUTO_INCREMENT = 1,
CHARACTER SET utf8mb4,
COLLATE utf8mb4_general_ci,
COMMENT = 'Основной каталог образцов стрелкового оружия',
ROW_FORMAT = DYNAMIC;

ALTER TABLE weapons
ADD UNIQUE INDEX UK_weapons_wName (wName);

ALTER TABLE weapons
ADD INDEX IDX_weapons_type_name (IDwt, wName);

ALTER TABLE weapons
ADD INDEX IDX_weapons_year (wYear);

ALTER TABLE weapons
ADD INDEX IDX_weapons_caliber (IDcaliber);

ALTER TABLE weapons
ADD CONSTRAINT FK_weapons_IDwt FOREIGN KEY (IDwt)
REFERENCES weapon_types (IDwt) ON DELETE RESTRICT;

ALTER TABLE weapons
ADD CONSTRAINT FK_weapons_IDmfg FOREIGN KEY (IDmfg)
REFERENCES manufacturers (IDmfg) ON DELETE RESTRICT;

ALTER TABLE weapons
ADD CONSTRAINT FK_weapons_IDcaliber FOREIGN KEY (IDcaliber)
REFERENCES calibers (IDcaliber) ON DELETE RESTRICT;

ALTER TABLE weapons
ADD CONSTRAINT FK_weapons_IDaction FOREIGN KEY (IDaction)
REFERENCES action_types (IDaction) ON DELETE RESTRICT;

--
-- 7. Таблица модификаций образцов оружия (`modifications`)
--
CREATE TABLE modifications (
  IDmod int(11) NOT NULL AUTO_INCREMENT COMMENT 'Код модификации',
  IDweapon int(11) NOT NULL COMMENT 'Код базового образца оружия',
  modName varchar(100) NOT NULL COMMENT 'Наименование модификации',
  modYear smallint(6) NOT NULL COMMENT 'Год создания модификации',
  modChanges varchar(255) NOT NULL COMMENT 'Основные конструктивные отличия',
  PRIMARY KEY (IDmod)
)
ENGINE = INNODB,
AUTO_INCREMENT = 1,
CHARACTER SET utf8mb4,
COLLATE utf8mb4_general_ci,
COMMENT = 'Модификации образцов стрелкового оружия',
ROW_FORMAT = DYNAMIC;

ALTER TABLE modifications
ADD UNIQUE INDEX UK_modifications_weapon_name (IDweapon, modName);

ALTER TABLE modifications
ADD CONSTRAINT FK_modifications_IDweapon FOREIGN KEY (IDweapon)
REFERENCES weapons (IDweapon) ON DELETE CASCADE;

--
-- 8. Таблица стран-эксплуатантов (`weapon_operators`, связь M:N)
--
CREATE TABLE weapon_operators (
  IDweapon int(11) NOT NULL COMMENT 'Код образца оружия',
  IDcountry int(11) NOT NULL COMMENT 'Код страны-эксплуатанта',
  opStartYear smallint(6) NOT NULL COMMENT 'Год принятия на вооружение',
  opEndYear smallint(6) DEFAULT NULL COMMENT 'Год снятия с вооружения (NULL - эксплуатируется)',
  opStatus varchar(40) NOT NULL DEFAULT 'На вооружении' COMMENT 'Текущий статус эксплуатации',
  PRIMARY KEY (IDweapon, IDcountry)
)
ENGINE = INNODB,
CHARACTER SET utf8mb4,
COLLATE utf8mb4_general_ci,
COMMENT = 'Страны-эксплуатанты образцов оружия',
ROW_FORMAT = DYNAMIC;

ALTER TABLE weapon_operators
ADD INDEX IDX_weapon_operators_IDcountry (IDcountry);

ALTER TABLE weapon_operators
ADD CONSTRAINT FK_weapon_operators_IDweapon FOREIGN KEY (IDweapon)
REFERENCES weapons (IDweapon) ON DELETE CASCADE;

ALTER TABLE weapon_operators
ADD CONSTRAINT FK_weapon_operators_IDcountry FOREIGN KEY (IDcountry)
REFERENCES countries (IDcountry) ON DELETE RESTRICT;

--
-- 9. Таблица ролей пользователей (`roles`)
--
CREATE TABLE roles (
  IDrole int(11) NOT NULL AUTO_INCREMENT COMMENT 'Код роли',
  rCode varchar(30) NOT NULL COMMENT 'Системный код роли (guest, editor, admin)',
  rName varchar(60) NOT NULL COMMENT 'Отображаемое наименование роли',
  rDescription varchar(255) DEFAULT NULL COMMENT 'Описание прав доступа роли',
  PRIMARY KEY (IDrole)
)
ENGINE = INNODB,
AUTO_INCREMENT = 1,
CHARACTER SET utf8mb4,
COLLATE utf8mb4_general_ci,
COMMENT = 'Роли пользователей для реализации групповой политики',
ROW_FORMAT = DYNAMIC;

ALTER TABLE roles
ADD UNIQUE INDEX UK_roles_rCode (rCode);

ALTER TABLE roles
ADD UNIQUE INDEX UK_roles_rName (rName);

--
-- 10. Таблица учётных записей пользователей (`users`)
--
CREATE TABLE users (
  IDuser int(11) NOT NULL AUTO_INCREMENT COMMENT 'Код пользователя',
  uLogin varchar(50) NOT NULL COMMENT 'Логин пользователя',
  uPasswordHash varchar(64) NOT NULL COMMENT 'SHA-256 хеш пароля',
  uFullName varchar(100) NOT NULL COMMENT 'ФИО пользователя',
  IDrole int(11) NOT NULL COMMENT 'Код назначенной роли',
  uIsActive tinyint(1) NOT NULL DEFAULT 1 COMMENT 'Признак активности учётной записи (1 - активна, 0 - заблокирована)',
  uCreatedAt datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Дата и время создания учётной записи',
  PRIMARY KEY (IDuser)
)
ENGINE = INNODB,
AUTO_INCREMENT = 1,
CHARACTER SET utf8mb4,
COLLATE utf8mb4_general_ci,
COMMENT = 'Учётные записи пользователей информационной системы',
ROW_FORMAT = DYNAMIC;

ALTER TABLE users
ADD UNIQUE INDEX UK_users_uLogin (uLogin);

ALTER TABLE users
ADD INDEX IDX_users_IDrole (IDrole);

ALTER TABLE users
ADD CONSTRAINT FK_users_IDrole FOREIGN KEY (IDrole)
REFERENCES roles (IDrole) ON DELETE RESTRICT;

--
-- Представления (`VIEW`) для работы приложения, отчётов и графиков
--

CREATE VIEW view_weapons_catalog AS
SELECT
  w.IDweapon AS IDweapon,
  w.wName AS wName,
  w.wIndex AS wIndex,
  w.IDwt AS IDwt,
  wt.wtName AS wtName,
  w.IDmfg AS IDmfg,
  m.mName AS mName,
  m.IDcountry AS IDcountry,
  c.cName AS cName,
  w.IDcaliber AS IDcaliber,
  cal.calName AS calName,
  cal.calCategory AS calCategory,
  w.IDaction AS IDaction,
  a.aName AS aName,
  w.wYear AS wYear,
  w.wWeightKg AS wWeightKg,
  w.wLengthMm AS wLengthMm,
  w.wBarrelMm AS wBarrelMm,
  w.wRangeM AS wRangeM,
  w.wFireRate AS wFireRate,
  w.wMagCapacity AS wMagCapacity,
  w.wInService AS wInService,
  IF(w.wInService = 1, 'На вооружении', 'Снято с вооружения') AS wServiceText,
  w.wDescription AS wDescription,
  w.wPhoto AS wPhoto
FROM weapons w
  JOIN weapon_types wt ON w.IDwt = wt.IDwt
  JOIN manufacturers m ON w.IDmfg = m.IDmfg
  JOIN countries c ON m.IDcountry = c.IDcountry
  JOIN calibers cal ON w.IDcaliber = cal.IDcaliber
  JOIN action_types a ON w.IDaction = a.IDaction;

CREATE VIEW view_manufacturers AS
SELECT
  m.IDmfg AS IDmfg,
  m.mName AS mName,
  m.IDcountry AS IDcountry,
  c.cName AS cName,
  m.mFoundedYear AS mFoundedYear,
  m.mWebsite AS mWebsite,
  m.mDescription AS mDescription
FROM manufacturers m
  JOIN countries c ON m.IDcountry = c.IDcountry;

CREATE VIEW view_weapon_modifications AS
SELECT
  md.IDmod AS IDmod,
  md.IDweapon AS IDweapon,
  w.wName AS wName,
  w.wYear AS baseYear,
  md.modName AS modName,
  md.modYear AS modYear,
  md.modChanges AS modChanges
FROM modifications md
  JOIN weapons w ON md.IDweapon = w.IDweapon;

CREATE VIEW view_weapon_operators AS
SELECT
  wo.IDweapon AS IDweapon,
  w.wName AS wName,
  wo.IDcountry AS IDcountry,
  c.cName AS cName,
  c.cCode AS cCode,
  wo.opStartYear AS opStartYear,
  wo.opEndYear AS opEndYear,
  wo.opStatus AS opStatus
FROM weapon_operators wo
  JOIN weapons w ON wo.IDweapon = w.IDweapon
  JOIN countries c ON wo.IDcountry = c.IDcountry;

CREATE VIEW view_users_roles AS
SELECT
  u.IDuser AS IDuser,
  u.uLogin AS uLogin,
  u.uFullName AS uFullName,
  u.IDrole AS IDrole,
  r.rCode AS rCode,
  r.rName AS rName,
  u.uIsActive AS uIsActive,
  u.uCreatedAt AS uCreatedAt
FROM users u
  JOIN roles r ON u.IDrole = r.IDrole;

CREATE VIEW view_chart_by_type AS
SELECT
  wt.IDwt AS IDwt,
  wt.wtName AS wtName,
  COUNT(w.IDweapon) AS weaponCount,
  ROUND(AVG(w.wRangeM), 1) AS avgRangeM,
  ROUND(AVG(w.wWeightKg), 2) AS avgWeightKg
FROM weapon_types wt
  LEFT JOIN weapons w ON wt.IDwt = w.IDwt
GROUP BY wt.IDwt, wt.wtName;

CREATE VIEW view_chart_by_country AS
SELECT
  c.IDcountry AS IDcountry,
  c.cName AS cName,
  COUNT(w.IDweapon) AS weaponCount
FROM countries c
  JOIN manufacturers m ON c.IDcountry = m.IDcountry
  JOIN weapons w ON m.IDmfg = w.IDmfg
GROUP BY c.IDcountry, c.cName
ORDER BY weaponCount DESC;

CREATE VIEW view_chart_by_decade AS
SELECT
  CONCAT(FLOOR(w.wYear / 10) * 10, '-е') AS decadeLabel,
  FLOOR(w.wYear / 10) * 10 AS decadeStart,
  COUNT(w.IDweapon) AS weaponCount
FROM weapons w
GROUP BY FLOOR(w.wYear / 10) * 10
ORDER BY decadeStart ASC;

CREATE VIEW view_report_manufacturers AS
SELECT
  m.IDmfg AS IDmfg,
  m.mName AS mName,
  c.cName AS cName,
  m.mFoundedYear AS mFoundedYear,
  COUNT(w.IDweapon) AS weaponCount,
  ROUND(AVG(w.wWeightKg), 2) AS avgWeightKg,
  ROUND(AVG(w.wRangeM), 0) AS avgRangeM,
  MIN(w.wYear) AS minYear,
  MAX(w.wYear) AS maxYear
FROM manufacturers m
  JOIN countries c ON m.IDcountry = c.IDcountry
  LEFT JOIN weapons w ON m.IDmfg = w.IDmfg
GROUP BY m.IDmfg, m.mName, c.cName, m.mFoundedYear;

--
-- Наполнение таблиц тестовыми и справочными данными
--

INSERT INTO weapon_types (IDwt, wtName, wtDescription) VALUES
(1, 'Пистолеты', 'Короткоствольное индивидуальное стрелковое оружие для ближнего боя'),
(2, 'Пистолеты-пулемёты', 'Автоматическое оружие под пистолетный патрон'),
(3, 'Автоматы (штурмовые винтовки)', 'Индивидуальное автоматическое оружие под промежуточный патрон'),
(4, 'Снайперские винтовки', 'Высокоточное оружие для поражения удалённых и важных целей'),
(5, 'Пулемёты', 'Групповое или индивидуальное автоматическое оружие огневой поддержки'),
(6, 'Дробовики', 'Гладкоствольное оружие для ближнего боя и специальных задач'),
(7, 'Винтовки и карабины', 'Магазинные и самозарядные винтовки под винтовочный патрон');

INSERT INTO countries (IDcountry, cName, cCode) VALUES
(1, 'Россия / СССР', 'RUS'),
(2, 'США', 'USA'),
(3, 'Германия', 'DEU'),
(4, 'Бельгия', 'BEL'),
(5, 'Австрия', 'AUT'),
(6, 'Израиль', 'ISR'),
(7, 'Швейцария', 'CHE'),
(8, 'Великобритания', 'GBR'),
(9, 'Италия', 'ITA'),
(10, 'Чехия', 'CZE'),
(11, 'Китай', 'CHN'),
(12, 'Франция', 'FRA');

INSERT INTO manufacturers (IDmfg, mName, IDcountry, mFoundedYear, mWebsite, mDescription) VALUES
(1, 'Концерн «Калашников» (Ижмаш)', 1, 1807, 'https://kalashnikovgroup.ru', 'Крупнейший российский разработчик и производитель боевого автоматического и снайперского оружия'),
(2, 'ТОЗ (Тульский оружейный завод)', 1, 1712, 'https://tulatoz.ru', 'Старейшее российское оружейное предприятие в Туле'),
(3, 'ЦНИИТОЧМАШ', 1, 1944, 'https://tsniitochmash.ru', 'Центральный научно-исследовательский институт точного машиностроения, разработчик специального оружия'),
(4, 'Colt''s Manufacturing Company', 2, 1855, 'https://www.colt.com', 'Американский производитель огнестрельного оружия, известный пистолетами M1911 и винтовками серии AR'),
(5, 'Heckler & Koch', 3, 1949, 'https://www.heckler-koch.com', 'Немецкая оружейная компания, производитель семейств MP5, G36 и HK416'),
(6, 'FN Herstal', 4, 1889, 'https://fnherstal.com', 'Бельгийский производитель стрелкового оружия для армий стран мира'),
(7, 'Glock GmbH', 5, 1963, 'https://eu.glock.com', 'Австрийская компания, создатель полимерных пистолетов Glock'),
(8, 'SIG Sauer', 7, 1853, 'https://www.sigsauer.com', 'Швейцарско-немецко-американский производитель пистолетов и штурмовых винтовок'),
(9, 'Beretta', 9, 1526, 'https://www.beretta.com', 'Старейшая действующая оружейная компания Италии и мира'),
(10, 'IWI (Israel Weapon Industries)', 6, 1933, 'https://iwi.net', 'Израильский разработчик стрелкового оружия (Uzi, Tavor, Negev)'),
(11, 'Accuracy International', 8, 1978, 'https://www.accuracyinternational.com', 'Британский производитель высокоточных снайперских винтовок'),
(12, 'Česká zbrojovka (CZ)', 10, 1936, 'https://www.czub.cz', 'Крупнейший чешский производитель пистолетов, пистолетов-пулемётов и винтовок'),
(13, 'Mossberg', 2, 1919, 'https://www.mossberg.com', 'Американский производитель гладкоствольных помповых дробовиков и винтовок'),
(14, 'Norinco', 11, 1980, 'https://www.norinco.com', 'Китайская государственная корпорация оборонной промышленности');

INSERT INTO calibers (IDcaliber, calName, calBulletDia, calCaseLen, calMuzzleEnergy, calCategory) VALUES
(1, '9×18 мм ПМ', 9.25, 18.10, 300, 'Пистолетный'),
(2, '9×19 мм Parabellum', 9.01, 19.15, 520, 'Пистолетный'),
(3, '.45 ACP (11.43×23 мм)', 11.48, 22.81, 550, 'Пистолетный'),
(4, '5.45×39 мм', 5.62, 39.82, 1380, 'Промежуточный'),
(5, '7.62×39 мм', 7.92, 38.70, 2100, 'Промежуточный'),
(6, '5.56×45 мм NATO', 5.70, 44.70, 1750, 'Промежуточный'),
(7, '7.62×51 мм NATO', 7.82, 51.18, 3400, 'Винтовочный'),
(8, '7.62×54 мм R', 7.92, 53.72, 3600, 'Винтовочный'),
(9, '.338 Lapua Magnum', 8.58, 69.20, 6600, 'Крупнокалиберный снайперский'),
(10, '12.7×108 мм', 12.98, 108.00, 17500, 'Крупнокалиберный'),
(11, '.50 BMG (12.7×99 мм)', 12.98, 99.30, 18000, 'Крупнокалиберный'),
(12, '9×39 мм', 9.25, 39.00, 700, 'Специальный дозвуковой'),
(13, '12 калибр (18.5×70 мм)', 18.50, 70.00, 3200, 'Гладкоствольный'),
(14, '5.7×28 мм', 5.70, 28.90, 540, 'Малокалиберный бронебойный');

INSERT INTO action_types (IDaction, aName, aDescription) VALUES
(1, 'Свободный затвор', 'Запирание канала ствола осуществляется массой затвора и усилием возвратной пружины'),
(2, 'Короткий ход ствола', 'Сцеплённые ствол и затвор откатываются вместе на короткое расстояние, после чего происходит расцепление'),
(3, 'Отвод пороховых газов (длинный ход поршня)', 'Газовый поршень жёстко связан с затворной рамой и проходит с ней весь путь назад'),
(4, 'Отвод пороховых газов (короткий ход поршня)', 'Газовый поршень имеет собственный короткий ход и передаёт импульс затворной раме'),
(5, 'Прямой отвод газов в затворную раму', 'Пороховые газы по газоотводной трубке воздействуют непосредственно на затворную раму'),
(6, 'Продольно-скользящий затвор', 'Ручное перезаряжание путём поворота и продольного перемещения затвора'),
(7, 'Помповая перезарядка (ручная)', 'Ручное перезаряжание за счёт продольного перемещения подвижного цевья');

INSERT INTO weapons (
  IDweapon, wName, wIndex, IDwt, IDmfg, IDcaliber, IDaction,
  wYear, wWeightKg, wLengthMm, wBarrelMm, wRangeM, wFireRate, wMagCapacity,
  wInService, wDescription, wPhoto
) VALUES
(1, 'Пистолет Макарова (ПМ)', '56-А-125', 1, 1, 1, 1, 1951, 0.73, 161, 93, 50, 30, 8, 1, 'Легендарный советский самозарядный пистолет конструкции Н.Ф. Макарова, отличающийся высокой надёжностью и простотой конструкции.', NULL),
(2, 'Автоматический пистолет Стечкина (АПС)', '56-А-126', 1, 2, 1, 1, 1951, 1.02, 225, 140, 200, 700, 20, 1, 'Советский автоматический пистолет с возможностью ведения одиночного и непрерывного огня, комплектуется кобурой-прикладом.', NULL),
(3, 'Пистолет Ярыгина «Грач» (ПЯ)', '6П35', 1, 1, 2, 2, 2003, 0.95, 198, 112, 50, 40, 18, 1, 'Основной армейский пистолет ВС РФ калибра 9×19 мм со стальной рамкой и двухрядным магазином повышенной ёмкости.', NULL),
(4, 'Glock 17', 'G17', 1, 7, 2, 2, 1982, 0.62, 204, 114, 50, 45, 17, 1, 'Австрийский пистолет с полимерной рамкой и ударниковым УСМ Safe Action, получивший широчайшее распространение в армиях и полиции мира.', NULL),
(5, 'Beretta 92FS', 'M9', 1, 9, 2, 2, 1975, 0.95, 217, 125, 50, 40, 15, 1, 'Итальянский самозарядный пистолет с открытым сверху затвором и запиранием качающейся личинкой; стоял на вооружении армии США под индексом M9.', NULL),
(6, 'Colt M1911A1', 'M1911A1', 1, 4, 3, 2, 1911, 1.10, 216, 127, 50, 35, 7, 1, 'Классический американский самозарядный пистолет Джона Браунинга под патрон .45 ACP, находившийся на основном вооружении США более 70 лет.', NULL),
(7, 'CZ 75', 'CZ 75B', 1, 12, 2, 2, 1975, 1.00, 206, 120, 50, 40, 16, 1, 'Чехословацкий цельностальной пистолет с внутренними направляющими затвора и высокой эргономикой рукояти.', NULL),
(8, 'ППШ-41', '56-А-134', 2, 2, 1, 1, 1941, 3.63, 843, 269, 200, 900, 71, 0, 'Массовый советский пистолет-пулемёт Великой Отечественной войны с высоким темпом стрельбы и барабанным или секторным магазином.', NULL),
(9, 'ПП-19-01 «Витязь»', '6П53-01', 2, 1, 2, 1, 2004, 2.90, 705, 237, 200, 750, 30, 1, 'Российский пистолет-пулемёт, созданный на базе автомата АКС-74У под патрон 9×19 мм со свободным затвором.', NULL),
(10, 'Heckler & Koch MP5', 'MP5A3', 2, 5, 2, 1, 1966, 2.88, 680, 225, 200, 800, 30, 1, 'Немецкий пистолет-пулемёт с полусвободным затвором с роликовым замедлением, стандартное оружие антитеррористических подразделений.', NULL),
(11, 'Uzi', 'UZI SMG', 2, 10, 2, 1, 1954, 3.50, 650, 260, 200, 600, 32, 1, 'Израильский компактный пистолет-пулемёт с расположением магазина в пистолетной рукоятке и набегающим на ствол затвором.', NULL),
(12, 'FN P90', 'P90', 2, 6, 14, 1, 1990, 2.60, 505, 263, 200, 900, 50, 1, 'Бельгийский пистолет-пулемёт класса PDW в компоновке булл-пап с верхним прозрачным магазином на 50 патронов 5.7×28 мм.', NULL),
(13, 'АК-47', '56-А-212', 3, 1, 5, 3, 1949, 4.30, 870, 415, 800, 600, 30, 0, 'Базовый автомат Калашникова обр. 1949 года под патрон 7.62×39 мм, положивший начало самому массовому семейству стрелкового оружия.', NULL),
(14, 'АК-74', '6П20', 3, 1, 4, 3, 1974, 3.30, 940, 415, 1000, 600, 30, 1, 'Советский автомат калибра 5.45×39 мм с эффективным дульным тормозом-компенсатором и высокой кучностью автоматического огня.', NULL),
(15, 'АК-12', '6П70', 3, 1, 4, 3, 2018, 3.50, 940, 415, 1000, 650, 30, 1, 'Современный российский автомат комплекса экипировки «Ратник» с вывешенным цевьём, планками Пикатинни и телескопическим прикладом.', NULL),
(16, 'АС «Вал»', '6П30', 3, 3, 12, 3, 1987, 2.50, 875, 200, 400, 900, 20, 1, 'Бесшумный специальный автомат с интегрированным глушителем и дозвуковым бронебойным патроном 9×39 мм.', NULL),
(17, 'M16A2', 'M16A2', 3, 4, 6, 5, 1982, 3.77, 1006, 508, 550, 800, 30, 1, 'Американская штурмовая винтовка с отсечкой очереди по 3 выстрела, усиленным стволом и прямым газоотводом.', NULL),
(18, 'M4A1', 'M4A1', 3, 4, 6, 5, 1994, 2.88, 838, 368, 500, 850, 30, 1, 'Укороченный карабин на базе AR-15 с возможностью непрерывного огня и телескопическим прикладом.', NULL),
(19, 'Heckler & Koch HK416', 'HK416D', 3, 5, 6, 4, 2004, 3.49, 850, 368, 500, 850, 30, 1, 'Немецкая штурмовая винтовка на платформе AR-15, оснащённая газовым поршнем с коротким ходом для повышенной надёжности.', NULL),
(20, 'FN SCAR-L', 'Mk 16 Mod 0', 3, 6, 6, 4, 2004, 3.29, 850, 355, 500, 625, 30, 1, 'Модульная бельгийская штурмовая винтовка со сменными стволами и монолитной верхней частью ствольной коробки.', NULL),
(21, 'SIG SG 550', 'Stgw 90', 3, 8, 6, 3, 1990, 4.10, 998, 528, 400, 700, 20, 1, 'Швейцарская штурмовая винтовка высокой точности боя с длинным ходом газового поршня и складным прикладом.', NULL),
(22, 'FAMAS F1', 'FAMAS F1', 3, 5, 6, 1, 1978, 3.61, 757, 488, 300, 1000, 25, 0, 'Французская штурмовая винтовка в компоновке булл-пап с полусвободным затвором и рычажным замедлением.', NULL),
(23, 'QBZ-95', 'Type 95', 3, 14, 6, 4, 1995, 3.25, 745, 463, 400, 650, 30, 1, 'Китайский автомат компоновки булл-пап с широким применением ударопрочных полимеров.', NULL),
(24, 'СВД (Снайперская винтовка Драгунова)', '6В1', 4, 1, 8, 4, 1963, 4.30, 1225, 620, 1300, 30, 10, 1, 'Самозарядная снайперская винтовка, предназначенная для увеличения дальности эффективного огня мотострелкового отделения.', NULL),
(25, 'ВСС «Винторез»', '6П29', 4, 3, 12, 3, 1987, 2.60, 894, 200, 400, 800, 10, 1, 'Винтовка снайперская специальная с интегрированным глушителем для скрытного поражения защищённых целей.', NULL),
(26, 'СВ-98', '6В10', 4, 1, 8, 6, 1998, 5.80, 1200, 650, 1000, 15, 10, 1, 'Российская магазинная снайперская винтовка с продольно-скользящим затвором и вывешенным тяжёлым стволом.', NULL),
(27, 'Accuracy International AWM', 'L115A3', 4, 11, 9, 6, 1996, 6.90, 1230, 686, 1500, 10, 5, 1, 'Британская арктическая снайперская винтовка с ручным перезаряжанием под дальнобойный патрон .338 Lapua Magnum.', NULL),
(28, 'Barrett M82A1', 'M107', 4, 4, 11, 2, 1989, 14.00, 1450, 737, 1800, 20, 10, 1, 'Крупнокалиберная самозарядная антиматериальная снайперская винтовка калибра .50 BMG с коротким ходом ствола.', NULL),
(29, 'ПКМ (Пулемёт Калашникова модернизированный)', '6П6М', 5, 1, 8, 3, 1969, 7.50, 1192, 605, 1500, 650, 100, 1, 'Облегчённый единый пулемёт с ленточным питанием под патрон 7.62×54 мм R, отличающийся исключительной живучестью.', NULL),
(30, 'РПК-74', '6П18', 5, 1, 4, 3, 1974, 5.00, 1060, 590, 1000, 600, 45, 1, 'Ручной пулемёт Калашникова калибра 5.45×39 мм с удлиненным утяжелённым стволом и встроенными сошками.', NULL),
(31, 'FN Minimi (M249 SAW)', 'M249', 5, 6, 6, 3, 1982, 7.50, 1040, 465, 1000, 800, 200, 1, 'Бельгийский ручной пулемёт, способный использовать как патронные ленты, так и стандартные магазины STANAG.', NULL),
(32, 'Сайга-12К', '18.5 КС-К', 6, 1, 13, 3, 1997, 3.60, 910, 430, 100, 200, 8, 1, 'Самозарядное гладкоствольное ружьё 12 калибра на базе коробки автомата Калашникова с коробчатым магазином.', NULL),
(33, 'Mossberg 500', 'M500', 6, 13, 13, 7, 1961, 3.40, 1040, 470, 75, 40, 6, 1, 'Американский помповый дробовик с алюминиевой ствольной коробкой и двухсторонним предохранителем.', NULL),
(34, 'Benelli M4 Super 90', 'M1014', 6, 9, 13, 4, 1998, 3.82, 1010, 470, 100, 220, 7, 1, 'Итальянское тактическое полуавтоматическое ружьё с запатентованной системой автоматики ARGO с двумя газовыми поршнями.', NULL),
(35, 'Винтовка Мосина обр. 1891/30 г.', '56-В-222', 7, 2, 8, 6, 1891, 4.00, 1232, 730, 1200, 15, 5, 0, 'Русская трёхлинейная магазинная винтовка с продольно-скользящим поворотным затвором, прошедшая ряд мировых войн.', NULL);

INSERT INTO modifications (IDmod, IDweapon, modName, modYear, modChanges) VALUES
(1, 1, 'ПММ (модернизированный)', 1994, 'Увеличенная ёмкость магазина до 12 патронов и усиленный патрон 9×18 ПММ'),
(2, 4, 'Glock 19', 1988, 'Укороченные ствол (102 мм) и рукоятка под магазин на 15 патронов для скрытого ношения'),
(3, 4, 'Glock 17 Gen5', 2017, 'Отсутствие подпальцевых выемок, двусторонняя затворная задержка и ствол Marksman'),
(4, 5, 'Beretta 92X Performance', 2019, 'Стальная рамка Vertec, спортивный УСМ и улучшенные прицельные приспособления'),
(5, 6, 'Colt M45A1 CQBP', 2012, 'Планка Пикатинни под стволом, покрытие Cerakote и возвратная пружина двойного действия'),
(6, 10, 'MP5SD', 1974, 'Интегрированный глушитель и перфорированный ствол для снижения скорости пули до дозвуковой'),
(7, 10, 'MP5K', 1976, 'Сверхкомпактный вариант без приклада с передней вертикальной рукояткой'),
(8, 13, 'АКМ (Модернизированный)', 1959, 'Штампованная ствольная коробка, скошенный компенсатор и снижение массы на 1 кг'),
(9, 13, 'АКМС', 1959, 'Вариант АКМ со складным вниз-вперёд металлическим прикладом для ВДВ'),
(10, 14, 'АК-74М', 1991, 'Универсальный вариант со складным пластиковым прикладом и боковой планкой «ласточкин хвост»'),
(11, 14, 'АКС-74У', 1979, 'Укороченный вариант со стволом 206.5 мм и рамочным прикладом для экипажей техники'),
(12, 15, 'АК-12 обр. 2023 г.', 2023, 'Упрощённый двусторонний предохранитель, несъёмный ДТК и обновлённый диоптрический прицел'),
(13, 15, 'АК-15', 2018, 'Вариант платформы АК-12 под более мощный промежуточный патрон 7.62×39 мм'),
(14, 16, 'АСМ «Вал» (6П30М)', 2018, 'Повышенный ресурс ствола, планка Пикатинни на крышке коробки и прозрачные магазины'),
(15, 17, 'M16A4', 1997, 'Съёмная ручка для переноски на планке Пикатинни и цевьё с четырьмя направляющими'),
(16, 18, 'M4A1 SOPMOD Block II', 2005, 'Удлинённое вывешенное цевьё RIS II и широкий набор тактических оптических модулей'),
(17, 19, 'HK416 A5', 2013, 'Регулируемый газовый блок без инструмента и полностью двусторонние органы управления'),
(18, 20, 'FN SCAR-H (Mk 17)', 2005, 'Модификация под более мощный винтовочный патрон 7.62×51 мм NATO'),
(19, 24, 'СВДС', 1995, 'Десантный вариант со складным металлическим прикладом и укороченным до 565 мм стволом'),
(20, 24, 'СВДМ', 2016, 'Утолщённый ствол, съёмные сошки и планка Пикатинни на жёсткой крышке коробки'),
(21, 25, 'ВССМ «Винторез-М»', 2018, 'Новый регулируемый приклад, планка Пикатинни и увеличенный ресурс ствола'),
(22, 26, 'СВ-98М', 2013, 'Алюминиевая ложа со складным прикладом и интегрированной направляющей для оптики'),
(23, 29, 'ПКП «Печенег»', 2001, 'Несъёмный ствол с принудительным воздушным охлаждением и повышенным ресурсом'),
(24, 33, 'Mossberg 590A1', 1990, 'Армейская версия с утолщённым стволом и металлической скобой спускового крючка'),
(25, 35, 'Карабин Мосина обр. 1944 г.', 1944, 'Укороченный ствол (517 мм) и несъёмный откидной игольчатый штык');

INSERT INTO weapon_operators (IDweapon, IDcountry, opStartYear, opEndYear, opStatus) VALUES
(1, 1, 1951, NULL, 'На вооружении'),
(1, 10, 1955, 1995, 'Снято с вооружения'),
(1, 11, 1959, NULL, 'На вооружении'),
(2, 1, 1951, NULL, 'На вооружении'),
(3, 1, 2003, NULL, 'На вооружении'),
(4, 5, 1982, NULL, 'На вооружении'),
(4, 2, 1990, NULL, 'На вооружении'),
(4, 8, 2013, NULL, 'На вооружении'),
(4, 12, 2020, NULL, 'На вооружении'),
(5, 9, 1978, NULL, 'На вооружении'),
(5, 2, 1985, 2017, 'Снято с вооружения'),
(5, 12, 1989, 2020, 'Снято с вооружения'),
(6, 2, 1911, 1985, 'Снято с вооружения'),
(7, 10, 1975, NULL, 'На вооружении'),
(8, 1, 1941, 1955, 'Снято с вооружения'),
(9, 1, 2005, NULL, 'На вооружении'),
(10, 3, 1966, NULL, 'На вооружении'),
(10, 2, 1980, NULL, 'На вооружении'),
(10, 8, 1978, NULL, 'На вооружении'),
(11, 6, 1954, 2003, 'Снято с вооружения'),
(11, 3, 1959, 1990, 'Снято с вооружения'),
(12, 4, 1991, NULL, 'На вооружении'),
(12, 12, 1995, NULL, 'На вооружении'),
(13, 1, 1949, 1978, 'Снято с вооружения'),
(13, 11, 1956, 1995, 'Снято с вооружения'),
(14, 1, 1974, NULL, 'На вооружении'),
(15, 1, 2018, NULL, 'На вооружении'),
(16, 1, 1987, NULL, 'На вооружении'),
(17, 2, 1983, 2015, 'Снято с вооружения'),
(18, 2, 1994, NULL, 'На вооружении'),
(18, 6, 2001, NULL, 'На вооружении'),
(19, 3, 2008, NULL, 'На вооружении'),
(19, 12, 2017, NULL, 'На вооружении'),
(19, 2, 2007, NULL, 'На вооружении'),
(20, 4, 2007, NULL, 'На вооружении'),
(20, 2, 2009, NULL, 'На вооружении'),
(21, 7, 1990, NULL, 'На вооружении'),
(22, 12, 1979, 2024, 'Снято с вооружения'),
(23, 11, 1997, NULL, 'На вооружении'),
(24, 1, 1963, NULL, 'На вооружении'),
(25, 1, 1987, NULL, 'На вооружении'),
(26, 1, 2003, NULL, 'На вооружении'),
(27, 8, 2008, NULL, 'На вооружении'),
(28, 2, 1990, NULL, 'На вооружении'),
(29, 1, 1969, NULL, 'На вооружении'),
(30, 1, 1974, NULL, 'На вооружении'),
(31, 4, 1982, NULL, 'На вооружении'),
(31, 2, 1984, NULL, 'На вооружении'),
(32, 1, 2006, NULL, 'На вооружении'),
(33, 2, 1979, NULL, 'На вооружении'),
(34, 9, 1999, NULL, 'На вооружении'),
(34, 2, 1999, NULL, 'На вооружении'),
(35, 1, 1891, 1960, 'Снято с вооружения');

INSERT INTO roles (IDrole, rCode, rName, rDescription) VALUES
(1, 'guest', 'Гость', 'Просмотр каталога, поиск, фильтрация, сравнение образцов, просмотр графиков и отчётов'),
(2, 'editor', 'Редактор', 'Права гостя, а также добавление, редактирование и удаление образцов оружия, модификаций и эксплуатантов'),
(3, 'admin', 'Администратор', 'Полный доступ: все права редактора, ведение справочников и управление учётными записями пользователей');

INSERT INTO users (IDuser, uLogin, uPasswordHash, uFullName, IDrole, uIsActive, uCreatedAt) VALUES
(1, 'admin', SHA2('admin123', 256), 'Администратор системы', 3, 1, '2026-09-10 10:00:00'),
(2, 'editor', SHA2('editor123', 256), 'Редактор каталога', 2, 1, '2026-09-10 10:05:00'),
(3, 'expert', SHA2('expert123', 256), 'Эксперт-оружейник', 2, 1, '2026-09-15 14:20:00'),
(4, 'guest', SHA2('guest123', 256), 'Гостевой пользователь', 1, 1, '2026-09-10 10:10:00');

--
-- Триггеры и хранимые процедуры (реализация бизнес-правил на стороне СУБД)
--

DELIMITER $$

CREATE TRIGGER tr_weapons_before_insert
BEFORE INSERT ON weapons
FOR EACH ROW
BEGIN
  SET NEW.wName = TRIM(NEW.wName);
  IF NEW.wName = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Наименование образца оружия не может быть пустым.';
  END IF;
  IF NEW.wYear < 1850 OR NEW.wYear > 2030 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Год разработки должен находиться в диапазоне от 1850 до 2030.';
  END IF;
  IF NEW.wWeightKg <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Масса образца должна быть строго больше 0 кг.';
  END IF;
  IF NEW.wLengthMm <= 0 OR NEW.wBarrelMm <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Общая длина и длина ствола должны быть положительными.';
  END IF;
  IF NEW.wBarrelMm >= NEW.wLengthMm THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Длина ствола не может превышать или равняться общей длине оружия.';
  END IF;
  IF NEW.wRangeM <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Прицельная дальность должна быть больше 0 м.';
  END IF;
  IF NEW.wFireRate < 0 OR NEW.wMagCapacity < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Темп стрельбы и ёмкость магазина не могут быть отрицательными.';
  END IF;
END
$$

CREATE TRIGGER tr_weapons_before_update
BEFORE UPDATE ON weapons
FOR EACH ROW
BEGIN
  SET NEW.wName = TRIM(NEW.wName);
  IF NEW.wName = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Наименование образца оружия не может быть пустым.';
  END IF;
  IF NEW.wYear < 1850 OR NEW.wYear > 2030 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Год разработки должен находиться в диапазоне от 1850 до 2030.';
  END IF;
  IF NEW.wWeightKg <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Масса образца должна быть строго больше 0 кг.';
  END IF;
  IF NEW.wLengthMm <= 0 OR NEW.wBarrelMm <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Общая длина и длина ствола должны быть положительными.';
  END IF;
  IF NEW.wBarrelMm >= NEW.wLengthMm THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Длина ствола не может превышать или равняться общей длине оружия.';
  END IF;
  IF NEW.wRangeM <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Прицельная дальность должна быть больше 0 м.';
  END IF;
  IF NEW.wFireRate < 0 OR NEW.wMagCapacity < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Темп стрельбы и ёмкость магазина не могут быть отрицательными.';
  END IF;
END
$$

CREATE TRIGGER tr_modifications_before_insert
BEFORE INSERT ON modifications
FOR EACH ROW
BEGIN
  DECLARE vBaseYear SMALLINT;
  SELECT wYear INTO vBaseYear FROM weapons WHERE IDweapon = NEW.IDweapon;
  IF vBaseYear IS NOT NULL AND NEW.modYear < vBaseYear THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Год создания модификации не может быть меньше года базового образца.';
  END IF;
END
$$

CREATE TRIGGER tr_weapon_operators_before_insert
BEFORE INSERT ON weapon_operators
FOR EACH ROW
BEGIN
  DECLARE vBaseYear SMALLINT;
  SELECT wYear INTO vBaseYear FROM weapons WHERE IDweapon = NEW.IDweapon;
  IF vBaseYear IS NOT NULL AND NEW.opStartYear < vBaseYear THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Год принятия на вооружение не может быть меньше года создания образца.';
  END IF;
  IF NEW.opEndYear IS NOT NULL AND NEW.opEndYear < NEW.opStartYear THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Год снятия с вооружения не может быть меньше года принятия.';
  END IF;
  IF NEW.opEndYear IS NOT NULL THEN
    SET NEW.opStatus = 'Снято с вооружения';
  END IF;
END
$$

CREATE TRIGGER tr_users_before_delete
BEFORE DELETE ON users
FOR EACH ROW
BEGIN
  DECLARE vAdminCount INT DEFAULT 0;
  DECLARE vTargetCode VARCHAR(30) DEFAULT '';

  SELECT rCode INTO vTargetCode FROM roles WHERE IDrole = OLD.IDrole;
  IF vTargetCode = 'admin' THEN
    SELECT COUNT(*) INTO vAdminCount
    FROM users u
    JOIN roles r ON u.IDrole = r.IDrole
    WHERE r.rCode = 'admin' AND u.uIsActive = 1 AND u.IDuser <> OLD.IDuser;
    IF vAdminCount = 0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Нельзя удалить единственного активного администратора системы.';
    END IF;
  END IF;
END
$$

CREATE PROCEDURE sp_authenticate_user(
  IN pLogin VARCHAR(50),
  IN pPassword VARCHAR(100)
)
BEGIN
  SELECT
    u.IDuser,
    u.uLogin,
    u.uFullName,
    u.IDrole,
    r.rCode,
    r.rName
  FROM users u
    JOIN roles r ON u.IDrole = r.IDrole
  WHERE u.uLogin = pLogin
    AND u.uPasswordHash = SHA2(pPassword, 256)
    AND u.uIsActive = 1
  LIMIT 1;
END
$$

CREATE PROCEDURE sp_get_weapons_summary_by_type(
  IN pIDwt INT
)
BEGIN
  SELECT
    wt.IDwt,
    wt.wtName,
    COUNT(w.IDweapon) AS weaponCount,
    MIN(w.wYear) AS minYear,
    MAX(w.wYear) AS maxYear,
    ROUND(AVG(w.wWeightKg), 2) AS avgWeightKg,
    ROUND(AVG(w.wRangeM), 0) AS avgRangeM,
    MAX(w.wRangeM) AS maxRangeM
  FROM weapon_types wt
    LEFT JOIN weapons w ON wt.IDwt = w.IDwt
  WHERE (pIDwt = 0 OR wt.IDwt = pIDwt)
  GROUP BY wt.IDwt, wt.wtName
  ORDER BY weaponCount DESC, wt.wtName ASC;
END
$$

DELIMITER ;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS = @OLD_FOREIGN_KEY_CHECKS */;
