-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3307
-- Generation Time: Dec 03, 2026 at 10:50 PM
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

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `AddAccount` (IN `c_customer_id` INT, IN `c_branch_id` INT)   BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM customers WHERE customer_id = c_customer_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer does not exist';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM branches WHERE branch_id = c_branch_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Branch does not exist';
    END IF;

    INSERT INTO accounts (customer_id, branch_id, balance)
    VALUES (c_customer_id, c_branch_id, 0.00);

    SELECT LAST_INSERT_ID() AS new_account_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `AddCustomer` (IN `c_name` VARCHAR(255), IN `c_email` VARCHAR(255), IN `c_zipcode` VARCHAR(20))   BEGIN
    IF c_name IS NULL OR TRIM(c_name) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer name is required';
    END IF;

    IF c_email IS NULL OR TRIM(c_email) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer email is required';
    END IF;

    IF c_zipcode IS NULL OR TRIM(c_zipcode) NOT REGEXP '^[0-9]{5}$' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'ZIP code must contain exactly five digits';
    END IF;

    INSERT INTO customers (name, email, zipcode)
    VALUES (TRIM(c_name), TRIM(c_email), TRIM(c_zipcode));

    SELECT LAST_INSERT_ID() AS new_customer_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `AddTransaction` (IN `c_account_id` INT, IN `c_transaction_type` VARCHAR(255), IN `c_amount` DECIMAL(12,2))   BEGIN
    IF c_amount IS NULL OR c_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Transaction amount must be greater than zero';
    END IF;

    IF c_transaction_type IS NULL
       OR c_transaction_type NOT IN ('Deposit', 'Withdrawal') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Transaction type must be Deposit or Withdrawal';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM accounts WHERE account_id = c_account_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Account does not exist';
    END IF;

    INSERT INTO transactions (account_id, transaction_type, amount)
    VALUES (c_account_id, c_transaction_type, c_amount);

    SELECT LAST_INSERT_ID() AS new_transaction_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `GetCustomerAccounts` (IN `c_customer_id` INT)   BEGIN
    SELECT
        a.account_id,
        a.customer_id,
        b.branch_name,
        a.balance
    FROM accounts AS a
    JOIN branches AS b ON b.branch_id = a.branch_id
    WHERE a.customer_id = c_customer_id
    ORDER BY a.account_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `TestBankTransactionRules` ()   BEGIN
    DECLARE test_customer INT;
    DECLARE test_account INT;
    DECLARE test_branch INT;
    DECLARE rejected BOOLEAN DEFAULT FALSE;

    DECLARE deposit_ok BOOLEAN DEFAULT FALSE;
    DECLARE withdrawal_ok BOOLEAN DEFAULT FALSE;
    DECLARE overdraft_ok BOOLEAN DEFAULT FALSE;
    DECLARE exact_balance_ok BOOLEAN DEFAULT FALSE;
    DECLARE negative_ok BOOLEAN DEFAULT FALSE;
    DECLARE invalid_type_ok BOOLEAN DEFAULT FALSE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT MIN(branch_id) INTO test_branch
    FROM branches;

    IF test_branch IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Create at least one branch before running these tests';
    END IF;

    INSERT INTO customers (name, email, zipcode)
    VALUES ('Test Customer', CONCAT(UUID(), '@example.com'), '02108');

    SET test_customer = LAST_INSERT_ID();

    INSERT INTO accounts (customer_id, branch_id, balance)
    VALUES (test_customer, test_branch, 0.00);

    SET test_account = LAST_INSERT_ID();

    -- Test 1. A deposit of 50.50 should credit the account exactly once.
    INSERT INTO transactions (account_id, transaction_type, amount)
    VALUES (test_account, 'Deposit', 50.50);

    SET deposit_ok =
        (SELECT balance = 50.50 FROM accounts WHERE account_id = test_account)
        AND (SELECT COUNT(*) = 1 FROM transactions WHERE account_id = test_account);

    -- Test 2. Withdrawing 0.50 should leave exactly 50.00.
    INSERT INTO transactions (account_id, transaction_type, amount)
    VALUES (test_account, 'Withdrawal', 0.50);

    SET withdrawal_ok =
        (SELECT balance = 50.00 FROM accounts WHERE account_id = test_account)
        AND (SELECT COUNT(*) = 2 FROM transactions WHERE account_id = test_account);

    -- Test 3. An overdraft of one cent should leave both tables unchanged.
    SAVEPOINT before_overdraft;

    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' SET rejected = TRUE;

        INSERT INTO transactions (account_id, transaction_type, amount)
        VALUES (test_account, 'Withdrawal', 50.01);
    END;

    SET overdraft_ok = rejected
        AND (SELECT balance = 50.00 FROM accounts WHERE account_id = test_account)
        AND (SELECT COUNT(*) = 2 FROM transactions WHERE account_id = test_account);

    ROLLBACK TO SAVEPOINT before_overdraft;

    -- Test 4. Withdrawing the exact balance should leave 0.00.
    INSERT INTO transactions (account_id, transaction_type, amount)
    VALUES (test_account, 'Withdrawal', 50.00);

    SET exact_balance_ok =
        (SELECT balance = 0.00 FROM accounts WHERE account_id = test_account)
        AND (SELECT COUNT(*) = 3 FROM transactions WHERE account_id = test_account);

    -- Test 5. A direct insert with a negative amount should fail.
    SAVEPOINT before_negative;
    SET rejected = FALSE;

    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rejected = TRUE;

        INSERT INTO transactions (account_id, transaction_type, amount)
        VALUES (test_account, 'Withdrawal', -10.00);
    END;

    SET negative_ok = rejected
        AND (SELECT balance = 0.00 FROM accounts WHERE account_id = test_account)
        AND (SELECT COUNT(*) = 3 FROM transactions WHERE account_id = test_account);

    ROLLBACK TO SAVEPOINT before_negative;

    -- Test 6. A direct insert with a misspelled transaction type should fail.
    SET rejected = FALSE;

    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rejected = TRUE;

        INSERT INTO transactions (account_id, transaction_type, amount)
        VALUES (test_account, 'Depsoit', 10.00);
    END;

    SET invalid_type_ok = rejected
        AND (SELECT balance = 0.00 FROM accounts WHERE account_id = test_account)
        AND (SELECT COUNT(*) = 3 FROM transactions WHERE account_id = test_account);

    -- Remove the test data. The local variables retain the six results.
    ROLLBACK;

    SELECT '1. Deposit credits exactly once' AS test_name,
           IF(deposit_ok, 'PASS', 'FAIL') AS result
    UNION ALL
    SELECT '2. Withdrawal subtracts cents',
           IF(withdrawal_ok, 'PASS', 'FAIL')
    UNION ALL
    SELECT '3. Overdraft by one cent is rejected',
           IF(overdraft_ok, 'PASS', 'FAIL')
    UNION ALL
    SELECT '4. Exact-balance withdrawal succeeds',
           IF(exact_balance_ok, 'PASS', 'FAIL')
    UNION ALL
    SELECT '5. Negative withdrawal is rejected',
           IF(negative_ok, 'PASS', 'FAIL')
    UNION ALL
    SELECT '6. Misspelled transaction type is rejected',
           IF(invalid_type_ok, 'PASS', 'FAIL');
END$$

--
-- Functions
--
CREATE DEFINER=`root`@`localhost` FUNCTION `CountCustomersWithMultipleAccounts` () RETURNS BIGINT(20) READS SQL DATA BEGIN
    DECLARE customer_count BIGINT;

    SELECT COUNT(*) INTO customer_count
    FROM (
        SELECT customer_id
        FROM accounts
        GROUP BY customer_id
        HAVING COUNT(*) > 1
    ) AS customers_with_multiple_accounts;

    RETURN customer_count;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `accounts`
--

CREATE TABLE `accounts` (
  `account_id` int(11) NOT NULL,
  `customer_id` int(11) NOT NULL,
  `branch_id` int(11) NOT NULL,
  `balance` decimal(12,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `accounts`
--

INSERT INTO `accounts` (`account_id`, `customer_id`, `branch_id`, `balance`) VALUES
(1, 1, 1, 100959.00),
(2, 2, 2, 2803.00),
(3, 3, 3, 4502.00),
(4, 4, 4, 1364.00),
(5, 1, 2, 1120.00),
(6, 1, 1, 2546.00),
(7, 2, 2, 1738.00),
(8, 3, 3, 4278.00),
(9, 4, 4, 856.00),
(10, 5, 1, 3210.00),
(11, 6, 2, 2624.00),
(12, 7, 3, 1742.00),
(13, 8, 4, 5042.00),
(14, 9, 1, 4474.00),
(15, 10, 2, 1060.00),
(16, 11, 3, 3606.00),
(17, 12, 4, 2678.00),
(18, 13, 1, 5388.00),
(19, 14, 2, 2446.00),
(20, 15, 3, 1520.00),
(21, 16, 4, 5464.00),
(22, 17, 1, 3252.00),
(23, 18, 2, 2082.00),
(24, 19, 3, 4684.00),
(25, 20, 4, 3200.00),
(26, 21, 1, 2616.00),
(27, 22, 2, 4668.00),
(28, 23, 3, 2298.00),
(29, 24, 4, 2436.00),
(30, 25, 1, 6230.00),
(31, 26, 2, 2904.00),
(32, 27, 3, 3112.00),
(33, 28, 4, 1972.00),
(34, 29, 1, 4244.00),
(35, 30, 2, 3740.00),
(36, 31, 3, 776.00),
(37, 32, 4, 7158.00),
(38, 33, 1, 1608.00),
(39, 34, 2, 5726.00),
(40, 35, 3, 390.00),
(41, 36, 4, 4844.00),
(42, 37, 1, 4972.00),
(43, 38, 2, 3262.00),
(44, 39, 3, 3654.00),
(45, 40, 4, 3930.00),
(46, 41, 1, 2636.00),
(47, 42, 2, 2748.00),
(48, 43, 3, 3918.00),
(49, 44, 4, 3466.00),
(50, 45, 1, 3300.00),
(51, 46, 2, 4134.00),
(52, 47, 3, 2632.00),
(53, 48, 4, 4802.00),
(54, 49, 1, 3364.00),
(55, 50, 2, 2170.00),
(56, 51, 3, 4646.00),
(57, 52, 4, 3338.00),
(58, 53, 1, 1328.00),
(59, 54, 2, 5956.00),
(60, 55, 3, 2610.00),
(61, 56, 4, 4074.00),
(62, 57, 1, 2242.00),
(63, 58, 2, 4942.00),
(64, 59, 3, 3174.00),
(65, 60, 4, 1610.00),
(66, 61, 1, 5456.00),
(67, 62, 2, 2728.00),
(68, 63, 3, 3788.00),
(69, 64, 4, 1846.00),
(70, 65, 1, 4670.00),
(71, 66, 2, 2914.00),
(72, 67, 3, 1652.00),
(73, 68, 4, 6982.00),
(74, 69, 1, 2584.00),
(75, 70, 2, 2850.00),
(76, 71, 3, 4138.00),
(77, 72, 4, 3599.00),
(78, 73, 1, 2864.00),
(79, 74, 2, 2923.00),
(80, 75, 3, 4490.00),
(81, 76, 4, 4147.00),
(82, 77, 1, 3016.00),
(83, 78, 2, 3621.00),
(84, 79, 3, 3542.00),
(85, 80, 4, 4795.00),
(86, 81, 1, 168.00),
(87, 82, 2, 7419.00),
(88, 83, 3, 1294.00),
(89, 84, 4, 5143.00),
(90, 85, 1, 620.00),
(91, 86, 2, 6917.00),
(92, 87, 3, 1496.00),
(93, 88, 4, 6241.00),
(94, 89, 1, 822.00),
(95, 90, 2, 7465.00),
(96, 91, 3, 1548.00),
(97, 92, 4, 3639.00),
(98, 93, 1, 3224.00),
(99, 94, 2, 4763.00),
(100, 95, 3, 2250.00),
(101, 96, 4, 4187.00),
(102, 97, 1, 3526.00),
(103, 98, 2, 2761.00),
(104, 99, 3, 3652.00),
(105, 100, 4, 2135.00),
(106, 101, 1, 4478.00),
(107, 102, 2, 3459.00),
(108, 103, 3, 2104.00),
(109, 104, 4, 5583.00),
(110, 1, 2, 1130.00),
(111, 2, 3, 3157.00),
(112, 3, 4, 1456.00),
(113, 4, 1, 3881.00),
(114, 5, 2, 1682.00),
(115, 6, 3, 4655.00),
(116, 7, 4, 1058.00),
(117, 8, 1, 5929.00),
(118, 9, 2, 2184.00),
(119, 10, 3, 4303.00),
(120, 11, 4, 1310.00),
(121, 12, 1, 5527.00),
(122, 13, 2, 2286.00),
(123, 14, 3, 2651.00),
(124, 15, 4, 4062.00),
(125, 16, 1, 3475.00),
(136, 115, 2, 1000.00);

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
  `zipcode` char(5) NOT NULL
) ;

--
-- Dumping data for table `customers`
--

INSERT INTO `customers` (`customer_id`, `name`, `email`, `zipcode`) VALUES
(1, 'Memphis Etzler', 'memphis@example.com', '73101'),
(2, 'Jordan Smith', 'jordan@example.com', '73069'),
(3, 'Taylor Johnson', 'taylor@example.com', '74103'),
(4, 'Morgan Davis', 'morgan@example.com', '73034'),
(5, 'Liam Anderson', 'liam.anderson@example.com', '74103'),
(6, 'Olivia Bennett', 'olivia.bennett@example.com', '73102'),
(7, 'Noah Carter', 'noah.carter@example.com', '73069'),
(8, 'Emma Collins', 'emma.collins@example.com', '73034'),
(9, 'Ethan Cooper', 'ethan.cooper@example.com', '74104'),
(10, 'Ava Clark', 'ava.clark@example.com', '73103'),
(11, 'Mason Campbell', 'mason.campbell@example.com', '73071'),
(12, 'Sophia Brooks', 'sophia.brooks@example.com', '74012'),
(13, 'Lucas Baker', 'lucas.baker@example.com', '74105'),
(14, 'Isabella Adams', 'isabella.adams@example.com', '73104'),
(15, 'Jackson Bell', 'jackson.bell@example.com', '73072'),
(16, 'Mia Bryant', 'mia.bryant@example.com', '73013'),
(17, 'Aiden Brown', 'aiden.brown@example.com', '74106'),
(18, 'Charlotte Cox', 'charlotte.cox@example.com', '73105'),
(19, 'James Diaz', 'james.diaz@example.com', '73003'),
(20, 'Amelia Edwards', 'amelia.edwards@example.com', '74011'),
(21, 'Benjamin Evans', 'benjamin.evans@example.com', '74107'),
(22, 'Harper Foster', 'harper.foster@example.com', '73106'),
(23, 'Elijah Garcia', 'elijah.garcia@example.com', '73019'),
(24, 'Evelyn Gray', 'evelyn.gray@example.com', '73099'),
(25, 'William Green', 'william.green@example.com', '74108'),
(26, 'Abigail Hall', 'abigail.hall@example.com', '73107'),
(27, 'Henry Harris', 'henry.harris@example.com', '73020'),
(28, 'Emily Hayes', 'emily.hayes@example.com', '74014'),
(29, 'Alexander Hill', 'alexander.hill@example.com', '74110'),
(30, 'Elizabeth Howard', 'elizabeth.howard@example.com', '73108'),
(31, 'Michael Hughes', 'michael.hughes@example.com', '73026'),
(32, 'Sofia Jackson', 'sofia.jackson@example.com', '73049'),
(33, 'Daniel James', 'daniel.james@example.com', '74112'),
(34, 'Avery Jenkins', 'avery.jenkins@example.com', '73109'),
(35, 'Matthew Kelly', 'matthew.kelly@example.com', '73051'),
(36, 'Ella King', 'ella.king@example.com', '74015'),
(37, 'Sebastian Lee', 'sebastian.lee@example.com', '74114'),
(38, 'Scarlett Lewis', 'scarlett.lewis@example.com', '73110'),
(39, 'David Long', 'david.long@example.com', '73064'),
(40, 'Grace Martin', 'grace.martin@example.com', '73068'),
(41, 'Joseph Miller', 'joseph.miller@example.com', '74115'),
(42, 'Chloe Mitchell', 'chloe.mitchell@example.com', '73111'),
(43, 'Samuel Moore', 'samuel.moore@example.com', '73070'),
(44, 'Victoria Morgan', 'victoria.morgan@example.com', '74017'),
(45, 'John Morris', 'john.morris@example.com', '74116'),
(46, 'Riley Murphy', 'riley.murphy@example.com', '73112'),
(47, 'Owen Nelson', 'owen.nelson@example.com', '73072'),
(48, 'Aria Parker', 'aria.parker@example.com', '73078'),
(49, 'Wyatt Perez', 'wyatt.perez@example.com', '74117'),
(50, 'Lily Perry', 'lily.perry@example.com', '73114'),
(51, 'Gabriel Phillips', 'gabriel.phillips@example.com', '73080'),
(52, 'Layla Powell', 'layla.powell@example.com', '74021'),
(53, 'Carter Price', 'carter.price@example.com', '74119'),
(54, 'Zoe Reed', 'zoe.reed@example.com', '73115'),
(55, 'Julian Richardson', 'julian.richardson@example.com', '73084'),
(56, 'Nora Rivera', 'nora.rivera@example.com', '74023'),
(57, 'Levi Roberts', 'levi.roberts@example.com', '74120'),
(58, 'Hannah Robinson', 'hannah.robinson@example.com', '73116'),
(59, 'Isaac Rogers', 'isaac.rogers@example.com', '73086'),
(60, 'Lillian Ross', 'lillian.ross@example.com', '73089'),
(61, 'Lincoln Russell', 'lincoln.russell@example.com', '74126'),
(62, 'Addison Sanchez', 'addison.sanchez@example.com', '73117'),
(63, 'Anthony Scott', 'anthony.scott@example.com', '73090'),
(64, 'Aubrey Simmons', 'aubrey.simmons@example.com', '74033'),
(65, 'Dylan Smith', 'dylan.smith@example.com', '74127'),
(66, 'Natalie Stewart', 'natalie.stewart@example.com', '73118'),
(67, 'Andrew Taylor', 'andrew.taylor@example.com', '73096'),
(68, 'Savannah Thomas', 'savannah.thomas@example.com', '74037'),
(69, 'Joshua Thompson', 'joshua.thompson@example.com', '74128'),
(70, 'Brooklyn Turner', 'brooklyn.turner@example.com', '73119'),
(71, 'Christopher Walker', 'christopher.walker@example.com', '73097'),
(72, 'Claire Ward', 'claire.ward@example.com', '74053'),
(73, 'Nathan Watson', 'nathan.watson@example.com', '74129'),
(74, 'Skylar White', 'skylar.white@example.com', '73120'),
(75, 'Aaron Williams', 'aaron.williams@example.com', '73098'),
(76, 'Lucy Wilson', 'lucy.wilson@example.com', '74055'),
(77, 'Thomas Wood', 'thomas.wood@example.com', '74130'),
(78, 'Paisley Wright', 'paisley.wright@example.com', '73121'),
(79, 'Charles Young', 'charles.young@example.com', '73122'),
(80, 'Audrey Allen', 'audrey.allen@example.com', '74131'),
(81, 'Christian Bailey', 'christian.bailey@example.com', '73008'),
(82, 'Bella Barnes', 'bella.barnes@example.com', '74063'),
(83, 'Jonathan Butler', 'jonathan.butler@example.com', '73127'),
(84, 'Stella Coleman', 'stella.coleman@example.com', '74132'),
(85, 'Ryan Cook', 'ryan.cook@example.com', '73012'),
(86, 'Maya Cox', 'maya.cox@example.com', '74066'),
(87, 'Adrian Fisher', 'adrian.fisher@example.com', '73128'),
(88, 'Naomi Flores', 'naomi.flores@example.com', '74133'),
(89, 'Hunter Ford', 'hunter.ford@example.com', '73013'),
(90, 'Alice Gomez', 'alice.gomez@example.com', '74070'),
(91, 'Connor Gonzalez', 'connor.gonzalez@example.com', '73129'),
(92, 'Ruby Griffin', 'ruby.griffin@example.com', '74134'),
(93, 'Jeremiah Hamilton', 'jeremiah.hamilton@example.com', '73025'),
(94, 'Eva Henderson', 'eva.henderson@example.com', '74074'),
(95, 'Robert Hernandez', 'robert.hernandez@example.com', '73130'),
(96, 'Sarah Holmes', 'sarah.holmes@example.com', '74135'),
(97, 'Nicholas Hunt', 'nicholas.hunt@example.com', '73044'),
(98, 'Caroline Johnston', 'caroline.johnston@example.com', '74075'),
(99, 'Adam Knight', 'adam.knight@example.com', '73131'),
(100, 'Madeline Lane', 'madeline.lane@example.com', '74136'),
(101, 'Kevin Marshall', 'kevin.marshall@example.com', '73054'),
(102, 'Piper Mason', 'piper.mason@example.com', '74078'),
(103, 'Jason Matthews', 'jason.matthews@example.com', '73132'),
(104, 'Anna Peterson', 'anna.peterson@example.com', '74137'),
(115, 'John K', 'johnK@email.com', '10111'),
(117, 'john', 'J@email.com', '55555');

-- --------------------------------------------------------

--
-- Table structure for table `transactions`
--

CREATE TABLE `transactions` (
  `transaction_id` int(11) NOT NULL,
  `account_id` int(11) NOT NULL,
  `transaction_type` varchar(255) NOT NULL,
  `amount` decimal(12,2) NOT NULL
) ;

--
-- Dumping data for table `transactions`
--

INSERT INTO `transactions` (`transaction_id`, `account_id`, `transaction_type`, `amount`) VALUES
(1, 1, 'Deposit', 500.00),
(2, 1, 'Withdrawal', 75.00),
(3, 2, 'Deposit', 1000.00),
(4, 3, 'Withdrawal', 250.00),
(5, 4, 'Deposit', 400.00),
(6, 5, 'Withdrawal', 50.00),
(7, 1, 'Deposit', 137.00),
(8, 2, 'Withdrawal', 174.00),
(9, 3, 'Deposit', 211.00),
(10, 4, 'Withdrawal', 248.00),
(11, 5, 'Deposit', 285.00),
(12, 6, 'Withdrawal', 322.00),
(13, 7, 'Deposit', 359.00),
(14, 8, 'Withdrawal', 396.00),
(15, 9, 'Deposit', 433.00),
(16, 10, 'Withdrawal', 470.00),
(17, 11, 'Deposit', 507.00),
(18, 12, 'Withdrawal', 544.00),
(19, 13, 'Deposit', 581.00),
(20, 14, 'Withdrawal', 618.00),
(21, 15, 'Deposit', 655.00),
(22, 16, 'Withdrawal', 692.00),
(23, 17, 'Deposit', 729.00),
(24, 18, 'Withdrawal', 766.00),
(25, 19, 'Deposit', 803.00),
(26, 20, 'Withdrawal', 840.00),
(27, 21, 'Deposit', 877.00),
(28, 22, 'Withdrawal', 914.00),
(29, 23, 'Deposit', 951.00),
(30, 24, 'Withdrawal', 988.00),
(31, 25, 'Deposit', 1025.00),
(32, 26, 'Withdrawal', 1062.00),
(33, 27, 'Deposit', 1099.00),
(34, 28, 'Withdrawal', 1136.00),
(35, 29, 'Deposit', 1173.00),
(36, 30, 'Withdrawal', 1210.00),
(37, 31, 'Deposit', 1247.00),
(38, 32, 'Withdrawal', 1284.00),
(39, 33, 'Deposit', 1321.00),
(40, 34, 'Withdrawal', 1358.00),
(41, 35, 'Deposit', 1395.00),
(42, 36, 'Withdrawal', 1432.00),
(43, 37, 'Deposit', 1469.00),
(44, 38, 'Withdrawal', 1506.00),
(45, 39, 'Deposit', 1543.00),
(46, 40, 'Withdrawal', 1580.00),
(47, 41, 'Deposit', 1617.00),
(48, 42, 'Withdrawal', 1654.00),
(49, 43, 'Deposit', 1691.00),
(50, 44, 'Withdrawal', 1728.00),
(51, 45, 'Deposit', 1765.00),
(52, 46, 'Withdrawal', 1802.00),
(53, 47, 'Deposit', 1839.00),
(54, 48, 'Withdrawal', 1876.00),
(55, 49, 'Deposit', 1913.00),
(56, 50, 'Withdrawal', 1950.00),
(57, 51, 'Deposit', 1987.00),
(58, 52, 'Withdrawal', 124.00),
(59, 53, 'Deposit', 161.00),
(60, 54, 'Withdrawal', 198.00),
(61, 55, 'Deposit', 235.00),
(62, 56, 'Withdrawal', 272.00),
(63, 57, 'Deposit', 309.00),
(64, 58, 'Withdrawal', 346.00),
(65, 59, 'Deposit', 383.00),
(66, 60, 'Withdrawal', 420.00),
(67, 61, 'Deposit', 457.00),
(68, 62, 'Withdrawal', 494.00),
(69, 63, 'Deposit', 531.00),
(70, 64, 'Withdrawal', 568.00),
(71, 65, 'Deposit', 605.00),
(72, 66, 'Withdrawal', 642.00),
(73, 67, 'Deposit', 679.00),
(74, 68, 'Withdrawal', 716.00),
(75, 69, 'Deposit', 753.00),
(76, 70, 'Withdrawal', 790.00),
(77, 71, 'Deposit', 827.00),
(78, 72, 'Withdrawal', 864.00),
(79, 73, 'Deposit', 901.00),
(80, 74, 'Withdrawal', 938.00),
(81, 75, 'Deposit', 975.00),
(82, 76, 'Withdrawal', 1012.00),
(83, 77, 'Deposit', 1049.00),
(84, 78, 'Withdrawal', 1086.00),
(85, 79, 'Deposit', 1123.00),
(86, 80, 'Withdrawal', 1160.00),
(87, 81, 'Deposit', 1197.00),
(88, 82, 'Withdrawal', 1234.00),
(89, 83, 'Deposit', 1271.00),
(90, 84, 'Withdrawal', 1308.00),
(91, 85, 'Deposit', 1345.00),
(92, 86, 'Withdrawal', 1382.00),
(93, 87, 'Deposit', 1419.00),
(94, 88, 'Withdrawal', 1456.00),
(95, 89, 'Deposit', 1493.00),
(96, 90, 'Withdrawal', 1530.00),
(97, 91, 'Deposit', 1567.00),
(98, 92, 'Withdrawal', 1604.00),
(99, 93, 'Deposit', 1641.00),
(100, 94, 'Withdrawal', 1678.00),
(101, 95, 'Deposit', 1715.00),
(102, 96, 'Withdrawal', 1752.00),
(103, 97, 'Deposit', 1789.00),
(104, 98, 'Withdrawal', 1826.00),
(105, 99, 'Deposit', 1863.00),
(106, 100, 'Withdrawal', 1900.00),
(107, 101, 'Deposit', 1937.00),
(108, 102, 'Withdrawal', 1974.00),
(109, 103, 'Deposit', 111.00),
(110, 104, 'Withdrawal', 148.00),
(111, 105, 'Deposit', 185.00),
(112, 106, 'Withdrawal', 222.00),
(113, 107, 'Deposit', 259.00),
(114, 108, 'Withdrawal', 296.00),
(115, 109, 'Deposit', 333.00),
(116, 110, 'Withdrawal', 370.00),
(117, 111, 'Deposit', 407.00),
(118, 112, 'Withdrawal', 444.00),
(119, 113, 'Deposit', 481.00),
(120, 114, 'Withdrawal', 518.00),
(121, 115, 'Deposit', 555.00),
(122, 116, 'Withdrawal', 592.00),
(123, 117, 'Deposit', 629.00),
(124, 118, 'Withdrawal', 666.00),
(125, 119, 'Deposit', 703.00),
(126, 120, 'Withdrawal', 740.00),
(127, 121, 'Deposit', 777.00),
(128, 122, 'Withdrawal', 814.00),
(129, 123, 'Deposit', 851.00),
(130, 124, 'Withdrawal', 888.00),
(131, 125, 'Deposit', 925.00),
(132, 1, 'Withdrawal', 103.00),
(133, 2, 'Deposit', 156.00),
(134, 3, 'Withdrawal', 209.00),
(135, 4, 'Deposit', 262.00),
(136, 5, 'Withdrawal', 315.00),
(137, 6, 'Deposit', 368.00),
(138, 7, 'Withdrawal', 421.00),
(139, 8, 'Deposit', 474.00),
(140, 9, 'Withdrawal', 527.00),
(141, 10, 'Deposit', 580.00),
(142, 11, 'Withdrawal', 633.00),
(143, 12, 'Deposit', 686.00),
(144, 13, 'Withdrawal', 739.00),
(145, 14, 'Deposit', 792.00),
(146, 15, 'Withdrawal', 845.00),
(147, 16, 'Deposit', 898.00),
(148, 17, 'Withdrawal', 951.00),
(149, 18, 'Deposit', 54.00),
(150, 19, 'Withdrawal', 107.00),
(151, 20, 'Deposit', 160.00),
(152, 21, 'Withdrawal', 213.00),
(153, 22, 'Deposit', 266.00),
(154, 23, 'Withdrawal', 319.00),
(155, 24, 'Deposit', 372.00),
(156, 25, 'Withdrawal', 425.00),
(157, 26, 'Deposit', 478.00),
(158, 27, 'Withdrawal', 531.00),
(159, 28, 'Deposit', 584.00),
(160, 29, 'Withdrawal', 637.00),
(161, 30, 'Deposit', 690.00),
(162, 31, 'Withdrawal', 743.00),
(163, 32, 'Deposit', 796.00),
(164, 33, 'Withdrawal', 849.00),
(165, 34, 'Deposit', 902.00),
(166, 35, 'Withdrawal', 955.00),
(167, 36, 'Deposit', 58.00),
(168, 37, 'Withdrawal', 111.00),
(169, 38, 'Deposit', 164.00),
(170, 39, 'Withdrawal', 217.00),
(171, 40, 'Deposit', 270.00),
(172, 41, 'Withdrawal', 323.00),
(173, 42, 'Deposit', 376.00),
(174, 43, 'Withdrawal', 429.00),
(175, 44, 'Deposit', 482.00),
(176, 45, 'Withdrawal', 535.00),
(177, 46, 'Deposit', 588.00),
(178, 47, 'Withdrawal', 641.00),
(179, 48, 'Deposit', 694.00),
(180, 49, 'Withdrawal', 747.00),
(181, 50, 'Deposit', 800.00),
(182, 51, 'Withdrawal', 853.00),
(183, 52, 'Deposit', 906.00),
(184, 53, 'Withdrawal', 959.00),
(185, 54, 'Deposit', 62.00),
(186, 55, 'Withdrawal', 115.00),
(187, 56, 'Deposit', 168.00),
(188, 57, 'Withdrawal', 221.00),
(189, 58, 'Deposit', 274.00),
(190, 59, 'Withdrawal', 327.00),
(191, 60, 'Deposit', 380.00),
(192, 61, 'Withdrawal', 433.00),
(193, 62, 'Deposit', 486.00),
(194, 63, 'Withdrawal', 539.00),
(195, 64, 'Deposit', 592.00),
(196, 65, 'Withdrawal', 645.00),
(197, 66, 'Deposit', 698.00),
(198, 67, 'Withdrawal', 751.00),
(199, 68, 'Deposit', 804.00),
(200, 69, 'Withdrawal', 857.00),
(201, 70, 'Deposit', 910.00),
(202, 71, 'Withdrawal', 963.00),
(203, 72, 'Deposit', 66.00),
(204, 73, 'Withdrawal', 119.00),
(205, 74, 'Deposit', 172.00),
(206, 75, 'Withdrawal', 225.00),
(232, 1, 'Deposit', 500.00),
(241, 136, 'Deposit', 1000.00);

--
-- Triggers `transactions`
--
DELIMITER $$
CREATE TRIGGER `update_balance_after_transaction` AFTER INSERT ON `transactions` FOR EACH ROW BEGIN
    IF NEW.transaction_type = 'Deposit' THEN
        UPDATE accounts
        SET balance = balance + NEW.amount
        WHERE account_id = NEW.account_id;

    ELSEIF NEW.transaction_type = 'Withdrawal' THEN
        UPDATE accounts
        SET balance = balance - NEW.amount
        WHERE account_id = NEW.account_id
          AND balance >= NEW.amount;

        IF ROW_COUNT() = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Insufficient funds for withdrawal';
        END IF;
    END IF;
END
$$
DELIMITER ;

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
  MODIFY `account_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=138;

--
-- AUTO_INCREMENT for table `branches`
--
ALTER TABLE `branches`
  MODIFY `branch_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `customers`
--
ALTER TABLE `customers`
  MODIFY `customer_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `transactions`
--
ALTER TABLE `transactions`
  MODIFY `transaction_id` int(11) NOT NULL AUTO_INCREMENT;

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
