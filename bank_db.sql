-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3307
-- Generation Time: Dec 03, 2026 at 01:04 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.1.25

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `bank_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `accounts`
--

CREATE TABLE `accounts` (
  `account_id` int(11) NOT NULL,
  `customer_id` int(11) NOT NULL,
  `branch_id` int(11) NOT NULL,
  `balance` decimal(10,0) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `accounts`
--

INSERT INTO `accounts` (`account_id`, `customer_id`, `branch_id`, `balance`) VALUES
(1, 1, 1, 100000),
(2, 2, 2, 1821),
(3, 3, 3, 4750),
(4, 4, 4, 950),
(5, 1, 2, 1200),
(6, 1, 1, 2500),
(7, 2, 2, 1800),
(8, 3, 3, 4200),
(9, 4, 4, 950),
(10, 5, 1, 3100),
(11, 6, 2, 2750),
(12, 7, 3, 1600),
(13, 8, 4, 5200),
(14, 9, 1, 4300),
(15, 10, 2, 1250),
(16, 11, 3, 3400),
(17, 12, 4, 2900),
(18, 13, 1, 6100),
(19, 14, 2, 1750),
(20, 15, 3, 2200),
(21, 16, 4, 4800),
(22, 17, 1, 3900),
(23, 18, 2, 1450),
(24, 19, 3, 5300),
(25, 20, 4, 2600),
(26, 21, 1, 3200),
(27, 22, 2, 4100),
(28, 23, 3, 2850),
(29, 24, 4, 1900),
(30, 25, 1, 6750),
(31, 26, 2, 2400),
(32, 27, 3, 3600),
(33, 28, 4, 1500),
(34, 29, 1, 4700),
(35, 30, 2, 3300),
(36, 31, 3, 2150),
(37, 32, 4, 5800),
(38, 33, 1, 2950),
(39, 34, 2, 4400),
(40, 35, 3, 1700),
(41, 36, 4, 3550),
(42, 37, 1, 6250),
(43, 38, 2, 2000),
(44, 39, 3, 4900),
(45, 40, 4, 2700),
(46, 41, 1, 3850),
(47, 42, 2, 1550),
(48, 43, 3, 5100),
(49, 44, 4, 2300),
(50, 45, 1, 4450),
(51, 46, 2, 3000),
(52, 47, 3, 1850),
(53, 48, 4, 5600),
(54, 49, 1, 3500),
(55, 50, 2, 2050),
(56, 51, 3, 4750),
(57, 52, 4, 3250),
(58, 53, 1, 1400),
(59, 54, 2, 5900),
(60, 55, 3, 2650),
(61, 56, 4, 4050),
(62, 57, 1, 2250),
(63, 58, 2, 4950),
(64, 59, 3, 3150),
(65, 60, 4, 1650),
(66, 61, 1, 5400),
(67, 62, 2, 2800),
(68, 63, 3, 3700),
(69, 64, 4, 1950),
(70, 65, 1, 4550),
(71, 66, 2, 3050),
(72, 67, 3, 2450),
(73, 68, 4, 6200),
(74, 69, 1, 3350),
(75, 70, 2, 2100),
(76, 71, 3, 5150),
(77, 72, 4, 2550),
(78, 73, 1, 3950),
(79, 74, 2, 1800),
(80, 75, 3, 5650),
(81, 76, 4, 2950),
(82, 77, 1, 4250),
(83, 78, 2, 2350),
(84, 79, 3, 4850),
(85, 80, 4, 3450),
(86, 81, 1, 1550),
(87, 82, 2, 6000),
(88, 83, 3, 2750),
(89, 84, 4, 3650),
(90, 85, 1, 2150),
(91, 86, 2, 5350),
(92, 87, 3, 3100),
(93, 88, 4, 4600),
(94, 89, 1, 2500),
(95, 90, 2, 5750),
(96, 91, 3, 3300),
(97, 92, 4, 1850),
(98, 93, 1, 5050),
(99, 94, 2, 2900),
(100, 95, 3, 4150),
(101, 96, 4, 2250),
(102, 97, 1, 5500),
(103, 98, 2, 2650),
(104, 99, 3, 3800),
(105, 100, 4, 1950),
(106, 101, 1, 4700),
(107, 102, 2, 3200),
(108, 103, 3, 2400),
(109, 104, 4, 5250),
(110, 1, 2, 1500),
(111, 2, 3, 2750),
(112, 3, 4, 1900),
(113, 4, 1, 3400),
(114, 5, 2, 2200),
(115, 6, 3, 4100),
(116, 7, 4, 1650),
(117, 8, 1, 5300),
(118, 9, 2, 2850),
(119, 10, 3, 3600),
(120, 11, 4, 2050),
(121, 12, 1, 4750),
(122, 13, 2, 3100),
(123, 14, 3, 1800),
(124, 15, 4, 4950),
(125, 16, 1, 2550);

-- --------------------------------------------------------

--
-- Table structure for table `branches`
--

CREATE TABLE `branches` (
  `branch_id` int(11) NOT NULL,
  `branch_name` varchar(255) NOT NULL,
  `city` varchar(255) NOT NULL,
  `routing_number` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `branches`
--

INSERT INTO `branches` (`branch_id`, `branch_name`, `city`, `routing_number`) VALUES
(1, 'Downtown Branch', 'Oklahoma City', '103000001'),
(2, 'Norman Branch', 'Norman', '103000002'),
(3, 'Tulsa Branch', 'Tulsa', '103000003'),
(4, 'Edmond Branch', 'Edmond', '103000004');

-- --------------------------------------------------------

--
-- Table structure for table `customers`
--

CREATE TABLE `customers` (
  `customer_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `zipcode` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `customers`
--

INSERT INTO `customers` (`customer_id`, `name`, `email`, `zipcode`) VALUES
(1, 'Memphis Etzler', 'memphis@example.com', 73101),
(2, 'Jordan Smith', 'jordan@example.com', 73069),
(3, 'Taylor Johnson', 'taylor@example.com', 74103),
(4, 'Morgan Davis', 'morgan@example.com', 73034),
(5, 'Liam Anderson', 'liam.anderson@example.com', 74103),
(6, 'Olivia Bennett', 'olivia.bennett@example.com', 73102),
(7, 'Noah Carter', 'noah.carter@example.com', 73069),
(8, 'Emma Collins', 'emma.collins@example.com', 73034),
(9, 'Ethan Cooper', 'ethan.cooper@example.com', 74104),
(10, 'Ava Clark', 'ava.clark@example.com', 73103),
(11, 'Mason Campbell', 'mason.campbell@example.com', 73071),
(12, 'Sophia Brooks', 'sophia.brooks@example.com', 74012),
(13, 'Lucas Baker', 'lucas.baker@example.com', 74105),
(14, 'Isabella Adams', 'isabella.adams@example.com', 73104),
(15, 'Jackson Bell', 'jackson.bell@example.com', 73072),
(16, 'Mia Bryant', 'mia.bryant@example.com', 73013),
(17, 'Aiden Brown', 'aiden.brown@example.com', 74106),
(18, 'Charlotte Cox', 'charlotte.cox@example.com', 73105),
(19, 'James Diaz', 'james.diaz@example.com', 73003),
(20, 'Amelia Edwards', 'amelia.edwards@example.com', 74011),
(21, 'Benjamin Evans', 'benjamin.evans@example.com', 74107),
(22, 'Harper Foster', 'harper.foster@example.com', 73106),
(23, 'Elijah Garcia', 'elijah.garcia@example.com', 73019),
(24, 'Evelyn Gray', 'evelyn.gray@example.com', 73099),
(25, 'William Green', 'william.green@example.com', 74108),
(26, 'Abigail Hall', 'abigail.hall@example.com', 73107),
(27, 'Henry Harris', 'henry.harris@example.com', 73020),
(28, 'Emily Hayes', 'emily.hayes@example.com', 74014),
(29, 'Alexander Hill', 'alexander.hill@example.com', 74110),
(30, 'Elizabeth Howard', 'elizabeth.howard@example.com', 73108),
(31, 'Michael Hughes', 'michael.hughes@example.com', 73026),
(32, 'Sofia Jackson', 'sofia.jackson@example.com', 73049),
(33, 'Daniel James', 'daniel.james@example.com', 74112),
(34, 'Avery Jenkins', 'avery.jenkins@example.com', 73109),
(35, 'Matthew Kelly', 'matthew.kelly@example.com', 73051),
(36, 'Ella King', 'ella.king@example.com', 74015),
(37, 'Sebastian Lee', 'sebastian.lee@example.com', 74114),
(38, 'Scarlett Lewis', 'scarlett.lewis@example.com', 73110),
(39, 'David Long', 'david.long@example.com', 73064),
(40, 'Grace Martin', 'grace.martin@example.com', 73068),
(41, 'Joseph Miller', 'joseph.miller@example.com', 74115),
(42, 'Chloe Mitchell', 'chloe.mitchell@example.com', 73111),
(43, 'Samuel Moore', 'samuel.moore@example.com', 73070),
(44, 'Victoria Morgan', 'victoria.morgan@example.com', 74017),
(45, 'John Morris', 'john.morris@example.com', 74116),
(46, 'Riley Murphy', 'riley.murphy@example.com', 73112),
(47, 'Owen Nelson', 'owen.nelson@example.com', 73072),
(48, 'Aria Parker', 'aria.parker@example.com', 73078),
(49, 'Wyatt Perez', 'wyatt.perez@example.com', 74117),
(50, 'Lily Perry', 'lily.perry@example.com', 73114),
(51, 'Gabriel Phillips', 'gabriel.phillips@example.com', 73080),
(52, 'Layla Powell', 'layla.powell@example.com', 74021),
(53, 'Carter Price', 'carter.price@example.com', 74119),
(54, 'Zoe Reed', 'zoe.reed@example.com', 73115),
(55, 'Julian Richardson', 'julian.richardson@example.com', 73084),
(56, 'Nora Rivera', 'nora.rivera@example.com', 74023),
(57, 'Levi Roberts', 'levi.roberts@example.com', 74120),
(58, 'Hannah Robinson', 'hannah.robinson@example.com', 73116),
(59, 'Isaac Rogers', 'isaac.rogers@example.com', 73086),
(60, 'Lillian Ross', 'lillian.ross@example.com', 73089),
(61, 'Lincoln Russell', 'lincoln.russell@example.com', 74126),
(62, 'Addison Sanchez', 'addison.sanchez@example.com', 73117),
(63, 'Anthony Scott', 'anthony.scott@example.com', 73090),
(64, 'Aubrey Simmons', 'aubrey.simmons@example.com', 74033),
(65, 'Dylan Smith', 'dylan.smith@example.com', 74127),
(66, 'Natalie Stewart', 'natalie.stewart@example.com', 73118),
(67, 'Andrew Taylor', 'andrew.taylor@example.com', 73096),
(68, 'Savannah Thomas', 'savannah.thomas@example.com', 74037),
(69, 'Joshua Thompson', 'joshua.thompson@example.com', 74128),
(70, 'Brooklyn Turner', 'brooklyn.turner@example.com', 73119),
(71, 'Christopher Walker', 'christopher.walker@example.com', 73097),
(72, 'Claire Ward', 'claire.ward@example.com', 74053),
(73, 'Nathan Watson', 'nathan.watson@example.com', 74129),
(74, 'Skylar White', 'skylar.white@example.com', 73120),
(75, 'Aaron Williams', 'aaron.williams@example.com', 73098),
(76, 'Lucy Wilson', 'lucy.wilson@example.com', 74055),
(77, 'Thomas Wood', 'thomas.wood@example.com', 74130),
(78, 'Paisley Wright', 'paisley.wright@example.com', 73121),
(79, 'Charles Young', 'charles.young@example.com', 73122),
(80, 'Audrey Allen', 'audrey.allen@example.com', 74131),
(81, 'Christian Bailey', 'christian.bailey@example.com', 73008),
(82, 'Bella Barnes', 'bella.barnes@example.com', 74063),
(83, 'Jonathan Butler', 'jonathan.butler@example.com', 73127),
(84, 'Stella Coleman', 'stella.coleman@example.com', 74132),
(85, 'Ryan Cook', 'ryan.cook@example.com', 73012),
(86, 'Maya Cox', 'maya.cox@example.com', 74066),
(87, 'Adrian Fisher', 'adrian.fisher@example.com', 73128),
(88, 'Naomi Flores', 'naomi.flores@example.com', 74133),
(89, 'Hunter Ford', 'hunter.ford@example.com', 73013),
(90, 'Alice Gomez', 'alice.gomez@example.com', 74070),
(91, 'Connor Gonzalez', 'connor.gonzalez@example.com', 73129),
(92, 'Ruby Griffin', 'ruby.griffin@example.com', 74134),
(93, 'Jeremiah Hamilton', 'jeremiah.hamilton@example.com', 73025),
(94, 'Eva Henderson', 'eva.henderson@example.com', 74074),
(95, 'Robert Hernandez', 'robert.hernandez@example.com', 73130),
(96, 'Sarah Holmes', 'sarah.holmes@example.com', 74135),
(97, 'Nicholas Hunt', 'nicholas.hunt@example.com', 73044),
(98, 'Caroline Johnston', 'caroline.johnston@example.com', 74075),
(99, 'Adam Knight', 'adam.knight@example.com', 73131),
(100, 'Madeline Lane', 'madeline.lane@example.com', 74136),
(101, 'Kevin Marshall', 'kevin.marshall@example.com', 73054),
(102, 'Piper Mason', 'piper.mason@example.com', 74078),
(103, 'Jason Matthews', 'jason.matthews@example.com', 73132),
(104, 'Anna Peterson', 'anna.peterson@example.com', 74137);

-- --------------------------------------------------------

--
-- Table structure for table `transactions`
--

CREATE TABLE `transactions` (
  `transaction_id` int(11) NOT NULL,
  `account_id` int(11) NOT NULL,
  `transaction_type` varchar(255) NOT NULL,
  `amount` decimal(10,0) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `transactions`
--

INSERT INTO `transactions` (`transaction_id`, `account_id`, `transaction_type`, `amount`) VALUES
(1, 1, 'Deposit', 500),
(2, 1, 'Withdrawal', 75),
(3, 2, 'Deposit', 1000),
(4, 3, 'Withdrawal', 250),
(5, 4, 'Deposit', 400),
(6, 5, 'Withdrawal', 50),
(7, 1, 'Deposit', 137),
(8, 2, 'Withdrawal', 174),
(9, 3, 'Deposit', 211),
(10, 4, 'Withdrawal', 248),
(11, 5, 'Deposit', 285),
(12, 6, 'Withdrawal', 322),
(13, 7, 'Deposit', 359),
(14, 8, 'Withdrawal', 396),
(15, 9, 'Deposit', 433),
(16, 10, 'Withdrawal', 470),
(17, 11, 'Deposit', 507),
(18, 12, 'Withdrawal', 544),
(19, 13, 'Deposit', 581),
(20, 14, 'Withdrawal', 618),
(21, 15, 'Deposit', 655),
(22, 16, 'Withdrawal', 692),
(23, 17, 'Deposit', 729),
(24, 18, 'Withdrawal', 766),
(25, 19, 'Deposit', 803),
(26, 20, 'Withdrawal', 840),
(27, 21, 'Deposit', 877),
(28, 22, 'Withdrawal', 914),
(29, 23, 'Deposit', 951),
(30, 24, 'Withdrawal', 988),
(31, 25, 'Deposit', 1025),
(32, 26, 'Withdrawal', 1062),
(33, 27, 'Deposit', 1099),
(34, 28, 'Withdrawal', 1136),
(35, 29, 'Deposit', 1173),
(36, 30, 'Withdrawal', 1210),
(37, 31, 'Deposit', 1247),
(38, 32, 'Withdrawal', 1284),
(39, 33, 'Deposit', 1321),
(40, 34, 'Withdrawal', 1358),
(41, 35, 'Deposit', 1395),
(42, 36, 'Withdrawal', 1432),
(43, 37, 'Deposit', 1469),
(44, 38, 'Withdrawal', 1506),
(45, 39, 'Deposit', 1543),
(46, 40, 'Withdrawal', 1580),
(47, 41, 'Deposit', 1617),
(48, 42, 'Withdrawal', 1654),
(49, 43, 'Deposit', 1691),
(50, 44, 'Withdrawal', 1728),
(51, 45, 'Deposit', 1765),
(52, 46, 'Withdrawal', 1802),
(53, 47, 'Deposit', 1839),
(54, 48, 'Withdrawal', 1876),
(55, 49, 'Deposit', 1913),
(56, 50, 'Withdrawal', 1950),
(57, 51, 'Deposit', 1987),
(58, 52, 'Withdrawal', 124),
(59, 53, 'Deposit', 161),
(60, 54, 'Withdrawal', 198),
(61, 55, 'Deposit', 235),
(62, 56, 'Withdrawal', 272),
(63, 57, 'Deposit', 309),
(64, 58, 'Withdrawal', 346),
(65, 59, 'Deposit', 383),
(66, 60, 'Withdrawal', 420),
(67, 61, 'Deposit', 457),
(68, 62, 'Withdrawal', 494),
(69, 63, 'Deposit', 531),
(70, 64, 'Withdrawal', 568),
(71, 65, 'Deposit', 605),
(72, 66, 'Withdrawal', 642),
(73, 67, 'Deposit', 679),
(74, 68, 'Withdrawal', 716),
(75, 69, 'Deposit', 753),
(76, 70, 'Withdrawal', 790),
(77, 71, 'Deposit', 827),
(78, 72, 'Withdrawal', 864),
(79, 73, 'Deposit', 901),
(80, 74, 'Withdrawal', 938),
(81, 75, 'Deposit', 975),
(82, 76, 'Withdrawal', 1012),
(83, 77, 'Deposit', 1049),
(84, 78, 'Withdrawal', 1086),
(85, 79, 'Deposit', 1123),
(86, 80, 'Withdrawal', 1160),
(87, 81, 'Deposit', 1197),
(88, 82, 'Withdrawal', 1234),
(89, 83, 'Deposit', 1271),
(90, 84, 'Withdrawal', 1308),
(91, 85, 'Deposit', 1345),
(92, 86, 'Withdrawal', 1382),
(93, 87, 'Deposit', 1419),
(94, 88, 'Withdrawal', 1456),
(95, 89, 'Deposit', 1493),
(96, 90, 'Withdrawal', 1530),
(97, 91, 'Deposit', 1567),
(98, 92, 'Withdrawal', 1604),
(99, 93, 'Deposit', 1641),
(100, 94, 'Withdrawal', 1678),
(101, 95, 'Deposit', 1715),
(102, 96, 'Withdrawal', 1752),
(103, 97, 'Deposit', 1789),
(104, 98, 'Withdrawal', 1826),
(105, 99, 'Deposit', 1863),
(106, 100, 'Withdrawal', 1900),
(107, 101, 'Deposit', 1937),
(108, 102, 'Withdrawal', 1974),
(109, 103, 'Deposit', 111),
(110, 104, 'Withdrawal', 148),
(111, 105, 'Deposit', 185),
(112, 106, 'Withdrawal', 222),
(113, 107, 'Deposit', 259),
(114, 108, 'Withdrawal', 296),
(115, 109, 'Deposit', 333),
(116, 110, 'Withdrawal', 370),
(117, 111, 'Deposit', 407),
(118, 112, 'Withdrawal', 444),
(119, 113, 'Deposit', 481),
(120, 114, 'Withdrawal', 518),
(121, 115, 'Deposit', 555),
(122, 116, 'Withdrawal', 592),
(123, 117, 'Deposit', 629),
(124, 118, 'Withdrawal', 666),
(125, 119, 'Deposit', 703),
(126, 120, 'Withdrawal', 740),
(127, 121, 'Deposit', 777),
(128, 122, 'Withdrawal', 814),
(129, 123, 'Deposit', 851),
(130, 124, 'Withdrawal', 888),
(131, 125, 'Deposit', 925),
(132, 1, 'Withdrawal', 103),
(133, 2, 'Deposit', 156),
(134, 3, 'Withdrawal', 209),
(135, 4, 'Deposit', 262),
(136, 5, 'Withdrawal', 315),
(137, 6, 'Deposit', 368),
(138, 7, 'Withdrawal', 421),
(139, 8, 'Deposit', 474),
(140, 9, 'Withdrawal', 527),
(141, 10, 'Deposit', 580),
(142, 11, 'Withdrawal', 633),
(143, 12, 'Deposit', 686),
(144, 13, 'Withdrawal', 739),
(145, 14, 'Deposit', 792),
(146, 15, 'Withdrawal', 845),
(147, 16, 'Deposit', 898),
(148, 17, 'Withdrawal', 951),
(149, 18, 'Deposit', 54),
(150, 19, 'Withdrawal', 107),
(151, 20, 'Deposit', 160),
(152, 21, 'Withdrawal', 213),
(153, 22, 'Deposit', 266),
(154, 23, 'Withdrawal', 319),
(155, 24, 'Deposit', 372),
(156, 25, 'Withdrawal', 425),
(157, 26, 'Deposit', 478),
(158, 27, 'Withdrawal', 531),
(159, 28, 'Deposit', 584),
(160, 29, 'Withdrawal', 637),
(161, 30, 'Deposit', 690),
(162, 31, 'Withdrawal', 743),
(163, 32, 'Deposit', 796),
(164, 33, 'Withdrawal', 849),
(165, 34, 'Deposit', 902),
(166, 35, 'Withdrawal', 955),
(167, 36, 'Deposit', 58),
(168, 37, 'Withdrawal', 111),
(169, 38, 'Deposit', 164),
(170, 39, 'Withdrawal', 217),
(171, 40, 'Deposit', 270),
(172, 41, 'Withdrawal', 323),
(173, 42, 'Deposit', 376),
(174, 43, 'Withdrawal', 429),
(175, 44, 'Deposit', 482),
(176, 45, 'Withdrawal', 535),
(177, 46, 'Deposit', 588),
(178, 47, 'Withdrawal', 641),
(179, 48, 'Deposit', 694),
(180, 49, 'Withdrawal', 747),
(181, 50, 'Deposit', 800),
(182, 51, 'Withdrawal', 853),
(183, 52, 'Deposit', 906),
(184, 53, 'Withdrawal', 959),
(185, 54, 'Deposit', 62),
(186, 55, 'Withdrawal', 115),
(187, 56, 'Deposit', 168),
(188, 57, 'Withdrawal', 221),
(189, 58, 'Deposit', 274),
(190, 59, 'Withdrawal', 327),
(191, 60, 'Deposit', 380),
(192, 61, 'Withdrawal', 433),
(193, 62, 'Deposit', 486),
(194, 63, 'Withdrawal', 539),
(195, 64, 'Deposit', 592),
(196, 65, 'Withdrawal', 645),
(197, 66, 'Deposit', 698),
(198, 67, 'Withdrawal', 751),
(199, 68, 'Deposit', 804),
(200, 69, 'Withdrawal', 857),
(201, 70, 'Deposit', 910),
(202, 71, 'Withdrawal', 963),
(203, 72, 'Deposit', 66),
(204, 73, 'Withdrawal', 119),
(205, 74, 'Deposit', 172),
(206, 75, 'Withdrawal', 225);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `accounts`
--
ALTER TABLE `accounts`
  ADD PRIMARY KEY (`account_id`),
  ADD KEY `fk_accounts_customer` (`customer_id`),
  ADD KEY `fk_accounts_branch` (`branch_id`);

--
-- Indexes for table `branches`
--
ALTER TABLE `branches`
  ADD PRIMARY KEY (`branch_id`),
  ADD UNIQUE KEY `Routing` (`routing_number`);

--
-- Indexes for table `customers`
--
ALTER TABLE `customers`
  ADD PRIMARY KEY (`customer_id`);

--
-- Indexes for table `transactions`
--
ALTER TABLE `transactions`
  ADD PRIMARY KEY (`transaction_id`),
  ADD KEY `fk_transactions_account` (`account_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `accounts`
--
ALTER TABLE `accounts`
  MODIFY `account_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=126;

--
-- AUTO_INCREMENT for table `branches`
--
ALTER TABLE `branches`
  MODIFY `branch_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `customers`
--
ALTER TABLE `customers`
  MODIFY `customer_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=105;

--
-- AUTO_INCREMENT for table `transactions`
--
ALTER TABLE `transactions`
  MODIFY `transaction_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=207;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `accounts`
--
ALTER TABLE `accounts`
  ADD CONSTRAINT `fk_accounts_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`branch_id`),
  ADD CONSTRAINT `fk_accounts_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`);

--
-- Constraints for table `transactions`
--
ALTER TABLE `transactions`
  ADD CONSTRAINT `fk_transactions_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`account_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
