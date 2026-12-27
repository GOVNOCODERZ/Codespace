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
DROP VIEW IF EXISTS view_weapon_images;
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
DROP TRIGGER IF EXISTS tr_weapon_images_before_insert;
DROP TRIGGER IF EXISTS tr_weapon_operators_before_insert;
DROP TRIGGER IF EXISTS tr_modifications_before_insert;
DROP TRIGGER IF EXISTS tr_weapons_before_update;
DROP TRIGGER IF EXISTS tr_weapons_before_insert;

DROP TABLE IF EXISTS weapon_images;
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
-- 11. Таблица изображений образцов оружия (`weapon_images`, хранение путей вне БД)
--
CREATE TABLE weapon_images (
  IDimg int(11) NOT NULL AUTO_INCREMENT COMMENT 'Код изображения',
  IDweapon int(11) NOT NULL COMMENT 'Код образца оружия',
  imgFilePath varchar(255) NOT NULL COMMENT 'Относительный путь к файлу изображения (вне БД)',
  imgCaption varchar(120) DEFAULT NULL COMMENT 'Подпись или описание ракурса',
  imgSortOrder smallint(6) NOT NULL DEFAULT 1 COMMENT 'Порядок отображения в галерее',
  imgIsPrimary tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Признак главного изображения (1 - основное, 0 - дополнительное)',
  PRIMARY KEY (IDimg)
)
ENGINE = INNODB,
AUTO_INCREMENT = 1,
CHARACTER SET utf8mb4,
COLLATE utf8mb4_general_ci,
COMMENT = 'Ссылки на внешние файлы изображений образцов оружия (1:N)',
ROW_FORMAT = DYNAMIC;

ALTER TABLE weapon_images
ADD INDEX IDX_weapon_images_IDweapon (IDweapon, imgIsPrimary, imgSortOrder);

ALTER TABLE weapon_images
ADD CONSTRAINT FK_weapon_images_IDweapon FOREIGN KEY (IDweapon)
REFERENCES weapons (IDweapon) ON DELETE CASCADE;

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
  (SELECT COUNT(*) FROM weapon_images wi WHERE wi.IDweapon = w.IDweapon) AS imgCount,
  (SELECT wi.imgFilePath FROM weapon_images wi WHERE wi.IDweapon = w.IDweapon ORDER BY wi.imgIsPrimary DESC, wi.imgSortOrder ASC, wi.IDimg ASC LIMIT 1) AS primaryImgPath
FROM weapons w
  JOIN weapon_types wt ON w.IDwt = wt.IDwt
  JOIN manufacturers m ON w.IDmfg = m.IDmfg
  JOIN countries c ON m.IDcountry = c.IDcountry
  JOIN calibers cal ON w.IDcaliber = cal.IDcaliber
  JOIN action_types a ON w.IDaction = a.IDaction;

CREATE VIEW view_weapon_images AS
SELECT
  wi.IDimg AS IDimg,
  wi.IDweapon AS IDweapon,
  w.wName AS wName,
  wi.imgFilePath AS imgFilePath,
  wi.imgCaption AS imgCaption,
  wi.imgSortOrder AS imgSortOrder,
  wi.imgIsPrimary AS imgIsPrimary
FROM weapon_images wi
  JOIN weapons w ON wi.IDweapon = w.IDweapon;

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
(12, 'Франция', 'FRA'),
(13, 'Финляндия', 'FIN'),
(14, 'Швеция', 'SWE'),
(15, 'Япония', 'JPN');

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
(14, 'Norinco', 11, 1980, 'https://www.norinco.com', 'Китайская государственная корпорация оборонной промышленности'),
(15, 'MAS / GIAT Industries (Nexter)', 12, 1764, 'https://www.knds.fr', 'Французский государственный оружейный арсенал в Сент-Этьене, разработчик штурмовой винтовки FAMAS'),
(16, 'Barrett Firearms Manufacturing', 2, 1982, 'https://barrett.net', 'Американский разработчик и производитель крупнокалиберных снайперских винтовок калибра .50 BMG'),
(17, 'Benelli Armi S.p.A.', 9, 1967, 'https://www.benelli.it', 'Итальянский производитель тактических и охотничьих гладкоствольных ружей'),
(18, 'Steyr Arms', 5, 1864, 'https://www.steyr-arms.com', 'Австрийский производитель стрелкового оружия, создатель винтовок AUG и SSG 69'),
(19, 'Carl Walther GmbH', 3, 1886, 'https://carl-walther.com', 'Немецкий оружейный производитель, известный пистолетами PPK, P38 и PDP'),
(20, 'Mauser-Werke', 3, 1874, 'https://www.mauser.com', 'Исторический немецкий производитель магазинных винтовок системы Маузера'),
(21, 'Springfield Armory', 2, 1794, 'https://www.springfield-armory.com', 'Исторический американский арсенал, разработчик винтовок M1 Garand и M14'),
(22, 'Remington Arms', 2, 1816, 'https://www.remarms.com', 'Старейший американский производитель оружия, создатель Model 870 и Model 700'),
(23, 'Royal Small Arms Factory (RSAF Enfield)', 8, 1816, 'https://en.wikipedia.org/wiki/Royal_Small_Arms_Factory', 'Британский государственный оружейный завод, разработчик Lee-Enfield, Sten и SA80'),
(24, 'PGM Précision', 12, 1991, 'https://www.pgmprecision.com', 'Французский производитель высокоточных и крупнокалиберных снайперских винтовок'),
(25, 'MAT (Manufacture d''Armes de Tulle)', 12, 1777, 'https://en.wikipedia.org/wiki/Manufacture_d%27Armes_de_Tulle', 'Французский государственный оружейный завод, разработчик пистолета-пулемёта MAT-49'),
(26, 'Brügger & Thomet (B&T)', 7, 1991, 'https://bt-ag.ch', 'Швейцарский производитель тактического оружия, глушителей и пистолетов-пулемётов'),
(27, 'W+F Bern (Waffenfabrik Bern)', 7, 1871, 'https://en.wikipedia.org/wiki/Waffenfabrik_Bern', 'Швейцарский государственный арсенал, производитель винтовок K31 и Stgw 57'),
(28, 'Luigi Franchi S.p.A.', 9, 1868, 'https://www.franchiusa.com', 'Итальянский производитель охотничьих и боевых гладкоствольных ружей (SPAS-12)'),
(29, 'Auto-Ordnance', 2, 1916, 'https://www.auto-ordnance.com', 'Американский производитель легендарного пистолета-пулемёта Томпсона'),
(30, 'Winchester Repeating Arms', 2, 1866, 'https://www.winchesterguns.com', 'Историческая американская оружейная компания, известная винтовками и дробовиками'),
(31, 'Sako (SAKO Ltd.)', 13, 1921, 'https://www.sako.global', 'Финский производитель высокоточных снайперских винтовок серии TRG и охотничьего оружия'),
(32, 'Tikkakoski Oy', 13, 1893, 'https://en.wikipedia.org/wiki/Tikkakoski_(company)', 'Финское машиностроительное предприятие, выпускавшее пистолет-пулемёт Suomi KP/-31'),
(33, 'Carl Gustafs Stads Gevärsfaktori (Bofors)', 14, 1812, 'https://www.saab.com', 'Шведский государственный оружейный завод, производитель автоматов Ak 5 и ПП m/45'),
(34, 'Howa Machinery', 15, 1907, 'https://www.howa.co.jp', 'Японский производитель стрелкового оружия для Сил самообороны Японии'),
(35, 'Sterling Armaments Company', 8, 1940, 'https://en.wikipedia.org/wiki/Sterling_Armaments_Company', 'Британский производитель пистолетов-пулемётов серии Sterling L2'),
(36, 'C.G. Haenel', 3, 1840, 'https://www.cg-haenel.de', 'Немецкий оружейный производитель из Зуля, создатель штурмовой винтовки StG 44');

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
(14, '5.7×28 мм', 5.70, 28.90, 540, 'Малокалиберный бронебойный'),
(15, '7.62×25 мм ТТ', 7.85, 25.10, 500, 'Пистолетный'),
(16, '5.8×42 мм DBP87', 6.00, 42.10, 1950, 'Промежуточный'),
(17, '.30-06 Springfield (7.62×63 мм)', 7.82, 63.35, 3800, 'Винтовочный'),
(18, '7.92×57 мм Mauser', 8.22, 57.00, 3700, 'Винтовочный'),
(19, '.303 British (7.7×56 мм R)', 7.92, 56.40, 3400, 'Винтовочный'),
(20, '7.5×55 мм Swiss (GP 11)', 7.77, 55.60, 3500, 'Винтовочный'),
(21, '7.65×17 мм (.32 ACP)', 7.94, 17.30, 200, 'Пистолетный'),
(22, '5.8×21 мм DAP92', 5.98, 21.00, 380, 'Пистолетный'),
(23, '7.92×33 мм Kurz', 8.22, 33.00, 1900, 'Промежуточный'),
(24, '7.63×25 мм Mauser', 7.86, 25.15, 500, 'Пистолетный'),
(25, '.50 AE (12.7×33 мм)', 12.70, 32.60, 2000, 'Крупнокалиберный пистолетный'),
(26, '7.5×54 мм French', 7.82, 54.00, 3200, 'Винтовочный');

INSERT INTO action_types (IDaction, aName, aDescription) VALUES
(1, 'Свободный затвор', 'Запирание канала ствола осуществляется массой затвора и усилием возвратной пружины'),
(2, 'Короткий ход ствола', 'Сцеплённые ствол и затвор откатываются вместе на короткое расстояние, после чего происходит расцепление'),
(3, 'Отвод пороховых газов (длинный ход поршня)', 'Газовый поршень жёстко связан с затворной рамой и проходит с ней весь путь назад'),
(4, 'Отвод пороховых газов (короткий ход поршня)', 'Газовый поршень имеет собственный короткий ход и передаёт импульс затворной раме'),
(5, 'Прямой отвод газов в затворную раму', 'Пороховые газы по газоотводной трубке воздействуют непосредственно на затворную раму'),
(6, 'Продольно-скользящий затвор', 'Ручное перезаряжание путём поворота и продольного перемещения затвора'),
(7, 'Помповая перезарядка (ручная)', 'Ручное перезаряжание за счёт продольного перемещения подвижного цевья'),
(8, 'Полусвободный затвор', 'Замедление отката затвора с помощью роликов или рычага без жёсткого запирания ствола');

INSERT INTO weapons (
  IDweapon, wName, wIndex, IDwt, IDmfg, IDcaliber, IDaction,
  wYear, wWeightKg, wLengthMm, wBarrelMm, wRangeM, wFireRate, wMagCapacity,
  wInService, wDescription
) VALUES
(1, 'Пистолет Макарова (ПМ)', '56-А-125', 1, 1, 1, 1, 1951, 0.73, 161, 93, 50, 30, 8, 1, 'Легендарный советский самозарядный пистолет конструкции Н.Ф. Макарова, отличающийся высокой надёжностью и простотой конструкции.'),
(2, 'Автоматический пистолет Стечкина (АПС)', '56-А-126', 1, 2, 1, 1, 1951, 1.02, 225, 140, 200, 700, 20, 1, 'Советский автоматический пистолет с возможностью ведения одиночного и непрерывного огня, комплектуется кобурой-прикладом.'),
(3, 'Пистолет Ярыгина «Грач» (ПЯ)', '6П35', 1, 1, 2, 2, 2003, 0.95, 198, 112, 50, 40, 18, 1, 'Основной армейский пистолет ВС РФ калибра 9×19 мм со стальной рамкой и двухрядным магазином повышенной ёмкости.'),
(4, 'Glock 17', 'G17', 1, 7, 2, 2, 1982, 0.62, 204, 114, 50, 45, 17, 1, 'Австрийский пистолет с полимерной рамкой и ударниковым УСМ Safe Action, получивший широчайшее распространение в армиях и полиции мира.'),
(5, 'Beretta 92FS', 'M9', 1, 9, 2, 2, 1975, 0.95, 217, 125, 50, 40, 15, 1, 'Итальянский самозарядный пистолет с открытым сверху затвором и запиранием качающейся личинкой; стоял на вооружении армии США под индексом M9.'),
(6, 'Colt M1911A1', 'M1911A1', 1, 4, 3, 2, 1911, 1.10, 216, 127, 50, 35, 7, 1, 'Классический американский самозарядный пистолет Джона Браунинга под патрон .45 ACP, находившийся на основном вооружении США более 70 лет.'),
(7, 'CZ 75', 'CZ 75B', 1, 12, 2, 2, 1975, 1.00, 206, 120, 50, 40, 16, 1, 'Чехословацкий цельностальной пистолет с внутренними направляющими затвора и высокой эргономикой рукояти.'),
(8, 'ППШ-41', '56-А-134', 2, 2, 15, 1, 1941, 3.63, 843, 269, 200, 900, 71, 0, 'Массовый советский пистолет-пулемёт Великой Отечественной войны с высоким темпом стрельбы и барабанным или секторным магазином.'),
(9, 'ПП-19-01 «Витязь»', '6П53-01', 2, 1, 2, 1, 2004, 2.90, 705, 237, 200, 750, 30, 1, 'Российский пистолет-пулемёт, созданный на базе автомата АКС-74У под патрон 9×19 мм со свободным затвором.'),
(10, 'Heckler & Koch MP5', 'MP5A3', 2, 5, 2, 8, 1966, 2.88, 680, 225, 200, 800, 30, 1, 'Немецкий пистолет-пулемёт с полусвободным затвором с роликовым замедлением, стандартное оружие антитеррористических подразделений.'),
(11, 'Uzi', 'UZI SMG', 2, 10, 2, 1, 1954, 3.50, 650, 260, 200, 600, 32, 1, 'Израильский компактный пистолет-пулемёт с расположением магазина в пистолетной рукоятке и набегающим на ствол затвором.'),
(12, 'FN P90', 'P90', 2, 6, 14, 1, 1990, 2.60, 505, 263, 200, 900, 50, 1, 'Бельгийский пистолет-пулемёт класса PDW в компоновке булл-пап с верхним прозрачным магазином на 50 патронов 5.7×28 мм.'),
(13, 'АК-47', '56-А-212', 3, 1, 5, 3, 1949, 4.30, 870, 415, 800, 600, 30, 0, 'Базовый автомат Калашникова обр. 1949 года под патрон 7.62×39 мм, положивший начало самому массовому семейству стрелкового оружия.'),
(14, 'АК-74', '6П20', 3, 1, 4, 3, 1974, 3.30, 940, 415, 1000, 600, 30, 1, 'Советский автомат калибра 5.45×39 мм с эффективным дульным тормозом-компенсатором и высокой кучностью автоматического огня.'),
(15, 'АК-12', '6П70', 3, 1, 4, 3, 2018, 3.50, 940, 415, 1000, 650, 30, 1, 'Современный российский автомат комплекса экипировки «Ратник» с вывешенным цевьём, планками Пикатинни и телескопическим прикладом.'),
(16, 'АС «Вал»', '6П30', 3, 3, 12, 3, 1987, 2.50, 875, 200, 400, 900, 20, 1, 'Бесшумный специальный автомат с интегрированным глушителем и дозвуковым бронебойным патроном 9×39 мм.'),
(17, 'M16A2', 'M16A2', 3, 4, 6, 5, 1982, 3.77, 1006, 508, 550, 800, 30, 1, 'Американская штурмовая винтовка с отсечкой очереди по 3 выстрела, усиленным стволом и прямым газоотводом.'),
(18, 'M4A1', 'M4A1', 3, 4, 6, 5, 1994, 2.88, 838, 368, 500, 850, 30, 1, 'Укороченный карабин на базе AR-15 с возможностью непрерывного огня и телескопическим прикладом.'),
(19, 'Heckler & Koch HK416', 'HK416D', 3, 5, 6, 4, 2004, 3.49, 850, 368, 500, 850, 30, 1, 'Немецкая штурмовая винтовка на платформе AR-15, оснащённая газовым поршнем с коротким ходом для повышенной надёжности.'),
(20, 'FN SCAR-L', 'Mk 16 Mod 0', 3, 6, 6, 4, 2004, 3.29, 850, 355, 500, 625, 30, 1, 'Модульная бельгийская штурмовая винтовка со сменными стволами и монолитной верхней частью ствольной коробки.'),
(21, 'SIG SG 550', 'Stgw 90', 3, 8, 6, 3, 1990, 4.10, 998, 528, 400, 700, 20, 1, 'Швейцарская штурмовая винтовка высокой точности боя с длинным ходом газового поршня и складным прикладом.'),
(22, 'FAMAS F1', 'FAMAS F1', 3, 15, 6, 8, 1978, 3.61, 757, 488, 300, 1000, 25, 0, 'Французская штурмовая винтовка в компоновке булл-пап с полусвободным затвором и рычажным замедлением.'),
(23, 'QBZ-95', 'Type 95', 3, 14, 16, 4, 1995, 3.25, 745, 463, 400, 650, 30, 1, 'Китайский автомат компоновки булл-пап с широким применением ударопрочных полимеров.'),
(24, 'СВД (Снайперская винтовка Драгунова)', '6В1', 4, 1, 8, 4, 1963, 4.30, 1225, 620, 1300, 30, 10, 1, 'Самозарядная снайперская винтовка, предназначенная для увеличения дальности эффективного огня мотострелкового отделения.'),
(25, 'ВСС «Винторез»', '6П29', 4, 3, 12, 3, 1987, 2.60, 894, 200, 400, 800, 10, 1, 'Винтовка снайперская специальная с интегрированным глушителем для скрытного поражения защищённых целей.'),
(26, 'СВ-98', '6В10', 4, 1, 8, 6, 1998, 5.80, 1200, 650, 1000, 15, 10, 1, 'Российская магазинная снайперская винтовка с продольно-скользящим затвором и вывешенным тяжёлым стволом.'),
(27, 'Accuracy International AWM', 'L115A3', 4, 11, 9, 6, 1996, 6.90, 1230, 686, 1500, 10, 5, 1, 'Британская арктическая снайперская винтовка с ручным перезаряжанием под дальнобойный патрон .338 Lapua Magnum.'),
(28, 'Barrett M82A1', 'M107', 4, 16, 11, 2, 1989, 14.00, 1450, 737, 1800, 20, 10, 1, 'Крупнокалиберная самозарядная антиматериальная снайперская винтовка калибра .50 BMG с коротким ходом ствола.'),
(29, 'ПКМ (Пулемёт Калашникова модернизированный)', '6П6М', 5, 1, 8, 3, 1969, 7.50, 1192, 605, 1500, 650, 100, 1, 'Облегчённый единый пулемёт с ленточным питанием под патрон 7.62×54 мм R, отличающийся исключительной живучестью.'),
(30, 'РПК-74', '6П18', 5, 1, 4, 3, 1974, 5.00, 1060, 590, 1000, 600, 45, 1, 'Ручной пулемёт Калашникова калибра 5.45×39 мм с удлиненным утяжелённым стволом и встроенными сошками.'),
(31, 'FN Minimi (M249 SAW)', 'M249', 5, 6, 6, 3, 1982, 7.50, 1040, 465, 1000, 800, 200, 1, 'Бельгийский ручной пулемёт, способный использовать как патронные ленты, так и стандартные магазины STANAG.'),
(32, 'Сайга-12К', '18.5 КС-К', 6, 1, 13, 3, 1997, 3.60, 910, 430, 100, 200, 8, 1, 'Самозарядное гладкоствольное ружьё 12 калибра на базе коробки автомата Калашникова с коробчатым магазином.'),
(33, 'Mossberg 500', 'M500', 6, 13, 13, 7, 1961, 3.40, 1040, 470, 75, 40, 6, 1, 'Американский помповый дробовик с алюминиевой ствольной коробкой и двухсторонним предохранителем.'),
(34, 'Benelli M4 Super 90', 'M1014', 6, 17, 13, 4, 1998, 3.82, 1010, 470, 100, 220, 7, 1, 'Итальянское тактическое полуавтоматическое ружьё с запатентованной системой автоматики ARGO с двумя газовыми поршнями.'),
(35, 'Винтовка Мосина обр. 1891/30 г.', '56-В-222', 7, 2, 8, 6, 1891, 4.00, 1232, 730, 1200, 15, 5, 0, 'Русская трёхлинейная магазинная винтовка с продольно-скользящим поворотным затвором, прошедшая ряд мировых войн.'),
(36, 'M1 Garand', 'M1', 7, 21, 17, 3, 1936, 4.30, 1107, 610, 450, 40, 8, 0, 'Американская самозарядная винтовка с пачечным заряжанием, ставшая первой массовой самозарядной винтовкой пехоты.'),
(37, 'Remington 870', 'M870', 6, 22, 13, 7, 1950, 3.20, 978, 470, 50, 40, 7, 1, 'Популярнейший американский помповый дробовик со стальной ствольной коробкой, широко применяемый армией и полицией.'),
(38, 'M24 SWS', 'M24', 4, 22, 7, 6, 1988, 5.40, 1092, 610, 800, 15, 5, 1, 'Армейская снайперская винтовка армии США на базе затворной группы Remington 700 с регулируемым прикладом.'),
(39, 'M14', 'M14', 7, 21, 7, 4, 1957, 4.10, 1126, 559, 460, 700, 20, 1, 'Американская автоматическая винтовка под патрон 7.62×51 мм NATO, используемая в марксманском и церемониальном вариантах.'),
(40, 'Heckler & Koch G36', 'G36', 3, 5, 6, 4, 1995, 3.63, 999, 480, 500, 750, 30, 1, 'Немецкая штурмовая винтовка с корпусом из полиамида, армированного стекловолокном, и встроенной двойной оптикой.'),
(41, 'Heckler & Koch G3', 'G3A3', 7, 5, 7, 8, 1959, 4.40, 1025, 450, 400, 550, 20, 1, 'Классическая немецкая автоматическая винтовка с полусвободным затвором и роликовым замедлением.'),
(42, 'Karabiner 98k', 'Kar 98k', 7, 20, 18, 6, 1935, 3.90, 1110, 600, 500, 15, 5, 0, 'Немецкий магазинный карабин системы Маузера, основное индивидуальное стрелковое оружие вермахта.'),
(43, 'Walther P38', 'P38', 1, 19, 2, 2, 1938, 0.80, 216, 125, 50, 30, 8, 0, 'Немецкий самозарядный пистолет двойного действия с запиранием ствола качающейся личинкой.'),
(44, 'FN FAL', 'FAL 50.00', 7, 6, 7, 4, 1953, 4.45, 1090, 533, 600, 650, 20, 1, 'Легендарная бельгийская автоматическая винтовка, стоявшая на вооружении более чем 90 стран мира.'),
(45, 'FN Browning Hi-Power', 'GP-35', 1, 6, 2, 2, 1935, 0.90, 197, 118, 50, 35, 13, 1, 'Бельгийский самозарядный пистолет конструкции Джона Браунинга и Дьёдонне Сэва с двухрядным магазином на 13 патронов.'),
(46, 'FN MAG (M240)', 'MAG-58', 5, 6, 7, 3, 1958, 11.79, 1263, 630, 1200, 800, 100, 1, 'Бельгийский единый пулемёт с ленточным питанием и газовым регулятором, принятый в США под индексом M240.'),
(47, 'Steyr AUG A1', 'StG 77', 3, 18, 6, 4, 1977, 3.60, 790, 508, 500, 700, 30, 1, 'Австрийская модульная штурмовая винтовка компоновки булл-пап с интегрированным оптическим прицелом 1.5×.'),
(48, 'Steyr SSG 69', 'SSG 69', 4, 18, 7, 6, 1969, 4.00, 1140, 650, 800, 15, 5, 1, 'Австрийская высокоточная снайперская винтовка с продольно-скользящим затвором и роторным магазином.'),
(49, 'Steyr M9-A1', 'M9-A1', 1, 18, 2, 2, 1999, 0.78, 187, 102, 50, 40, 17, 1, 'Австрийский полимерный пистолет с низкой осью ствола и характерными трапециевидными прицельными приспособлениями.'),
(50, 'IWI Tavor TAR-21', 'TAR-21', 3, 10, 6, 3, 2001, 3.27, 725, 460, 500, 800, 30, 1, 'Израильская штурмовая винтовка компоновки булл-пап с ударопрочным полимерным корпусом и газовым поршнем.'),
(51, 'IMI Galil ARM', 'Galil ARM', 3, 10, 6, 3, 1972, 4.35, 979, 460, 500, 650, 35, 1, 'Израильская штурмовая винтовка на основе схемы затвора АК и финской ствольной коробки Valmet со складным прикладом.'),
(52, 'IWI Negev', 'Negev NG5', 5, 10, 6, 3, 1997, 7.60, 1020, 460, 1000, 950, 150, 1, 'Израильский ручной пулемёт с двойным питанием (лента или магазин) и возможностью ведения одиночного огня.'),
(53, 'SIG Sauer P226', 'P226', 1, 8, 2, 2, 1984, 0.96, 196, 112, 50, 40, 15, 1, 'Швейцарско-немецкий армейский пистолет с алюминиевой рамкой и рычагом безопасного спуска курка.'),
(54, 'B&T MP9', 'MP9-N', 2, 26, 2, 2, 2001, 1.40, 523, 130, 100, 900, 30, 1, 'Сверхкомпактный швейцарский пистолет-пулемёт со складным прикладом и запиранием поворотом ствола.'),
(55, 'Karabiner 31 (K31)', 'K31', 7, 27, 20, 6, 1933, 4.00, 1107, 652, 600, 20, 6, 0, 'Швейцарский карабин с затвором прямого действия, славящийся исключительной точностью изготовления и боя.'),
(56, 'SA80 (L85A2)', 'L85A2', 3, 23, 6, 4, 1985, 4.98, 785, 518, 500, 700, 30, 1, 'Основная британская штурмовая винтовка компоновки булл-пап, модернизированная компанией Heckler & Koch до стандарта A2.'),
(57, 'Lee-Enfield No. 4 Mk I', 'No. 4 Mk I', 7, 23, 19, 6, 1941, 4.11, 1129, 640, 500, 30, 10, 0, 'Британская магазинная винтовка с очень плавным ходом затвора и ёмким десятизарядным магазином.'),
(58, 'Sten Mk II', 'STEN Mk II', 2, 23, 2, 1, 1941, 3.00, 762, 196, 100, 550, 32, 0, 'Простейший массовый британский пистолет-пулемёт времён Второй мировой войны со свободным затвором и боковым магазином.'),
(59, 'Franchi SPAS-12', 'SPAS-12', 6, 28, 13, 4, 1979, 4.40, 1041, 546, 50, 240, 8, 0, 'Итальянское боевое ружьё с переключаемым режимом работы: полуавтоматический газоотводный или ручной помповый.'),
(60, 'Beretta ARX-160', 'ARX-160A1', 3, 9, 6, 4, 2008, 3.10, 920, 406, 500, 700, 30, 1, 'Современная итальянская модульная штурмовая винтовка с полностью двусторонним управлением и быстрой сменой ствола.'),
(61, 'Beretta M12', 'PM12S', 2, 9, 2, 1, 1959, 3.20, 660, 200, 200, 550, 32, 1, 'Итальянский пистолет-пулемёт с набегающим на ствол затвором и цельнометаллической штампованной коробкой.'),
(62, 'Škorpion vz. 61', 'vz. 61', 2, 12, 21, 1, 1961, 1.30, 517, 115, 100, 850, 20, 1, 'Компактный чехословацкий пистолет-пулемёт с инерционным замедлителем темпа стрельбы в рукоятке.'),
(63, 'CZ Scorpion EVO 3 A1', 'EVO 3 A1', 2, 12, 2, 1, 2009, 2.77, 670, 196, 200, 1150, 30, 1, 'Современный чешский полимерный пистолет-пулемёт с высоким темпом стрельбы и развитыми планками Пикатинни.'),
(64, 'CZ 805 BREN', 'BREN A1', 3, 12, 6, 4, 2009, 3.60, 910, 360, 500, 760, 30, 1, 'Модульная чешская штурмовая винтовка с алюминиевой ствольной коробкой и коротким ходом газового поршня.'),
(65, 'Type 56 (Тип 56)', 'Type 56', 3, 14, 5, 3, 1956, 3.80, 874, 415, 400, 650, 30, 1, 'Китайский лицензионный вариант автомата АК с характерным неотъёмным игольчатым штыком и закрытой мушкой.'),
(66, 'QSZ-92 (Type 92)', 'QSZ-92', 1, 14, 22, 2, 1998, 0.76, 188, 111, 50, 35, 20, 1, 'Основной современный армейский пистолет НОАК с полимерной рамкой под скоростной бронебойный патрон 5.8×21 мм.'),
(67, 'QBU-88 (Type 88)', 'QBU-88', 4, 14, 16, 4, 1997, 4.10, 920, 620, 800, 30, 10, 1, 'Китайская марксманская самозарядная винтовка в компоновке булл-пап под тяжёлый патрон 5.8×42 мм.'),
(68, 'PGM Hécate II', 'Hécate II', 4, 24, 11, 6, 1993, 13.80, 1380, 700, 1800, 10, 7, 1, 'Французская крупнокалиберная антиматериальная снайперская винтовка с продольно-скользящим затвором калибра .50 BMG.'),
(69, 'FR F2', 'FR F2', 4, 15, 7, 6, 1986, 5.10, 1138, 650, 800, 15, 10, 0, 'Французская армейская снайперская винтовка с термоизолирующим кожухом ствола под патрон 7.62×51 мм NATO.'),
(70, 'MAT-49', 'MAT-49', 2, 25, 2, 1, 1949, 3.50, 720, 228, 150, 600, 32, 0, 'Французский послевоенный пистолет-пулемёт с выдвижным проволочным прикладом и складывающейся вперёд горловиной магазина.'),
(71, 'Thompson M1A1', 'M1A1', 2, 29, 3, 1, 1942, 4.80, 811, 267, 150, 700, 30, 0, 'Американский пистолет-пулемёт времён Второй мировой войны со свободным затвором и упрощённой конструкцией.'),
(72, 'Winchester Model 1897', 'M1897', 6, 30, 13, 7, 1897, 3.60, 997, 508, 50, 45, 5, 0, 'Легендарный американский помповый дробовик Джона Браунинга с внешним курком, прославившийся как траншейное ружьё.'),
(73, 'M1918 BAR', 'M1918A2', 5, 30, 17, 3, 1918, 8.80, 1214, 610, 600, 550, 20, 0, 'Американская автоматическая винтовка и ручной пулемёт конструкции Джона Браунинга под патрон .30-06 Springfield.'),
(74, 'StG 44 (Sturmgewehr 44)', 'StG 44', 3, 36, 23, 3, 1944, 4.62, 940, 419, 300, 550, 30, 0, 'Немецкий автомат под промежуточный патрон 7.92×33 мм Kurz, один из первых серийных образцов нового класса оружия.'),
(75, 'MG 42', 'MG 42', 5, 20, 18, 2, 1942, 11.57, 1220, 530, 1000, 1200, 250, 0, 'Немецкий единый пулемёт с роликовым запиранием, штампованной коробкой и сверхвысоким темпом стрельбы.'),
(76, 'Mauser C96', 'C96', 1, 20, 24, 2, 1896, 1.13, 312, 140, 150, 30, 10, 0, 'Знаменитый немецкий самозарядный пистолет с магазином перед спусковой скобой и кобурой-прикладом.'),
(77, 'Desert Eagle', 'DE Mk XIX', 1, 10, 25, 4, 1983, 1.99, 273, 152, 100, 30, 7, 1, 'Крупнокалиберный самозарядный пистолет с газоотводной автоматикой, разработанный для мощнейшего патрона .50 AE.'),
(78, 'FN Five-seveN', 'Five-seveN', 1, 6, 14, 8, 1998, 0.61, 208, 122, 50, 40, 20, 1, 'Лёгкий бельгийский полимерный пистолет под скоростной бронебойный патрон 5.7×28 мм с 20-зарядным магазином.'),
(79, 'Sterling L2A3', 'L2A3', 2, 35, 2, 1, 1953, 2.72, 690, 198, 200, 550, 34, 0, 'Британский надёжный пистолет-пулемёт с боковым изогнутым магазином и складным вниз прикладом.'),
(80, 'Beretta 93R', 'M93R', 1, 9, 2, 2, 1979, 1.17, 240, 156, 50, 1100, 20, 1, 'Итальянский автоматический пистолет с отсечкой очереди по 3 выстрела и складной передней рукояткой.'),
(81, 'Sa vz. 58', 'vz. 58P', 3, 12, 5, 4, 1958, 2.91, 845, 390, 400, 800, 30, 1, 'Чехословацкий автомат калибра 7.62×39 мм с оригинальной конструкцией, фрезерованной коробкой и коротким ходом поршня.'),
(82, 'MAS-36', 'MAS 1936', 7, 15, 26, 6, 1936, 3.72, 1020, 575, 400, 15, 5, 0, 'Французская армейская магазинная винтовка с продольно-скользящим затвором и встроенным игольчатым штыком.'),
(83, 'Glock 18', 'G18', 1, 7, 2, 2, 1986, 0.62, 204, 114, 50, 1200, 33, 1, 'Австрийский автоматический пистолет с переводчиком режимов огня на затворе и увеличенным магазином на 33 патрона.'),
(84, 'SIG P210', 'SP 47/8', 1, 8, 2, 2, 1949, 0.90, 215, 120, 50, 35, 8, 0, 'Швейцарский цельностальной армейский пистолет, эталон точности и качества механической обработки.'),
(85, 'Sako TRG-42', '8.6 TKIV 2000', 4, 31, 9, 6, 1999, 5.10, 1200, 690, 1500, 12, 5, 1, 'Финская высокоточная дальнобойная снайперская винтовка под мощный патрон .338 Lapua Magnum.'),
(86, 'Suomi KP/-31', 'KP/-31', 2, 32, 2, 1, 1931, 4.60, 870, 314, 200, 900, 71, 0, 'Финский пистолет-пулемёт с тяжёлым фрезерованным затвором и знаменитым барабанным магазином на 71 патрон.'),
(87, 'Ak 5 (Automatkarbin 5)', 'Ak 5', 3, 33, 6, 3, 1986, 3.90, 1008, 450, 400, 650, 30, 1, 'Шведская штурмовая винтовка на базе FN FNC, адаптированная к эксплуатации в суровом арктическом климате.'),
(88, 'Carl Gustaf m/45', 'Kpist m/45B', 2, 33, 2, 1, 1945, 3.35, 808, 212, 200, 600, 36, 0, 'Шведский простой и крайне надёжный пистолет-пулемёт со складным металлическим прикладом.'),
(89, 'Howa Type 89', 'Type 89', 3, 34, 6, 4, 1989, 3.50, 916, 420, 500, 750, 30, 1, 'Основная штурмовая винтовка Сил самообороны Японии с режимом отсечки по 3 выстрела и съёмными сошками.'),
(90, 'Howa Type 64', 'Type 64', 7, 34, 7, 4, 1964, 4.30, 990, 450, 400, 500, 20, 0, 'Японская автоматическая винтовка калибра 7.62×51 мм с коротким ходом газового поршня и сошками.');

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
(25, 35, 'Карабин Мосина обр. 1944 г.', 1944, 'Укороченный ствол (517 мм) и несъёмный откидной игольчатый штык'),
(26, 39, 'Mk 14 EBR', 2004, 'Модульная алюминиевая ложа, телескопический приклад и планки Пикатинни для марксманов'),
(27, 40, 'HK G36K', 1997, 'Укороченный карабин со стволом 318 мм для спецподразделений'),
(28, 40, 'HK G36C', 2001, 'Сверхкомпактная версия со стволом 228 мм и планкой Пикатинни вместо оптики'),
(29, 41, 'HK G3SG/1', 1973, 'Снайперский вариант с отобранным стволом, шнеллером и оптическим прицелом'),
(30, 44, 'FN FAL Para (50.61)', 1963, 'Десантный вариант со складным рамочным прикладом и укороченным стволом'),
(31, 46, 'M240B', 1997, 'Модернизированный американский вариант с гидробуфером отдачи и планками для оптики'),
(32, 47, 'Steyr AUG A3', 2005, 'Модификация с планкой Пикатинни и затворной задержкой'),
(33, 50, 'IWI X95 (Micro-Tavor)', 2009, 'Укороченная и облегчённая версия платформы Tavor с улучшенной эргономикой'),
(34, 53, 'SIG Sauer P226 Mk 25', 2011, 'Флотский вариант с антикоррозийным покрытием и планкой Пикатинни'),
(35, 56, 'SA80 A3 (L85A3)', 2018, 'Глубокая модернизация с облегчённым цевьём KeyMod/M-LOK и обновлённой окраской'),
(36, 60, 'Beretta ARX-200', 2015, 'Марксманская модификация под мощный винтовочный патрон 7.62×51 мм NATO'),
(37, 64, 'CZ BREN 2', 2016, 'Облегчённое второе поколение с переработанной затворной группой и органами управления'),
(38, 65, 'Type 56-1', 1963, 'Вариант со складным вниз металлическим прикладом по типу АКС'),
(39, 67, 'QBU-88 (экспортный 5.56)', 2005, 'Вариант QBU-88 / KBU-97A под стандартный патрон НАТО 5.56×45 мм'),
(40, 23, 'QBZ-95-1', 2010, 'Модернизация с новым предохранителем у рукояти и улучшенным ДТК'),
(41, 71, 'Thompson M1928A1', 1942, 'Модификация с возможностью использования барабанных магазинов на 50 и 100 патронов'),
(42, 75, 'MG 3', 1959, 'Послевоенная модернизация MG 42 под стандартный патрон НАТО 7.62×51 мм'),
(43, 76, 'Mauser M712 Schnellfeuer', 1932, 'Вариант с переводчиком автоматического огня и отъёмным магазином на 20 патронов'),
(44, 79, 'Sterling L34A1', 1966, 'Бесшумный вариант с интегрированным двухкамерным глушителем'),
(45, 81, 'Sa vz. 58V', 1958, 'Десантный вариант со складным вправо металлическим прикладом'),
(46, 83, 'Glock 18C', 1996, 'Вариант с компенсатором отдачи в затворе и стволе для снижения подброса при очереди'),
(47, 85, 'Sako TRG-22', 1999, 'Вариант снайперской винтовки под более распространённый патрон .308 Winchester'),
(48, 87, 'Ak 5C', 2006, 'Глубокая модернизация с планками Пикатинни, телескопическим прикладом и коллиматором'),
(49, 87, 'Ak 5D', 2006, 'Укороченный карабин для экипажей бронетехники и спецподразделений'),
(50, 89, 'Howa Type 89-F', 1989, 'Версия со складным рамочным прикладом для парашютных и механизированных частей');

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
(35, 1, 1891, 1960, 'Снято с вооружения'),
(36, 2, 1936, 1957, 'Снято с вооружения'),
(36, 9, 1945, 1970, 'Снято с вооружения'),
(37, 2, 1950, NULL, 'На вооружении'),
(37, 8, 1990, NULL, 'На вооружении'),
(38, 2, 1988, NULL, 'На вооружении'),
(38, 6, 1998, NULL, 'На вооружении'),
(39, 2, 1959, NULL, 'На вооружении'),
(40, 3, 1997, NULL, 'На вооружении'),
(40, 8, 2005, NULL, 'На вооружении'),
(41, 3, 1959, 1997, 'Снято с вооружения'),
(42, 3, 1935, 1945, 'Снято с вооружения'),
(43, 3, 1939, 1994, 'Снято с вооружения'),
(44, 4, 1956, NULL, 'На вооружении'),
(44, 8, 1954, 1985, 'Снято с вооружения'),
(45, 4, 1935, NULL, 'На вооружении'),
(45, 8, 1954, 2013, 'Снято с вооружения'),
(46, 4, 1958, NULL, 'На вооружении'),
(46, 2, 1977, NULL, 'На вооружении'),
(46, 8, 1961, NULL, 'На вооружении'),
(47, 5, 1978, NULL, 'На вооружении'),
(48, 5, 1969, 2018, 'Снято с вооружения'),
(49, 5, 1999, NULL, 'На вооружении'),
(50, 6, 2006, NULL, 'На вооружении'),
(51, 6, 1974, 2006, 'Снято с вооружения'),
(52, 6, 1997, NULL, 'На вооружении'),
(53, 7, 1984, NULL, 'На вооружении'),
(53, 2, 1989, 2016, 'Снято с вооружения'),
(53, 8, 1990, NULL, 'На вооружении'),
(54, 7, 2001, NULL, 'На вооружении'),
(54, 9, 2006, NULL, 'На вооружении'),
(55, 7, 1933, 1958, 'Снято с вооружения'),
(56, 8, 1985, NULL, 'На вооружении'),
(57, 8, 1941, 1957, 'Снято с вооружения'),
(58, 8, 1941, 1960, 'Снято с вооружения'),
(59, 9, 1979, 2000, 'Снято с вооружения'),
(60, 9, 2010, NULL, 'На вооружении'),
(61, 9, 1959, NULL, 'На вооружении'),
(62, 10, 1963, NULL, 'На вооружении'),
(63, 10, 2010, NULL, 'На вооружении'),
(64, 10, 2011, NULL, 'На вооружении'),
(65, 11, 1956, NULL, 'На вооружении'),
(66, 11, 1999, NULL, 'На вооружении'),
(67, 11, 1997, NULL, 'На вооружении'),
(68, 12, 1993, NULL, 'На вооружении'),
(69, 12, 1986, 2022, 'Снято с вооружения'),
(70, 12, 1950, 1979, 'Снято с вооружения'),
(71, 2, 1942, 1971, 'Снято с вооружения'),
(71, 8, 1942, 1945, 'Снято с вооружения'),
(72, 2, 1898, 1945, 'Снято с вооружения'),
(73, 2, 1918, 1957, 'Снято с вооружения'),
(73, 14, 1937, 1970, 'Снято с вооружения'),
(74, 3, 1944, 1945, 'Снято с вооружения'),
(75, 3, 1942, 1945, 'Снято с вооружения'),
(76, 3, 1896, 1945, 'Снято с вооружения'),
(76, 11, 1920, 1950, 'Снято с вооружения'),
(77, 6, 1983, NULL, 'На вооружении'),
(77, 2, 1985, NULL, 'На вооружении'),
(78, 4, 2000, NULL, 'На вооружении'),
(78, 12, 2004, NULL, 'На вооружении'),
(79, 8, 1953, 1994, 'Снято с вооружения'),
(80, 9, 1979, NULL, 'На вооружении'),
(81, 10, 1959, 2011, 'Снято с вооружения'),
(82, 12, 1936, 1962, 'Снято с вооружения'),
(83, 5, 1986, NULL, 'На вооружении'),
(84, 7, 1949, 1975, 'Снято с вооружения'),
(85, 13, 2000, NULL, 'На вооружении'),
(85, 9, 2005, NULL, 'На вооружении'),
(86, 13, 1931, 1990, 'Снято с вооружения'),
(87, 14, 1986, NULL, 'На вооружении'),
(88, 14, 1945, 2007, 'Снято с вооружения'),
(89, 15, 1989, NULL, 'На вооружении'),
(90, 15, 1964, 1995, 'Снято с вооружения');

INSERT INTO weapon_images (IDimg, IDweapon, imgFilePath, imgCaption, imgSortOrder, imgIsPrimary) VALUES
(1, 1, 'Images/pm_1.png', 'Пистолет Макарова (ПМ), общий вид', 1, 1),
(2, 2, 'Images/aps_1.jpg', 'АПС (Стечкин), общий вид', 1, 1),
(3, 3, 'Images/pya_1.jpg', 'ПЯ «Грач», общий вид', 1, 1),
(4, 4, 'Images/glock17_1.jpg', 'Glock 17, общий вид', 1, 1),
(5, 4, 'Images/glock17_2.png', 'Glock 17, профиль', 2, 0),
(6, 4, 'Images/glock17_3.jpg', 'Сравнение рукоятей Glock Gen3 и Gen4', 3, 0),
(7, 5, 'Images/beretta92_1.jpg', 'Beretta 92FS, общий вид', 1, 1),
(8, 5, 'Images/beretta92_2.jpg', 'Beretta 92FS, вид справа', 2, 0),
(9, 5, 'Images/beretta92_3.jpg', 'Beretta 92FS, вид слева', 3, 0),
(10, 6, 'Images/m1911a1_1.png', 'Colt M1911A1, общий вид', 1, 1),
(11, 7, 'Images/cz75_1.png', 'CZ 75 (выпуск 1977 г.), общий вид', 1, 1),
(12, 7, 'Images/cz75_2.jpg', 'CZ 75BD, вид сбоку', 2, 0),
(13, 7, 'Images/cz75_3.png', 'CZ 75 раннего выпуска (Short Rail)', 3, 0),
(14, 8, 'Images/ppsh41_1.png', 'ППШ-41, общий вид', 1, 1),
(15, 9, 'Images/vityaz_1.jpg', 'ПП-19-01 «Витязь», общий вид', 1, 1),
(16, 10, 'Images/mp5_1.jpg', 'Heckler & Koch MP5, общий вид', 1, 1),
(17, 10, 'Images/mp5_2.jpg', 'HK MP5, цевьё и прицельные приспособления', 2, 0),
(18, 10, 'Images/mp5_3.jpg', 'HK MP5, профиль со стороны затвора', 3, 0),
(19, 11, 'Images/uzi_1.png', 'Uzi, общий вид', 1, 1),
(20, 11, 'Images/uzi_2.jpg', 'Uzi армии Израиля (белый фон)', 2, 0),
(21, 11, 'Images/uzi_3.jpg', 'Ранний образец IMI Uzi с деревянным прикладом', 3, 0),
(22, 12, 'Images/p90_1.png', 'FN P90, вид слева', 1, 1),
(23, 12, 'Images/p90_2.jpg', 'FN P90, вид справа', 2, 0),
(24, 12, 'Images/p90_3.jpg', 'FN P90 с планками Tri-Rail, вид слева', 3, 0),
(25, 13, 'Images/ak47_1.png', 'АК-47 (тип 2), общий вид', 1, 1),
(26, 13, 'Images/ak47_2.png', 'АК-47 (тип 3) и АКС-47 со складным прикладом', 2, 0),
(27, 13, 'Images/ak47_3.jpg', 'АКС-47, неполная разборка', 3, 0),
(28, 14, 'Images/ak74_1.png', 'АК-74, общий вид слева', 1, 1),
(29, 15, 'Images/ak12_1.png', 'АК-12 (6П70), камуфляжный вариант', 1, 1),
(30, 16, 'Images/as_val_1.png', 'АС «Вал», общий вид', 1, 1),
(31, 17, 'Images/m16a2_1.jpg', 'M16A2, общий вид', 1, 1),
(32, 18, 'Images/m4a1_1.png', 'Карабин M4 с коллиматором M68', 1, 1),
(33, 18, 'Images/m4a1_2.jpg', 'M4A1, вид справа', 2, 0),
(34, 18, 'Images/m4a1_3.jpg', 'Карабин M4 MWS в полевых условиях', 3, 0),
(35, 19, 'Images/hk416_1.png', 'Heckler & Koch HK416, общий вид', 1, 1),
(36, 20, 'Images/scar_l_1.png', 'FN SCAR-L, общий вид', 1, 1),
(37, 20, 'Images/scar_l_2.png', 'FN SCAR-L (5,56 мм) и SCAR-H (7,62 мм)', 2, 0),
(38, 20, 'Images/scar_l_3.jpg', 'FN SCAR-L, неполная разборка', 3, 0),
(39, 21, 'Images/sg550_1.jpg', 'SIG SG 550 (Stgw 90), общий вид', 1, 1),
(40, 21, 'Images/sg550_2.jpg', 'SIG SG 550 на сошках', 2, 0),
(41, 21, 'Images/sg550_3.jpg', 'SIG SG 550, неполная разборка', 3, 0),
(42, 22, 'Images/famas_1.png', 'FAMAS F1, общий вид', 1, 1),
(43, 22, 'Images/famas_2.jpg', 'FAMAS G2 на белом фоне', 2, 0),
(44, 22, 'Images/famas_3.jpg', 'FAMAS F1 со штык-ножом', 3, 0),
(45, 23, 'Images/qbz95_1.png', 'QBZ-95, общий вид', 1, 1),
(46, 23, 'Images/qbz95_2.jpg', 'QBZ-95-1, модернизированный вариант', 2, 0),
(47, 23, 'Images/qbz95_3.jpg', 'QBZ-95B-1, укороченный карабин', 3, 0),
(48, 24, 'Images/svd_2.jpg', 'СВД 7,62 мм, вид справа', 1, 1),
(49, 24, 'Images/svd_1.jpg', 'СВД на выставке «Интерполитех»', 2, 0),
(50, 24, 'Images/svd_3.jpg', 'Винтовка системы СВД с прицелом ПСО-1', 3, 0),
(51, 25, 'Images/vss_1.jpg', 'ВСС «Винторез», общий вид', 1, 1),
(52, 26, 'Images/sv98_1.jpg', 'СВ-98, общий вид', 1, 1),
(53, 27, 'Images/awm_1.jpg', 'Accuracy International AWM, общий вид', 1, 1),
(54, 28, 'Images/barrett_m82a1_1.jpg', 'Barrett M82A1, общий вид', 1, 1),
(55, 28, 'Images/barrett_m82a1_2.jpg', 'Barrett M82A1 в полевой маскировке', 2, 0),
(56, 28, 'Images/barrett_m82a1_3.jpg', 'Barrett M82A1 (12,7 TKIV 2000)', 3, 0),
(57, 29, 'Images/pkm_1.jpg', 'ПКМ, общий вид', 1, 1),
(58, 30, 'Images/rpk74_1.jpg', 'РПК-74, общий вид', 1, 1),
(59, 31, 'Images/fn_minimi_1.jpg', 'FN Minimi (M249 SAW), общий вид', 1, 1),
(60, 32, 'Images/saiga12k_1.jpg', 'Сайга-12К, общий вид', 1, 1),
(61, 33, 'Images/mossberg500_1.jpg', 'Mossberg 500, общий вид', 1, 1),
(62, 34, 'Images/benelli_m4_1.jpg', 'Benelli M4 Super 90, общий вид', 1, 1),
(63, 35, 'Images/mosin_1.png', 'Винтовка Мосина, общий вид', 1, 1),
(64, 36, 'Images/m1_garand_1.png', 'M1 Garand, общий вид', 1, 1),
(65, 37, 'Images/remington870_1.jpg', 'Remington 870, общий вид', 1, 1),
(66, 38, 'Images/m24_sws_1.png', 'M24 SWS, общий вид', 1, 1),
(67, 39, 'Images/m14_1.png', 'M14, общий вид', 1, 1),
(68, 40, 'Images/g36_1.png', 'Heckler & Koch G36, общий вид', 1, 1),
(69, 40, 'Images/g36_2.jpg', 'HK G36, вид сбоку', 2, 0),
(70, 40, 'Images/g36_3.jpg', 'HK G36 с тактическим обвесом', 3, 0),
(71, 41, 'Images/hk_g3_1.png', 'Heckler & Koch G3, общий вид', 1, 1),
(72, 42, 'Images/kar98k_1.png', 'Karabiner 98k, общий вид', 1, 1),
(73, 43, 'Images/walther_p38_1.jpg', 'Walther P38, общий вид', 1, 1),
(74, 44, 'Images/fn_fal_1.jpg', 'FN FAL, общий вид', 1, 1),
(75, 45, 'Images/hipower_1.jpg', 'FN Browning Hi-Power, общий вид', 1, 1),
(76, 46, 'Images/fn_mag_1.jpg', 'FN MAG (M240), общий вид', 1, 1),
(77, 47, 'Images/aug_1.jpg', 'Steyr AUG, общий вид', 1, 1),
(78, 47, 'Images/aug_2.jpg', 'Steyr AUG A2, вид справа', 2, 0),
(79, 47, 'Images/aug_3.jpg', 'Steyr AUG в экспозиции музея', 3, 0),
(80, 48, 'Images/ssg69_1.jpg', 'Steyr SSG 69, общий вид', 1, 1),
(81, 49, 'Images/steyr_m9a1_1.png', 'Steyr M9-A1, общий вид', 1, 1),
(82, 50, 'Images/tavor_1.png', 'IWI Tavor TAR-21, общий вид', 1, 1),
(83, 51, 'Images/galil_1.png', 'IMI Galil ARM, общий вид', 1, 1),
(84, 52, 'Images/negev_1.jpg', 'IWI Negev, общий вид', 1, 1),
(85, 53, 'Images/sig_p226_1.jpg', 'SIG Sauer P226, общий вид', 1, 1),
(86, 54, 'Images/bt_mp9_1.jpg', 'B&T MP9, общий вид', 1, 1),
(87, 55, 'Images/k31_1.jpg', 'Karabiner 31 (K31), общий вид', 1, 1),
(88, 56, 'Images/l85a2_1.jpg', 'SA80 (L85A2), общий вид', 1, 1),
(89, 56, 'Images/l85a2_2.jpg', 'Британские армейские винтовки (в т. ч. L85A2)', 2, 0),
(90, 56, 'Images/l85a2_3.jpg', 'L85A2, вид сбоку с оптикой SUSAT', 3, 0),
(91, 57, 'Images/lee_enfield_1.jpg', 'Lee-Enfield No. 4 Mk I, общий вид', 1, 1),
(92, 58, 'Images/sten_mk2_1.jpg', 'Sten Mk II, общий вид', 1, 1),
(93, 59, 'Images/spas12_1.jpg', 'Franchi SPAS-12, общий вид', 1, 1),
(94, 60, 'Images/arx160_1.png', 'Beretta ARX-160, общий вид', 1, 1),
(95, 61, 'Images/beretta_m12_1.jpg', 'Beretta M12, общий вид', 1, 1),
(96, 62, 'Images/skorpion61_1.jpg', 'Škorpion vz. 61, общий вид', 1, 1),
(97, 63, 'Images/evo3_1.jpg', 'CZ Scorpion EVO 3 A1, общий вид', 1, 1),
(98, 64, 'Images/cz805_1.png', 'CZ 805 BREN, общий вид', 1, 1),
(99, 65, 'Images/type56_1.png', 'Type 56 (Тип 56), общий вид', 1, 1),
(100, 66, 'Images/qsz92_1.jpg', 'QSZ-92 (Type 92), общий вид', 1, 1),
(101, 67, 'Images/qbu88_1.jpg', 'QBU-88 (Type 88), общий вид', 1, 1),
(102, 68, 'Images/hecate2_1.jpg', 'PGM Hécate II, общий вид', 1, 1),
(103, 69, 'Images/frf2_1.jpg', 'FR F2, общий вид', 1, 1),
(104, 70, 'Images/mat49_1.jpg', 'MAT-49, общий вид', 1, 1),
(105, 71, 'Images/thompson_3.jpg', 'Пистолет-пулемёт Томпсона с барабанным магазином', 1, 1),
(106, 71, 'Images/thompson_2.jpg', 'Ранний вариант Colt-Thompson обр. 1921 г.', 2, 0),
(107, 71, 'Images/thompson_1.jpg', 'Пистолет-пулемёт Томпсона, общий вид', 3, 0),
(108, 72, 'Images/win1897_1.jpg', 'Winchester Model 1897, общий вид', 1, 1),
(109, 73, 'Images/m1918_bar_1.jpg', 'M1918 BAR, общий вид', 1, 1),
(110, 74, 'Images/stg44_1.jpg', 'StG 44 (MP 44), общий вид', 1, 1),
(111, 74, 'Images/stg44_2.jpg', 'StG 44 в экспозиции музея', 2, 0),
(112, 74, 'Images/stg44_3.jpg', 'Сравнение силуэтов АК и StG 44', 3, 0),
(113, 75, 'Images/mg42_1.jpg', 'Пулемёт MG 42, общий вид', 1, 1),
(114, 75, 'Images/mg42_2.jpg', 'MG 42 на сошках', 2, 0),
(115, 75, 'Images/mg42_3.jpg', 'MG 42 в музейной экспозиции', 3, 0),
(116, 76, 'Images/c96_1.jpg', 'Mauser C96 калибра 7,63 мм, общий вид', 1, 1),
(117, 76, 'Images/c96_2.jpg', 'Mauser C96 в экспозиции музея', 2, 0),
(118, 76, 'Images/c96_3.jpg', 'Авиационная установка из 10 пистолетов Mauser C96 (ПМВ)', 3, 0),
(119, 77, 'Images/deagle_1.jpg', 'Desert Eagle .50 AE, общий вид', 1, 1),
(120, 77, 'Images/deagle_2.jpg', 'Desert Eagle в хромированном исполнении', 2, 0),
(121, 77, 'Images/deagle_3.jpg', 'Desert Eagle .44 Magnum, вид сбоку', 3, 0),
(122, 78, 'Images/fiveseven_1.jpg', 'FN Five-seveN, общий вид', 1, 1),
(123, 78, 'Images/fiveseven_2.jpg', 'FN Five-seveN с магазином 5,7×28 мм', 2, 0),
(124, 78, 'Images/fiveseven_3.jpg', 'FN Five-seveN, вид спереди', 3, 0),
(125, 79, 'Images/sterling_l2_1.jpg', 'Sterling L2A3, общий вид', 1, 1),
(126, 80, 'Images/beretta93r_1.jpg', 'Beretta 93R, общий вид', 1, 1),
(127, 81, 'Images/vz58_1.jpg', 'Sa vz. 58, общий вид', 1, 1),
(128, 82, 'Images/mas36_1.png', 'MAS-36, общий вид', 1, 1),
(129, 83, 'Images/glock18_1.jpg', 'Glock 18, общий вид', 1, 1),
(130, 84, 'Images/sig_p210_1.png', 'SIG P210, общий вид', 1, 1),
(131, 85, 'Images/trg42_1.jpg', 'Sako TRG со складным прикладом и оптикой', 1, 1),
(132, 85, 'Images/trg42_2.jpg', 'Sako TRG-42 (8,6 TKIV 2000) на выставке', 2, 0),
(133, 85, 'Images/trg42_3.jpg', 'Sako TRG-42 на сошках', 3, 0),
(134, 86, 'Images/suomi_kp31_1.jpg', 'Suomi KP/-31, общий вид', 1, 1),
(135, 87, 'Images/ak5_1.png', 'Семейство Ak 5 (A/B/C/D), общий вид', 1, 1),
(136, 87, 'Images/ak5_2.jpg', 'Ak 5, полный профиль', 2, 0),
(137, 87, 'Images/ak5_3.jpg', 'Обслуживание винтовки Ak 5', 3, 0),
(138, 88, 'Images/carl_gustaf_1.jpg', 'Carl Gustaf m/45, общий вид', 1, 1),
(139, 89, 'Images/type89_1.jpg', 'Howa Type 89, общий вид', 1, 1),
(140, 89, 'Images/type89_2.jpg', 'Howa Type 89, ствольная коробка', 2, 0),
(141, 89, 'Images/type89_3.jpg', 'Howa Type 89, переводчик режимов огня', 3, 0),
(142, 90, 'Images/type64_1.jpg', 'Howa Type 64, общий вид', 1, 1);

INSERT INTO roles (IDrole, rCode, rName, rDescription) VALUES
(1, 'guest', 'Гость', 'Просмотр каталога, поиск, фильтрация, сравнение образцов, просмотр графиков и отчётов'),
(2, 'editor', 'Редактор', 'Права гостя, а также добавление, редактирование и удаление образцов оружия, модификаций и эксплуатантов'),
(3, 'admin', 'Администратор', 'Полный доступ: все права редактора, ведение справочников и управление учётными записями пользователей');

INSERT INTO users (IDuser, uLogin, uPasswordHash, uFullName, IDrole, uIsActive, uCreatedAt) VALUES
(1, 'admin', SHA2('admin123', 256), 'Администратор системы', 3, 1, '2026-11-12 10:00:00'),
(2, 'editor', SHA2('editor123', 256), 'Редактор каталога', 2, 1, '2026-11-12 10:05:00'),
(3, 'expert', SHA2('expert123', 256), 'Эксперт-оружейник', 2, 1, '2026-11-14 14:20:00'),
(4, 'guest', SHA2('guest123', 256), 'Гостевой пользователь', 1, 1, '2026-11-12 10:10:00');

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

CREATE TRIGGER tr_weapon_images_before_insert
BEFORE INSERT ON weapon_images
FOR EACH ROW
BEGIN
  SET NEW.imgFilePath = TRIM(NEW.imgFilePath);
  IF NEW.imgFilePath = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Путь к файлу изображения не может быть пустым.';
  END IF;
  IF NEW.imgSortOrder < 1 THEN
    SET NEW.imgSortOrder = 1;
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
