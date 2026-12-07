-- MySQL dump 10.13  Distrib 26.7.0, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: citas_medicas
-- ------------------------------------------------------
-- Server version	26.7.0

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
-- Table structure for table `cita`
--

DROP TABLE IF EXISTS `cita`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cita` (
  `codigo` varchar(10) NOT NULL,
  `colegiatura_doctor` varchar(10) NOT NULL,
  `dni_paciente` varchar(8) NOT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `duracion_minutos` int NOT NULL DEFAULT '30',
  `motivo` varchar(200) NOT NULL,
  `estado` varchar(15) NOT NULL,
  `observacion` varchar(300) DEFAULT NULL,
  `pendiente_confirmacion_paciente` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`codigo`),
  KEY `colegiatura_doctor` (`colegiatura_doctor`),
  KEY `dni_paciente` (`dni_paciente`),
  CONSTRAINT `cita_ibfk_1` FOREIGN KEY (`colegiatura_doctor`) REFERENCES `doctor` (`colegiatura`),
  CONSTRAINT `cita_ibfk_2` FOREIGN KEY (`dni_paciente`) REFERENCES `paciente` (`dni`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cita`
--

LOCK TABLES `cita` WRITE;
/*!40000 ALTER TABLE `cita` DISABLE KEYS */;
INSERT INTO `cita` VALUES ('CIT-00001','045821','71234567','2026-10-20','09:00:00',30,'Control de presion arterial','PENDIENTE',NULL,0),('CIT-00002','038914','72345678','2026-10-21','10:30:00',30,'Dolor de cabeza frecuente','PENDIENTE',NULL,0),('CIT-00003','045821','71234567','2026-10-20','10:00:00',30,'Dolor de pecho','PENDIENTE',NULL,0),('CIT-00004','045821','71234567','2026-10-26','11:00:00',30,'Control','COMPLETADA','Presion normal, volver en 3 meses',0),('CIT-00005','045821','71234567','2026-10-26','12:00:00',30,'Chequeo','CONFIRMADA',NULL,0),('CIT-00006','067890','75076618','2026-11-21','08:30:00',30,'Seguimiento mensual de salud','PENDIENTE',NULL,0),('CIT-00007','038914','46532918','2026-11-18','10:00:00',30,'chequeo','PENDIENTE',NULL,0),('CIT-00008','038914','75076618','2026-12-04','08:30:00',30,'chequeo mensual','PENDIENTE',NULL,0),('CIT-00009','038915','76915983','2026-12-17','15:00:00',30,'Consulta para mi peque','CONFIRMADA','Reprogramacion de cita para el dia 17/12/26 - motivo cita seguimiento del peque',0),('CIT-00010','038915','75470695','2026-12-08','09:00:00',30,'consulta de la pequeña','CONFIRMADA',NULL,0),('CIT-00011','038915','72410230','2026-12-07','16:00:00',30,'consulta mensual','PENDIENTE','Repgromacion de cita',1),('CIT-00012','038915','76672910','2026-12-08','12:00:00',30,'consulta semanal','PENDIENTE',NULL,1);
/*!40000 ALTER TABLE `cita` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `doctor`
--

DROP TABLE IF EXISTS `doctor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `doctor` (
  `colegiatura` varchar(10) NOT NULL,
  `nombres` varchar(60) NOT NULL,
  `apellidos` varchar(60) NOT NULL,
  `telefono` varchar(15) DEFAULT NULL,
  `id_especialidad` bigint DEFAULT NULL,
  `id_usuario` bigint DEFAULT NULL,
  PRIMARY KEY (`colegiatura`),
  UNIQUE KEY `id_usuario` (`id_usuario`),
  KEY `id_especialidad` (`id_especialidad`),
  CONSTRAINT `doctor_ibfk_1` FOREIGN KEY (`id_especialidad`) REFERENCES `especialidad` (`id_especialidad`),
  CONSTRAINT `doctor_ibfk_2` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `doctor`
--

LOCK TABLES `doctor` WRITE;
/*!40000 ALTER TABLE `doctor` DISABLE KEYS */;
INSERT INTO `doctor` VALUES ('038914','Jorge Luis','Mendoza Rojas','965432109',3,4),('038915','German','Nizama','904721614',2,10),('045821','Carlos Alberto','Ramirez Torres','987654321',1,2),('052347','Lucia','Fernandez Quispe','976543210',2,3),('061234','Rosa Elena','Salazar Paredes','954321098',4,8),('067890','Miguel Angel','Rojas Vega','945678123',3,9);
/*!40000 ALTER TABLE `doctor` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `especialidad`
--

DROP TABLE IF EXISTS `especialidad`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `especialidad` (
  `id_especialidad` bigint NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `precio` decimal(10,2) NOT NULL DEFAULT '0.00',
  `activo` bit(1) NOT NULL,
  PRIMARY KEY (`id_especialidad`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `especialidad`
--

LOCK TABLES `especialidad` WRITE;
/*!40000 ALTER TABLE `especialidad` DISABLE KEYS */;
INSERT INTO `especialidad` VALUES (1,'Cardiologia','Corazon y presion arterial',120.00,_binary ''),(2,'Pediatria','Atencion de niños',80.00,_binary ''),(3,'Medicina General','Consulta general',60.00,_binary ''),(4,'Dermatologia','Piel, cabello y uñas',100.00,_binary ''),(5,'Traumatologia','Huesos y fracturas',110.00,_binary '');
/*!40000 ALTER TABLE `especialidad` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `horario_medico`
--

DROP TABLE IF EXISTS `horario_medico`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `horario_medico` (
  `id_horario` bigint NOT NULL AUTO_INCREMENT,
  `colegiatura_doctor` varchar(10) NOT NULL,
  `dia_semana` varchar(10) NOT NULL,
  `hora_inicio` time NOT NULL,
  `hora_fin` time NOT NULL,
  `activo` bit(1) NOT NULL,
  PRIMARY KEY (`id_horario`),
  KEY `colegiatura_doctor` (`colegiatura_doctor`),
  CONSTRAINT `horario_medico_ibfk_1` FOREIGN KEY (`colegiatura_doctor`) REFERENCES `doctor` (`colegiatura`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `horario_medico`
--

LOCK TABLES `horario_medico` WRITE;
/*!40000 ALTER TABLE `horario_medico` DISABLE KEYS */;
INSERT INTO `horario_medico` VALUES (1,'045821','LUNES','08:00:00','13:00:00',_binary ''),(2,'045821','MARTES','08:00:00','13:00:00',_binary ''),(3,'045821','MIERCOLES','08:00:00','13:00:00',_binary ''),(4,'052347','MARTES','14:00:00','19:00:00',_binary ''),(5,'052347','JUEVES','14:00:00','19:00:00',_binary ''),(6,'038914','LUNES','08:00:00','12:00:00',_binary ''),(7,'038914','MIERCOLES','08:00:00','12:00:00',_binary ''),(8,'038914','VIERNES','08:00:00','12:00:00',_binary ''),(9,'061234','VIERNES','09:00:00','13:00:00',_binary ''),(10,'067890','SABADO','08:00:00','12:00:00',_binary ''),(11,'067890','SABADO','14:00:00','17:00:00',_binary ''),(12,'038915','JUEVES','02:00:00','22:00:00',_binary ''),(13,'038915','MARTES','08:00:00','18:00:00',_binary ''),(14,'038915','LUNES','10:00:00','19:00:00',_binary '');
/*!40000 ALTER TABLE `horario_medico` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `paciente`
--

DROP TABLE IF EXISTS `paciente`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `paciente` (
  `dni` varchar(8) NOT NULL,
  `nombres` varchar(60) NOT NULL,
  `apellidos` varchar(60) NOT NULL,
  `fecha_nacimiento` date DEFAULT NULL,
  `telefono` varchar(15) DEFAULT NULL,
  `id_usuario` bigint DEFAULT NULL,
  PRIMARY KEY (`dni`),
  UNIQUE KEY `id_usuario` (`id_usuario`),
  CONSTRAINT `paciente_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `paciente`
--

LOCK TABLES `paciente` WRITE;
/*!40000 ALTER TABLE `paciente` DISABLE KEYS */;
INSERT INTO `paciente` VALUES ('46532918','Jose Luis','Sihuayro Sullca','2000-08-16',NULL,NULL),('71234567','Ana Maria','Gonzales Huaman','1998-05-14','999888777',NULL),('72345678','Pedro','Castillo Vargas','1985-11-02','923456789',NULL),('72410230','Nicole Jharumy','Miguel Flores',NULL,'953566215',NULL),('73456789','Luis','Perez Soto','2000-03-10','934567890',NULL),('75076618','German Junior','Suyon Nizama','2004-11-22',NULL,NULL),('75470695','Andy Mirelly','Benancio Sanchez',NULL,'956623576',NULL),('76672910','Luz Mariana','Paredes Miranda',NULL,'956356254',NULL),('76915983','Diego Antonio','Garcia Puyo',NULL,'953566215',NULL);
/*!40000 ALTER TABLE `paciente` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pago`
--

DROP TABLE IF EXISTS `pago`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pago` (
  `id_pago` bigint NOT NULL AUTO_INCREMENT,
  `codigo_cita` varchar(10) NOT NULL,
  `monto` decimal(10,2) NOT NULL,
  `metodo` varchar(15) NOT NULL,
  `estado` varchar(12) NOT NULL,
  `fecha_pago` datetime(6) NOT NULL,
  `numero_operacion` varchar(30) DEFAULT NULL,
  PRIMARY KEY (`id_pago`),
  KEY `codigo_cita` (`codigo_cita`),
  CONSTRAINT `pago_ibfk_1` FOREIGN KEY (`codigo_cita`) REFERENCES `cita` (`codigo`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pago`
--

LOCK TABLES `pago` WRITE;
/*!40000 ALTER TABLE `pago` DISABLE KEYS */;
INSERT INTO `pago` VALUES (1,'CIT-00004',80.00,'YAPE','COMPLETADO','2026-10-12 00:45:26.000000','OP-20261012004526'),(2,'CIT-00005',50.00,'EFECTIVO','COMPLETADO','2026-10-12 00:56:44.000000','OP-20261012005927'),(3,'CIT-00009',80.00,'TARJETA','COMPLETADO','2026-12-03 03:26:29.141764','OP-20261203032629'),(4,'CIT-00010',80.00,'TRANSFERENCIA','COMPLETADO','2026-12-06 02:01:50.653036','OP-20261206020150'),(5,'CIT-00011',80.00,'PLIN','COMPLETADO','2026-12-06 02:46:40.767735','OP-20261206024640'),(6,'CIT-00012',80.00,'TARJETA','COMPLETADO','2026-12-06 17:16:01.177030','OP-20261206171601');
/*!40000 ALTER TABLE `pago` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usuario`
--

DROP TABLE IF EXISTS `usuario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuario` (
  `id_usuario` bigint NOT NULL AUTO_INCREMENT,
  `correo` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `rol` varchar(20) NOT NULL,
  `activo` bit(1) NOT NULL,
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `correo` (`correo`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuario`
--

LOCK TABLES `usuario` WRITE;
/*!40000 ALTER TABLE `usuario` DISABLE KEYS */;
INSERT INTO `usuario` VALUES (1,'admin@clinica.pe','$2a$10$WlMQiR6lgRwq.02vc0WUme9gEU21zGRyTk.uEfGTnlIALnRMtTuHC','ADMIN',_binary ''),(2,'cramirez@clinica.pe','$2a$10$fYyub3hd1bflUqOt2kvl6eW4IXQM1cO4jcSUW81P5A.Qgzjo6iP7y','MEDICO',_binary ''),(3,'lfernandez@clinica.pe','$2a$10$fYyub3hd1bflUqOt2kvl6eW4IXQM1cO4jcSUW81P5A.Qgzjo6iP7y','MEDICO',_binary ''),(4,'jmendoza@clinica.pe','$2a$10$fYyub3hd1bflUqOt2kvl6eW4IXQM1cO4jcSUW81P5A.Qgzjo6iP7y','MEDICO',_binary ''),(8,'rsalazar@clinica.pe','$2a$10$fYyub3hd1bflUqOt2kvl6eW4IXQM1cO4jcSUW81P5A.Qgzjo6iP7y','MEDICO',_binary ''),(9,'mrojas@clinica.pe','$2a$10$fYyub3hd1bflUqOt2kvl6eW4IXQM1cO4jcSUW81P5A.Qgzjo6iP7y','MEDICO',_binary ''),(10,'german@clinica.pe','$2a$10$EnsRRC4UASzjn/0w/JINye5y5Idcnp4oAHu3U1lEiNcX3cHGGGKdS','MEDICO',_binary '');
/*!40000 ALTER TABLE `usuario` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'citas_medicas'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-06 22:36:22
