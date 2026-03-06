CREATE DATABASE  IF NOT EXISTS `pbd` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `pbd`;
-- MySQL dump 10.13  Distrib 8.0.41, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: pbd
-- ------------------------------------------------------
-- Server version	8.0.41

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `abonati`
--

DROP TABLE IF EXISTS `abonati`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `abonati` (
  `id_abonat` int NOT NULL AUTO_INCREMENT,
  `nume` varchar(45) DEFAULT NULL,
  `prenume` varchar(45) DEFAULT NULL,
  `email` varchar(45) DEFAULT NULL,
  `telefon` varchar(15) DEFAULT NULL,
  `cnp` varchar(13) DEFAULT NULL,
  `parola` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id_abonat`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `abonati`
--

LOCK TABLES `abonati` WRITE;
/*!40000 ALTER TABLE `abonati` DISABLE KEYS */;
INSERT INTO `abonati` VALUES (1,'Popescu','Ion','ion@email.com','0740000001','1900101123456','1234'),(2,'Radu','Alina','alina@email.com','0740000002','2920505123456','alina123'),(3,'daria','voicu','voicudaria_567@yahoo.com','0773376510','6040114161696','daria');
/*!40000 ALTER TABLE `abonati` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `abonati_servicii`
--

DROP TABLE IF EXISTS `abonati_servicii`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `abonati_servicii` (
  `id_abonati_servicii` int NOT NULL AUTO_INCREMENT,
  `id_abonat` int DEFAULT NULL,
  `id_serviciu` int DEFAULT NULL,
  `data_activare` date DEFAULT NULL,
  `cost_lunar` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`id_abonati_servicii`),
  KEY `id_abonat` (`id_abonat`),
  KEY `id_serviciu` (`id_serviciu`),
  CONSTRAINT `abonati_servicii_ibfk_1` FOREIGN KEY (`id_abonat`) REFERENCES `abonati` (`id_abonat`) ON DELETE CASCADE,
  CONSTRAINT `abonati_servicii_ibfk_2` FOREIGN KEY (`id_serviciu`) REFERENCES `servicii` (`id_serviciu`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `abonati_servicii`
--

LOCK TABLES `abonati_servicii` WRITE;
/*!40000 ALTER TABLE `abonati_servicii` DISABLE KEYS */;
INSERT INTO `abonati_servicii` VALUES (1,1,1,'2024-01-10',25.00),(2,2,1,'2024-01-19',25.00),(3,1,3,'2024-01-12',35.00);
/*!40000 ALTER TABLE `abonati_servicii` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `servicii`
--

DROP TABLE IF EXISTS `servicii`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `servicii` (
  `id_serviciu` int NOT NULL AUTO_INCREMENT,
  `nume_serviciu` varchar(100) DEFAULT NULL,
  `descriere` text,
  `tip_serviciu` varchar(45) DEFAULT NULL,
  `pret` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`id_serviciu`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `servicii`
--

LOCK TABLES `servicii` WRITE;
/*!40000 ALTER TABLE `servicii` DISABLE KEYS */;
INSERT INTO `servicii` VALUES (1,'Mobil Start','Voce 100 min + 5GB Net','Voce',25.00),(2,'Mobil Nelimitat','Totul nelimitat national','Voce',45.00),(3,'Net Fiber 500','Internet fix 500 Mbps','Internet',35.00),(4,'Net Fiber 1000','Internet fix 1000 Mbps','Internet',45.00);
/*!40000 ALTER TABLE `servicii` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-03-07  0:08:35
