-- MySQL dump 10.13  Distrib 8.0.43, for Linux (aarch64)
--
-- Host: localhost    Database: mlflow
-- ------------------------------------------------------
-- Server version	8.0.43

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `alembic_version`
--

DROP TABLE IF EXISTS `alembic_version`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `alembic_version` (
  `version_num` varchar(32) NOT NULL,
  PRIMARY KEY (`version_num`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `alembic_version`
--

LOCK TABLES `alembic_version` WRITE;
/*!40000 ALTER TABLE `alembic_version` DISABLE KEYS */;
INSERT INTO `alembic_version` VALUES ('0584bdc529eb');
/*!40000 ALTER TABLE `alembic_version` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `datasets`
--

DROP TABLE IF EXISTS `datasets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `datasets` (
  `dataset_uuid` varchar(36) NOT NULL,
  `experiment_id` int NOT NULL,
  `name` varchar(500) NOT NULL,
  `digest` varchar(36) NOT NULL,
  `dataset_source_type` varchar(36) NOT NULL,
  `dataset_source` text NOT NULL,
  `dataset_schema` mediumtext,
  `dataset_profile` mediumtext,
  PRIMARY KEY (`experiment_id`,`name`,`digest`),
  KEY `index_datasets_dataset_uuid` (`dataset_uuid`),
  KEY `index_datasets_experiment_id_dataset_source_type` (`experiment_id`,`dataset_source_type`),
  CONSTRAINT `fk_datasets_experiment_id_experiments` FOREIGN KEY (`experiment_id`) REFERENCES `experiments` (`experiment_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `datasets`
--

LOCK TABLES `datasets` WRITE;
/*!40000 ALTER TABLE `datasets` DISABLE KEYS */;
/*!40000 ALTER TABLE `datasets` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `experiment_tags`
--

DROP TABLE IF EXISTS `experiment_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `experiment_tags` (
  `key` varchar(250) NOT NULL,
  `value` varchar(5000) DEFAULT NULL,
  `experiment_id` int NOT NULL,
  PRIMARY KEY (`key`,`experiment_id`),
  KEY `experiment_id` (`experiment_id`),
  CONSTRAINT `experiment_tags_ibfk_1` FOREIGN KEY (`experiment_id`) REFERENCES `experiments` (`experiment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `experiment_tags`
--

LOCK TABLES `experiment_tags` WRITE;
/*!40000 ALTER TABLE `experiment_tags` DISABLE KEYS */;
/*!40000 ALTER TABLE `experiment_tags` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `experiments`
--

DROP TABLE IF EXISTS `experiments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `experiments` (
  `experiment_id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(256) NOT NULL,
  `artifact_location` varchar(256) DEFAULT NULL,
  `lifecycle_stage` varchar(32) DEFAULT NULL,
  `creation_time` bigint DEFAULT NULL,
  `last_update_time` bigint DEFAULT NULL,
  PRIMARY KEY (`experiment_id`),
  UNIQUE KEY `name` (`name`),
  CONSTRAINT `experiments_lifecycle_stage` CHECK ((`lifecycle_stage` in (_utf8mb4'active',_utf8mb4'deleted')))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `experiments`
--

LOCK TABLES `experiments` WRITE;
/*!40000 ALTER TABLE `experiments` DISABLE KEYS */;
INSERT INTO `experiments` VALUES (0,'Default','/mlflow/mlruns/0','active',1757470402304,1757470402304),(1,'taste_bert_test','/mlflow/mlruns/1','active',1757470720081,1757470720081);
/*!40000 ALTER TABLE `experiments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `input_tags`
--

DROP TABLE IF EXISTS `input_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `input_tags` (
  `input_uuid` varchar(36) NOT NULL,
  `name` varchar(255) NOT NULL,
  `value` varchar(500) NOT NULL,
  PRIMARY KEY (`input_uuid`,`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `input_tags`
--

LOCK TABLES `input_tags` WRITE;
/*!40000 ALTER TABLE `input_tags` DISABLE KEYS */;
/*!40000 ALTER TABLE `input_tags` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inputs`
--

DROP TABLE IF EXISTS `inputs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inputs` (
  `input_uuid` varchar(36) NOT NULL,
  `source_type` varchar(36) NOT NULL,
  `source_id` varchar(36) NOT NULL,
  `destination_type` varchar(36) NOT NULL,
  `destination_id` varchar(36) NOT NULL,
  PRIMARY KEY (`source_type`,`source_id`,`destination_type`,`destination_id`),
  KEY `index_inputs_destination_type_destination_id_source_type` (`destination_type`,`destination_id`,`source_type`),
  KEY `index_inputs_input_uuid` (`input_uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inputs`
--

LOCK TABLES `inputs` WRITE;
/*!40000 ALTER TABLE `inputs` DISABLE KEYS */;
/*!40000 ALTER TABLE `inputs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `latest_metrics`
--

DROP TABLE IF EXISTS `latest_metrics`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `latest_metrics` (
  `key` varchar(250) NOT NULL,
  `value` double NOT NULL,
  `timestamp` bigint DEFAULT NULL,
  `step` bigint NOT NULL,
  `is_nan` tinyint(1) NOT NULL,
  `run_uuid` varchar(32) NOT NULL,
  PRIMARY KEY (`key`,`run_uuid`),
  KEY `index_latest_metrics_run_uuid` (`run_uuid`),
  CONSTRAINT `latest_metrics_ibfk_1` FOREIGN KEY (`run_uuid`) REFERENCES `runs` (`run_uuid`),
  CONSTRAINT `latest_metrics_chk_1` CHECK ((`is_nan` in (0,1)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `latest_metrics`
--

LOCK TABLES `latest_metrics` WRITE;
/*!40000 ALTER TABLE `latest_metrics` DISABLE KEYS */;
INSERT INTO `latest_metrics` VALUES ('epoch',2.9850746268656714,1757473439671,800,0,'14906037c15c463aa92b9fbc13f58c1c'),('epoch',3,1757471347737,804,0,'2af66b0f49f24b3c8a146a37b00f23e3'),('eval_accuracy',0.06063432835820896,1757473439671,800,0,'14906037c15c463aa92b9fbc13f58c1c'),('eval_accuracy',0.10261194029850747,1757471347737,804,0,'2af66b0f49f24b3c8a146a37b00f23e3'),('eval_f1',0.03811199061858692,1757473439671,800,0,'14906037c15c463aa92b9fbc13f58c1c'),('eval_f1',0.13499222754511778,1757471347737,804,0,'2af66b0f49f24b3c8a146a37b00f23e3'),('eval_loss',0.09647376090288162,1757473439671,800,0,'14906037c15c463aa92b9fbc13f58c1c'),('eval_loss',0.09154332429170609,1757471347737,804,0,'2af66b0f49f24b3c8a146a37b00f23e3'),('eval_runtime',2.0165,1757473439671,800,0,'14906037c15c463aa92b9fbc13f58c1c'),('eval_runtime',5.2772,1757471347737,804,0,'2af66b0f49f24b3c8a146a37b00f23e3'),('eval_samples_per_second',531.616,1757473439671,800,0,'14906037c15c463aa92b9fbc13f58c1c'),('eval_samples_per_second',203.137,1757471347737,804,0,'2af66b0f49f24b3c8a146a37b00f23e3'),('eval_steps_per_second',33.226,1757473439671,800,0,'14906037c15c463aa92b9fbc13f58c1c'),('eval_steps_per_second',12.696,1757471347737,804,0,'2af66b0f49f24b3c8a146a37b00f23e3'),('grad_norm',2.847306251525879,1757473433491,800,0,'14906037c15c463aa92b9fbc13f58c1c'),('grad_norm',3.2125461101531982,1757471332733,800,0,'2af66b0f49f24b3c8a146a37b00f23e3'),('learning_rate',0.00000024875621890547267,1757473433491,800,0,'14906037c15c463aa92b9fbc13f58c1c'),('learning_rate',0.00000024875621890547267,1757471332733,800,0,'2af66b0f49f24b3c8a146a37b00f23e3'),('loss',0.097,1757473433491,800,0,'14906037c15c463aa92b9fbc13f58c1c'),('loss',0.0832,1757471332733,800,0,'2af66b0f49f24b3c8a146a37b00f23e3'),('total_flos',110288716859916,1757473437613,800,0,'14906037c15c463aa92b9fbc13f58c1c'),('total_flos',110776915584216,1757471342401,804,0,'2af66b0f49f24b3c8a146a37b00f23e3'),('train_loss',0.10690698087215424,1757473437613,800,0,'14906037c15c463aa92b9fbc13f58c1c'),('train_loss',0.10206905707939347,1757471342401,804,0,'2af66b0f49f24b3c8a146a37b00f23e3'),('train_runtime',166.659,1757473437613,800,0,'14906037c15c463aa92b9fbc13f58c1c'),('train_runtime',328.5051,1757471342401,804,0,'2af66b0f49f24b3c8a146a37b00f23e3'),('train_samples_per_second',77.134,1757473437613,800,0,'14906037c15c463aa92b9fbc13f58c1c'),('train_samples_per_second',39.132,1757471342401,804,0,'2af66b0f49f24b3c8a146a37b00f23e3'),('train_steps_per_second',4.824,1757473437613,800,0,'14906037c15c463aa92b9fbc13f58c1c'),('train_steps_per_second',2.447,1757471342401,804,0,'2af66b0f49f24b3c8a146a37b00f23e3');
/*!40000 ALTER TABLE `latest_metrics` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `metrics`
--

DROP TABLE IF EXISTS `metrics`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `metrics` (
  `key` varchar(250) NOT NULL,
  `value` double NOT NULL,
  `timestamp` bigint NOT NULL,
  `run_uuid` varchar(32) NOT NULL,
  `step` bigint NOT NULL DEFAULT '0',
  `is_nan` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`key`,`timestamp`,`step`,`run_uuid`,`value`,`is_nan`),
  KEY `index_metrics_run_uuid` (`run_uuid`),
  CONSTRAINT `metrics_ibfk_1` FOREIGN KEY (`run_uuid`) REFERENCES `runs` (`run_uuid`),
  CONSTRAINT `metrics_chk_1` CHECK ((`is_nan` in (0,1))),
  CONSTRAINT `metrics_chk_2` CHECK ((`is_nan` in (0,1)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `metrics`
--

LOCK TABLES `metrics` WRITE;
/*!40000 ALTER TABLE `metrics` DISABLE KEYS */;
INSERT INTO `metrics` VALUES ('epoch',0.1865671641791045,1757473286387,'14906037c15c463aa92b9fbc13f58c1c',50,0),('epoch',0.373134328358209,1757473295118,'14906037c15c463aa92b9fbc13f58c1c',100,0),('epoch',0.5597014925373134,1757473304943,'14906037c15c463aa92b9fbc13f58c1c',150,0),('epoch',0.746268656716418,1757473313838,'14906037c15c463aa92b9fbc13f58c1c',200,0),('epoch',0.746268656716418,1757473316625,'14906037c15c463aa92b9fbc13f58c1c',200,0),('epoch',0.9328358208955224,1757473327157,'14906037c15c463aa92b9fbc13f58c1c',250,0),('epoch',1.1194029850746268,1757473336820,'14906037c15c463aa92b9fbc13f58c1c',300,0),('epoch',1.3059701492537314,1757473345725,'14906037c15c463aa92b9fbc13f58c1c',350,0),('epoch',1.4925373134328357,1757473354572,'14906037c15c463aa92b9fbc13f58c1c',400,0),('epoch',1.4925373134328357,1757473356666,'14906037c15c463aa92b9fbc13f58c1c',400,0),('epoch',1.6791044776119404,1757473366950,'14906037c15c463aa92b9fbc13f58c1c',450,0),('epoch',1.8656716417910446,1757473375763,'14906037c15c463aa92b9fbc13f58c1c',500,0),('epoch',2.0522388059701493,1757473385001,'14906037c15c463aa92b9fbc13f58c1c',550,0),('epoch',2.2388059701492535,1757473393881,'14906037c15c463aa92b9fbc13f58c1c',600,0),('epoch',2.2388059701492535,1757473396014,'14906037c15c463aa92b9fbc13f58c1c',600,0),('epoch',2.425373134328358,1757473406475,'14906037c15c463aa92b9fbc13f58c1c',650,0),('epoch',2.611940298507463,1757473415627,'14906037c15c463aa92b9fbc13f58c1c',700,0),('epoch',2.798507462686567,1757473424569,'14906037c15c463aa92b9fbc13f58c1c',750,0),('epoch',2.9850746268656714,1757473433491,'14906037c15c463aa92b9fbc13f58c1c',800,0),('epoch',2.9850746268656714,1757473435639,'14906037c15c463aa92b9fbc13f58c1c',800,0),('epoch',2.9850746268656714,1757473437613,'14906037c15c463aa92b9fbc13f58c1c',800,0),('epoch',2.9850746268656714,1757473439671,'14906037c15c463aa92b9fbc13f58c1c',800,0),('epoch',2.9850746268656714,1757473439997,'14906037c15c463aa92b9fbc13f58c1c',0,0),('eval_accuracy',0.06063432835820896,1757473316625,'14906037c15c463aa92b9fbc13f58c1c',200,0),('eval_accuracy',0.06063432835820896,1757473356666,'14906037c15c463aa92b9fbc13f58c1c',400,0),('eval_accuracy',0.06063432835820896,1757473396014,'14906037c15c463aa92b9fbc13f58c1c',600,0),('eval_accuracy',0.06063432835820896,1757473435639,'14906037c15c463aa92b9fbc13f58c1c',800,0),('eval_accuracy',0.06063432835820896,1757473439671,'14906037c15c463aa92b9fbc13f58c1c',800,0),('eval_accuracy',0.06063432835820896,1757473439767,'14906037c15c463aa92b9fbc13f58c1c',0,0),('eval_f1',0.03811199061858692,1757473316625,'14906037c15c463aa92b9fbc13f58c1c',200,0),('eval_f1',0.03811199061858692,1757473356666,'14906037c15c463aa92b9fbc13f58c1c',400,0),('eval_f1',0.03811199061858692,1757473396014,'14906037c15c463aa92b9fbc13f58c1c',600,0),('eval_f1',0.03811199061858692,1757473435639,'14906037c15c463aa92b9fbc13f58c1c',800,0),('eval_f1',0.03811199061858692,1757473439671,'14906037c15c463aa92b9fbc13f58c1c',800,0),('eval_f1',0.03811199061858692,1757473439799,'14906037c15c463aa92b9fbc13f58c1c',0,0),('eval_loss',0.09647376090288162,1757473316625,'14906037c15c463aa92b9fbc13f58c1c',200,0),('eval_loss',0.09638384729623795,1757473356666,'14906037c15c463aa92b9fbc13f58c1c',400,0),('eval_loss',0.09489750862121582,1757473396014,'14906037c15c463aa92b9fbc13f58c1c',600,0),('eval_loss',0.09334665536880493,1757473435639,'14906037c15c463aa92b9fbc13f58c1c',800,0),('eval_loss',0.09647376090288162,1757473439671,'14906037c15c463aa92b9fbc13f58c1c',800,0),('eval_loss',0.09647376090288162,1757473439735,'14906037c15c463aa92b9fbc13f58c1c',0,0),('eval_runtime',2.7228,1757473316625,'14906037c15c463aa92b9fbc13f58c1c',200,0),('eval_runtime',2.0184,1757473356666,'14906037c15c463aa92b9fbc13f58c1c',400,0),('eval_runtime',2.0746,1757473396014,'14906037c15c463aa92b9fbc13f58c1c',600,0),('eval_runtime',2.0917,1757473435639,'14906037c15c463aa92b9fbc13f58c1c',800,0),('eval_runtime',2.0165,1757473439671,'14906037c15c463aa92b9fbc13f58c1c',800,0),('eval_runtime',2.0165,1757473439826,'14906037c15c463aa92b9fbc13f58c1c',0,0),('eval_samples_per_second',393.707,1757473316625,'14906037c15c463aa92b9fbc13f58c1c',200,0),('eval_samples_per_second',531.127,1757473356666,'14906037c15c463aa92b9fbc13f58c1c',400,0),('eval_samples_per_second',516.715,1757473396014,'14906037c15c463aa92b9fbc13f58c1c',600,0),('eval_samples_per_second',512.502,1757473435639,'14906037c15c463aa92b9fbc13f58c1c',800,0),('eval_samples_per_second',531.616,1757473439671,'14906037c15c463aa92b9fbc13f58c1c',800,0),('eval_samples_per_second',531.616,1757473439855,'14906037c15c463aa92b9fbc13f58c1c',0,0),('eval_steps_per_second',24.607,1757473316625,'14906037c15c463aa92b9fbc13f58c1c',200,0),('eval_steps_per_second',33.195,1757473356666,'14906037c15c463aa92b9fbc13f58c1c',400,0),('eval_steps_per_second',32.295,1757473396014,'14906037c15c463aa92b9fbc13f58c1c',600,0),('eval_steps_per_second',32.031,1757473435639,'14906037c15c463aa92b9fbc13f58c1c',800,0),('eval_steps_per_second',33.226,1757473439671,'14906037c15c463aa92b9fbc13f58c1c',800,0),('eval_steps_per_second',33.226,1757473439963,'14906037c15c463aa92b9fbc13f58c1c',0,0),('grad_norm',7.855190753936768,1757473286387,'14906037c15c463aa92b9fbc13f58c1c',50,0),('grad_norm',1.092344880104065,1757473295118,'14906037c15c463aa92b9fbc13f58c1c',100,0),('grad_norm',12.35094165802002,1757473304943,'14906037c15c463aa92b9fbc13f58c1c',150,0),('grad_norm',3.350757122039795,1757473313838,'14906037c15c463aa92b9fbc13f58c1c',200,0),('grad_norm',0.8933761119842529,1757473327157,'14906037c15c463aa92b9fbc13f58c1c',250,0),('grad_norm',2.7673890590667725,1757473336820,'14906037c15c463aa92b9fbc13f58c1c',300,0),('grad_norm',1.0967206954956055,1757473345725,'14906037c15c463aa92b9fbc13f58c1c',350,0),('grad_norm',3.683936834335327,1757473354572,'14906037c15c463aa92b9fbc13f58c1c',400,0),('grad_norm',2.8828227519989014,1757473366950,'14906037c15c463aa92b9fbc13f58c1c',450,0),('grad_norm',1.9880489110946655,1757473375763,'14906037c15c463aa92b9fbc13f58c1c',500,0),('grad_norm',2.831165075302124,1757473385001,'14906037c15c463aa92b9fbc13f58c1c',550,0),('grad_norm',4.01663875579834,1757473393881,'14906037c15c463aa92b9fbc13f58c1c',600,0),('grad_norm',0.948127806186676,1757473406475,'14906037c15c463aa92b9fbc13f58c1c',650,0),('grad_norm',6.749048709869385,1757473415627,'14906037c15c463aa92b9fbc13f58c1c',700,0),('grad_norm',1.808929681777954,1757473424569,'14906037c15c463aa92b9fbc13f58c1c',750,0),('grad_norm',2.847306251525879,1757473433491,'14906037c15c463aa92b9fbc13f58c1c',800,0),('learning_rate',0.0000468905472636816,1757473286387,'14906037c15c463aa92b9fbc13f58c1c',50,0),('learning_rate',0.000043781094527363184,1757473295118,'14906037c15c463aa92b9fbc13f58c1c',100,0),('learning_rate',0.00004067164179104478,1757473304943,'14906037c15c463aa92b9fbc13f58c1c',150,0),('learning_rate',0.00003756218905472637,1757473313838,'14906037c15c463aa92b9fbc13f58c1c',200,0),('learning_rate',0.00003445273631840796,1757473327157,'14906037c15c463aa92b9fbc13f58c1c',250,0),('learning_rate',0.000031343283582089554,1757473336820,'14906037c15c463aa92b9fbc13f58c1c',300,0),('learning_rate',0.00002823383084577115,1757473345725,'14906037c15c463aa92b9fbc13f58c1c',350,0),('learning_rate',0.00002512437810945274,1757473354572,'14906037c15c463aa92b9fbc13f58c1c',400,0),('learning_rate',0.00002201492537313433,1757473366950,'14906037c15c463aa92b9fbc13f58c1c',450,0),('learning_rate',0.00001890547263681592,1757473375763,'14906037c15c463aa92b9fbc13f58c1c',500,0),('learning_rate',0.000015796019900497512,1757473385001,'14906037c15c463aa92b9fbc13f58c1c',550,0),('learning_rate',0.000012686567164179105,1757473393881,'14906037c15c463aa92b9fbc13f58c1c',600,0),('learning_rate',0.000009577114427860696,1757473406475,'14906037c15c463aa92b9fbc13f58c1c',650,0),('learning_rate',0.000006467661691542288,1757473415627,'14906037c15c463aa92b9fbc13f58c1c',700,0),('learning_rate',0.000003358208955223881,1757473424569,'14906037c15c463aa92b9fbc13f58c1c',750,0),('learning_rate',0.00000024875621890547267,1757473433491,'14906037c15c463aa92b9fbc13f58c1c',800,0),('loss',0.1181,1757473286387,'14906037c15c463aa92b9fbc13f58c1c',50,0),('loss',0.1151,1757473295118,'14906037c15c463aa92b9fbc13f58c1c',100,0),('loss',0.1318,1757473304943,'14906037c15c463aa92b9fbc13f58c1c',150,0),('loss',0.1205,1757473313838,'14906037c15c463aa92b9fbc13f58c1c',200,0),('loss',0.1035,1757473327157,'14906037c15c463aa92b9fbc13f58c1c',250,0),('loss',0.1062,1757473336820,'14906037c15c463aa92b9fbc13f58c1c',300,0),('loss',0.0995,1757473345725,'14906037c15c463aa92b9fbc13f58c1c',350,0),('loss',0.1071,1757473354572,'14906037c15c463aa92b9fbc13f58c1c',400,0),('loss',0.0933,1757473366950,'14906037c15c463aa92b9fbc13f58c1c',450,0),('loss',0.0975,1757473375763,'14906037c15c463aa92b9fbc13f58c1c',500,0),('loss',0.1112,1757473385001,'14906037c15c463aa92b9fbc13f58c1c',550,0),('loss',0.103,1757473393881,'14906037c15c463aa92b9fbc13f58c1c',600,0),('loss',0.0932,1757473406475,'14906037c15c463aa92b9fbc13f58c1c',650,0),('loss',0.1068,1757473415627,'14906037c15c463aa92b9fbc13f58c1c',700,0),('loss',0.1068,1757473424569,'14906037c15c463aa92b9fbc13f58c1c',750,0),('loss',0.097,1757473433491,'14906037c15c463aa92b9fbc13f58c1c',800,0),('total_flos',110288716859916,1757473437613,'14906037c15c463aa92b9fbc13f58c1c',800,0),('train_loss',0.10690698087215424,1757473437613,'14906037c15c463aa92b9fbc13f58c1c',800,0),('train_runtime',166.659,1757473437613,'14906037c15c463aa92b9fbc13f58c1c',800,0),('train_samples_per_second',77.134,1757473437613,'14906037c15c463aa92b9fbc13f58c1c',800,0),('train_steps_per_second',4.824,1757473437613,'14906037c15c463aa92b9fbc13f58c1c',800,0),('epoch',0.1865671641791045,1757471032185,'2af66b0f49f24b3c8a146a37b00f23e3',50,0),('epoch',0.373134328358209,1757471051067,'2af66b0f49f24b3c8a146a37b00f23e3',100,0),('epoch',0.5597014925373134,1757471069582,'2af66b0f49f24b3c8a146a37b00f23e3',150,0),('epoch',0.746268656716418,1757471088718,'2af66b0f49f24b3c8a146a37b00f23e3',200,0),('epoch',0.746268656716418,1757471094643,'2af66b0f49f24b3c8a146a37b00f23e3',200,0),('epoch',0.9328358208955224,1757471114318,'2af66b0f49f24b3c8a146a37b00f23e3',250,0),('epoch',1.1194029850746268,1757471134119,'2af66b0f49f24b3c8a146a37b00f23e3',300,0),('epoch',1.3059701492537314,1757471152105,'2af66b0f49f24b3c8a146a37b00f23e3',350,0),('epoch',1.4925373134328357,1757471170307,'2af66b0f49f24b3c8a146a37b00f23e3',400,0),('epoch',1.4925373134328357,1757471176226,'2af66b0f49f24b3c8a146a37b00f23e3',400,0),('epoch',1.6791044776119404,1757471195750,'2af66b0f49f24b3c8a146a37b00f23e3',450,0),('epoch',1.8656716417910446,1757471214093,'2af66b0f49f24b3c8a146a37b00f23e3',500,0),('epoch',2.0522388059701493,1757471233139,'2af66b0f49f24b3c8a146a37b00f23e3',550,0),('epoch',2.2388059701492535,1757471251690,'2af66b0f49f24b3c8a146a37b00f23e3',600,0),('epoch',2.2388059701492535,1757471257776,'2af66b0f49f24b3c8a146a37b00f23e3',600,0),('epoch',2.425373134328358,1757471278563,'2af66b0f49f24b3c8a146a37b00f23e3',650,0),('epoch',2.611940298507463,1757471296977,'2af66b0f49f24b3c8a146a37b00f23e3',700,0),('epoch',2.798507462686567,1757471314526,'2af66b0f49f24b3c8a146a37b00f23e3',750,0),('epoch',2.9850746268656714,1757471332733,'2af66b0f49f24b3c8a146a37b00f23e3',800,0),('epoch',2.9850746268656714,1757471338201,'2af66b0f49f24b3c8a146a37b00f23e3',800,0),('epoch',3,1757471342401,'2af66b0f49f24b3c8a146a37b00f23e3',804,0),('epoch',3,1757471347737,'2af66b0f49f24b3c8a146a37b00f23e3',804,0),('epoch',3,1757471348016,'2af66b0f49f24b3c8a146a37b00f23e3',0,0),('eval_accuracy',0.09328358208955224,1757471094643,'2af66b0f49f24b3c8a146a37b00f23e3',200,0),('eval_accuracy',0.10914179104477612,1757471176226,'2af66b0f49f24b3c8a146a37b00f23e3',400,0),('eval_accuracy',0.10261194029850747,1757471257776,'2af66b0f49f24b3c8a146a37b00f23e3',600,0),('eval_accuracy',0.11473880597014925,1757471338201,'2af66b0f49f24b3c8a146a37b00f23e3',800,0),('eval_accuracy',0.10261194029850747,1757471347737,'2af66b0f49f24b3c8a146a37b00f23e3',804,0),('eval_accuracy',0.10261194029850747,1757471347882,'2af66b0f49f24b3c8a146a37b00f23e3',0,0),('eval_f1',0.13170439851002644,1757471094643,'2af66b0f49f24b3c8a146a37b00f23e3',200,0),('eval_f1',0.121165572778476,1757471176226,'2af66b0f49f24b3c8a146a37b00f23e3',400,0),('eval_f1',0.13499222754511778,1757471257776,'2af66b0f49f24b3c8a146a37b00f23e3',600,0),('eval_f1',0.12878791798384717,1757471338201,'2af66b0f49f24b3c8a146a37b00f23e3',800,0),('eval_f1',0.13499222754511778,1757471347737,'2af66b0f49f24b3c8a146a37b00f23e3',804,0),('eval_f1',0.13499222754511778,1757471347903,'2af66b0f49f24b3c8a146a37b00f23e3',0,0),('eval_loss',0.09861139208078384,1757471094643,'2af66b0f49f24b3c8a146a37b00f23e3',200,0),('eval_loss',0.10896191000938416,1757471176226,'2af66b0f49f24b3c8a146a37b00f23e3',400,0),('eval_loss',0.09154332429170609,1757471257776,'2af66b0f49f24b3c8a146a37b00f23e3',600,0),('eval_loss',0.09399794042110443,1757471338201,'2af66b0f49f24b3c8a146a37b00f23e3',800,0),('eval_loss',0.09154332429170609,1757471347737,'2af66b0f49f24b3c8a146a37b00f23e3',804,0),('eval_loss',0.09154332429170609,1757471347802,'2af66b0f49f24b3c8a146a37b00f23e3',0,0),('eval_runtime',5.8795,1757471094643,'2af66b0f49f24b3c8a146a37b00f23e3',200,0),('eval_runtime',5.8656,1757471176226,'2af66b0f49f24b3c8a146a37b00f23e3',400,0),('eval_runtime',6.0317,1757471257776,'2af66b0f49f24b3c8a146a37b00f23e3',600,0),('eval_runtime',5.4153,1757471338201,'2af66b0f49f24b3c8a146a37b00f23e3',800,0),('eval_runtime',5.2772,1757471347737,'2af66b0f49f24b3c8a146a37b00f23e3',804,0),('eval_runtime',5.2772,1757471347941,'2af66b0f49f24b3c8a146a37b00f23e3',0,0),('eval_samples_per_second',182.327,1757471094643,'2af66b0f49f24b3c8a146a37b00f23e3',200,0),('eval_samples_per_second',182.761,1757471176226,'2af66b0f49f24b3c8a146a37b00f23e3',400,0),('eval_samples_per_second',177.727,1757471257776,'2af66b0f49f24b3c8a146a37b00f23e3',600,0),('eval_samples_per_second',197.959,1757471338201,'2af66b0f49f24b3c8a146a37b00f23e3',800,0),('eval_samples_per_second',203.137,1757471347737,'2af66b0f49f24b3c8a146a37b00f23e3',804,0),('eval_samples_per_second',203.137,1757471347967,'2af66b0f49f24b3c8a146a37b00f23e3',0,0),('eval_steps_per_second',11.395,1757471094643,'2af66b0f49f24b3c8a146a37b00f23e3',200,0),('eval_steps_per_second',11.423,1757471176226,'2af66b0f49f24b3c8a146a37b00f23e3',400,0),('eval_steps_per_second',11.108,1757471257776,'2af66b0f49f24b3c8a146a37b00f23e3',600,0),('eval_steps_per_second',12.372,1757471338201,'2af66b0f49f24b3c8a146a37b00f23e3',800,0),('eval_steps_per_second',12.696,1757471347737,'2af66b0f49f24b3c8a146a37b00f23e3',804,0),('eval_steps_per_second',12.696,1757471347992,'2af66b0f49f24b3c8a146a37b00f23e3',0,0),('grad_norm',10.152161598205566,1757471032185,'2af66b0f49f24b3c8a146a37b00f23e3',50,0),('grad_norm',0.957834005355835,1757471051067,'2af66b0f49f24b3c8a146a37b00f23e3',100,0),('grad_norm',10.829360008239746,1757471069582,'2af66b0f49f24b3c8a146a37b00f23e3',150,0),('grad_norm',1.8385103940963745,1757471088718,'2af66b0f49f24b3c8a146a37b00f23e3',200,0),('grad_norm',0.6621782779693604,1757471114318,'2af66b0f49f24b3c8a146a37b00f23e3',250,0),('grad_norm',2.664689779281616,1757471134119,'2af66b0f49f24b3c8a146a37b00f23e3',300,0),('grad_norm',0.678034245967865,1757471152105,'2af66b0f49f24b3c8a146a37b00f23e3',350,0),('grad_norm',1.7078356742858887,1757471170307,'2af66b0f49f24b3c8a146a37b00f23e3',400,0),('grad_norm',3.3649120330810547,1757471195750,'2af66b0f49f24b3c8a146a37b00f23e3',450,0),('grad_norm',0.3644672632217407,1757471214093,'2af66b0f49f24b3c8a146a37b00f23e3',500,0),('grad_norm',3.3584203720092773,1757471233139,'2af66b0f49f24b3c8a146a37b00f23e3',550,0),('grad_norm',3.8738865852355957,1757471251690,'2af66b0f49f24b3c8a146a37b00f23e3',600,0),('grad_norm',2.3112242221832275,1757471278563,'2af66b0f49f24b3c8a146a37b00f23e3',650,0),('grad_norm',5.753401756286621,1757471296977,'2af66b0f49f24b3c8a146a37b00f23e3',700,0),('grad_norm',3.1449172496795654,1757471314526,'2af66b0f49f24b3c8a146a37b00f23e3',750,0),('grad_norm',3.2125461101531982,1757471332733,'2af66b0f49f24b3c8a146a37b00f23e3',800,0),('learning_rate',0.0000468905472636816,1757471032185,'2af66b0f49f24b3c8a146a37b00f23e3',50,0),('learning_rate',0.000043781094527363184,1757471051067,'2af66b0f49f24b3c8a146a37b00f23e3',100,0),('learning_rate',0.00004067164179104478,1757471069582,'2af66b0f49f24b3c8a146a37b00f23e3',150,0),('learning_rate',0.00003756218905472637,1757471088718,'2af66b0f49f24b3c8a146a37b00f23e3',200,0),('learning_rate',0.00003445273631840796,1757471114318,'2af66b0f49f24b3c8a146a37b00f23e3',250,0),('learning_rate',0.000031343283582089554,1757471134119,'2af66b0f49f24b3c8a146a37b00f23e3',300,0),('learning_rate',0.00002823383084577115,1757471152105,'2af66b0f49f24b3c8a146a37b00f23e3',350,0),('learning_rate',0.00002512437810945274,1757471170307,'2af66b0f49f24b3c8a146a37b00f23e3',400,0),('learning_rate',0.00002201492537313433,1757471195750,'2af66b0f49f24b3c8a146a37b00f23e3',450,0),('learning_rate',0.00001890547263681592,1757471214093,'2af66b0f49f24b3c8a146a37b00f23e3',500,0),('learning_rate',0.000015796019900497512,1757471233139,'2af66b0f49f24b3c8a146a37b00f23e3',550,0),('learning_rate',0.000012686567164179105,1757471251690,'2af66b0f49f24b3c8a146a37b00f23e3',600,0),('learning_rate',0.000009577114427860696,1757471278563,'2af66b0f49f24b3c8a146a37b00f23e3',650,0),('learning_rate',0.000006467661691542288,1757471296977,'2af66b0f49f24b3c8a146a37b00f23e3',700,0),('learning_rate',0.000003358208955223881,1757471314526,'2af66b0f49f24b3c8a146a37b00f23e3',750,0),('learning_rate',0.00000024875621890547267,1757471332733,'2af66b0f49f24b3c8a146a37b00f23e3',800,0),('loss',0.1309,1757471032185,'2af66b0f49f24b3c8a146a37b00f23e3',50,0),('loss',0.1144,1757471051067,'2af66b0f49f24b3c8a146a37b00f23e3',100,0),('loss',0.1206,1757471069582,'2af66b0f49f24b3c8a146a37b00f23e3',150,0),('loss',0.1056,1757471088718,'2af66b0f49f24b3c8a146a37b00f23e3',200,0),('loss',0.1069,1757471114318,'2af66b0f49f24b3c8a146a37b00f23e3',250,0),('loss',0.1108,1757471134119,'2af66b0f49f24b3c8a146a37b00f23e3',300,0),('loss',0.0879,1757471152105,'2af66b0f49f24b3c8a146a37b00f23e3',350,0),('loss',0.1021,1757471170307,'2af66b0f49f24b3c8a146a37b00f23e3',400,0),('loss',0.093,1757471195750,'2af66b0f49f24b3c8a146a37b00f23e3',450,0),('loss',0.0957,1757471214093,'2af66b0f49f24b3c8a146a37b00f23e3',500,0),('loss',0.119,1757471233139,'2af66b0f49f24b3c8a146a37b00f23e3',550,0),('loss',0.0826,1757471251690,'2af66b0f49f24b3c8a146a37b00f23e3',600,0),('loss',0.0929,1757471278563,'2af66b0f49f24b3c8a146a37b00f23e3',650,0),('loss',0.0931,1757471296977,'2af66b0f49f24b3c8a146a37b00f23e3',700,0),('loss',0.093,1757471314526,'2af66b0f49f24b3c8a146a37b00f23e3',750,0),('loss',0.0832,1757471332733,'2af66b0f49f24b3c8a146a37b00f23e3',800,0),('total_flos',110776915584216,1757471342401,'2af66b0f49f24b3c8a146a37b00f23e3',804,0),('train_loss',0.10206905707939347,1757471342401,'2af66b0f49f24b3c8a146a37b00f23e3',804,0),('train_runtime',328.5051,1757471342401,'2af66b0f49f24b3c8a146a37b00f23e3',804,0),('train_samples_per_second',39.132,1757471342401,'2af66b0f49f24b3c8a146a37b00f23e3',804,0),('train_steps_per_second',2.447,1757471342401,'2af66b0f49f24b3c8a146a37b00f23e3',804,0);
/*!40000 ALTER TABLE `metrics` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `model_version_tags`
--

DROP TABLE IF EXISTS `model_version_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `model_version_tags` (
  `key` varchar(250) NOT NULL,
  `value` varchar(5000) DEFAULT NULL,
  `name` varchar(256) NOT NULL,
  `version` int NOT NULL,
  PRIMARY KEY (`key`,`name`,`version`),
  KEY `name` (`name`,`version`),
  CONSTRAINT `model_version_tags_ibfk_1` FOREIGN KEY (`name`, `version`) REFERENCES `model_versions` (`name`, `version`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `model_version_tags`
--

LOCK TABLES `model_version_tags` WRITE;
/*!40000 ALTER TABLE `model_version_tags` DISABLE KEYS */;
/*!40000 ALTER TABLE `model_version_tags` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `model_versions`
--

DROP TABLE IF EXISTS `model_versions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `model_versions` (
  `name` varchar(256) NOT NULL,
  `version` int NOT NULL,
  `creation_time` bigint DEFAULT NULL,
  `last_updated_time` bigint DEFAULT NULL,
  `description` varchar(5000) DEFAULT NULL,
  `user_id` varchar(256) DEFAULT NULL,
  `current_stage` varchar(20) DEFAULT NULL,
  `source` varchar(500) DEFAULT NULL,
  `run_id` varchar(32) DEFAULT NULL,
  `status` varchar(20) DEFAULT NULL,
  `status_message` varchar(500) DEFAULT NULL,
  `run_link` varchar(500) DEFAULT NULL,
  `storage_location` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`name`,`version`),
  CONSTRAINT `model_versions_ibfk_1` FOREIGN KEY (`name`) REFERENCES `registered_models` (`name`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `model_versions`
--

LOCK TABLES `model_versions` WRITE;
/*!40000 ALTER TABLE `model_versions` DISABLE KEYS */;
/*!40000 ALTER TABLE `model_versions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `params`
--

DROP TABLE IF EXISTS `params`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `params` (
  `key` varchar(250) NOT NULL,
  `value` varchar(8000) NOT NULL,
  `run_uuid` varchar(32) NOT NULL,
  PRIMARY KEY (`key`,`run_uuid`),
  KEY `index_params_run_uuid` (`run_uuid`),
  CONSTRAINT `params_ibfk_1` FOREIGN KEY (`run_uuid`) REFERENCES `runs` (`run_uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `params`
--

LOCK TABLES `params` WRITE;
/*!40000 ALTER TABLE `params` DISABLE KEYS */;
INSERT INTO `params` VALUES ('_attn_implementation_autoset','True','14906037c15c463aa92b9fbc13f58c1c'),('_attn_implementation_autoset','True','2af66b0f49f24b3c8a146a37b00f23e3'),('_name_or_path','klue/bert-base','14906037c15c463aa92b9fbc13f58c1c'),('_name_or_path','klue/bert-base','2af66b0f49f24b3c8a146a37b00f23e3'),('accelerator_config','{\'split_batches\': False, \'dispatch_batches\': None, \'even_batches\': True, \'use_seedable_sampler\': True, \'non_blocking\': False, \'gradient_accumulation_kwargs\': None}','14906037c15c463aa92b9fbc13f58c1c'),('accelerator_config','{\'split_batches\': False, \'dispatch_batches\': None, \'even_batches\': True, \'use_seedable_sampler\': True, \'non_blocking\': False, \'gradient_accumulation_kwargs\': None}','2af66b0f49f24b3c8a146a37b00f23e3'),('adafactor','False','14906037c15c463aa92b9fbc13f58c1c'),('adafactor','False','2af66b0f49f24b3c8a146a37b00f23e3'),('adam_beta1','0.9','14906037c15c463aa92b9fbc13f58c1c'),('adam_beta1','0.9','2af66b0f49f24b3c8a146a37b00f23e3'),('adam_beta2','0.999','14906037c15c463aa92b9fbc13f58c1c'),('adam_beta2','0.999','2af66b0f49f24b3c8a146a37b00f23e3'),('adam_epsilon','1e-08','14906037c15c463aa92b9fbc13f58c1c'),('adam_epsilon','1e-08','2af66b0f49f24b3c8a146a37b00f23e3'),('add_cross_attention','False','14906037c15c463aa92b9fbc13f58c1c'),('add_cross_attention','False','2af66b0f49f24b3c8a146a37b00f23e3'),('architectures','[\'BertForMaskedLM\']','14906037c15c463aa92b9fbc13f58c1c'),('architectures','[\'BertForMaskedLM\']','2af66b0f49f24b3c8a146a37b00f23e3'),('attention_probs_dropout_prob','0.1','14906037c15c463aa92b9fbc13f58c1c'),('attention_probs_dropout_prob','0.1','2af66b0f49f24b3c8a146a37b00f23e3'),('auto_find_batch_size','False','14906037c15c463aa92b9fbc13f58c1c'),('auto_find_batch_size','False','2af66b0f49f24b3c8a146a37b00f23e3'),('average_tokens_across_devices','False','14906037c15c463aa92b9fbc13f58c1c'),('average_tokens_across_devices','False','2af66b0f49f24b3c8a146a37b00f23e3'),('bad_words_ids','None','14906037c15c463aa92b9fbc13f58c1c'),('bad_words_ids','None','2af66b0f49f24b3c8a146a37b00f23e3'),('batch_eval_metrics','False','14906037c15c463aa92b9fbc13f58c1c'),('batch_eval_metrics','False','2af66b0f49f24b3c8a146a37b00f23e3'),('begin_suppress_tokens','None','14906037c15c463aa92b9fbc13f58c1c'),('begin_suppress_tokens','None','2af66b0f49f24b3c8a146a37b00f23e3'),('bf16','False','14906037c15c463aa92b9fbc13f58c1c'),('bf16','False','2af66b0f49f24b3c8a146a37b00f23e3'),('bf16_full_eval','False','14906037c15c463aa92b9fbc13f58c1c'),('bf16_full_eval','False','2af66b0f49f24b3c8a146a37b00f23e3'),('bos_token_id','None','14906037c15c463aa92b9fbc13f58c1c'),('bos_token_id','None','2af66b0f49f24b3c8a146a37b00f23e3'),('chunk_size_feed_forward','0','14906037c15c463aa92b9fbc13f58c1c'),('chunk_size_feed_forward','0','2af66b0f49f24b3c8a146a37b00f23e3'),('classifier_dropout','None','14906037c15c463aa92b9fbc13f58c1c'),('classifier_dropout','None','2af66b0f49f24b3c8a146a37b00f23e3'),('cross_attention_hidden_size','None','14906037c15c463aa92b9fbc13f58c1c'),('cross_attention_hidden_size','None','2af66b0f49f24b3c8a146a37b00f23e3'),('data_seed','None','14906037c15c463aa92b9fbc13f58c1c'),('data_seed','None','2af66b0f49f24b3c8a146a37b00f23e3'),('dataloader_drop_last','False','14906037c15c463aa92b9fbc13f58c1c'),('dataloader_drop_last','False','2af66b0f49f24b3c8a146a37b00f23e3'),('dataloader_num_workers','0','14906037c15c463aa92b9fbc13f58c1c'),('dataloader_num_workers','0','2af66b0f49f24b3c8a146a37b00f23e3'),('dataloader_persistent_workers','False','14906037c15c463aa92b9fbc13f58c1c'),('dataloader_persistent_workers','False','2af66b0f49f24b3c8a146a37b00f23e3'),('dataloader_pin_memory','True','14906037c15c463aa92b9fbc13f58c1c'),('dataloader_pin_memory','False','2af66b0f49f24b3c8a146a37b00f23e3'),('dataloader_prefetch_factor','None','14906037c15c463aa92b9fbc13f58c1c'),('dataloader_prefetch_factor','None','2af66b0f49f24b3c8a146a37b00f23e3'),('ddp_backend','None','14906037c15c463aa92b9fbc13f58c1c'),('ddp_backend','None','2af66b0f49f24b3c8a146a37b00f23e3'),('ddp_broadcast_buffers','None','14906037c15c463aa92b9fbc13f58c1c'),('ddp_broadcast_buffers','None','2af66b0f49f24b3c8a146a37b00f23e3'),('ddp_bucket_cap_mb','None','14906037c15c463aa92b9fbc13f58c1c'),('ddp_bucket_cap_mb','None','2af66b0f49f24b3c8a146a37b00f23e3'),('ddp_find_unused_parameters','None','14906037c15c463aa92b9fbc13f58c1c'),('ddp_find_unused_parameters','None','2af66b0f49f24b3c8a146a37b00f23e3'),('ddp_timeout','1800','14906037c15c463aa92b9fbc13f58c1c'),('ddp_timeout','1800','2af66b0f49f24b3c8a146a37b00f23e3'),('debug','[]','14906037c15c463aa92b9fbc13f58c1c'),('debug','[]','2af66b0f49f24b3c8a146a37b00f23e3'),('decoder_start_token_id','None','14906037c15c463aa92b9fbc13f58c1c'),('decoder_start_token_id','None','2af66b0f49f24b3c8a146a37b00f23e3'),('deepspeed','None','14906037c15c463aa92b9fbc13f58c1c'),('deepspeed','None','2af66b0f49f24b3c8a146a37b00f23e3'),('disable_tqdm','False','14906037c15c463aa92b9fbc13f58c1c'),('disable_tqdm','False','2af66b0f49f24b3c8a146a37b00f23e3'),('dispatch_batches','None','14906037c15c463aa92b9fbc13f58c1c'),('dispatch_batches','None','2af66b0f49f24b3c8a146a37b00f23e3'),('diversity_penalty','0.0','14906037c15c463aa92b9fbc13f58c1c'),('diversity_penalty','0.0','2af66b0f49f24b3c8a146a37b00f23e3'),('do_eval','True','14906037c15c463aa92b9fbc13f58c1c'),('do_eval','True','2af66b0f49f24b3c8a146a37b00f23e3'),('do_predict','False','14906037c15c463aa92b9fbc13f58c1c'),('do_predict','False','2af66b0f49f24b3c8a146a37b00f23e3'),('do_sample','False','14906037c15c463aa92b9fbc13f58c1c'),('do_sample','False','2af66b0f49f24b3c8a146a37b00f23e3'),('do_train','False','14906037c15c463aa92b9fbc13f58c1c'),('do_train','False','2af66b0f49f24b3c8a146a37b00f23e3'),('early_stopping','False','14906037c15c463aa92b9fbc13f58c1c'),('early_stopping','False','2af66b0f49f24b3c8a146a37b00f23e3'),('encoder_no_repeat_ngram_size','0','14906037c15c463aa92b9fbc13f58c1c'),('encoder_no_repeat_ngram_size','0','2af66b0f49f24b3c8a146a37b00f23e3'),('eos_token_id','None','14906037c15c463aa92b9fbc13f58c1c'),('eos_token_id','None','2af66b0f49f24b3c8a146a37b00f23e3'),('eval_accumulation_steps','None','14906037c15c463aa92b9fbc13f58c1c'),('eval_accumulation_steps','None','2af66b0f49f24b3c8a146a37b00f23e3'),('eval_delay','0','14906037c15c463aa92b9fbc13f58c1c'),('eval_delay','0','2af66b0f49f24b3c8a146a37b00f23e3'),('eval_do_concat_batches','True','14906037c15c463aa92b9fbc13f58c1c'),('eval_do_concat_batches','True','2af66b0f49f24b3c8a146a37b00f23e3'),('eval_on_start','False','14906037c15c463aa92b9fbc13f58c1c'),('eval_on_start','False','2af66b0f49f24b3c8a146a37b00f23e3'),('eval_steps','200','14906037c15c463aa92b9fbc13f58c1c'),('eval_steps','200','2af66b0f49f24b3c8a146a37b00f23e3'),('eval_strategy','steps','14906037c15c463aa92b9fbc13f58c1c'),('eval_strategy','steps','2af66b0f49f24b3c8a146a37b00f23e3'),('eval_use_gather_object','False','14906037c15c463aa92b9fbc13f58c1c'),('eval_use_gather_object','False','2af66b0f49f24b3c8a146a37b00f23e3'),('evaluation_strategy','None','14906037c15c463aa92b9fbc13f58c1c'),('evaluation_strategy','steps','2af66b0f49f24b3c8a146a37b00f23e3'),('exponential_decay_length_penalty','None','14906037c15c463aa92b9fbc13f58c1c'),('exponential_decay_length_penalty','None','2af66b0f49f24b3c8a146a37b00f23e3'),('finetuning_task','None','14906037c15c463aa92b9fbc13f58c1c'),('finetuning_task','None','2af66b0f49f24b3c8a146a37b00f23e3'),('forced_bos_token_id','None','14906037c15c463aa92b9fbc13f58c1c'),('forced_bos_token_id','None','2af66b0f49f24b3c8a146a37b00f23e3'),('forced_eos_token_id','None','14906037c15c463aa92b9fbc13f58c1c'),('forced_eos_token_id','None','2af66b0f49f24b3c8a146a37b00f23e3'),('fp16','False','14906037c15c463aa92b9fbc13f58c1c'),('fp16','False','2af66b0f49f24b3c8a146a37b00f23e3'),('fp16_backend','auto','14906037c15c463aa92b9fbc13f58c1c'),('fp16_backend','auto','2af66b0f49f24b3c8a146a37b00f23e3'),('fp16_full_eval','False','14906037c15c463aa92b9fbc13f58c1c'),('fp16_full_eval','False','2af66b0f49f24b3c8a146a37b00f23e3'),('fp16_opt_level','O1','14906037c15c463aa92b9fbc13f58c1c'),('fp16_opt_level','O1','2af66b0f49f24b3c8a146a37b00f23e3'),('fsdp','[]','14906037c15c463aa92b9fbc13f58c1c'),('fsdp','[]','2af66b0f49f24b3c8a146a37b00f23e3'),('fsdp_config','{\'min_num_params\': 0, \'xla\': False, \'xla_fsdp_v2\': False, \'xla_fsdp_grad_ckpt\': False}','14906037c15c463aa92b9fbc13f58c1c'),('fsdp_config','{\'min_num_params\': 0, \'xla\': False, \'xla_fsdp_v2\': False, \'xla_fsdp_grad_ckpt\': False}','2af66b0f49f24b3c8a146a37b00f23e3'),('fsdp_min_num_params','0','14906037c15c463aa92b9fbc13f58c1c'),('fsdp_min_num_params','0','2af66b0f49f24b3c8a146a37b00f23e3'),('fsdp_transformer_layer_cls_to_wrap','None','14906037c15c463aa92b9fbc13f58c1c'),('fsdp_transformer_layer_cls_to_wrap','None','2af66b0f49f24b3c8a146a37b00f23e3'),('full_determinism','False','14906037c15c463aa92b9fbc13f58c1c'),('full_determinism','False','2af66b0f49f24b3c8a146a37b00f23e3'),('gradient_accumulation_steps','1','14906037c15c463aa92b9fbc13f58c1c'),('gradient_accumulation_steps','1','2af66b0f49f24b3c8a146a37b00f23e3'),('gradient_checkpointing','False','14906037c15c463aa92b9fbc13f58c1c'),('gradient_checkpointing','False','2af66b0f49f24b3c8a146a37b00f23e3'),('gradient_checkpointing_kwargs','None','14906037c15c463aa92b9fbc13f58c1c'),('gradient_checkpointing_kwargs','None','2af66b0f49f24b3c8a146a37b00f23e3'),('greater_is_better','True','14906037c15c463aa92b9fbc13f58c1c'),('greater_is_better','True','2af66b0f49f24b3c8a146a37b00f23e3'),('group_by_length','False','14906037c15c463aa92b9fbc13f58c1c'),('group_by_length','False','2af66b0f49f24b3c8a146a37b00f23e3'),('half_precision_backend','auto','14906037c15c463aa92b9fbc13f58c1c'),('half_precision_backend','auto','2af66b0f49f24b3c8a146a37b00f23e3'),('hidden_act','gelu','14906037c15c463aa92b9fbc13f58c1c'),('hidden_act','gelu','2af66b0f49f24b3c8a146a37b00f23e3'),('hidden_dropout_prob','0.1','14906037c15c463aa92b9fbc13f58c1c'),('hidden_dropout_prob','0.1','2af66b0f49f24b3c8a146a37b00f23e3'),('hidden_size','768','14906037c15c463aa92b9fbc13f58c1c'),('hidden_size','768','2af66b0f49f24b3c8a146a37b00f23e3'),('hub_always_push','False','14906037c15c463aa92b9fbc13f58c1c'),('hub_always_push','False','2af66b0f49f24b3c8a146a37b00f23e3'),('hub_model_id','None','14906037c15c463aa92b9fbc13f58c1c'),('hub_model_id','None','2af66b0f49f24b3c8a146a37b00f23e3'),('hub_private_repo','None','14906037c15c463aa92b9fbc13f58c1c'),('hub_private_repo','None','2af66b0f49f24b3c8a146a37b00f23e3'),('hub_strategy','every_save','14906037c15c463aa92b9fbc13f58c1c'),('hub_strategy','every_save','2af66b0f49f24b3c8a146a37b00f23e3'),('hub_token','<HUB_TOKEN>','14906037c15c463aa92b9fbc13f58c1c'),('hub_token','<HUB_TOKEN>','2af66b0f49f24b3c8a146a37b00f23e3'),('id2label','{0: \'0\', 1: \'1\', 2: \'2\'}','14906037c15c463aa92b9fbc13f58c1c'),('id2label','{0: \'0\', 1: \'1\', 2: \'2\'}','2af66b0f49f24b3c8a146a37b00f23e3'),('ignore_data_skip','False','14906037c15c463aa92b9fbc13f58c1c'),('ignore_data_skip','False','2af66b0f49f24b3c8a146a37b00f23e3'),('include_for_metrics','[]','14906037c15c463aa92b9fbc13f58c1c'),('include_for_metrics','[]','2af66b0f49f24b3c8a146a37b00f23e3'),('include_inputs_for_metrics','False','14906037c15c463aa92b9fbc13f58c1c'),('include_inputs_for_metrics','False','2af66b0f49f24b3c8a146a37b00f23e3'),('include_num_input_tokens_seen','False','14906037c15c463aa92b9fbc13f58c1c'),('include_num_input_tokens_seen','False','2af66b0f49f24b3c8a146a37b00f23e3'),('include_tokens_per_second','False','14906037c15c463aa92b9fbc13f58c1c'),('include_tokens_per_second','False','2af66b0f49f24b3c8a146a37b00f23e3'),('initializer_range','0.02','14906037c15c463aa92b9fbc13f58c1c'),('initializer_range','0.02','2af66b0f49f24b3c8a146a37b00f23e3'),('intermediate_size','3072','14906037c15c463aa92b9fbc13f58c1c'),('intermediate_size','3072','2af66b0f49f24b3c8a146a37b00f23e3'),('is_decoder','False','14906037c15c463aa92b9fbc13f58c1c'),('is_decoder','False','2af66b0f49f24b3c8a146a37b00f23e3'),('is_encoder_decoder','False','14906037c15c463aa92b9fbc13f58c1c'),('is_encoder_decoder','False','2af66b0f49f24b3c8a146a37b00f23e3'),('jit_mode_eval','False','14906037c15c463aa92b9fbc13f58c1c'),('jit_mode_eval','False','2af66b0f49f24b3c8a146a37b00f23e3'),('label_names','None','14906037c15c463aa92b9fbc13f58c1c'),('label_names','None','2af66b0f49f24b3c8a146a37b00f23e3'),('label_smoothing_factor','0.0','14906037c15c463aa92b9fbc13f58c1c'),('label_smoothing_factor','0.0','2af66b0f49f24b3c8a146a37b00f23e3'),('label2id','{\'0\': 0, \'1\': 1, \'2\': 2}','14906037c15c463aa92b9fbc13f58c1c'),('label2id','{\'0\': 0, \'1\': 1, \'2\': 2}','2af66b0f49f24b3c8a146a37b00f23e3'),('layer_norm_eps','1e-12','14906037c15c463aa92b9fbc13f58c1c'),('layer_norm_eps','1e-12','2af66b0f49f24b3c8a146a37b00f23e3'),('learning_rate','5e-05','14906037c15c463aa92b9fbc13f58c1c'),('learning_rate','5e-05','2af66b0f49f24b3c8a146a37b00f23e3'),('length_column_name','length','14906037c15c463aa92b9fbc13f58c1c'),('length_column_name','length','2af66b0f49f24b3c8a146a37b00f23e3'),('length_penalty','1.0','14906037c15c463aa92b9fbc13f58c1c'),('length_penalty','1.0','2af66b0f49f24b3c8a146a37b00f23e3'),('load_best_model_at_end','True','14906037c15c463aa92b9fbc13f58c1c'),('load_best_model_at_end','True','2af66b0f49f24b3c8a146a37b00f23e3'),('local_rank','0','14906037c15c463aa92b9fbc13f58c1c'),('local_rank','0','2af66b0f49f24b3c8a146a37b00f23e3'),('log_level','passive','14906037c15c463aa92b9fbc13f58c1c'),('log_level','passive','2af66b0f49f24b3c8a146a37b00f23e3'),('log_level_replica','warning','14906037c15c463aa92b9fbc13f58c1c'),('log_level_replica','warning','2af66b0f49f24b3c8a146a37b00f23e3'),('log_on_each_node','True','14906037c15c463aa92b9fbc13f58c1c'),('log_on_each_node','True','2af66b0f49f24b3c8a146a37b00f23e3'),('logging_dir','models/taste_bert/run_20250910_120109/runs/Sep10_12-01-09_haebin-ui-MacBookPro.local','14906037c15c463aa92b9fbc13f58c1c'),('logging_dir','models/taste_bert_klue_base/run_20250910_112333/runs/Sep10_11-23-33_haebin-ui-MacBookPro.local','2af66b0f49f24b3c8a146a37b00f23e3'),('logging_first_step','False','14906037c15c463aa92b9fbc13f58c1c'),('logging_first_step','False','2af66b0f49f24b3c8a146a37b00f23e3'),('logging_nan_inf_filter','True','14906037c15c463aa92b9fbc13f58c1c'),('logging_nan_inf_filter','True','2af66b0f49f24b3c8a146a37b00f23e3'),('logging_steps','50','14906037c15c463aa92b9fbc13f58c1c'),('logging_steps','50','2af66b0f49f24b3c8a146a37b00f23e3'),('logging_strategy','steps','14906037c15c463aa92b9fbc13f58c1c'),('logging_strategy','steps','2af66b0f49f24b3c8a146a37b00f23e3'),('lr_scheduler_kwargs','{}','14906037c15c463aa92b9fbc13f58c1c'),('lr_scheduler_kwargs','{}','2af66b0f49f24b3c8a146a37b00f23e3'),('lr_scheduler_type','linear','14906037c15c463aa92b9fbc13f58c1c'),('lr_scheduler_type','linear','2af66b0f49f24b3c8a146a37b00f23e3'),('max_grad_norm','1.0','14906037c15c463aa92b9fbc13f58c1c'),('max_grad_norm','1.0','2af66b0f49f24b3c8a146a37b00f23e3'),('max_length','20','14906037c15c463aa92b9fbc13f58c1c'),('max_length','20','2af66b0f49f24b3c8a146a37b00f23e3'),('max_position_embeddings','512','14906037c15c463aa92b9fbc13f58c1c'),('max_position_embeddings','512','2af66b0f49f24b3c8a146a37b00f23e3'),('max_steps','-1','14906037c15c463aa92b9fbc13f58c1c'),('max_steps','-1','2af66b0f49f24b3c8a146a37b00f23e3'),('metric_for_best_model','f1','14906037c15c463aa92b9fbc13f58c1c'),('metric_for_best_model','f1','2af66b0f49f24b3c8a146a37b00f23e3'),('min_length','0','14906037c15c463aa92b9fbc13f58c1c'),('min_length','0','2af66b0f49f24b3c8a146a37b00f23e3'),('model_type','bert','14906037c15c463aa92b9fbc13f58c1c'),('model_type','bert','2af66b0f49f24b3c8a146a37b00f23e3'),('mp_parameters','','14906037c15c463aa92b9fbc13f58c1c'),('mp_parameters','','2af66b0f49f24b3c8a146a37b00f23e3'),('neftune_noise_alpha','None','14906037c15c463aa92b9fbc13f58c1c'),('neftune_noise_alpha','None','2af66b0f49f24b3c8a146a37b00f23e3'),('no_cuda','False','14906037c15c463aa92b9fbc13f58c1c'),('no_cuda','True','2af66b0f49f24b3c8a146a37b00f23e3'),('no_repeat_ngram_size','0','14906037c15c463aa92b9fbc13f58c1c'),('no_repeat_ngram_size','0','2af66b0f49f24b3c8a146a37b00f23e3'),('num_attention_heads','12','14906037c15c463aa92b9fbc13f58c1c'),('num_attention_heads','12','2af66b0f49f24b3c8a146a37b00f23e3'),('num_beam_groups','1','14906037c15c463aa92b9fbc13f58c1c'),('num_beam_groups','1','2af66b0f49f24b3c8a146a37b00f23e3'),('num_beams','1','14906037c15c463aa92b9fbc13f58c1c'),('num_beams','1','2af66b0f49f24b3c8a146a37b00f23e3'),('num_hidden_layers','12','14906037c15c463aa92b9fbc13f58c1c'),('num_hidden_layers','12','2af66b0f49f24b3c8a146a37b00f23e3'),('num_return_sequences','1','14906037c15c463aa92b9fbc13f58c1c'),('num_return_sequences','1','2af66b0f49f24b3c8a146a37b00f23e3'),('num_train_epochs','3','14906037c15c463aa92b9fbc13f58c1c'),('num_train_epochs','3','2af66b0f49f24b3c8a146a37b00f23e3'),('optim','adamw_torch','14906037c15c463aa92b9fbc13f58c1c'),('optim','adamw_torch','2af66b0f49f24b3c8a146a37b00f23e3'),('optim_args','None','14906037c15c463aa92b9fbc13f58c1c'),('optim_args','None','2af66b0f49f24b3c8a146a37b00f23e3'),('optim_target_modules','None','14906037c15c463aa92b9fbc13f58c1c'),('optim_target_modules','None','2af66b0f49f24b3c8a146a37b00f23e3'),('output_attentions','False','14906037c15c463aa92b9fbc13f58c1c'),('output_attentions','False','2af66b0f49f24b3c8a146a37b00f23e3'),('output_dir','models/taste_bert/run_20250910_120109','14906037c15c463aa92b9fbc13f58c1c'),('output_dir','models/taste_bert_klue_base/run_20250910_112333','2af66b0f49f24b3c8a146a37b00f23e3'),('output_hidden_states','False','14906037c15c463aa92b9fbc13f58c1c'),('output_hidden_states','False','2af66b0f49f24b3c8a146a37b00f23e3'),('output_scores','False','14906037c15c463aa92b9fbc13f58c1c'),('output_scores','False','2af66b0f49f24b3c8a146a37b00f23e3'),('overwrite_output_dir','False','14906037c15c463aa92b9fbc13f58c1c'),('overwrite_output_dir','False','2af66b0f49f24b3c8a146a37b00f23e3'),('pad_token_id','0','14906037c15c463aa92b9fbc13f58c1c'),('pad_token_id','0','2af66b0f49f24b3c8a146a37b00f23e3'),('past_index','-1','14906037c15c463aa92b9fbc13f58c1c'),('past_index','-1','2af66b0f49f24b3c8a146a37b00f23e3'),('per_device_eval_batch_size','16','14906037c15c463aa92b9fbc13f58c1c'),('per_device_eval_batch_size','16','2af66b0f49f24b3c8a146a37b00f23e3'),('per_device_train_batch_size','16','14906037c15c463aa92b9fbc13f58c1c'),('per_device_train_batch_size','16','2af66b0f49f24b3c8a146a37b00f23e3'),('per_gpu_eval_batch_size','None','14906037c15c463aa92b9fbc13f58c1c'),('per_gpu_eval_batch_size','None','2af66b0f49f24b3c8a146a37b00f23e3'),('per_gpu_train_batch_size','None','14906037c15c463aa92b9fbc13f58c1c'),('per_gpu_train_batch_size','None','2af66b0f49f24b3c8a146a37b00f23e3'),('position_embedding_type','absolute','14906037c15c463aa92b9fbc13f58c1c'),('position_embedding_type','absolute','2af66b0f49f24b3c8a146a37b00f23e3'),('prediction_loss_only','False','14906037c15c463aa92b9fbc13f58c1c'),('prediction_loss_only','False','2af66b0f49f24b3c8a146a37b00f23e3'),('prefix','None','14906037c15c463aa92b9fbc13f58c1c'),('prefix','None','2af66b0f49f24b3c8a146a37b00f23e3'),('problem_type','None','14906037c15c463aa92b9fbc13f58c1c'),('problem_type','None','2af66b0f49f24b3c8a146a37b00f23e3'),('pruned_heads','{}','14906037c15c463aa92b9fbc13f58c1c'),('pruned_heads','{}','2af66b0f49f24b3c8a146a37b00f23e3'),('push_to_hub','False','14906037c15c463aa92b9fbc13f58c1c'),('push_to_hub','False','2af66b0f49f24b3c8a146a37b00f23e3'),('push_to_hub_model_id','None','14906037c15c463aa92b9fbc13f58c1c'),('push_to_hub_model_id','None','2af66b0f49f24b3c8a146a37b00f23e3'),('push_to_hub_organization','None','14906037c15c463aa92b9fbc13f58c1c'),('push_to_hub_organization','None','2af66b0f49f24b3c8a146a37b00f23e3'),('push_to_hub_token','<PUSH_TO_HUB_TOKEN>','14906037c15c463aa92b9fbc13f58c1c'),('push_to_hub_token','<PUSH_TO_HUB_TOKEN>','2af66b0f49f24b3c8a146a37b00f23e3'),('ray_scope','last','14906037c15c463aa92b9fbc13f58c1c'),('ray_scope','last','2af66b0f49f24b3c8a146a37b00f23e3'),('remove_invalid_values','False','14906037c15c463aa92b9fbc13f58c1c'),('remove_invalid_values','False','2af66b0f49f24b3c8a146a37b00f23e3'),('remove_unused_columns','True','14906037c15c463aa92b9fbc13f58c1c'),('remove_unused_columns','True','2af66b0f49f24b3c8a146a37b00f23e3'),('repetition_penalty','1.0','14906037c15c463aa92b9fbc13f58c1c'),('repetition_penalty','1.0','2af66b0f49f24b3c8a146a37b00f23e3'),('report_to','[\'mlflow\']','14906037c15c463aa92b9fbc13f58c1c'),('report_to','[\'mlflow\']','2af66b0f49f24b3c8a146a37b00f23e3'),('restore_callback_states_from_checkpoint','False','14906037c15c463aa92b9fbc13f58c1c'),('restore_callback_states_from_checkpoint','False','2af66b0f49f24b3c8a146a37b00f23e3'),('resume_from_checkpoint','None','14906037c15c463aa92b9fbc13f58c1c'),('resume_from_checkpoint','None','2af66b0f49f24b3c8a146a37b00f23e3'),('return_dict','True','14906037c15c463aa92b9fbc13f58c1c'),('return_dict','True','2af66b0f49f24b3c8a146a37b00f23e3'),('return_dict_in_generate','False','14906037c15c463aa92b9fbc13f58c1c'),('return_dict_in_generate','False','2af66b0f49f24b3c8a146a37b00f23e3'),('run_name','models/taste_bert/run_20250910_120109','14906037c15c463aa92b9fbc13f58c1c'),('run_name','models/taste_bert_klue_base/run_20250910_112333','2af66b0f49f24b3c8a146a37b00f23e3'),('save_on_each_node','False','14906037c15c463aa92b9fbc13f58c1c'),('save_on_each_node','False','2af66b0f49f24b3c8a146a37b00f23e3'),('save_only_model','False','14906037c15c463aa92b9fbc13f58c1c'),('save_only_model','False','2af66b0f49f24b3c8a146a37b00f23e3'),('save_safetensors','True','14906037c15c463aa92b9fbc13f58c1c'),('save_safetensors','True','2af66b0f49f24b3c8a146a37b00f23e3'),('save_steps','200','14906037c15c463aa92b9fbc13f58c1c'),('save_steps','200','2af66b0f49f24b3c8a146a37b00f23e3'),('save_strategy','steps','14906037c15c463aa92b9fbc13f58c1c'),('save_strategy','steps','2af66b0f49f24b3c8a146a37b00f23e3'),('save_total_limit','2','14906037c15c463aa92b9fbc13f58c1c'),('save_total_limit','2','2af66b0f49f24b3c8a146a37b00f23e3'),('seed','42','14906037c15c463aa92b9fbc13f58c1c'),('seed','42','2af66b0f49f24b3c8a146a37b00f23e3'),('sep_token_id','None','14906037c15c463aa92b9fbc13f58c1c'),('sep_token_id','None','2af66b0f49f24b3c8a146a37b00f23e3'),('skip_memory_metrics','True','14906037c15c463aa92b9fbc13f58c1c'),('skip_memory_metrics','True','2af66b0f49f24b3c8a146a37b00f23e3'),('split_batches','None','14906037c15c463aa92b9fbc13f58c1c'),('split_batches','None','2af66b0f49f24b3c8a146a37b00f23e3'),('suppress_tokens','None','14906037c15c463aa92b9fbc13f58c1c'),('suppress_tokens','None','2af66b0f49f24b3c8a146a37b00f23e3'),('task_specific_params','None','14906037c15c463aa92b9fbc13f58c1c'),('task_specific_params','None','2af66b0f49f24b3c8a146a37b00f23e3'),('temperature','1.0','14906037c15c463aa92b9fbc13f58c1c'),('temperature','1.0','2af66b0f49f24b3c8a146a37b00f23e3'),('tf_legacy_loss','False','14906037c15c463aa92b9fbc13f58c1c'),('tf_legacy_loss','False','2af66b0f49f24b3c8a146a37b00f23e3'),('tf32','None','14906037c15c463aa92b9fbc13f58c1c'),('tf32','None','2af66b0f49f24b3c8a146a37b00f23e3'),('tie_encoder_decoder','False','14906037c15c463aa92b9fbc13f58c1c'),('tie_encoder_decoder','False','2af66b0f49f24b3c8a146a37b00f23e3'),('tie_word_embeddings','True','14906037c15c463aa92b9fbc13f58c1c'),('tie_word_embeddings','True','2af66b0f49f24b3c8a146a37b00f23e3'),('tokenizer_class','None','14906037c15c463aa92b9fbc13f58c1c'),('tokenizer_class','None','2af66b0f49f24b3c8a146a37b00f23e3'),('top_k','50','14906037c15c463aa92b9fbc13f58c1c'),('top_k','50','2af66b0f49f24b3c8a146a37b00f23e3'),('top_p','1.0','14906037c15c463aa92b9fbc13f58c1c'),('top_p','1.0','2af66b0f49f24b3c8a146a37b00f23e3'),('torch_compile','False','14906037c15c463aa92b9fbc13f58c1c'),('torch_compile','False','2af66b0f49f24b3c8a146a37b00f23e3'),('torch_compile_backend','None','14906037c15c463aa92b9fbc13f58c1c'),('torch_compile_backend','None','2af66b0f49f24b3c8a146a37b00f23e3'),('torch_compile_mode','None','14906037c15c463aa92b9fbc13f58c1c'),('torch_compile_mode','None','2af66b0f49f24b3c8a146a37b00f23e3'),('torch_dtype','None','14906037c15c463aa92b9fbc13f58c1c'),('torch_dtype','None','2af66b0f49f24b3c8a146a37b00f23e3'),('torch_empty_cache_steps','None','14906037c15c463aa92b9fbc13f58c1c'),('torch_empty_cache_steps','None','2af66b0f49f24b3c8a146a37b00f23e3'),('torchdynamo','None','14906037c15c463aa92b9fbc13f58c1c'),('torchdynamo','None','2af66b0f49f24b3c8a146a37b00f23e3'),('torchscript','False','14906037c15c463aa92b9fbc13f58c1c'),('torchscript','False','2af66b0f49f24b3c8a146a37b00f23e3'),('tpu_metrics_debug','False','14906037c15c463aa92b9fbc13f58c1c'),('tpu_metrics_debug','False','2af66b0f49f24b3c8a146a37b00f23e3'),('tpu_num_cores','None','14906037c15c463aa92b9fbc13f58c1c'),('tpu_num_cores','None','2af66b0f49f24b3c8a146a37b00f23e3'),('transformers_version','4.47.1','14906037c15c463aa92b9fbc13f58c1c'),('transformers_version','4.47.1','2af66b0f49f24b3c8a146a37b00f23e3'),('type_vocab_size','2','14906037c15c463aa92b9fbc13f58c1c'),('type_vocab_size','2','2af66b0f49f24b3c8a146a37b00f23e3'),('typical_p','1.0','14906037c15c463aa92b9fbc13f58c1c'),('typical_p','1.0','2af66b0f49f24b3c8a146a37b00f23e3'),('use_bfloat16','False','14906037c15c463aa92b9fbc13f58c1c'),('use_bfloat16','False','2af66b0f49f24b3c8a146a37b00f23e3'),('use_cache','True','14906037c15c463aa92b9fbc13f58c1c'),('use_cache','True','2af66b0f49f24b3c8a146a37b00f23e3'),('use_cpu','False','14906037c15c463aa92b9fbc13f58c1c'),('use_cpu','True','2af66b0f49f24b3c8a146a37b00f23e3'),('use_ipex','False','14906037c15c463aa92b9fbc13f58c1c'),('use_ipex','False','2af66b0f49f24b3c8a146a37b00f23e3'),('use_legacy_prediction_loop','False','14906037c15c463aa92b9fbc13f58c1c'),('use_legacy_prediction_loop','False','2af66b0f49f24b3c8a146a37b00f23e3'),('use_liger_kernel','False','14906037c15c463aa92b9fbc13f58c1c'),('use_liger_kernel','False','2af66b0f49f24b3c8a146a37b00f23e3'),('use_mps_device','False','14906037c15c463aa92b9fbc13f58c1c'),('use_mps_device','False','2af66b0f49f24b3c8a146a37b00f23e3'),('vocab_size','32000','14906037c15c463aa92b9fbc13f58c1c'),('vocab_size','32000','2af66b0f49f24b3c8a146a37b00f23e3'),('warmup_ratio','0.0','14906037c15c463aa92b9fbc13f58c1c'),('warmup_ratio','0.0','2af66b0f49f24b3c8a146a37b00f23e3'),('warmup_steps','0','14906037c15c463aa92b9fbc13f58c1c'),('warmup_steps','0','2af66b0f49f24b3c8a146a37b00f23e3'),('weight_decay','0.0','14906037c15c463aa92b9fbc13f58c1c'),('weight_decay','0.0','2af66b0f49f24b3c8a146a37b00f23e3');
/*!40000 ALTER TABLE `params` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `registered_model_aliases`
--

DROP TABLE IF EXISTS `registered_model_aliases`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `registered_model_aliases` (
  `alias` varchar(256) NOT NULL,
  `version` int NOT NULL,
  `name` varchar(256) NOT NULL,
  PRIMARY KEY (`name`,`alias`),
  CONSTRAINT `registered_model_alias_name_fkey` FOREIGN KEY (`name`) REFERENCES `registered_models` (`name`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `registered_model_aliases`
--

LOCK TABLES `registered_model_aliases` WRITE;
/*!40000 ALTER TABLE `registered_model_aliases` DISABLE KEYS */;
/*!40000 ALTER TABLE `registered_model_aliases` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `registered_model_tags`
--

DROP TABLE IF EXISTS `registered_model_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `registered_model_tags` (
  `key` varchar(250) NOT NULL,
  `value` varchar(5000) DEFAULT NULL,
  `name` varchar(256) NOT NULL,
  PRIMARY KEY (`key`,`name`),
  KEY `name` (`name`),
  CONSTRAINT `registered_model_tags_ibfk_1` FOREIGN KEY (`name`) REFERENCES `registered_models` (`name`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `registered_model_tags`
--

LOCK TABLES `registered_model_tags` WRITE;
/*!40000 ALTER TABLE `registered_model_tags` DISABLE KEYS */;
/*!40000 ALTER TABLE `registered_model_tags` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `registered_models`
--

DROP TABLE IF EXISTS `registered_models`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `registered_models` (
  `name` varchar(256) NOT NULL,
  `creation_time` bigint DEFAULT NULL,
  `last_updated_time` bigint DEFAULT NULL,
  `description` varchar(5000) DEFAULT NULL,
  PRIMARY KEY (`name`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `registered_models`
--

LOCK TABLES `registered_models` WRITE;
/*!40000 ALTER TABLE `registered_models` DISABLE KEYS */;
/*!40000 ALTER TABLE `registered_models` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `runs`
--

DROP TABLE IF EXISTS `runs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `runs` (
  `run_uuid` varchar(32) NOT NULL,
  `name` varchar(250) DEFAULT NULL,
  `source_type` varchar(20) DEFAULT NULL,
  `source_name` varchar(500) DEFAULT NULL,
  `entry_point_name` varchar(50) DEFAULT NULL,
  `user_id` varchar(256) DEFAULT NULL,
  `status` varchar(9) DEFAULT NULL,
  `start_time` bigint DEFAULT NULL,
  `end_time` bigint DEFAULT NULL,
  `source_version` varchar(50) DEFAULT NULL,
  `lifecycle_stage` varchar(20) DEFAULT NULL,
  `artifact_uri` varchar(200) DEFAULT NULL,
  `experiment_id` int DEFAULT NULL,
  `deleted_time` bigint DEFAULT NULL,
  PRIMARY KEY (`run_uuid`),
  KEY `experiment_id` (`experiment_id`),
  CONSTRAINT `runs_ibfk_1` FOREIGN KEY (`experiment_id`) REFERENCES `experiments` (`experiment_id`),
  CONSTRAINT `runs_chk_1` CHECK ((`status` in (_utf8mb4'SCHEDULED',_utf8mb4'FAILED',_utf8mb4'FINISHED',_utf8mb4'RUNNING',_utf8mb4'KILLED'))),
  CONSTRAINT `runs_lifecycle_stage` CHECK ((`lifecycle_stage` in (_utf8mb4'active',_utf8mb4'deleted'))),
  CONSTRAINT `source_type` CHECK ((`source_type` in (_utf8mb4'NOTEBOOK',_utf8mb4'JOB',_utf8mb4'LOCAL',_utf8mb4'UNKNOWN',_utf8mb4'PROJECT')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `runs`
--

LOCK TABLES `runs` WRITE;
/*!40000 ALTER TABLE `runs` DISABLE KEYS */;
INSERT INTO `runs` VALUES ('14906037c15c463aa92b9fbc13f58c1c','train_20250910_120109','UNKNOWN','','','haeb','FAILED',1757473270857,1757473440768,'','active','/mlflow/mlruns/1/14906037c15c463aa92b9fbc13f58c1c/artifacts',1,NULL),('2af66b0f49f24b3c8a146a37b00f23e3','train_20250910_112333','UNKNOWN','','','haeb','FAILED',1757471013694,1757471348831,'','active','/mlflow/mlruns/1/2af66b0f49f24b3c8a146a37b00f23e3/artifacts',1,NULL),('4303dc8c5f1e4f659b1946c43f41a361','pipeline_log','UNKNOWN','','','haeb','FAILED',1757471348235,1757471348273,'','active','/mlflow/mlruns/1/4303dc8c5f1e4f659b1946c43f41a361/artifacts',1,NULL),('47c88d7c26344d1da82bd697c2426b3e','pipeline_log','UNKNOWN','','','haeb','FAILED',1757473440350,1757473440396,'','active','/mlflow/mlruns/1/47c88d7c26344d1da82bd697c2426b3e/artifacts',1,NULL);
/*!40000 ALTER TABLE `runs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tags`
--

DROP TABLE IF EXISTS `tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tags` (
  `key` varchar(250) NOT NULL,
  `value` varchar(8000) DEFAULT NULL,
  `run_uuid` varchar(32) NOT NULL,
  PRIMARY KEY (`key`,`run_uuid`),
  KEY `index_tags_run_uuid` (`run_uuid`),
  CONSTRAINT `tags_ibfk_1` FOREIGN KEY (`run_uuid`) REFERENCES `runs` (`run_uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tags`
--

LOCK TABLES `tags` WRITE;
/*!40000 ALTER TABLE `tags` DISABLE KEYS */;
INSERT INTO `tags` VALUES ('mlflow.parentRunId','2af66b0f49f24b3c8a146a37b00f23e3','4303dc8c5f1e4f659b1946c43f41a361'),('mlflow.parentRunId','14906037c15c463aa92b9fbc13f58c1c','47c88d7c26344d1da82bd697c2426b3e'),('mlflow.runName','train_20250910_120109','14906037c15c463aa92b9fbc13f58c1c'),('mlflow.runName','train_20250910_112333','2af66b0f49f24b3c8a146a37b00f23e3'),('mlflow.runName','pipeline_log','4303dc8c5f1e4f659b1946c43f41a361'),('mlflow.runName','pipeline_log','47c88d7c26344d1da82bd697c2426b3e'),('mlflow.source.git.commit','f70068caedbe1503996ac4e4b940a2ca9881ced1','14906037c15c463aa92b9fbc13f58c1c'),('mlflow.source.git.commit','f70068caedbe1503996ac4e4b940a2ca9881ced1','2af66b0f49f24b3c8a146a37b00f23e3'),('mlflow.source.git.commit','f70068caedbe1503996ac4e4b940a2ca9881ced1','4303dc8c5f1e4f659b1946c43f41a361'),('mlflow.source.git.commit','f70068caedbe1503996ac4e4b940a2ca9881ced1','47c88d7c26344d1da82bd697c2426b3e'),('mlflow.source.name','train_model/01_train_taste_bert.py','14906037c15c463aa92b9fbc13f58c1c'),('mlflow.source.name','train_model/01_train_taste_bert.py','2af66b0f49f24b3c8a146a37b00f23e3'),('mlflow.source.name','train_model/01_train_taste_bert.py','4303dc8c5f1e4f659b1946c43f41a361'),('mlflow.source.name','train_model/01_train_taste_bert.py','47c88d7c26344d1da82bd697c2426b3e'),('mlflow.source.type','LOCAL','14906037c15c463aa92b9fbc13f58c1c'),('mlflow.source.type','LOCAL','2af66b0f49f24b3c8a146a37b00f23e3'),('mlflow.source.type','LOCAL','4303dc8c5f1e4f659b1946c43f41a361'),('mlflow.source.type','LOCAL','47c88d7c26344d1da82bd697c2426b3e'),('mlflow.user','haeb','14906037c15c463aa92b9fbc13f58c1c'),('mlflow.user','haeb','2af66b0f49f24b3c8a146a37b00f23e3'),('mlflow.user','haeb','4303dc8c5f1e4f659b1946c43f41a361'),('mlflow.user','haeb','47c88d7c26344d1da82bd697c2426b3e');
/*!40000 ALTER TABLE `tags` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `trace_info`
--

DROP TABLE IF EXISTS `trace_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `trace_info` (
  `request_id` varchar(50) NOT NULL,
  `experiment_id` int NOT NULL,
  `timestamp_ms` bigint NOT NULL,
  `execution_time_ms` bigint DEFAULT NULL,
  `status` varchar(50) NOT NULL,
  PRIMARY KEY (`request_id`),
  KEY `index_trace_info_experiment_id_timestamp_ms` (`experiment_id`,`timestamp_ms`),
  CONSTRAINT `fk_trace_info_experiment_id` FOREIGN KEY (`experiment_id`) REFERENCES `experiments` (`experiment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `trace_info`
--

LOCK TABLES `trace_info` WRITE;
/*!40000 ALTER TABLE `trace_info` DISABLE KEYS */;
/*!40000 ALTER TABLE `trace_info` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `trace_request_metadata`
--

DROP TABLE IF EXISTS `trace_request_metadata`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `trace_request_metadata` (
  `key` varchar(250) NOT NULL,
  `value` varchar(8000) DEFAULT NULL,
  `request_id` varchar(50) NOT NULL,
  PRIMARY KEY (`key`,`request_id`),
  KEY `index_trace_request_metadata_request_id` (`request_id`),
  CONSTRAINT `fk_trace_request_metadata_request_id` FOREIGN KEY (`request_id`) REFERENCES `trace_info` (`request_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `trace_request_metadata`
--

LOCK TABLES `trace_request_metadata` WRITE;
/*!40000 ALTER TABLE `trace_request_metadata` DISABLE KEYS */;
/*!40000 ALTER TABLE `trace_request_metadata` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `trace_tags`
--

DROP TABLE IF EXISTS `trace_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `trace_tags` (
  `key` varchar(250) NOT NULL,
  `value` varchar(8000) DEFAULT NULL,
  `request_id` varchar(50) NOT NULL,
  PRIMARY KEY (`key`,`request_id`),
  KEY `index_trace_tags_request_id` (`request_id`),
  CONSTRAINT `fk_trace_tags_request_id` FOREIGN KEY (`request_id`) REFERENCES `trace_info` (`request_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `trace_tags`
--

LOCK TABLES `trace_tags` WRITE;
/*!40000 ALTER TABLE `trace_tags` DISABLE KEYS */;
/*!40000 ALTER TABLE `trace_tags` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-09-10  4:19:08
