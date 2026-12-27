-- MySQL dump 10.13  Distrib 5.7.11, for Win32 (AMD64)
--
-- Host: localhost    Database: supply_department
-- ------------------------------------------------------
-- Server version	5.7.11

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `departments`
--

DROP TABLE IF EXISTS `departments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `departments` (
  `id_department` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор подразделения',
  `dept_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Наименование подразделения',
  `head_name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'ФИО руководителя подразделения',
  `phone` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Контактный телефон',
  `monthly_budget` decimal(12,2) NOT NULL DEFAULT '0.00' COMMENT 'Месячный бюджет на снабжение, руб.',
  PRIMARY KEY (`id_department`),
  UNIQUE KEY `uq_departments_name` (`dept_name`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Подразделения предприятия';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `departments`
--

LOCK TABLES `departments` WRITE;
/*!40000 ALTER TABLE `departments` DISABLE KEYS */;
INSERT INTO `departments` VALUES (1,'Механический цех № 1','Волков Игорь Николаевич','+7 (391) 245-11-01',450000.00),(2,'Сборочный цех № 2','Лебедев Павел Андреевич','+7 (391) 245-11-02',380000.00),(3,'Электромонтажный участок','Зайцев Максим Олегович','+7 (391) 245-11-03',290000.00),(4,'Ремонтно-механический отдел','Фёдоров Сергей Васильевич','+7 (391) 245-11-04',210000.00),(5,'Участок упаковки и логистики','Козлова Наталья Борисовна','+7 (391) 245-11-05',165000.00),(6,'Отдел главного энергетика','Семёнов Виктор Геннадьевич','+7 (391) 245-11-06',240000.00),(7,'Служба охраны труда и ТБ','Белова Ирина Алексеевна','+7 (391) 245-11-07',140000.00),(8,'Инструментальный цех','Егоров Алексей Дмитриевич','+7 (391) 245-11-08',320000.00);
/*!40000 ALTER TABLE `departments` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_departments_bi
BEFORE INSERT ON departments
FOR EACH ROW
BEGIN
    IF NEW.monthly_budget < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Месячный бюджет подразделения не может быть отрицательным';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_departments_bu
BEFORE UPDATE ON departments
FOR EACH ROW
BEGIN
    IF NEW.monthly_budget < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Месячный бюджет подразделения не может быть отрицательным';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `material_categories`
--

DROP TABLE IF EXISTS `material_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `material_categories` (
  `id_category` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор категории',
  `category_name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Наименование категории ТМЦ',
  `description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Описание категории',
  PRIMARY KEY (`id_category`),
  UNIQUE KEY `uq_categories_name` (`category_name`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Категории ТМЦ';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `material_categories`
--

LOCK TABLES `material_categories` WRITE;
/*!40000 ALTER TABLE `material_categories` DISABLE KEYS */;
INSERT INTO `material_categories` VALUES (1,'Металлопрокат','Листовой, сортовой и трубный прокат из углеродистых и легированных сталей'),(2,'Электрокомпоненты','Кабельно-проводниковая продукция, автоматические выключатели, датчики и реле'),(3,'Крепёжные изделия','Болты, гайки, шайбы, винты, анкеры по ГОСТ и DIN'),(4,'Упаковочные материалы','Стрейч-плёнка, гофротара, полипропиленовая лента, скотч и поддоны'),(5,'Спецодежда и СИЗ','Защитные костюмы, перчатки, каски, очки, респираторы и спецобувь'),(6,'Расходные материалы','Сварочные электроды, отрезные круги, СОЖ, смазочные материалы и ветошь'),(7,'Инструмент и оснастка','Свёрла, фрезы, резцы, измерительный и слесарно-монтажный инструмент');
/*!40000 ALTER TABLE `material_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `material_photos`
--

DROP TABLE IF EXISTS `material_photos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `material_photos` (
  `id_photo` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор фотографии',
  `id_material` int(11) NOT NULL COMMENT 'Ссылка на материал',
  `file_path` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Относительный путь к файлу внутри каталога хранилища фото',
  `original_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Исходное имя загруженного файла',
  `mime_type` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'MIME-тип (image/jpeg, image/png)',
  `file_size` int(11) NOT NULL DEFAULT '0' COMMENT 'Размер сохранённого файла, байт',
  `width_px` int(11) DEFAULT NULL COMMENT 'Ширина, px',
  `height_px` int(11) DEFAULT NULL COMMENT 'Высота, px',
  `caption` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Подпись к фото',
  `sort_order` int(11) NOT NULL DEFAULT '0' COMMENT 'Порядок в галерее',
  `is_primary` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Главное фото (обложка карточки)',
  `uploaded_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Дата и время загрузки',
  `id_user` int(11) DEFAULT NULL COMMENT 'Пользователь, загрузивший фото',
  PRIMARY KEY (`id_photo`),
  UNIQUE KEY `uq_material_photos_path` (`file_path`),
  KEY `idx_mp_material_order` (`id_material`,`sort_order`),
  KEY `idx_mp_user` (`id_user`),
  CONSTRAINT `fk_mp_material` FOREIGN KEY (`id_material`) REFERENCES `materials` (`id_material`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_mp_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Галерея фотографий ТМЦ (метаданные и относительные пути)';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `material_photos`
--

LOCK TABLES `material_photos` WRITE;
/*!40000 ALTER TABLE `material_photos` DISABLE KEYS */;
INSERT INTO `material_photos` VALUES (6,31,'0031/20261224_151932_0fb40959.jpg','ИНС-001.jpg','image/jpeg',172929,750,1000,NULL,1,1,'2026-12-24 15:19:32',1),(7,32,'0032/20261224_151932_61a238d6.jpg','ИНС-002.jpg','image/jpeg',27986,1000,1000,NULL,1,1,'2026-12-24 15:19:32',1),(8,33,'0033/20261224_151932_018ebb9b.jpg','ИНС-003.jpg','image/jpeg',98330,750,1000,NULL,1,1,'2026-12-24 15:19:32',1),(9,34,'0034/20261224_151932_40044c1d.jpg','ИНС-004.jpg','image/jpeg',79083,1000,1000,NULL,1,1,'2026-12-24 15:19:33',1),(10,35,'0035/20261224_151933_f2aafd5e.jpg','ИНС-005.jpg','image/jpeg',21477,560,504,NULL,1,1,'2026-12-24 15:19:33',1),(11,11,'0011/20261224_151933_a25d9b85.jpg','КРП-001.jpg','image/jpeg',83419,750,1000,NULL,1,1,'2026-12-24 15:19:33',1),(12,12,'0012/20261224_151933_6e5accff.jpg','КРП-002.jpg','image/jpeg',176217,750,1000,NULL,1,1,'2026-12-24 15:19:33',1),(13,13,'0013/20261224_151933_f0a9e2f1.jpg','КРП-003.jpg','image/jpeg',79225,631,858,NULL,1,1,'2026-12-24 15:19:33',1),(14,14,'0014/20261224_151933_7a674a12.jpg','КРП-004.jpg','image/jpeg',137853,999,1000,NULL,1,1,'2026-12-24 15:19:33',1),(15,15,'0015/20261224_151933_39ae9be1.jpg','КРП-005.jpg','image/jpeg',69836,750,1000,NULL,1,1,'2026-12-24 15:19:33',1),(16,1,'0001/20261224_151933_691dbab0.jpg','МЕТ-001.jpg','image/jpeg',97154,1000,1000,NULL,1,1,'2026-12-24 15:19:33',1),(17,2,'0002/20261224_151933_025f2aa8.jpg','МЕТ-002.jpg','image/jpeg',98667,750,1000,NULL,1,1,'2026-12-24 15:19:33',1),(18,3,'0003/20261224_151933_e46aae41.jpg','МЕТ-003.jpg','image/jpeg',100484,750,1000,NULL,1,1,'2026-12-24 15:19:33',1),(19,4,'0004/20261224_151933_2c310b71.jpg','МЕТ-004.jpg','image/jpeg',149150,1000,982,NULL,1,1,'2026-12-24 15:19:33',1),(20,5,'0005/20261224_151933_3e1ba011.jpg','МЕТ-005.jpg','image/jpeg',80095,1000,1000,NULL,1,1,'2026-12-24 15:19:33',1),(21,26,'0026/20261224_151933_bd406caf.jpg','РСХ-001.jpg','image/jpeg',79432,1000,667,NULL,1,1,'2026-12-24 15:19:33',1),(22,27,'0027/20261224_151933_c22ff1fa.jpg','РСХ-002.jpg','image/jpeg',158389,1000,667,NULL,1,1,'2026-12-24 15:19:33',1),(23,28,'0028/20261224_151933_7db15023.jpg','РСХ-003.jpg','image/jpeg',102902,820,1000,NULL,1,1,'2026-12-24 15:19:33',1),(24,29,'0029/20261224_151933_0b170c63.jpg','РСХ-004.jpg','image/jpeg',146079,750,1000,NULL,1,1,'2026-12-24 15:19:33',1),(25,30,'0030/20261224_151933_97db4f18.jpg','РСХ-005.jpg','image/jpeg',87420,1000,1000,NULL,1,1,'2026-12-24 15:19:33',1),(26,21,'0021/20261224_151933_1584a9af.jpg','СИЗ-001.jpg','image/jpeg',124710,750,1000,NULL,1,1,'2026-12-24 15:19:33',1),(27,22,'0022/20261224_151933_ff2ccd75.jpg','СИЗ-002.jpg','image/jpeg',67509,773,1000,NULL,1,1,'2026-12-24 15:19:33',1),(28,23,'0023/20261224_151933_598ef491.jpg','СИЗ-003.jpg','image/jpeg',45604,1000,1000,NULL,1,1,'2026-12-24 15:19:33',1),(29,24,'0024/20261224_151933_334eb289.jpg','СИЗ-004.jpg','image/jpeg',63969,1000,933,NULL,1,1,'2026-12-24 15:19:33',1),(30,25,'0025/20261224_151933_c9982f0d.jpg','СИЗ-005.jpg','image/jpeg',138992,750,1000,NULL,1,1,'2026-12-24 15:19:33',1),(31,16,'0016/20261224_151933_b46d5710.jpg','УПК-001.jpg','image/jpeg',136145,750,1000,NULL,1,1,'2026-12-24 15:19:33',1),(32,17,'0017/20261224_151933_cfd37f0c.jpg','УПК-002.jpg','image/jpeg',79476,750,1000,NULL,1,1,'2026-12-24 15:19:33',1),(33,18,'0018/20261224_151933_da0fe721.jpg','УПК-003.jpg','image/jpeg',89558,750,1000,NULL,1,1,'2026-12-24 15:19:33',1),(34,19,'0019/20261224_151933_00b73c7f.jpg','УПК-004.jpg','image/jpeg',60722,450,600,NULL,1,1,'2026-12-24 15:19:33',1),(35,20,'0020/20261224_151933_9c6b8216.jpg','УПК-005.jpg','image/jpeg',70962,1000,1000,NULL,1,1,'2026-12-24 15:19:33',1),(36,6,'0006/20261224_151933_989cfda7.jpg','ЭЛК-001.jpg','image/jpeg',113711,750,1000,NULL,1,1,'2026-12-24 15:19:33',1),(37,7,'0007/20261224_151933_183035aa.jpg','ЭЛК-002.jpg','image/jpeg',160010,750,1000,NULL,1,1,'2026-12-24 15:19:34',1),(38,8,'0008/20261224_151934_8845b291.jpg','ЭЛК-003.jpg','image/jpeg',42429,600,600,NULL,1,1,'2026-12-24 15:19:34',1),(39,9,'0009/20261224_151934_71716145.jpg','ЭЛК-004.jpg','image/jpeg',128017,1000,1000,NULL,1,1,'2026-12-24 15:19:34',1),(40,10,'0010/20261224_151934_54cc17c9.jpg','ЭЛК-005.jpg','image/jpeg',113815,1000,1000,NULL,1,1,'2026-12-24 15:19:34',1);
/*!40000 ALTER TABLE `material_photos` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_material_photos_bi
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_material_photos_bu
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `materials`
--

DROP TABLE IF EXISTS `materials`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `materials` (
  `id_material` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор материала',
  `sku` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Артикул (уникальный код ТМЦ)',
  `material_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Наименование материала',
  `id_category` int(11) NOT NULL COMMENT 'Ссылка на категорию ТМЦ',
  `unit` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Единица измерения (шт, кг, м, л, уп)',
  `min_stock` decimal(12,3) NOT NULL DEFAULT '0.000' COMMENT 'Минимальный неснижаемый остаток',
  `current_stock` decimal(12,3) NOT NULL DEFAULT '0.000' COMMENT 'Текущий остаток на складе',
  `unit_price` decimal(12,2) NOT NULL DEFAULT '0.00' COMMENT 'Учётная цена за единицу, руб.',
  `description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Техническое описание / ГОСТ',
  PRIMARY KEY (`id_material`),
  UNIQUE KEY `uq_materials_sku` (`sku`),
  KEY `idx_materials_name` (`material_name`),
  KEY `idx_materials_cat_name` (`id_category`,`material_name`),
  CONSTRAINT `fk_materials_category` FOREIGN KEY (`id_category`) REFERENCES `material_categories` (`id_category`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=39 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Номенклатура ТМЦ и остатки';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `materials`
--

LOCK TABLES `materials` WRITE;
/*!40000 ALTER TABLE `materials` DISABLE KEYS */;
INSERT INTO `materials` VALUES (1,'МЕТ-001','Лист стальной г/к 4 мм Ст3сп',1,'кг',250.000,613.000,84.50,'ГОСТ 19903-2015, раскрой 1500х6000'),(2,'МЕТ-002','Труба профильная 40х40х3 мм',1,'м',120.000,74.000,310.00,'ГОСТ 30245-2003, сталь Ст3'),(3,'МЕТ-003','Круг калиброванный d20 мм Ст45',1,'кг',150.000,555.000,112.00,'ГОСТ 7417-75'),(4,'МЕТ-004','Уголок стальной 50х50х5 мм',1,'м',80.000,208.000,295.00,'ГОСТ 8509-93'),(5,'МЕТ-005','Лист алюминиевый АМг2 2 мм',1,'кг',60.000,192.000,460.00,'ГОСТ 21631-76'),(6,'ЭЛК-001','Кабель ВВГнг(А)-LS 3х2,5',2,'м',200.000,470.000,118.00,'Медный силовой кабель, 660 В'),(7,'ЭЛК-002','Автомат выкл. 3П 16А ВА47-29',2,'шт',25.000,0.000,490.00,'Характеристика C, 4.5 кА'),(8,'ЭЛК-003','Реле промежуточное 24В DC 4CO',2,'шт',20.000,45.000,640.00,'С цоколем на DIN-рейку'),(9,'ЭЛК-004','Датчик индуктивный М12 PNP NO',2,'шт',15.000,7.000,1450.00,'Дистанция срабатывания 4 мм, IP67'),(10,'ЭЛК-005','Пускатель магнитный ПМЛ-1100 10А',2,'шт',12.000,34.000,1280.00,'Катушка 220В AC'),(11,'КРП-001','Болт М10х40 кл.пр. 8.8 оцинк.',3,'шт',500.000,1100.000,9.50,'ГОСТ 7798-70 / DIN 933'),(12,'КРП-002','Гайка шестигранная М10 оцинк.',3,'шт',500.000,2375.000,4.20,'ГОСТ 5915-70 / DIN 934'),(13,'КРП-003','Шайба плоская М10 усиленная',3,'шт',600.000,3300.000,2.80,'ГОСТ 6958-78'),(14,'КРП-004','Винт с внутр. шестигр. М6х20',3,'шт',400.000,246.000,5.40,'DIN 912, класс прочности 12.9'),(15,'КРП-005','Анкер-болт с гайкой М12х100',3,'шт',100.000,250.000,38.00,'Для бетона и полнотелого кирпича'),(16,'УПК-001','Плёнка стрейч паллетная 500мм 23мкм',4,'шт',30.000,55.000,420.00,'Рулон 2.2 кг, прозрачная'),(17,'УПК-002','Короб гофрокартонный 400х300х250',4,'шт',150.000,555.000,68.00,'Трёхслойный картон Т-23'),(18,'УПК-003','Лента упаковочная ПП 12х0,6 мм',4,'м',1000.000,2850.000,3.50,'Бухта 2000 м, белая'),(19,'УПК-004','Скотч упаковочный 48ммх66м прозр.',4,'шт',80.000,48.000,75.00,'Акриловый клей, 45 мкм'),(20,'УПК-005','Поддон деревянный 1200х800 мм',4,'шт',25.000,69.000,540.00,'Стандарт EUR, 2 сорт'),(21,'СИЗ-001','Перчатки ХБ с ПВХ-точкой 5 нитей',5,'уп',40.000,188.000,260.00,'Упаковка 10 пар, класс 10'),(22,'СИЗ-002','Костюм рабочий летний смесовый',5,'шт',15.000,32.000,2350.00,'Ткань Грета 210 г/м2'),(23,'СИЗ-003','Очки защитные открытые поликарб.',5,'шт',25.000,55.000,210.00,'Покрытие от царапин и запотевания'),(24,'СИЗ-004','Каска защитная белая с храповиком',5,'шт',12.000,33.000,590.00,'ГОСТ EN 397-2012'),(25,'СИЗ-005','Респиратор фильтрующий FFP2 с клапаном',5,'шт',60.000,0.000,95.00,'Защита до 12 ПДК'),(26,'РСХ-001','Электроды сварочные УОНИ-13/55 d3 мм',6,'уп',20.000,47.000,920.00,'Пачка 5 кг'),(27,'РСХ-002','Круг отрезной по металлу 125х1,2х22',6,'шт',100.000,39.000,48.00,'Для УШМ, усиленная сетка'),(28,'РСХ-003','СОЖ полусинтетическая концентрат',6,'л',60.000,156.000,340.00,'Канистра 20 л'),(29,'РСХ-004','Ветошь обтирочная х/б трикотаж',6,'кг',50.000,110.000,135.00,'Брикет прессованный 10 кг'),(30,'РСХ-005','Смазка литиевая Литол-24',6,'кг',18.000,54.000,410.00,'Ведро 18 кг'),(31,'ИНС-001','Сверло спиральное d8 мм Р6М5',7,'шт',30.000,111.000,195.00,'ГОСТ 10902-77, цилиндр. хвостовик'),(32,'ИНС-002','Фреза концевая тв.сплав d10 мм',7,'шт',10.000,7.000,1850.00,'4 зуба, покрытие TiAlN'),(33,'ИНС-003','Штангенциркуль цифровой 0-150 мм',7,'шт',6.000,22.000,2400.00,'Точность 0.01 мм, IP54'),(34,'ИНС-004','Набор ключей комбинированных 6-24 мм',7,'уп',5.000,9.000,3650.00,'18 предметов, Cr-V сталь'),(35,'ИНС-005','Метчик машинно-ручной М10 Р6М5',7,'шт',15.000,84.000,390.00,'Комплект №1+№2, ГОСТ 3266-81');
/*!40000 ALTER TABLE `materials` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_materials_bi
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_materials_bu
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `order_items`
--

DROP TABLE IF EXISTS `order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `order_items` (
  `id_order_item` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор позиции заказа',
  `id_order` int(11) NOT NULL COMMENT 'Ссылка на заказ поставщику',
  `id_material` int(11) NOT NULL COMMENT 'Ссылка на материал',
  `qty_ordered` decimal(12,3) NOT NULL COMMENT 'Заказанное количество',
  `qty_received` decimal(12,3) NOT NULL DEFAULT '0.000' COMMENT 'Принятое на склад количество',
  `unit_price` decimal(12,2) NOT NULL COMMENT 'Закупочная цена за единицу, руб.',
  PRIMARY KEY (`id_order_item`),
  UNIQUE KEY `uq_order_material` (`id_order`,`id_material`),
  KEY `idx_oi_material` (`id_material`),
  CONSTRAINT `fk_oi_material` FOREIGN KEY (`id_material`) REFERENCES `materials` (`id_material`) ON UPDATE CASCADE,
  CONSTRAINT `fk_oi_order` FOREIGN KEY (`id_order`) REFERENCES `purchase_orders` (`id_order`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=79 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Позиции заказов поставщикам';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_items`
--

LOCK TABLES `order_items` WRITE;
/*!40000 ALTER TABLE `order_items` DISABLE KEYS */;
INSERT INTO `order_items` VALUES (1,1,3,75.000,75.000,114.65),(2,1,2,180.000,180.000,317.46),(3,1,13,900.000,900.000,2.68),(4,2,6,100.000,100.000,118.06),(5,2,10,6.000,6.000,1287.84),(6,2,12,750.000,750.000,4.26),(7,3,12,500.000,500.000,4.33),(8,3,14,200.000,200.000,5.54),(9,3,24,6.000,6.000,601.69),(10,4,17,150.000,150.000,65.30),(11,4,20,25.000,25.000,518.22),(12,4,30,18.000,18.000,414.25),(13,5,25,60.000,60.000,91.00),(14,5,21,40.000,40.000,268.56),(15,5,35,23.000,23.000,405.03),(16,6,26,10.000,10.000,945.12),(17,6,30,9.000,9.000,424.57),(18,6,22,8.000,8.000,2321.83),(19,7,32,5.000,5.000,1881.48),(20,7,33,9.000,9.000,2504.80),(21,7,12,750.000,750.000,4.02),(22,8,2,120.000,120.000,325.18),(23,8,4,120.000,120.000,300.55),(24,8,18,500.000,500.000,3.56),(25,9,6,200.000,0.000,112.88),(26,9,8,30.000,0.000,664.09),(27,9,18,1000.000,0.000,3.40),(28,10,14,200.000,200.000,5.26),(29,10,12,750.000,750.000,4.22),(30,10,9,23.000,23.000,1462.26),(31,11,18,1500.000,1500.000,3.50),(32,11,17,75.000,75.000,70.46),(33,11,5,30.000,30.000,465.86),(34,12,24,12.000,12.000,591.72),(35,12,25,90.000,90.000,98.43),(36,12,20,13.000,13.000,549.74),(37,13,28,60.000,60.000,328.38),(38,13,26,10.000,10.000,961.75),(39,13,10,18.000,18.000,1249.71),(40,14,35,23.000,23.000,382.14),(41,14,31,45.000,45.000,195.15),(42,14,28,30.000,30.000,328.20),(43,15,5,30.000,30.000,442.15),(44,15,3,150.000,150.000,116.24),(45,15,21,40.000,40.000,253.23),(46,16,6,100.000,100.000,123.64),(47,16,9,23.000,23.000,1488.55),(48,16,32,5.000,5.000,1879.55),(49,17,13,900.000,900.000,2.87),(50,17,14,600.000,600.000,5.24),(51,17,7,25.000,25.000,485.05),(52,18,20,13.000,7.000,525.13),(53,18,19,80.000,40.000,71.41),(54,18,4,120.000,0.000,287.04),(55,19,21,20.000,20.000,270.54),(56,19,25,60.000,60.000,90.92),(57,19,8,10.000,10.000,625.82),(58,20,30,27.000,14.000,413.12),(59,20,27,50.000,25.000,49.37),(60,20,24,12.000,0.000,571.73),(61,21,33,6.000,0.000,2487.32),(62,21,34,10.000,0.000,3713.28),(63,21,14,600.000,0.000,5.18),(64,22,1,125.000,63.000,84.81),(65,22,2,60.000,30.000,307.58),(66,22,12,500.000,0.000,4.18),(67,23,10,18.000,0.000,1343.91),(68,23,6,100.000,0.000,123.53),(69,23,2,60.000,0.000,299.66),(70,24,12,250.000,0.000,4.06),(71,24,14,200.000,0.000,5.66),(72,24,34,5.000,0.000,3805.68);
/*!40000 ALTER TABLE `order_items` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_order_items_bi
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_order_items_ai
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_order_items_bu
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_order_items_au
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_order_items_ad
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `purchase_orders`
--

DROP TABLE IF EXISTS `purchase_orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `purchase_orders` (
  `id_order` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор заказа поставщику',
  `order_number` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Номер заказа поставщику',
  `id_supplier` int(11) NOT NULL COMMENT 'Ссылка на поставщика',
  `id_user` int(11) NOT NULL COMMENT 'Ответственный менеджер',
  `order_date` date NOT NULL COMMENT 'Дата оформления заказа',
  `expected_date` date NOT NULL COMMENT 'Плановая дата поставки',
  `status` enum('Черновик','Отправлен','Частично поставлен','Поставлен','Отменён') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Черновик' COMMENT 'Статус заказа',
  `total_amount` decimal(14,2) NOT NULL DEFAULT '0.00' COMMENT 'Общая сумма заказа, руб.',
  `comment` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Примечание к заказу',
  PRIMARY KEY (`id_order`),
  UNIQUE KEY `uq_orders_number` (`order_number`),
  KEY `idx_po_supplier` (`id_supplier`),
  KEY `idx_po_user` (`id_user`),
  KEY `idx_po_date_status` (`order_date`,`status`),
  CONSTRAINT `fk_po_supplier` FOREIGN KEY (`id_supplier`) REFERENCES `suppliers` (`id_supplier`) ON UPDATE CASCADE,
  CONSTRAINT `fk_po_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Заказы на закупку поставщикам';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchase_orders`
--

LOCK TABLES `purchase_orders` WRITE;
/*!40000 ALTER TABLE `purchase_orders` DISABLE KEYS */;
INSERT INTO `purchase_orders` VALUES (1,'ЗК-2026-0001',1,2,'2026-05-04','2026-05-10','Поставлен',68153.55,'Плановая закупка ТМЦ (металлопрокат)'),(2,'ЗК-2026-0002',2,4,'2026-05-12','2026-05-23','Поставлен',22728.04,'Плановая закупка ТМЦ (электрокомпоненты)'),(3,'ЗК-2026-0003',10,2,'2026-05-20','2026-06-02','Поставлен',6883.14,'Плановая закупка ТМЦ (крепёжные изделия)'),(4,'ЗК-2026-0004',12,4,'2026-06-04','2026-06-14','Поставлен',30207.00,'Плановая закупка ТМЦ (упаковочные материалы)'),(5,'ЗК-2026-0005',10,2,'2026-06-12','2026-06-17','Поставлен',25518.09,'Плановая закупка ТМЦ (спецодежда и сиз)'),(6,'ЗК-2026-0006',6,4,'2026-06-20','2026-06-30','Поставлен',31846.97,'Плановая закупка ТМЦ (расходные материалы)'),(7,'ЗК-2026-0007',1,2,'2026-07-04','2026-07-16','Поставлен',34965.60,'Плановая закупка ТМЦ (инструмент и оснастка)'),(8,'ЗК-2026-0008',1,4,'2026-07-12','2026-07-19','Поставлен',76867.60,'Плановая закупка ТМЦ (металлопрокат)'),(9,'ЗК-2026-0009',2,2,'2026-07-20','2026-07-25','Отменён',45898.70,'Плановая закупка ТМЦ (электрокомпоненты)'),(10,'ЗК-2026-0010',10,4,'2026-08-04','2026-08-16','Поставлен',37848.98,'Плановая закупка ТМЦ (крепёжные изделия)'),(11,'ЗК-2026-0011',12,2,'2026-08-12','2026-08-26','Поставлен',24510.30,'Плановая закупка ТМЦ (упаковочные материалы)'),(12,'ЗК-2026-0012',5,4,'2026-08-20','2026-08-31','Поставлен',23105.96,'Плановая закупка ТМЦ (спецодежда и сиз)'),(13,'ЗК-2026-0013',11,2,'2026-09-04','2026-09-10','Поставлен',51815.08,'Плановая закупка ТМЦ (расходные материалы)'),(14,'ЗК-2026-0014',7,4,'2026-09-12','2026-09-25','Поставлен',27416.97,'Плановая закупка ТМЦ (инструмент и оснастка)'),(15,'ЗК-2026-0015',1,2,'2026-09-20','2026-09-27','Поставлен',40829.70,'Плановая закупка ТМЦ (металлопрокат)'),(16,'ЗК-2026-0016',2,4,'2026-10-04','2026-10-12','Поставлен',55998.40,'Плановая закупка ТМЦ (электрокомпоненты)'),(17,'ЗК-2026-0017',3,2,'2026-10-12','2026-10-25','Поставлен',17853.25,'Плановая закупка ТМЦ (крепёжные изделия)'),(18,'ЗК-2026-0018',12,4,'2026-10-20','2026-10-30','Частично поставлен',46984.29,'Плановая закупка ТМЦ (упаковочные материалы)'),(19,'ЗК-2026-0019',5,2,'2026-11-04','2026-11-12','Поставлен',17124.20,'Плановая закупка ТМЦ (спецодежда и сиз)'),(20,'ЗК-2026-0020',6,4,'2026-11-12','2026-11-24','Частично поставлен',20483.50,'Плановая закупка ТМЦ (расходные материалы)'),(21,'ЗК-2026-0021',1,2,'2026-11-20','2026-11-26','Отправлен',55164.72,'Плановая закупка ТМЦ (инструмент и оснастка)'),(22,'ЗК-2026-0022',8,4,'2026-12-04','2026-12-15','Частично поставлен',31146.05,'Плановая закупка ТМЦ (металлопрокат)'),(23,'ЗК-2026-0023',9,2,'2026-12-12','2026-12-18','Отправлен',54522.98,'Плановая закупка ТМЦ (электрокомпоненты)'),(24,'ЗК-2026-0024',10,4,'2026-12-17','2026-12-29','Черновик',21175.40,'Плановая закупка ТМЦ (крепёжные изделия)');
/*!40000 ALTER TABLE `purchase_orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `request_items`
--

DROP TABLE IF EXISTS `request_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `request_items` (
  `id_request_item` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор позиции заявки',
  `id_request` int(11) NOT NULL COMMENT 'Ссылка на заявку',
  `id_material` int(11) NOT NULL COMMENT 'Ссылка на материал',
  `qty_requested` decimal(12,3) NOT NULL COMMENT 'Запрошенное количество',
  `qty_issued` decimal(12,3) NOT NULL DEFAULT '0.000' COMMENT 'Фактически выданное количество',
  PRIMARY KEY (`id_request_item`),
  UNIQUE KEY `uq_request_material` (`id_request`,`id_material`),
  KEY `idx_ri_material` (`id_material`),
  CONSTRAINT `fk_ri_material` FOREIGN KEY (`id_material`) REFERENCES `materials` (`id_material`) ON UPDATE CASCADE,
  CONSTRAINT `fk_ri_request` FOREIGN KEY (`id_request`) REFERENCES `supply_requests` (`id_request`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=66 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Позиции заявок подразделений';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `request_items`
--

LOCK TABLES `request_items` WRITE;
/*!40000 ALTER TABLE `request_items` DISABLE KEYS */;
INSERT INTO `request_items` VALUES (1,1,28,24.000,24.000),(2,1,32,4.000,4.000),(3,1,10,5.000,5.000),(4,2,14,160.000,160.000),(5,2,4,32.000,32.000),(6,3,21,16.000,16.000),(7,3,4,32.000,32.000),(8,3,31,12.000,12.000),(9,4,33,2.000,2.000),(10,4,6,80.000,80.000),(11,5,5,24.000,24.000),(12,5,16,12.000,12.000),(13,5,26,8.000,8.000),(14,6,16,12.000,12.000),(15,6,3,60.000,60.000),(16,7,34,2.000,2.000),(17,7,21,16.000,16.000),(18,7,17,60.000,60.000),(19,8,21,16.000,16.000),(20,8,16,12.000,12.000),(21,9,9,6.000,6.000),(22,9,20,10.000,10.000),(23,9,30,7.000,7.000),(24,10,1,100.000,100.000),(25,10,30,7.000,7.000),(26,11,35,6.000,0.000),(27,11,14,160.000,0.000),(28,11,33,2.000,0.000),(29,12,23,10.000,10.000),(30,12,5,24.000,24.000),(31,13,19,32.000,32.000),(32,13,11,200.000,200.000),(33,13,29,20.000,20.000),(34,14,34,2.000,2.000),(35,14,1,100.000,100.000),(36,15,7,10.000,10.000),(37,15,9,6.000,6.000),(38,15,17,60.000,60.000),(39,16,10,5.000,5.000),(40,16,18,400.000,400.000),(41,17,14,160.000,160.000),(42,17,22,6.000,6.000),(43,17,17,60.000,60.000),(44,18,4,32.000,16.000),(45,18,6,80.000,0.000),(46,19,3,60.000,60.000),(47,19,1,100.000,100.000),(48,19,22,6.000,6.000),(49,20,17,60.000,30.000),(50,20,11,200.000,0.000),(51,21,28,24.000,0.000),(52,21,1,100.000,0.000),(53,21,8,8.000,0.000),(54,22,10,5.000,3.000),(55,22,35,6.000,0.000),(56,23,10,5.000,0.000),(57,23,28,24.000,0.000),(58,23,9,6.000,0.000),(59,24,24,5.000,0.000),(60,24,3,60.000,0.000);
/*!40000 ALTER TABLE `request_items` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_request_items_bi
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_request_items_bu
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `roles` (
  `id_role` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор роли',
  `role_code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Системный код роли (admin, manager, storekeeper)',
  `role_name` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Наименование роли',
  `description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Описание полномочий роли',
  PRIMARY KEY (`id_role`),
  UNIQUE KEY `uq_roles_code` (`role_code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Роли пользователей системы';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES (1,'admin','Администратор','Полный доступ: управление пользователями, ролями, справочниками и резервным копированием БД'),(2,'manager','Менеджер по снабжению','Ведение номенклатуры, поставщиков, заявок подразделений, заказов на закупку и отчётности'),(3,'storekeeper','Кладовщик','Приёмка поставок от поставщиков, выдача ТМЦ по заявкам, ведение складского учёта');
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stock_movements`
--

DROP TABLE IF EXISTS `stock_movements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `stock_movements` (
  `id_movement` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор складской операции',
  `doc_number` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Номер первичного документа (накладной)',
  `movement_type` enum('Приход','Расход') COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Тип операции (Приход / Расход)',
  `movement_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Дата и время операции',
  `id_material` int(11) NOT NULL COMMENT 'Ссылка на материал',
  `quantity` decimal(12,3) NOT NULL COMMENT 'Количество по операции',
  `unit_price` decimal(12,2) NOT NULL COMMENT 'Цена единицы по документу, руб.',
  `id_order` int(11) DEFAULT NULL COMMENT 'Ссылка на заказ поставщику (для прихода)',
  `id_department` int(11) DEFAULT NULL COMMENT 'Ссылка на подразделение (для расхода)',
  `id_request` int(11) DEFAULT NULL COMMENT 'Ссылка на заявку подразделения (опционально)',
  `id_user` int(11) NOT NULL COMMENT 'Сотрудник, оформивший операцию',
  `notes` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Примечание к операции',
  PRIMARY KEY (`id_movement`),
  KEY `idx_sm_date_type` (`movement_date`,`movement_type`),
  KEY `idx_sm_material` (`id_material`),
  KEY `idx_sm_order` (`id_order`),
  KEY `idx_sm_department` (`id_department`),
  KEY `idx_sm_request` (`id_request`),
  KEY `idx_sm_user` (`id_user`),
  CONSTRAINT `fk_sm_department` FOREIGN KEY (`id_department`) REFERENCES `departments` (`id_department`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_sm_material` FOREIGN KEY (`id_material`) REFERENCES `materials` (`id_material`) ON UPDATE CASCADE,
  CONSTRAINT `fk_sm_order` FOREIGN KEY (`id_order`) REFERENCES `purchase_orders` (`id_order`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_sm_request` FOREIGN KEY (`id_request`) REFERENCES `supply_requests` (`id_request`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_sm_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=172 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Журнал движения ТМЦ на складе';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stock_movements`
--

LOCK TABLES `stock_movements` WRITE;
/*!40000 ALTER TABLE `stock_movements` DISABLE KEYS */;
INSERT INTO `stock_movements` VALUES (1,'ПН-НАЧ-001','Приход','2026-05-01 09:05:00',1,850.000,84.50,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(2,'ПН-НАЧ-002','Приход','2026-05-01 09:10:00',2,300.000,310.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(3,'ПН-НАЧ-003','Приход','2026-05-01 09:15:00',3,450.000,112.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(4,'ПН-НАЧ-004','Приход','2026-05-01 09:20:00',4,256.000,295.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(5,'ПН-НАЧ-005','Приход','2026-05-01 09:25:00',5,180.000,460.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(6,'ПН-НАЧ-006','Приход','2026-05-01 09:30:00',6,520.000,118.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(7,'ПН-НАЧ-007','Приход','2026-05-01 09:35:00',7,65.000,490.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(8,'ПН-НАЧ-008','Приход','2026-05-01 09:40:00',8,50.000,640.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(9,'ПН-НАЧ-009','Приход','2026-05-01 09:45:00',9,45.000,1450.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(10,'ПН-НАЧ-010','Приход','2026-05-01 09:50:00',10,39.000,1280.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(11,'ПН-НАЧ-011','Приход','2026-05-01 09:55:00',11,1300.000,9.50,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(12,'ПН-НАЧ-012','Приход','2026-05-01 10:00:00',12,1250.000,4.20,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(13,'ПН-НАЧ-013','Приход','2026-05-01 10:05:00',13,1500.000,2.80,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(14,'ПН-НАЧ-014','Приход','2026-05-01 10:10:00',14,1200.000,5.40,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(15,'ПН-НАЧ-015','Приход','2026-05-01 10:15:00',15,250.000,38.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(16,'ПН-НАЧ-016','Приход','2026-05-01 10:20:00',16,102.000,420.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(17,'ПН-НАЧ-017','Приход','2026-05-01 10:25:00',17,540.000,68.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(18,'ПН-НАЧ-018','Приход','2026-05-01 10:30:00',18,2600.000,3.50,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(19,'ПН-НАЧ-019','Приход','2026-05-01 10:35:00',19,208.000,75.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(20,'ПН-НАЧ-020','Приход','2026-05-01 10:40:00',20,65.000,540.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(21,'ПН-НАЧ-021','Приход','2026-05-01 10:45:00',21,136.000,260.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(22,'ПН-НАЧ-022','Приход','2026-05-01 10:50:00',22,45.000,2350.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(23,'ПН-НАЧ-023','Приход','2026-05-01 10:55:00',23,65.000,210.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(24,'ПН-НАЧ-024','Приход','2026-05-01 11:00:00',24,30.000,590.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(25,'ПН-НАЧ-025','Приход','2026-05-01 11:05:00',25,150.000,95.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(26,'ПН-НАЧ-026','Приход','2026-05-01 11:10:00',26,52.000,920.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(27,'ПН-НАЧ-027','Приход','2026-05-01 11:15:00',27,250.000,48.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(28,'ПН-НАЧ-028','Приход','2026-05-01 11:20:00',28,156.000,340.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(29,'ПН-НАЧ-029','Приход','2026-05-01 11:25:00',29,130.000,135.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(30,'ПН-НАЧ-030','Приход','2026-05-01 11:30:00',30,54.000,410.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(31,'ПН-НАЧ-031','Приход','2026-05-01 11:35:00',31,78.000,195.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(32,'ПН-НАЧ-032','Приход','2026-05-01 11:40:00',32,26.000,1850.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(33,'ПН-НАЧ-033','Приход','2026-05-01 11:45:00',33,15.000,2400.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(34,'ПН-НАЧ-034','Приход','2026-05-01 11:50:00',34,15.000,3650.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(35,'ПН-НАЧ-035','Приход','2026-05-01 11:55:00',35,38.000,390.00,NULL,NULL,NULL,3,'Ввод начальных остатков склада'),(36,'РН-2026-0002','Расход','2026-05-04 14:02:00',32,4.000,1850.00,NULL,1,1,3,'Выдача подразделению по заявке ЗВ-2026-0001'),(37,'РН-2026-0003','Расход','2026-05-04 14:03:00',10,5.000,1280.00,NULL,1,1,5,'Выдача подразделению по заявке ЗВ-2026-0001'),(38,'РН-2026-0001','Расход','2026-05-06 14:01:00',28,24.000,340.00,NULL,1,1,5,'Выдача подразделению по заявке ЗВ-2026-0001'),(39,'ПН-2026-0002','Приход','2026-05-08 10:02:00',2,180.000,317.46,1,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0001'),(40,'ПН-2026-0001','Приход','2026-05-09 10:01:00',3,75.000,114.65,1,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0001'),(41,'ПН-2026-0003','Приход','2026-05-12 10:03:00',13,900.000,2.68,1,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0001'),(42,'ПН-2026-0006','Приход','2026-05-15 10:06:00',12,750.000,4.26,2,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0002'),(43,'РН-2026-0005','Расход','2026-05-15 14:05:00',4,32.000,295.00,NULL,2,2,5,'Выдача подразделению по заявке ЗВ-2026-0002'),(44,'ПН-2026-0004','Приход','2026-05-16 10:04:00',6,100.000,118.06,2,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0002'),(45,'РН-2026-0004','Расход','2026-05-16 14:04:00',14,160.000,5.40,NULL,2,2,3,'Выдача подразделению по заявке ЗВ-2026-0002'),(46,'ПН-2026-0005','Приход','2026-05-20 10:05:00',10,6.000,1287.84,2,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0002'),(47,'РН-2026-0008','Расход','2026-05-22 14:08:00',31,12.000,195.00,NULL,3,3,3,'Выдача подразделению по заявке ЗВ-2026-0003'),(48,'РН-2026-0006','Расход','2026-05-24 14:06:00',21,16.000,260.00,NULL,3,3,3,'Выдача подразделению по заявке ЗВ-2026-0003'),(49,'ПН-2026-0007','Приход','2026-05-25 10:07:00',12,500.000,4.33,3,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0003'),(50,'РН-2026-0007','Расход','2026-05-25 14:07:00',4,32.000,295.00,NULL,3,3,5,'Выдача подразделению по заявке ЗВ-2026-0003'),(51,'ПН-2026-0009','Приход','2026-05-26 10:09:00',24,6.000,601.69,3,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0003'),(52,'ПН-2026-0008','Приход','2026-05-27 10:08:00',14,200.000,5.54,3,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0003'),(53,'РН-2026-0010','Расход','2026-06-05 14:10:00',6,80.000,118.00,NULL,4,4,3,'Выдача подразделению по заявке ЗВ-2026-0004'),(54,'РН-2026-0009','Расход','2026-06-07 14:09:00',33,2.000,2400.00,NULL,4,4,5,'Выдача подразделению по заявке ЗВ-2026-0004'),(55,'ПН-2026-0012','Приход','2026-06-08 10:12:00',30,18.000,414.25,4,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0004'),(56,'ПН-2026-0010','Приход','2026-06-11 10:10:00',17,150.000,65.30,4,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0004'),(57,'ПН-2026-0011','Приход','2026-06-12 10:11:00',20,25.000,518.22,4,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0004'),(58,'РН-2026-0012','Расход','2026-06-13 14:12:00',16,12.000,420.00,NULL,5,5,3,'Выдача подразделению по заявке ЗВ-2026-0005'),(59,'РН-2026-0011','Расход','2026-06-15 14:11:00',5,24.000,460.00,NULL,5,5,5,'Выдача подразделению по заявке ЗВ-2026-0005'),(60,'ПН-2026-0013','Приход','2026-06-16 10:13:00',25,60.000,91.00,5,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0005'),(61,'ПН-2026-0014','Приход','2026-06-16 10:14:00',21,40.000,268.56,5,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0005'),(62,'ПН-2026-0015','Приход','2026-06-16 10:15:00',35,23.000,405.03,5,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0005'),(63,'РН-2026-0013','Расход','2026-06-16 14:13:00',26,8.000,920.00,NULL,5,5,5,'Выдача подразделению по заявке ЗВ-2026-0005'),(64,'РН-2026-0014','Расход','2026-06-22 14:14:00',16,12.000,420.00,NULL,6,6,3,'Выдача подразделению по заявке ЗВ-2026-0006'),(65,'ПН-2026-0017','Приход','2026-06-23 10:17:00',30,9.000,424.57,6,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0006'),(66,'РН-2026-0015','Расход','2026-06-23 14:15:00',3,60.000,112.00,NULL,6,6,5,'Выдача подразделению по заявке ЗВ-2026-0006'),(67,'ПН-2026-0018','Приход','2026-06-24 10:18:00',22,8.000,2321.83,6,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0006'),(68,'ПН-2026-0016','Приход','2026-06-26 10:16:00',26,10.000,945.12,6,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0006'),(69,'РН-2026-0018','Расход','2026-07-04 14:18:00',17,60.000,68.00,NULL,7,7,3,'Выдача подразделению по заявке ЗВ-2026-0007'),(70,'РН-2026-0016','Расход','2026-07-06 14:16:00',34,2.000,3650.00,NULL,7,7,3,'Выдача подразделению по заявке ЗВ-2026-0007'),(71,'РН-2026-0017','Расход','2026-07-07 14:17:00',21,16.000,260.00,NULL,7,7,5,'Выдача подразделению по заявке ЗВ-2026-0007'),(72,'ПН-2026-0020','Приход','2026-07-09 10:20:00',33,9.000,2504.80,7,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0007'),(73,'ПН-2026-0021','Приход','2026-07-10 10:21:00',12,750.000,4.02,7,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0007'),(74,'ПН-2026-0019','Приход','2026-07-12 10:19:00',32,5.000,1881.48,7,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0007'),(75,'РН-2026-0019','Расход','2026-07-15 14:19:00',21,16.000,260.00,NULL,8,8,5,'Выдача подразделению по заявке ЗВ-2026-0008'),(76,'РН-2026-0020','Расход','2026-07-15 14:20:00',16,12.000,420.00,NULL,8,8,3,'Выдача подразделению по заявке ЗВ-2026-0008'),(77,'ПН-2026-0024','Приход','2026-07-16 10:24:00',18,500.000,3.56,8,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0008'),(78,'ПН-2026-0022','Приход','2026-07-20 10:22:00',2,120.000,325.18,8,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0008'),(79,'ПН-2026-0023','Приход','2026-07-20 10:23:00',4,120.000,300.55,8,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0008'),(80,'РН-2026-0021','Расход','2026-07-22 14:21:00',9,6.000,1450.00,NULL,1,9,5,'Выдача подразделению по заявке ЗВ-2026-0009'),(81,'РН-2026-0022','Расход','2026-07-24 14:22:00',20,10.000,540.00,NULL,1,9,3,'Выдача подразделению по заявке ЗВ-2026-0009'),(82,'РН-2026-0023','Расход','2026-07-24 14:23:00',30,7.000,410.00,NULL,1,9,5,'Выдача подразделению по заявке ЗВ-2026-0009'),(83,'РН-2026-0025','Расход','2026-08-06 14:25:00',30,7.000,410.00,NULL,2,10,5,'Выдача подразделению по заявке ЗВ-2026-0010'),(84,'РН-2026-0024','Расход','2026-08-07 14:24:00',1,100.000,84.50,NULL,2,10,3,'Выдача подразделению по заявке ЗВ-2026-0010'),(85,'ПН-2026-0029','Приход','2026-08-08 10:29:00',12,750.000,4.22,10,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0010'),(86,'ПН-2026-0028','Приход','2026-08-09 10:28:00',14,200.000,5.26,10,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0010'),(87,'ПН-2026-0030','Приход','2026-08-12 10:30:00',9,23.000,1462.26,10,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0010'),(88,'ПН-2026-0031','Приход','2026-08-15 10:31:00',18,1500.000,3.50,11,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0011'),(89,'ПН-2026-0033','Приход','2026-08-15 10:33:00',5,30.000,465.86,11,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0011'),(90,'ПН-2026-0032','Приход','2026-08-18 10:32:00',17,75.000,70.46,11,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0011'),(91,'ПН-2026-0035','Приход','2026-08-24 10:35:00',25,90.000,98.43,12,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0012'),(92,'ПН-2026-0036','Приход','2026-08-24 10:36:00',20,13.000,549.74,12,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0012'),(93,'РН-2026-0030','Расход','2026-08-24 14:30:00',5,24.000,460.00,NULL,4,12,3,'Выдача подразделению по заявке ЗВ-2026-0012'),(94,'РН-2026-0029','Расход','2026-08-25 14:29:00',23,10.000,210.00,NULL,4,12,5,'Выдача подразделению по заявке ЗВ-2026-0012'),(95,'ПН-2026-0034','Приход','2026-08-26 10:34:00',24,12.000,591.72,12,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0012'),(96,'РН-2026-0031','Расход','2026-09-05 14:31:00',19,32.000,75.00,NULL,5,13,5,'Выдача подразделению по заявке ЗВ-2026-0013'),(97,'РН-2026-0032','Расход','2026-09-05 14:32:00',11,200.000,9.50,NULL,5,13,3,'Выдача подразделению по заявке ЗВ-2026-0013'),(98,'РН-2026-0033','Расход','2026-09-07 14:33:00',29,20.000,135.00,NULL,5,13,5,'Выдача подразделению по заявке ЗВ-2026-0013'),(99,'ПН-2026-0038','Приход','2026-09-09 10:38:00',26,10.000,961.75,13,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0013'),(100,'ПН-2026-0039','Приход','2026-09-09 10:39:00',10,18.000,1249.71,13,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0013'),(101,'ПН-2026-0037','Приход','2026-09-10 10:37:00',28,60.000,328.38,13,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0013'),(102,'РН-2026-0035','Расход','2026-09-14 14:35:00',1,100.000,84.50,NULL,6,14,5,'Выдача подразделению по заявке ЗВ-2026-0014'),(103,'ПН-2026-0042','Приход','2026-09-15 10:42:00',28,30.000,328.20,14,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0014'),(104,'ПН-2026-0040','Приход','2026-09-16 10:40:00',35,23.000,382.14,14,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0014'),(105,'ПН-2026-0041','Приход','2026-09-16 10:41:00',31,45.000,195.15,14,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0014'),(106,'РН-2026-0034','Расход','2026-09-16 14:34:00',34,2.000,3650.00,NULL,6,14,3,'Выдача подразделению по заявке ЗВ-2026-0014'),(107,'РН-2026-0038','Расход','2026-09-22 14:38:00',17,60.000,68.00,NULL,7,15,3,'Выдача подразделению по заявке ЗВ-2026-0015'),(108,'ПН-2026-0044','Приход','2026-09-24 10:44:00',3,150.000,116.24,15,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0015'),(109,'РН-2026-0036','Расход','2026-09-24 14:36:00',7,10.000,490.00,NULL,7,15,3,'Выдача подразделению по заявке ЗВ-2026-0015'),(110,'РН-2026-0037','Расход','2026-09-25 14:37:00',9,6.000,1450.00,NULL,7,15,5,'Выдача подразделению по заявке ЗВ-2026-0015'),(111,'ПН-2026-0045','Приход','2026-09-26 10:45:00',21,40.000,253.23,15,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0015'),(112,'ПН-2026-0043','Приход','2026-09-28 10:43:00',5,30.000,442.15,15,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0015'),(113,'РН-2026-0039','Расход','2026-10-06 14:39:00',10,5.000,1280.00,NULL,8,16,5,'Выдача подразделению по заявке ЗВ-2026-0016'),(114,'РН-2026-0040','Расход','2026-10-06 14:40:00',18,400.000,3.50,NULL,8,16,3,'Выдача подразделению по заявке ЗВ-2026-0016'),(115,'ПН-2026-0048','Приход','2026-10-07 10:48:00',32,5.000,1879.55,16,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0016'),(116,'ПН-2026-0046','Приход','2026-10-09 10:46:00',6,100.000,123.64,16,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0016'),(117,'ПН-2026-0047','Приход','2026-10-09 10:47:00',9,23.000,1488.55,16,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0016'),(118,'РН-2026-0041','Расход','2026-10-14 14:41:00',14,160.000,5.40,NULL,1,17,5,'Выдача подразделению по заявке ЗВ-2026-0017'),(119,'РН-2026-0043','Расход','2026-10-15 14:43:00',17,60.000,68.00,NULL,1,17,5,'Выдача подразделению по заявке ЗВ-2026-0017'),(120,'РН-2026-0042','Расход','2026-10-16 14:42:00',22,6.000,2350.00,NULL,1,17,3,'Выдача подразделению по заявке ЗВ-2026-0017'),(121,'ПН-2026-0050','Приход','2026-10-17 10:00:00',14,600.000,5.24,17,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0017'),(122,'ПН-2026-0049','Приход','2026-10-17 10:49:00',13,900.000,2.87,17,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0017'),(123,'ПН-2026-0051','Приход','2026-10-20 10:01:00',7,25.000,485.05,17,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0017'),(124,'РН-2026-0044','Расход','2026-10-25 14:44:00',4,16.000,295.00,NULL,2,18,3,'Выдача подразделению по заявке ЗВ-2026-0018'),(125,'ПН-2026-0053','Приход','2026-10-26 10:03:00',19,40.000,71.41,18,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0018'),(126,'ПН-2026-0052','Приход','2026-10-27 10:02:00',20,7.000,525.13,18,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0018'),(127,'РН-2026-0048','Расход','2026-11-05 14:48:00',22,6.000,2350.00,NULL,3,19,3,'Выдача подразделению по заявке ЗВ-2026-0019'),(128,'РН-2026-0046','Расход','2026-11-07 14:46:00',3,60.000,112.00,NULL,3,19,3,'Выдача подразделению по заявке ЗВ-2026-0019'),(129,'РН-2026-0047','Расход','2026-11-07 14:47:00',1,100.000,84.50,NULL,3,19,5,'Выдача подразделению по заявке ЗВ-2026-0019'),(130,'ПН-2026-0057','Приход','2026-11-09 10:07:00',8,10.000,625.82,19,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0019'),(131,'ПН-2026-0056','Приход','2026-11-11 10:06:00',25,60.000,90.92,19,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0019'),(132,'ПН-2026-0055','Приход','2026-11-12 10:05:00',21,20.000,270.54,19,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0019'),(133,'ПН-2026-0058','Приход','2026-11-15 10:08:00',30,14.000,413.12,20,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0020'),(134,'ПН-2026-0059','Приход','2026-11-15 10:09:00',27,25.000,49.37,20,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0020'),(135,'РН-2026-0049','Расход','2026-11-16 14:49:00',17,30.000,68.00,NULL,4,20,5,'Выдача подразделению по заявке ЗВ-2026-0020'),(136,'РН-2026-0054','Расход','2026-12-05 14:04:00',10,3.000,1280.00,NULL,6,22,3,'Выдача подразделению по заявке ЗВ-2026-0022'),(137,'ПН-2026-0065','Приход','2026-12-08 10:15:00',2,30.000,307.58,22,NULL,NULL,3,'Приёмка ТМЦ по заказу ЗК-2026-0022'),(138,'ПН-2026-0064','Приход','2026-12-09 10:14:00',1,63.000,84.81,22,NULL,NULL,5,'Приёмка ТМЦ по заказу ЗК-2026-0022'),(139,'РН-ЦЕХ-002','Расход','2026-12-15 11:14:00',4,88.000,295.00,NULL,4,NULL,5,'Отпуск по лимитно-заборной карте'),(140,'РН-ЦЕХ-003','Расход','2026-12-15 11:21:00',6,170.000,118.00,NULL,6,NULL,5,'Отпуск по лимитно-заборной карте'),(141,'РН-ЦЕХ-005','Расход','2026-12-15 11:35:00',8,15.000,640.00,NULL,8,NULL,5,'Отпуск по лимитно-заборной карте'),(142,'РН-ЦЕХ-007','Расход','2026-12-15 11:49:00',10,16.000,1280.00,NULL,2,NULL,5,'Отпуск по лимитно-заборной карте'),(143,'РН-ЦЕХ-008','Расход','2026-12-15 11:56:00',12,1625.000,4.20,NULL,4,NULL,5,'Отпуск по лимитно-заборной карте'),(144,'РН-ЦЕХ-010','Расход','2026-12-15 12:10:00',16,11.000,420.00,NULL,8,NULL,5,'Отпуск по лимитно-заборной карте'),(145,'РН-ЦЕХ-011','Расход','2026-12-15 12:17:00',18,1350.000,3.50,NULL,2,NULL,5,'Отпуск по лимитно-заборной карте'),(146,'РН-ЦЕХ-013','Расход','2026-12-15 12:31:00',20,31.000,540.00,NULL,4,NULL,5,'Отпуск по лимитно-заборной карте'),(147,'РН-ЦЕХ-014','Расход','2026-12-15 12:38:00',22,9.000,2350.00,NULL,6,NULL,5,'Отпуск по лимитно-заборной карте'),(148,'РН-ЦЕХ-015','Расход','2026-12-15 12:45:00',24,15.000,590.00,NULL,8,NULL,5,'Отпуск по лимитно-заборной карте'),(149,'РН-ЦЕХ-017','Расход','2026-12-15 12:59:00',26,17.000,920.00,NULL,2,NULL,5,'Отпуск по лимитно-заборной карте'),(150,'РН-ЦЕХ-019','Расход','2026-12-15 13:13:00',28,66.000,340.00,NULL,4,NULL,5,'Отпуск по лимитно-заборной карте'),(151,'РН-ЦЕХ-020','Расход','2026-12-15 13:20:00',30,27.000,410.00,NULL,6,NULL,5,'Отпуск по лимитно-заборной карте'),(152,'РН-ЦЕХ-022','Расход','2026-12-15 13:34:00',34,2.000,3650.00,NULL,2,NULL,5,'Отпуск по лимитно-заборной карте'),(153,'РН-ЦЕХ-001','Расход','2026-12-16 10:07:00',2,556.000,310.00,NULL,2,NULL,3,'Плановый отпуск в производство'),(154,'РН-ЦЕХ-004','Расход','2026-12-16 10:28:00',7,80.000,490.00,NULL,7,NULL,3,'Плановый отпуск в производство'),(155,'РН-ЦЕХ-006','Расход','2026-12-16 10:42:00',9,72.000,1450.00,NULL,1,NULL,3,'Плановый отпуск в производство'),(156,'РН-ЦЕХ-009','Расход','2026-12-16 11:03:00',14,1634.000,5.40,NULL,6,NULL,3,'Плановый отпуск в производство'),(157,'РН-ЦЕХ-012','Расход','2026-12-16 11:24:00',19,168.000,75.00,NULL,3,NULL,3,'Плановый отпуск в производство'),(158,'РН-ЦЕХ-016','Расход','2026-12-16 11:52:00',25,360.000,95.00,NULL,1,NULL,3,'Плановый отпуск в производство'),(159,'РН-ЦЕХ-018','Расход','2026-12-16 12:06:00',27,236.000,48.00,NULL,3,NULL,3,'Плановый отпуск в производство'),(160,'РН-ЦЕХ-021','Расход','2026-12-16 12:27:00',32,25.000,1850.00,NULL,8,NULL,3,'Плановый отпуск в производство');
/*!40000 ALTER TABLE `stock_movements` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_stock_movements_bi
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_stock_movements_ai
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `suppliers`
--

DROP TABLE IF EXISTS `suppliers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `suppliers` (
  `id_supplier` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор поставщика',
  `supplier_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Наименование организации-поставщика',
  `inn` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'ИНН поставщика (10 или 12 цифр)',
  `address` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Юридический/фактический адрес',
  `phone` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Телефон',
  `email` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Электронная почта',
  `contact_person` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Контактное лицо',
  `rating` decimal(3,2) NOT NULL DEFAULT '5.00' COMMENT 'Рейтинг надёжности (1.00 - 5.00)',
  PRIMARY KEY (`id_supplier`),
  UNIQUE KEY `uq_suppliers_name` (`supplier_name`),
  UNIQUE KEY `uq_suppliers_inn` (`inn`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Поставщики ТМЦ';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `suppliers`
--

LOCK TABLES `suppliers` WRITE;
/*!40000 ALTER TABLE `suppliers` DISABLE KEYS */;
INSERT INTO `suppliers` VALUES (1,'ООО «СибМеталлКомплект»','2465112340','г. Красноярск, ул. Северное шоссе, д. 17','+7 (391) 290-14-20','sales@sibmetkom.ru','Тимофеев Олег Игоревич',4.90),(2,'АО «КрасноярскЭлектроСнаб»','2460098712','г. Красноярск, ул. Калинина, д. 84','+7 (391) 277-45-10','info@kraselsnab.ru','Громова Марина Сергеевна',4.80),(3,'ООО «ЕнисейКрепёж»','2463045678','г. Красноярск, ул. Пограничников, д. 40','+7 (391) 255-88-33','zakaz@eniseykrepezh.ru','Баранов Виктор Алексеевич',4.65),(4,'ООО «ПакСервис-Сибирь»','2464078911','г. Красноярск, ул. Гайдашовка, д. 3','+7 (391) 219-30-45','order@pakservice-sib.ru','Мельникова Анна Павловна',4.50),(5,'ЗАО «ВостокСпецЗащита»','2466123456','г. Красноярск, пр. им. газеты Красноярский рабочий, д. 27','+7 (391) 264-12-90','corp@vostoksz.ru','Ильин Роман Викторович',4.95),(6,'ООО «ТехноРасходник»','2462054321','г. Красноярск, ул. Маерчака, д. 53','+7 (391) 233-71-18','sales@technorashod.ru','Попова Татьяна Юрьевна',4.40),(7,'ООО «СтанкоИнструмент-М»','5406187654','г. Новосибирск, ул. Станционная, д. 38','+7 (383) 340-55-60','snab@stankoinst.ru','Киселёв Артём Николаевич',4.85),(8,'ООО «УралСтальПром»','6670234567','г. Екатеринбург, ул. Машиностроителей, д. 19','+7 (343) 310-22-40','opt@uralstalprom.ru','Гаврилов Денис Олегович',4.70),(9,'ООО «ПромАвтоматика»','5408298765','г. Новосибирск, пр. Лаврентьева, д. 15','+7 (383) 330-91-05','b2b@promavt.ru','Орлова Светлана Ивановна',4.60),(10,'ИП Ковалёв С.В.','246501122334','г. Красноярск, ул. Тамбовская, д. 5','+7 (902) 940-18-77','kovalev.snab@mail.ru','Ковалёв Сергей Владимирович',3.95),(11,'ООО «СибХимОйл»','2461033445','г. Красноярск, ул. 60 лет Октября, д. 111','+7 (391) 261-80-14','trade@sibhimoil.ru','Жуков Владимир Петрович',4.30),(12,'ООО «АльфаТара»','3811044556','г. Иркутск, ул. Трактовая, д. 22','+7 (3952) 48-90-12','sales@alfatara38.ru','Чернова Дарья Андреевна',4.15);
/*!40000 ALTER TABLE `suppliers` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_suppliers_bi
BEFORE INSERT ON suppliers
FOR EACH ROW
BEGIN
    IF NEW.rating < 1.00 OR NEW.rating > 5.00 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Рейтинг поставщика должен быть в диапазоне от 1.00 до 5.00';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50003 TRIGGER tr_suppliers_bu
BEFORE UPDATE ON suppliers
FOR EACH ROW
BEGIN
    IF NEW.rating < 1.00 OR NEW.rating > 5.00 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Рейтинг поставщика должен быть в диапазоне от 1.00 до 5.00';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `supply_requests`
--

DROP TABLE IF EXISTS `supply_requests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `supply_requests` (
  `id_request` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор заявки',
  `request_number` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Регистрационный номер заявки',
  `id_department` int(11) NOT NULL COMMENT 'Подразделение-заказчик',
  `id_user` int(11) NOT NULL COMMENT 'Пользователь, оформивший заявку',
  `request_date` date NOT NULL COMMENT 'Дата создания заявки',
  `needed_date` date NOT NULL COMMENT 'Требуемая дата поставки/выдачи',
  `status` enum('Новая','Согласована','В закупке','Выполнена','Отклонена') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Новая' COMMENT 'Статус заявки',
  `comment` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Примечание к заявке',
  PRIMARY KEY (`id_request`),
  UNIQUE KEY `uq_requests_number` (`request_number`),
  KEY `idx_sr_dept` (`id_department`),
  KEY `idx_sr_user` (`id_user`),
  KEY `idx_sr_date_status` (`request_date`,`status`),
  CONSTRAINT `fk_sr_department` FOREIGN KEY (`id_department`) REFERENCES `departments` (`id_department`) ON UPDATE CASCADE,
  CONSTRAINT `fk_sr_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Внутренние заявки подразделений';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `supply_requests`
--

LOCK TABLES `supply_requests` WRITE;
/*!40000 ALTER TABLE `supply_requests` DISABLE KEYS */;
INSERT INTO `supply_requests` VALUES (1,'ЗВ-2026-0001',1,4,'2026-05-03','2026-05-13','Выполнена','Обеспечение текущей производственной программы (Механический цех № 1)'),(2,'ЗВ-2026-0002',2,4,'2026-05-12','2026-05-18','Выполнена','Обеспечение текущей производственной программы (Сборочный цех № 2)'),(3,'ЗВ-2026-0003',3,3,'2026-05-21','2026-05-24','Выполнена','Обеспечение текущей производственной программы (Электромонтажный участок)'),(4,'ЗВ-2026-0004',4,2,'2026-06-03','2026-06-08','Выполнена','Обеспечение текущей производственной программы (Ремонтно-механический отдел)'),(5,'ЗВ-2026-0005',5,2,'2026-06-12','2026-06-17','Выполнена','Обеспечение текущей производственной программы (Участок упаковки и логистики)'),(6,'ЗВ-2026-0006',6,3,'2026-06-21','2026-06-25','Выполнена','Обеспечение текущей производственной программы (Отдел главного энергетика)'),(7,'ЗВ-2026-0007',7,4,'2026-07-03','2026-07-07','Выполнена','Обеспечение текущей производственной программы (Служба охраны труда и ТБ)'),(8,'ЗВ-2026-0008',8,3,'2026-07-12','2026-07-18','Выполнена','Обеспечение текущей производственной программы (Инструментальный цех)'),(9,'ЗВ-2026-0009',1,4,'2026-07-21','2026-07-28','Выполнена','Обеспечение текущей производственной программы (Механический цех № 1)'),(10,'ЗВ-2026-0010',2,2,'2026-08-03','2026-08-11','Выполнена','Обеспечение текущей производственной программы (Сборочный цех № 2)'),(11,'ЗВ-2026-0011',3,2,'2026-08-12','2026-08-16','Отклонена','Обеспечение текущей производственной программы (Электромонтажный участок)'),(12,'ЗВ-2026-0012',4,2,'2026-08-21','2026-08-28','Выполнена','Обеспечение текущей производственной программы (Ремонтно-механический отдел)'),(13,'ЗВ-2026-0013',5,4,'2026-09-03','2026-09-09','Выполнена','Обеспечение текущей производственной программы (Участок упаковки и логистики)'),(14,'ЗВ-2026-0014',6,3,'2026-09-12','2026-09-19','Выполнена','Обеспечение текущей производственной программы (Отдел главного энергетика)'),(15,'ЗВ-2026-0015',7,3,'2026-09-21','2026-09-28','Выполнена','Обеспечение текущей производственной программы (Служба охраны труда и ТБ)'),(16,'ЗВ-2026-0016',8,2,'2026-10-03','2026-10-07','Выполнена','Обеспечение текущей производственной программы (Инструментальный цех)'),(17,'ЗВ-2026-0017',1,3,'2026-10-12','2026-10-19','Выполнена','Обеспечение текущей производственной программы (Механический цех № 1)'),(18,'ЗВ-2026-0018',2,4,'2026-10-21','2026-10-31','Согласована','Обеспечение текущей производственной программы (Сборочный цех № 2)'),(19,'ЗВ-2026-0019',3,4,'2026-11-03','2026-11-12','Выполнена','Обеспечение текущей производственной программы (Электромонтажный участок)'),(20,'ЗВ-2026-0020',4,3,'2026-11-12','2026-11-17','Согласована','Обеспечение текущей производственной программы (Ремонтно-механический отдел)'),(21,'ЗВ-2026-0021',5,3,'2026-11-21','2026-12-01','В закупке','Обеспечение текущей производственной программы (Участок упаковки и логистики)'),(22,'ЗВ-2026-0022',6,3,'2026-12-03','2026-12-07','Согласована','Обеспечение текущей производственной программы (Отдел главного энергетика)'),(23,'ЗВ-2026-0023',7,4,'2026-12-12','2026-12-15','В закупке','Обеспечение текущей производственной программы (Служба охраны труда и ТБ)'),(24,'ЗВ-2026-0024',8,4,'2026-12-16','2026-12-19','Новая','Обеспечение текущей производственной программы (Инструментальный цех)');
/*!40000 ALTER TABLE `supply_requests` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `users` (
  `id_user` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Идентификатор пользователя',
  `login` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Логин для входа',
  `password_hash` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'SHA-256 хеш пароля',
  `full_name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'ФИО пользователя',
  `id_role` int(11) NOT NULL COMMENT 'Ссылка на роль',
  `is_active` tinyint(1) NOT NULL DEFAULT '1' COMMENT 'Признак активности (1 - активен, 0 - заблокирован)',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Дата и время создания учётной записи',
  PRIMARY KEY (`id_user`),
  UNIQUE KEY `uq_users_login` (`login`),
  KEY `idx_users_role` (`id_role`),
  CONSTRAINT `fk_users_role` FOREIGN KEY (`id_role`) REFERENCES `roles` (`id_role`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Пользователи системы';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'admin','240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9','Гордов В. Т.',1,1,'2026-04-20 09:00:00'),(2,'manager','866485796cfa8d7c0cf7111640205b83076433547577511d81f8030ae99ecea5','Соколова Елена Викторовна',2,1,'2026-04-20 09:15:00'),(3,'storekeeper','8b3d9bca7c134a9190277204379941460eb33c39868309401f02fa8e0391d4a7','Кузнецов Андрей Петрович',3,1,'2026-04-20 09:30:00'),(4,'manager2','1d15529cd9697835efd0a23f8326d7918fa1e513195e78f181f48ac0146903ed','Морозов Дмитрий Сергеевич',2,1,'2026-05-05 10:00:00'),(5,'storekeeper2','558cf930e16a793e4484b9d569b5388d8517afe400bbafd467b566083cb62a9b','Новикова Ольга Ивановна',3,1,'2026-05-10 11:20:00');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `v_materials_stock`
--

DROP TABLE IF EXISTS `v_materials_stock`;
/*!50001 DROP VIEW IF EXISTS `v_materials_stock`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_materials_stock` AS SELECT 
 1 AS `id_material`,
 1 AS `sku`,
 1 AS `material_name`,
 1 AS `id_category`,
 1 AS `category_name`,
 1 AS `unit`,
 1 AS `min_stock`,
 1 AS `current_stock`,
 1 AS `unit_price`,
 1 AS `stock_value`,
 1 AS `is_deficit`,
 1 AS `deficit_qty`,
 1 AS `description`,
 1 AS `photos_count`,
 1 AS `primary_photo_path`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_movement_invoice_lines`
--

DROP TABLE IF EXISTS `v_movement_invoice_lines`;
/*!50001 DROP VIEW IF EXISTS `v_movement_invoice_lines`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_movement_invoice_lines` AS SELECT 
 1 AS `id_movement`,
 1 AS `doc_number`,
 1 AS `movement_type`,
 1 AS `movement_date`,
 1 AS `id_material`,
 1 AS `sku`,
 1 AS `material_name`,
 1 AS `unit`,
 1 AS `quantity`,
 1 AS `unit_price`,
 1 AS `line_amount`,
 1 AS `id_order`,
 1 AS `order_number`,
 1 AS `order_date`,
 1 AS `supplier_name`,
 1 AS `supplier_inn`,
 1 AS `supplier_address`,
 1 AS `supplier_phone`,
 1 AS `id_department`,
 1 AS `dept_name`,
 1 AS `dept_head_name`,
 1 AS `id_request`,
 1 AS `request_number`,
 1 AS `request_date`,
 1 AS `id_user`,
 1 AS `user_name`,
 1 AS `notes`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_purchase_orders_full`
--

DROP TABLE IF EXISTS `v_purchase_orders_full`;
/*!50001 DROP VIEW IF EXISTS `v_purchase_orders_full`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_purchase_orders_full` AS SELECT 
 1 AS `id_order`,
 1 AS `order_number`,
 1 AS `id_supplier`,
 1 AS `supplier_name`,
 1 AS `supplier_inn`,
 1 AS `id_user`,
 1 AS `manager_name`,
 1 AS `order_date`,
 1 AS `expected_date`,
 1 AS `status`,
 1 AS `total_amount`,
 1 AS `items_count`,
 1 AS `total_qty_ordered`,
 1 AS `total_qty_received`,
 1 AS `delivery_percent`,
 1 AS `comment`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_report_monthly_spend`
--

DROP TABLE IF EXISTS `v_report_monthly_spend`;
/*!50001 DROP VIEW IF EXISTS `v_report_monthly_spend`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_report_monthly_spend` AS SELECT 
 1 AS `month_key`,
 1 AS `order_year`,
 1 AS `order_month`,
 1 AS `orders_count`,
 1 AS `suppliers_count`,
 1 AS `total_spend`,
 1 AS `avg_order_amount`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_report_supplier_procurement`
--

DROP TABLE IF EXISTS `v_report_supplier_procurement`;
/*!50001 DROP VIEW IF EXISTS `v_report_supplier_procurement`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_report_supplier_procurement` AS SELECT 
 1 AS `id_supplier`,
 1 AS `supplier_name`,
 1 AS `inn`,
 1 AS `rating`,
 1 AS `orders_count`,
 1 AS `completed_orders_count`,
 1 AS `total_procurement_amount`,
 1 AS `avg_order_amount`,
 1 AS `last_order_date`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_stock_movements_full`
--

DROP TABLE IF EXISTS `v_stock_movements_full`;
/*!50001 DROP VIEW IF EXISTS `v_stock_movements_full`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_stock_movements_full` AS SELECT 
 1 AS `id_movement`,
 1 AS `doc_number`,
 1 AS `movement_type`,
 1 AS `movement_date`,
 1 AS `id_material`,
 1 AS `sku`,
 1 AS `material_name`,
 1 AS `category_name`,
 1 AS `unit`,
 1 AS `quantity`,
 1 AS `unit_price`,
 1 AS `line_amount`,
 1 AS `id_order`,
 1 AS `order_number`,
 1 AS `supplier_name`,
 1 AS `id_department`,
 1 AS `dept_name`,
 1 AS `id_request`,
 1 AS `request_number`,
 1 AS `counterparty_name`,
 1 AS `id_user`,
 1 AS `user_name`,
 1 AS `notes`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_supply_requests_full`
--

DROP TABLE IF EXISTS `v_supply_requests_full`;
/*!50001 DROP VIEW IF EXISTS `v_supply_requests_full`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_supply_requests_full` AS SELECT 
 1 AS `id_request`,
 1 AS `request_number`,
 1 AS `id_department`,
 1 AS `dept_name`,
 1 AS `id_user`,
 1 AS `author_name`,
 1 AS `request_date`,
 1 AS `needed_date`,
 1 AS `status`,
 1 AS `items_count`,
 1 AS `total_qty_requested`,
 1 AS `total_qty_issued`,
 1 AS `fulfillment_percent`,
 1 AS `comment`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping routines for database 'supply_department'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_issue_material_for_request` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_issue_material_for_request`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_receive_order_item` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_receive_order_item`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_set_primary_material_photo` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_set_primary_material_photo`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Final view structure for view `v_materials_stock`
--

/*!50001 DROP VIEW IF EXISTS `v_materials_stock`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
SQL SECURITY INVOKER
/*!50001 VIEW `v_materials_stock` AS select `m`.`id_material` AS `id_material`,`m`.`sku` AS `sku`,`m`.`material_name` AS `material_name`,`m`.`id_category` AS `id_category`,`mc`.`category_name` AS `category_name`,`m`.`unit` AS `unit`,`m`.`min_stock` AS `min_stock`,`m`.`current_stock` AS `current_stock`,`m`.`unit_price` AS `unit_price`,round((`m`.`current_stock` * `m`.`unit_price`),2) AS `stock_value`,(case when (`m`.`current_stock` <= `m`.`min_stock`) then 1 else 0 end) AS `is_deficit`,greatest((`m`.`min_stock` - `m`.`current_stock`),0.000) AS `deficit_qty`,`m`.`description` AS `description`,(select count(0) from `material_photos` `mp` where (`mp`.`id_material` = `m`.`id_material`)) AS `photos_count`,(select `mp`.`file_path` from `material_photos` `mp` where (`mp`.`id_material` = `m`.`id_material`) order by `mp`.`is_primary` desc,`mp`.`sort_order`,`mp`.`id_photo` limit 1) AS `primary_photo_path` from (`materials` `m` join `material_categories` `mc` on((`mc`.`id_category` = `m`.`id_category`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_movement_invoice_lines`
--

/*!50001 DROP VIEW IF EXISTS `v_movement_invoice_lines`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
SQL SECURITY INVOKER
/*!50001 VIEW `v_movement_invoice_lines` AS select `sm`.`id_movement` AS `id_movement`,`sm`.`doc_number` AS `doc_number`,`sm`.`movement_type` AS `movement_type`,`sm`.`movement_date` AS `movement_date`,`sm`.`id_material` AS `id_material`,`m`.`sku` AS `sku`,`m`.`material_name` AS `material_name`,`m`.`unit` AS `unit`,`sm`.`quantity` AS `quantity`,`sm`.`unit_price` AS `unit_price`,round((`sm`.`quantity` * `sm`.`unit_price`),2) AS `line_amount`,`sm`.`id_order` AS `id_order`,`po`.`order_number` AS `order_number`,`po`.`order_date` AS `order_date`,`s`.`supplier_name` AS `supplier_name`,`s`.`inn` AS `supplier_inn`,`s`.`address` AS `supplier_address`,`s`.`phone` AS `supplier_phone`,`sm`.`id_department` AS `id_department`,`d`.`dept_name` AS `dept_name`,`d`.`head_name` AS `dept_head_name`,`sm`.`id_request` AS `id_request`,`sr`.`request_number` AS `request_number`,`sr`.`request_date` AS `request_date`,`sm`.`id_user` AS `id_user`,`u`.`full_name` AS `user_name`,`sm`.`notes` AS `notes` from ((((((`stock_movements` `sm` join `materials` `m` on((`m`.`id_material` = `sm`.`id_material`))) join `users` `u` on((`u`.`id_user` = `sm`.`id_user`))) left join `purchase_orders` `po` on((`po`.`id_order` = `sm`.`id_order`))) left join `suppliers` `s` on((`s`.`id_supplier` = `po`.`id_supplier`))) left join `departments` `d` on((`d`.`id_department` = `sm`.`id_department`))) left join `supply_requests` `sr` on((`sr`.`id_request` = `sm`.`id_request`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_purchase_orders_full`
--

/*!50001 DROP VIEW IF EXISTS `v_purchase_orders_full`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
SQL SECURITY INVOKER
/*!50001 VIEW `v_purchase_orders_full` AS select `po`.`id_order` AS `id_order`,`po`.`order_number` AS `order_number`,`po`.`id_supplier` AS `id_supplier`,`s`.`supplier_name` AS `supplier_name`,`s`.`inn` AS `supplier_inn`,`po`.`id_user` AS `id_user`,`u`.`full_name` AS `manager_name`,`po`.`order_date` AS `order_date`,`po`.`expected_date` AS `expected_date`,`po`.`status` AS `status`,`po`.`total_amount` AS `total_amount`,count(`oi`.`id_order_item`) AS `items_count`,coalesce(sum(`oi`.`qty_ordered`),0.000) AS `total_qty_ordered`,coalesce(sum(`oi`.`qty_received`),0.000) AS `total_qty_received`,(case when (coalesce(sum(`oi`.`qty_ordered`),0) = 0) then 0.00 else round(((coalesce(sum(`oi`.`qty_received`),0) * 100.0) / sum(`oi`.`qty_ordered`)),2) end) AS `delivery_percent`,`po`.`comment` AS `comment` from (((`purchase_orders` `po` join `suppliers` `s` on((`s`.`id_supplier` = `po`.`id_supplier`))) join `users` `u` on((`u`.`id_user` = `po`.`id_user`))) left join `order_items` `oi` on((`oi`.`id_order` = `po`.`id_order`))) group by `po`.`id_order`,`po`.`order_number`,`po`.`id_supplier`,`s`.`supplier_name`,`s`.`inn`,`po`.`id_user`,`u`.`full_name`,`po`.`order_date`,`po`.`expected_date`,`po`.`status`,`po`.`total_amount`,`po`.`comment` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_report_monthly_spend`
--

/*!50001 DROP VIEW IF EXISTS `v_report_monthly_spend`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
SQL SECURITY INVOKER
/*!50001 VIEW `v_report_monthly_spend` AS select date_format(`po`.`order_date`,'%Y-%m') AS `month_key`,year(`po`.`order_date`) AS `order_year`,month(`po`.`order_date`) AS `order_month`,count(`po`.`id_order`) AS `orders_count`,count(distinct `po`.`id_supplier`) AS `suppliers_count`,coalesce(sum(`po`.`total_amount`),0.00) AS `total_spend`,coalesce(round(avg(`po`.`total_amount`),2),0.00) AS `avg_order_amount` from `purchase_orders` `po` where (`po`.`status` <> 'Отменён') group by date_format(`po`.`order_date`,'%Y-%m'),year(`po`.`order_date`),month(`po`.`order_date`) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_report_supplier_procurement`
--

/*!50001 DROP VIEW IF EXISTS `v_report_supplier_procurement`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
SQL SECURITY INVOKER
/*!50001 VIEW `v_report_supplier_procurement` AS select `s`.`id_supplier` AS `id_supplier`,`s`.`supplier_name` AS `supplier_name`,`s`.`inn` AS `inn`,`s`.`rating` AS `rating`,count(`po`.`id_order`) AS `orders_count`,sum((case when (`po`.`status` = 'Поставлен') then 1 else 0 end)) AS `completed_orders_count`,coalesce(sum(`po`.`total_amount`),0.00) AS `total_procurement_amount`,coalesce(round(avg(`po`.`total_amount`),2),0.00) AS `avg_order_amount`,max(`po`.`order_date`) AS `last_order_date` from (`suppliers` `s` left join `purchase_orders` `po` on(((`po`.`id_supplier` = `s`.`id_supplier`) and (`po`.`status` <> 'Отменён')))) group by `s`.`id_supplier`,`s`.`supplier_name`,`s`.`inn`,`s`.`rating` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_stock_movements_full`
--

/*!50001 DROP VIEW IF EXISTS `v_stock_movements_full`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
SQL SECURITY INVOKER
/*!50001 VIEW `v_stock_movements_full` AS select `sm`.`id_movement` AS `id_movement`,`sm`.`doc_number` AS `doc_number`,`sm`.`movement_type` AS `movement_type`,`sm`.`movement_date` AS `movement_date`,`sm`.`id_material` AS `id_material`,`m`.`sku` AS `sku`,`m`.`material_name` AS `material_name`,`mc`.`category_name` AS `category_name`,`m`.`unit` AS `unit`,`sm`.`quantity` AS `quantity`,`sm`.`unit_price` AS `unit_price`,round((`sm`.`quantity` * `sm`.`unit_price`),2) AS `line_amount`,`sm`.`id_order` AS `id_order`,`po`.`order_number` AS `order_number`,`s`.`supplier_name` AS `supplier_name`,`sm`.`id_department` AS `id_department`,`d`.`dept_name` AS `dept_name`,`sm`.`id_request` AS `id_request`,`sr`.`request_number` AS `request_number`,coalesce(`s`.`supplier_name`,`d`.`dept_name`,'Складская операция') AS `counterparty_name`,`sm`.`id_user` AS `id_user`,`u`.`full_name` AS `user_name`,`sm`.`notes` AS `notes` from (((((((`stock_movements` `sm` join `materials` `m` on((`m`.`id_material` = `sm`.`id_material`))) join `material_categories` `mc` on((`mc`.`id_category` = `m`.`id_category`))) join `users` `u` on((`u`.`id_user` = `sm`.`id_user`))) left join `purchase_orders` `po` on((`po`.`id_order` = `sm`.`id_order`))) left join `suppliers` `s` on((`s`.`id_supplier` = `po`.`id_supplier`))) left join `departments` `d` on((`d`.`id_department` = `sm`.`id_department`))) left join `supply_requests` `sr` on((`sr`.`id_request` = `sm`.`id_request`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_supply_requests_full`
--

/*!50001 DROP VIEW IF EXISTS `v_supply_requests_full`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
SQL SECURITY INVOKER
/*!50001 VIEW `v_supply_requests_full` AS select `sr`.`id_request` AS `id_request`,`sr`.`request_number` AS `request_number`,`sr`.`id_department` AS `id_department`,`d`.`dept_name` AS `dept_name`,`sr`.`id_user` AS `id_user`,`u`.`full_name` AS `author_name`,`sr`.`request_date` AS `request_date`,`sr`.`needed_date` AS `needed_date`,`sr`.`status` AS `status`,count(`ri`.`id_request_item`) AS `items_count`,coalesce(sum(`ri`.`qty_requested`),0.000) AS `total_qty_requested`,coalesce(sum(`ri`.`qty_issued`),0.000) AS `total_qty_issued`,(case when (coalesce(sum(`ri`.`qty_requested`),0) = 0) then 0.00 else round(((coalesce(sum(`ri`.`qty_issued`),0) * 100.0) / sum(`ri`.`qty_requested`)),2) end) AS `fulfillment_percent`,`sr`.`comment` AS `comment` from (((`supply_requests` `sr` join `departments` `d` on((`d`.`id_department` = `sr`.`id_department`))) join `users` `u` on((`u`.`id_user` = `sr`.`id_user`))) left join `request_items` `ri` on((`ri`.`id_request` = `sr`.`id_request`))) group by `sr`.`id_request`,`sr`.`request_number`,`sr`.`id_department`,`d`.`dept_name`,`sr`.`id_user`,`u`.`full_name`,`sr`.`request_date`,`sr`.`needed_date`,`sr`.`status`,`sr`.`comment` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-24 15:51:43
