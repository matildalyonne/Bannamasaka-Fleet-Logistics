/* =====================================================================
   update.sql - changes to the original bfl files

   RUN ONCE, as root, AFTER: tables, constraints, triggers, views, procedures.
   THEN RUN: users.sql, then monitoring.sql.
   (The ALTER TABLE lines in section 1 can't be re-run; everything else can.)

   1. Columns the security design needs
   2. Identity helpers + account helpers (who is calling?)
   3. Views: "my own data" views now only show the caller's rows, plus HR views
   4. Procedures: caller-ID checks added, one bug fixed, one procedure added
   ===================================================================== */
USE bfl;

/* ---------------------------------------------------------------------
   1. SCHEMA
   --------------------------------------------------------------------- */
ALTER TABLE staff     ADD COLUMN db_user VARCHAR(32) NULL UNIQUE;   -- MySQL login of this staff member
ALTER TABLE customer  ADD COLUMN db_user VARCHAR(32) NULL UNIQUE;   -- MySQL login of this customer
ALTER TABLE vehicle   ADD COLUMN odometer INT NOT NULL DEFAULT 0;   -- trg_trip_au already writes this column
ALTER TABLE vehicle   ADD CONSTRAINT chk_vehicle_odometer CHECK (odometer >= 0);
ALTER TABLE audit_log ADD COLUMN dbUser VARCHAR(80) NULL;           -- who did it (customers/root have no staffID)

DELIMITER $$

/* ---------------------------------------------------------------------
   2. IDENTITY HELPERS
   Logins are named <prefix><id> (drv12, mech4, cust7 ...) and staff.db_user /
   customer.db_user holds that name. USER() is the person who connected, even
   inside DEFINER views and procedures (CURRENT_USER() would return root).
   --------------------------------------------------------------------- */
DROP FUNCTION IF EXISTS fn_login_name$$
CREATE FUNCTION fn_login_name() RETURNS VARCHAR(32)
  NOT DETERMINISTIC NO SQL
  RETURN SUBSTRING_INDEX(USER(), '@', 1)$$

DROP FUNCTION IF EXISTS fn_is_root$$
CREATE FUNCTION fn_is_root() RETURNS TINYINT
  NOT DETERMINISTIC NO SQL
  RETURN fn_login_name() = 'root'$$

DROP FUNCTION IF EXISTS fn_actor_staff$$
CREATE FUNCTION fn_actor_staff() RETURNS INT
  NOT DETERMINISTIC READS SQL DATA
  RETURN (SELECT staffID FROM staff WHERE db_user = fn_login_name() LIMIT 1)$$

DROP FUNCTION IF EXISTS fn_actor_customer$$
CREATE FUNCTION fn_actor_customer() RETURNS INT
  NOT DETERMINISTIC READS SQL DATA
  RETURN (SELECT customerID FROM customer WHERE db_user = fn_login_name() LIMIT 1)$$

DROP PROCEDURE IF EXISTS sp_assert_staff$$
CREATE PROCEDURE sp_assert_staff(IN p_staffID INT)
BEGIN
  DECLARE v_actor INT;
  IF NOT fn_is_root() THEN
    SET v_actor = fn_actor_staff();
    IF v_actor IS NULL OR p_staffID IS NULL OR v_actor <> p_staffID THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'You can only act on your own account.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM staff WHERE staffID = v_actor AND isActive = 1) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Your account is inactive.';
    END IF;
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_assert_customer$$
CREATE PROCEDURE sp_assert_customer(IN p_customerID INT)
BEGIN
  DECLARE v_actor INT;
  IF NOT fn_is_root() THEN
    SET v_actor = fn_actor_customer();
    IF v_actor IS NULL OR p_customerID IS NULL OR v_actor <> p_customerID THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'You can only act on your own account.';
    END IF;
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_assert_payment_owner$$
CREATE PROCEDURE sp_assert_payment_owner(IN p_paymentID INT)
BEGIN
  IF NOT fn_is_root() THEN
    IF NOT EXISTS (
      SELECT 1 FROM payment p JOIN trip t ON t.tripID = p.tripID
       WHERE p.paymentID = p_paymentID AND t.customerID = fn_actor_customer()
    ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This payment is not yours.';
    END IF;
  END IF;
END$$

/* account helpers (used here and in users.sql) - not granted to any role */
DROP PROCEDURE IF EXISTS sp_acct_exec$$
CREATE PROCEDURE sp_acct_exec(IN p_sql TEXT)
BEGIN
  SET @acct_sql = p_sql;
  PREPARE acct_stmt FROM @acct_sql;
  EXECUTE acct_stmt;
  DEALLOCATE PREPARE acct_stmt;
END$$

DROP PROCEDURE IF EXISTS sp_acct_lock_staff$$
CREATE PROCEDURE sp_acct_lock_staff(IN p_staffID INT)
BEGIN
  DECLARE v_user VARCHAR(32) DEFAULT NULL;
  DECLARE v_host VARCHAR(255) DEFAULT NULL;
  SELECT db_user INTO v_user FROM staff WHERE staffID = p_staffID;
  IF v_user IS NOT NULL THEN
    SELECT Host INTO v_host FROM mysql.user WHERE User = v_user LIMIT 1;
    IF v_host IS NOT NULL THEN
      CALL sp_acct_exec(CONCAT('ALTER USER ', QUOTE(v_user), '@', QUOTE(v_host), ' ACCOUNT LOCK'));
    END IF;
  END IF;
END$$

DELIMITER ;

/* ---------------------------------------------------------------------
   3. VIEWS
   --------------------------------------------------------------------- */

/* ----- driver: own rows only ----- */
CREATE OR REPLACE VIEW v_driver_my_profile AS
SELECT d.staffID, s.firstName, s.lastName, s.phone,
       d.licenseNumber, d.code, d.distance, d.medical, d.licenseExpiry
FROM driver d
JOIN staff s ON d.staffID = s.staffID
WHERE d.staffID = fn_actor_staff();

CREATE OR REPLACE VIEW v_driver_my_trips AS
SELECT t.tripID, t.driverID, r.name AS routeName,
       v.numberPlate, v.model, c.name AS customerName,
       t.startTime, t.startLocation, t.finishTime, t.finishLocation, t.status
FROM trip t
JOIN route r ON t.routeID = r.routeID
JOIN vehicle v ON t.vehicleID = v.vehicleID
JOIN customer c ON t.customerID = c.customerID
WHERE t.driverID = fn_actor_staff();
/* v_driver_my_current_trip and v_driver_my_upcoming_trips read from the view above, so they are filtered too */

CREATE OR REPLACE VIEW v_driver_my_fuel_logs AS
SELECT f.logID, f.tripID, f.driverID, f.litres,
       f.totalCost, l.date_time
FROM fuelLog f
JOIN log l ON f.logID = l.logID
WHERE f.driverID = fn_actor_staff();

CREATE OR REPLACE VIEW v_driver_my_earnings AS
SELECT staffID, totalwage
FROM driver
WHERE staffID = fn_actor_staff();

CREATE OR REPLACE VIEW v_driver_my_violations AS
SELECT staffID, trafficViolations
FROM driver
WHERE staffID = fn_actor_staff();

CREATE OR REPLACE VIEW v_driver_my_vehicle AS
SELECT t.driverID, v.vehicleID, v.numberPlate,
       v.model, v.maxWeight, v.status
FROM trip t
JOIN vehicle v ON t.vehicleID = v.vehicleID
WHERE t.status IN ('pending', 'en route')
  AND t.driverID = fn_actor_staff();

/* ----- mechanic: own jobs only (logID added: the procedures need it) ----- */
CREATE OR REPLACE VIEW v_mech_my_jobs AS
SELECT logID, mechanicID, vehicleID, type, cost, nextDueDate
FROM maintenance
WHERE mechanicID = fn_actor_staff();

/* ----- customer: own rows only (paymentID, price and fine added: the customer needs them) ----- */
CREATE OR REPLACE VIEW v_cust_my_profile AS
SELECT customerID, name, phone, email, location
FROM customer
WHERE customerID = fn_actor_customer();

CREATE OR REPLACE VIEW v_cust_my_trips AS
SELECT t.tripID, t.customerID, r.name AS routeName,
       t.startTime, t.startLocation, t.finishTime, t.finishLocation, t.status,
       t.weight, t.distance, t.price, t.fine,
       s.firstName AS driverFirstName
FROM trip t
JOIN route r ON t.routeID = r.routeID
LEFT JOIN driver d ON t.driverID = d.staffID
LEFT JOIN staff s ON d.staffID = s.staffID
WHERE t.customerID = fn_actor_customer();

CREATE OR REPLACE VIEW v_cust_my_payments AS
SELECT p.paymentID, p.tripID, p.amount, p.method, p.date, p.status
FROM payment p
JOIN trip t ON t.tripID = p.tripID
WHERE t.customerID = fn_actor_customer();

/* ----- HR (new: HR had no views at all) ----- */
CREATE OR REPLACE VIEW v_hr_staff_directory AS
SELECT s.staffID, s.firstName, s.lastName, s.email, s.phone, s.Staff_address,
       s.dateOfAppointment, s.DOB, s.isActive,
       CASE WHEN d.staffID IS NOT NULL THEN 'driver' ELSE n.role END AS staffRole,
       n.branch,
       (s.db_user IS NOT NULL) AS hasAccount
FROM staff s
LEFT JOIN driver d ON d.staffID = s.staffID
LEFT JOIN nonDriving n ON n.staffID = s.staffID;

CREATE OR REPLACE VIEW v_hr_driver_compliance AS
SELECT d.staffID, s.firstName, s.lastName, d.licenseNumber, d.code, d.distance,
       d.medical, d.licenseExpiry, DATEDIFF(d.licenseExpiry, CURDATE()) AS daysToExpiry,
       d.trafficViolations, s.isActive
FROM driver d
JOIN staff s ON s.staffID = d.staffID;

CREATE OR REPLACE VIEW v_hr_vehicles AS
SELECT vehicleID, numberPlate, brand, model, VIN, year, color, type,
       status, maxWeight, fuelCapacity, odometer
FROM vehicle;

CREATE OR REPLACE VIEW v_hr_insurance AS
SELECT i.policyID, i.vehicleId AS vehicleID, v.numberPlate, i.insurer, i.policyNumber,
       i.startDate, i.endDate, DATEDIFF(i.endDate, CURDATE()) AS daysLeft, i.premiumAmount
FROM insurance i
JOIN vehicle v ON v.vehicleID = i.vehicleId;

/* ---------------------------------------------------------------------
   4. PROCEDURES
   Same signatures and behaviour as procedures.sql. Added to each of these:
   a check that the ID you pass is YOUR OWN (root is exempt, so your test
   script still works). Other fixes are noted inline.
   --------------------------------------------------------------------- */
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_cust_book_trip$$
CREATE PROCEDURE sp_cust_book_trip(
  IN p_customerID INT,
  IN p_startTime DATETIME,
  IN p_startLocation VARCHAR(50),
  IN p_finishLocation VARCHAR(50),
  IN p_weight INT,
  IN p_distance INT,
  IN p_routeID INT,
  IN p_vehicleID INT,
  IN p_driverID INT
)
BEGIN
  DECLARE v_vehicleStatus VARCHAR(20);
  DECLARE v_assignedDriver INT;
  DECLARE v_tripID INT;
  DECLARE v_price INT;
  /* identity check: you can only act as yourself */
  CALL sp_assert_customer(p_customerID);

  IF NOT EXISTS (SELECT 1 FROM customer WHERE customerID = p_customerID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer not found.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM route WHERE routeID = p_routeID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Route not found.';
  END IF;
  IF p_weight IS NULL OR p_weight <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Weight must be positive.';
  END IF;
  IF p_distance IS NULL OR p_distance <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Distance must be positive.';
  END IF;
  IF p_startTime < NOW() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pickup time cannot be in the past.';
  END IF;

  SELECT status INTO v_vehicleStatus FROM vehicle WHERE vehicleID = p_vehicleID;
  IF v_vehicleStatus IS NULL OR v_vehicleStatus <> 'available' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vehicle is not available.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM vehicle WHERE vehicleID = p_vehicleID AND maxWeight >= p_weight) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vehicle cannot carry the requested weight.';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM insurance
     WHERE vehicleID = p_vehicleID AND CURDATE() BETWEEN startDate AND endDate
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vehicle has no valid insurance.';
  END IF;

  IF p_driverID IS NOT NULL THEN
    SELECT COUNT(*) INTO v_assignedDriver
      FROM driver d JOIN staff s ON s.staffID = d.staffID
     WHERE d.staffID = p_driverID
       AND s.isActive = 1
       AND d.licenseExpiry >= CURDATE()
       AND d.trafficViolations <= 3
       AND NOT EXISTS (
         SELECT 1 FROM trip t
          WHERE t.driverID = d.staffID
            AND t.status IN ('pending','en route')
            AND p_startTime < COALESCE(t.finishTime, t.startTime + INTERVAL 6 HOUR)
            AND t.startTime < p_startTime + INTERVAL 6 HOUR
       );
    IF v_assignedDriver = 0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Chosen driver is not eligible.';
    END IF;
    SET v_assignedDriver = p_driverID;
  ELSE
    SELECT d.staffID INTO v_assignedDriver
      FROM driver d JOIN staff s ON s.staffID = d.staffID
     WHERE s.isActive = 1
       AND d.licenseExpiry >= CURDATE()
       AND d.trafficViolations <= 3
       AND NOT EXISTS (
         SELECT 1 FROM trip t
          WHERE t.driverID = d.staffID
            AND t.status IN ('pending','en route')
            AND p_startTime < COALESCE(t.finishTime, t.startTime + INTERVAL 6 HOUR)
            AND t.startTime < p_startTime + INTERVAL 6 HOUR
       )
     ORDER BY (
       SELECT COUNT(*) FROM trip t2
        WHERE t2.driverID = d.staffID AND t2.status IN ('pending','en route')
     ) ASC
     LIMIT 1;
  END IF;
  IF v_assignedDriver IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No eligible driver is available.';
  END IF;

  SET v_price = 50000 + 1500 * p_distance + 500 * CEIL(p_weight / 1000);

  INSERT INTO trip(startTime, startLocation, finishLocation, odometerStart, vehicleID, driverID,
                 routeID, customerID, status, weight, distance, price, fine)
  VALUES (p_startTime, p_startLocation, p_finishLocation, 0, p_vehicleID, v_assignedDriver,
        p_routeID, p_customerID, 'pending', p_weight, p_distance, v_price, 0);

  SET v_tripID = LAST_INSERT_ID();

  INSERT INTO payment(tripID, amount, method, date, status)
  VALUES (v_tripID, v_price, 'cash', CURDATE(), 'pending');

  SELECT v_tripID AS tripID, v_price AS price, v_assignedDriver AS assignedDriverID;
END$$

DROP PROCEDURE IF EXISTS sp_cust_cancel_trip$$
CREATE PROCEDURE sp_cust_cancel_trip(
  IN p_customerID INT,
  IN p_tripID INT
)
BEGIN
  DECLARE v_status VARCHAR(20);
  DECLARE v_owner INT;
  DECLARE v_vehicle INT;
  DECLARE v_fine INT DEFAULT 0;
  /* identity check: you can only act as yourself */
  CALL sp_assert_customer(p_customerID);

  SELECT status, customerID, vehicleID
    INTO v_status, v_owner, v_vehicle
    FROM trip WHERE tripID = p_tripID;
  IF v_status IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trip not found.';
  END IF;
  IF v_owner <> p_customerID THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trip does not belong to this customer.';
  END IF;
  IF v_status = 'completed' OR v_status = 'cancelled' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trip cannot be cancelled.';
  END IF;
  IF v_status = 'en route' THEN
    SET v_fine = 50000;   -- placeholder fine; change to your rule
  END IF;

  UPDATE trip
     SET status = 'cancelled',
         driverID = NULL,
         fine = fine + v_fine
   WHERE tripID = p_tripID;

  UPDATE vehicle SET status = 'available' WHERE vehicleID = v_vehicle;

  UPDATE payment SET status = 'failed', reason = 'trip cancelled'
   WHERE tripID = p_tripID AND status = 'pending';
END$$

DROP PROCEDURE IF EXISTS sp_cust_change_payment_method$$
CREATE PROCEDURE sp_cust_change_payment_method(
  IN p_paymentID INT,
  IN p_method VARCHAR(20)
)
BEGIN
  DECLARE v_status VARCHAR(20);
  /* identity check: you can only act as yourself */
  CALL sp_assert_payment_owner(p_paymentID);
  SELECT status INTO v_status FROM payment WHERE paymentID = p_paymentID;
  IF v_status IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment not found.';
  END IF;
  IF v_status <> 'pending' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only pending payments can change method.';
  END IF;
  IF p_method NOT IN ('cash','card','mobile money') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid payment method.';
  END IF;
  UPDATE payment SET method = p_method WHERE paymentID = p_paymentID;
END$$

DROP PROCEDURE IF EXISTS sp_cust_edit_trip$$
CREATE PROCEDURE sp_cust_edit_trip(
  IN p_customerID INT,
  IN p_tripID INT,
  IN p_startTime DATETIME,
  IN p_routeID INT
)
BEGIN
  DECLARE v_status VARCHAR(20);
  DECLARE v_owner INT;
  DECLARE v_fine INT DEFAULT 0;
  /* identity check: you can only act as yourself */
  CALL sp_assert_customer(p_customerID);

  SELECT status, customerID INTO v_status, v_owner FROM trip WHERE tripID = p_tripID;
  IF v_status IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trip not found.';
  END IF;
  IF v_owner <> p_customerID THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trip does not belong to this customer.';
  END IF;
  IF v_status = 'completed' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Completed trips cannot be edited.';
  END IF;
  IF v_status = 'cancelled' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cancelled trips cannot be edited.';
  END IF;
  IF v_status = 'en route' THEN
    SET v_fine = 25000;   -- placeholder fine; change to your rule
  END IF;

  UPDATE trip
     SET startTime = COALESCE(p_startTime, startTime),
         routeID   = COALESCE(p_routeID, routeID),
         fine      = fine + v_fine
   WHERE tripID = p_tripID;
END$$

DROP PROCEDURE IF EXISTS sp_cust_make_payment$$
CREATE PROCEDURE sp_cust_make_payment(
  IN p_paymentID INT,
  IN p_amount INT
)
BEGIN
  DECLARE v_total INT;
  DECLARE v_status VARCHAR(20);
  DECLARE v_newPaid INT;
  DECLARE v_newStatus VARCHAR(20);
  /* identity check: you can only act as yourself */
  CALL sp_assert_payment_owner(p_paymentID);

  SELECT status, amount INTO v_status, v_total FROM payment WHERE paymentID = p_paymentID;
  IF v_status IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment not found.';
  END IF;
  IF v_status = 'completed' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment is already completed.';
  END IF;
  IF p_amount <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Amount must be positive.';
  END IF;

  SET v_newPaid = p_amount;
  IF v_newPaid > v_total THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Overpayment rejected.';
  END IF;

  IF v_newPaid >= v_total THEN
    SET v_newStatus = 'completed';
  ELSE
    SET v_newStatus = 'pending';
  END IF;

  UPDATE payment
     SET amount = v_newPaid, status = v_newStatus, date = CURDATE()
   WHERE paymentID = p_paymentID;
END$$

DROP PROCEDURE IF EXISTS sp_cust_update_profile$$
CREATE PROCEDURE sp_cust_update_profile(
  IN p_customerID INT,
  IN p_phone VARCHAR(12),
  IN p_email VARCHAR(50),
  IN p_location VARCHAR(50)
)
BEGIN
  /* identity check: you can only act as yourself */
  CALL sp_assert_customer(p_customerID);
  IF NOT EXISTS (SELECT 1 FROM customer WHERE customerID = p_customerID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer not found.';
  END IF;
  UPDATE customer
     SET phone    = COALESCE(p_phone, phone),
         email    = COALESCE(p_email, email),
         location = COALESCE(p_location, location)
   WHERE customerID = p_customerID;
END$$

DROP PROCEDURE IF EXISTS sp_drv_accept_trip$$
CREATE PROCEDURE sp_drv_accept_trip(IN p_driverID INT, IN p_tripID INT)
BEGIN
  DECLARE v_status VARCHAR(20);
  DECLARE v_expiry DATE;
  DECLARE v_violations INT DEFAULT 0;
  DECLARE v_active TINYINT;
  DECLARE v_overlap INT DEFAULT 0;
  DECLARE v_start DATETIME;
  DECLARE v_vehicle INT;
  /* identity check: you can only act as yourself */
  CALL sp_assert_staff(p_driverID);

  SELECT status INTO v_status FROM trip WHERE tripID = p_tripID;
  IF v_status IS NULL OR v_status <> 'pending' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trip is not pending.';
  END IF;

  SELECT d.licenseExpiry, d.trafficViolations, s.isActive
    INTO v_expiry, v_violations, v_active
    FROM driver d JOIN staff s ON s.staffID = d.staffID
    WHERE d.staffID = p_driverID;
  IF v_expiry IS NULL OR v_expiry < CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Licence invalid.';
  END IF;
  IF v_active <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Driver is inactive.';
  END IF;
  IF v_violations > 3 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Too many violations.';
  END IF;

  SELECT startTime, vehicleID INTO v_start, v_vehicle
    FROM trip WHERE tripID = p_tripID;
  SELECT COUNT(*) INTO v_overlap
    FROM trip
   WHERE tripID <> p_tripID
     AND driverID = p_driverID
     AND status IN ('pending','en route')
     AND v_start < COALESCE(finishTime, startTime + INTERVAL 6 HOUR)
     AND startTime < v_start + INTERVAL 6 HOUR;
  IF v_overlap > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Driver already has an overlapping trip.';
  END IF;

  UPDATE trip SET driverID = p_driverID WHERE tripID = p_tripID;
END$$

DROP PROCEDURE IF EXISTS sp_drv_available_trips$$
CREATE PROCEDURE sp_drv_available_trips(IN p_driverID INT)
BEGIN
  DECLARE v_expiry DATE;
  DECLARE v_violations INT DEFAULT 0;
  DECLARE v_distance VARCHAR(10);
  /* identity check: you can only act as yourself */
  CALL sp_assert_staff(p_driverID);

  SELECT d.licenseExpiry, d.distance, d.trafficViolations
    INTO v_expiry, v_distance, v_violations
    FROM driver d JOIN staff s ON s.staffID = d.staffID
   WHERE d.staffID = p_driverID AND s.isActive = 1;

  IF v_expiry IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Driver not found or inactive.';
  END IF;
  IF v_expiry < CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Licence expired.';
  END IF;
  IF v_violations > 3 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Too many violations.';
  END IF;

  SELECT t.tripID, t.startTime, t.startLocation, t.finishLocation,
         t.weight, t.distance, t.routeID, t.vehicleID, t.customerID, t.price
    FROM trip t
    JOIN vehicle v ON v.vehicleID = t.vehicleID
   WHERE t.status = 'pending'
     AND v.maxWeight >= t.weight
     AND (
       (v.type = 'tri-cycle'         AND v_distance = 'short')
       OR (v.type = 'short distance' AND v_distance IN ('short','medium'))
       OR (v.type = 'long distance'  AND v_distance IN ('medium','long'))
     )
     AND NOT EXISTS (
       SELECT 1 FROM trip t2
        WHERE t2.driverID = p_driverID
          AND t2.status IN ('pending','en route')
          AND t.startTime < COALESCE(t2.finishTime, t2.startTime + INTERVAL 6 HOUR)
          AND t2.startTime < t.startTime + INTERVAL 6 HOUR
     );
END$$

DROP PROCEDURE IF EXISTS sp_drv_complete_trip$$
CREATE PROCEDURE sp_drv_complete_trip(
  IN p_driverID INT,
  IN p_tripID INT,
  IN p_finishTime DATETIME,
  IN p_finishLocation VARCHAR(50),
  IN p_odometerFinish INT
)
BEGIN
  DECLARE v_status VARCHAR(20);
  DECLARE v_driver INT;
  DECLARE v_vehicle INT;
  DECLARE v_price INT;
  DECLARE v_wage INT;
  /* identity check: you can only act as yourself */
  CALL sp_assert_staff(p_driverID);

  SELECT status, driverID, vehicleID, price
    INTO v_status, v_driver, v_vehicle, v_price
    FROM trip WHERE tripID = p_tripID;
  IF v_status IS NULL OR v_status <> 'en route' OR v_driver <> p_driverID THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trip cannot be completed.';
  END IF;
  IF p_odometerFinish < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Odometer invalid.';
  END IF;

  SET v_wage = CEIL(COALESCE(v_price,0) * 0.15);  -- placeholder wage; change to your rule

  UPDATE trip
     SET status = 'completed',
         finishTime = p_finishTime,
         finishLocation = p_finishLocation,
         odometerFinish = p_odometerFinish
   WHERE tripID = p_tripID;

  UPDATE vehicle SET status = 'available' WHERE vehicleID = v_vehicle;

  SET @allow_wage_increase = 1;
  UPDATE driver SET totalwage = totalwage + v_wage WHERE staffID = p_driverID;
  SET @allow_wage_increase = 0;

  UPDATE payment
     SET status = 'completed', date = CURDATE(), amount = v_price
   WHERE tripID = p_tripID AND status <> 'completed';
END$$

DROP PROCEDURE IF EXISTS sp_drv_correct_trip_entry$$
CREATE PROCEDURE sp_drv_correct_trip_entry(
  IN p_driverID INT,
  IN p_tripID INT,
  IN p_startTime DATETIME,
  IN p_startLocation VARCHAR(50),
  IN p_finishLocation VARCHAR(50),
  IN p_odometerStart INT,
  IN p_odometerFinish INT
)
BEGIN
  DECLARE v_status VARCHAR(20);
  DECLARE v_driver INT;
  /* identity check: you can only act as yourself */
  CALL sp_assert_staff(p_driverID);
  SELECT status, driverID INTO v_status, v_driver FROM trip WHERE tripID = p_tripID;
  IF v_status IS NULL OR v_status = 'completed' OR v_status = 'cancelled' OR v_driver <> p_driverID THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trip is locked or not yours.';
  END IF;
  UPDATE trip
     SET startTime      = COALESCE(p_startTime, startTime),
         startLocation  = COALESCE(p_startLocation, startLocation),
         finishLocation = COALESCE(p_finishLocation, finishLocation),
         odometerStart  = COALESCE(p_odometerStart, odometerStart),
         odometerFinish = COALESCE(p_odometerFinish, odometerFinish)
   WHERE tripID = p_tripID;
END$$

DROP PROCEDURE IF EXISTS sp_drv_log_fuel$$
CREATE PROCEDURE sp_drv_log_fuel(
  IN p_driverID INT,
  IN p_tripID INT,
  IN p_litres INT,
  IN p_costPerLitre INT
)
BEGIN
  DECLARE v_status VARCHAR(20);
  DECLARE v_driver INT;
  DECLARE v_logID INT;
  /* identity check: you can only act as yourself */
  CALL sp_assert_staff(p_driverID);

  SELECT status, driverID INTO v_status, v_driver FROM trip WHERE tripID = p_tripID;
  IF v_status IS NULL OR v_status <> 'en route' OR v_driver <> p_driverID THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fuel log only allowed on your en route trip.';
  END IF;

  INSERT INTO log(date_time, staffID) VALUES (NOW(), p_driverID);
  SET v_logID = LAST_INSERT_ID();

  INSERT INTO fuelLog(logID, tripID, driverID, litres, costPerLitre, totalCost)
  VALUES (v_logID, p_tripID, p_driverID, p_litres, p_costPerLitre, p_litres * p_costPerLitre);
END$$

DROP PROCEDURE IF EXISTS sp_drv_report_vehicle_issue$$
CREATE PROCEDURE sp_drv_report_vehicle_issue(
  IN p_driverID INT,
  IN p_vehicleID INT,
  IN p_description VARCHAR(255)
)
BEGIN
  DECLARE v_logID INT;
  /* identity check: you can only act as yourself */
  CALL sp_assert_staff(p_driverID);
  INSERT INTO log(date_time, staffID) VALUES (NOW(), p_driverID);
  SET v_logID = LAST_INSERT_ID();
  INSERT INTO maintenance(logID, staffID, vehicleID, driverID, mechanicID,
                          odometer, type, cost, nextDueDate)
  VALUES (v_logID, p_driverID, p_vehicleID, p_driverID, NULL,
          0, CONCAT('defect report: ', p_description), 0, NULL);
END$$

DROP PROCEDURE IF EXISTS sp_drv_start_trip$$
CREATE PROCEDURE sp_drv_start_trip(
  IN p_driverID INT,
  IN p_tripID INT,
  IN p_startTime DATETIME,
  IN p_startLocation VARCHAR(50),
  IN p_odometerStart INT
)
BEGIN
  DECLARE v_status VARCHAR(20);
  DECLARE v_driver INT;
  DECLARE v_vehicle INT;
  /* identity check: you can only act as yourself */
  CALL sp_assert_staff(p_driverID);
  SELECT status, driverID, vehicleID
    INTO v_status, v_driver, v_vehicle FROM trip WHERE tripID = p_tripID;
  IF v_status IS NULL OR v_status <> 'pending' OR v_driver <> p_driverID THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trip cannot be started.';
  END IF;
  IF p_odometerStart < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Odometer invalid.';
  END IF;
  UPDATE trip
     SET status = 'en route',
         startTime = p_startTime,
         startLocation = p_startLocation,
         odometerStart = p_odometerStart
   WHERE tripID = p_tripID;
  UPDATE vehicle SET status = 'in use' WHERE vehicleID = v_vehicle;
END$$

DROP PROCEDURE IF EXISTS sp_drv_withdraw_from_trip$$
CREATE PROCEDURE sp_drv_withdraw_from_trip(IN p_driverID INT, IN p_tripID INT)
BEGIN
  DECLARE v_status VARCHAR(20);
  DECLARE v_driver INT;
  /* identity check: you can only act as yourself */
  CALL sp_assert_staff(p_driverID);
  SELECT status, driverID INTO v_status, v_driver FROM trip WHERE tripID = p_tripID;
  IF v_status IS NULL OR v_status <> 'pending' OR v_driver <> p_driverID THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot withdraw from this trip.';
  END IF;
  UPDATE trip SET driverID = NULL WHERE tripID = p_tripID;
END$$

DROP PROCEDURE IF EXISTS sp_hr_remove_driver$$
CREATE PROCEDURE sp_hr_remove_driver(IN p_driverID INT)
BEGIN
  DECLARE v_trips INT DEFAULT 0;
  DECLARE v_fuel INT DEFAULT 0;

  IF NOT EXISTS (SELECT 1 FROM driver WHERE staffID = p_driverID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Driver not found.';
  END IF;

  SELECT COUNT(*) INTO v_trips FROM trip WHERE driverID = p_driverID;
  SELECT COUNT(*) INTO v_fuel FROM fuelLog WHERE driverID = p_driverID;

  /* leaver: lock the database login (kept for auditing, dropped later by root) */
  CALL sp_acct_lock_staff(p_driverID);

  IF v_trips = 0 AND v_fuel = 0 THEN
    DELETE FROM driver WHERE staffID = p_driverID;
    DELETE FROM staff WHERE staffID = p_driverID;
  ELSE
    UPDATE staff SET isActive = 0 WHERE staffID = p_driverID;
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_mech_complete_maintenance$$
CREATE PROCEDURE sp_mech_complete_maintenance(
  IN p_mechanicID INT,
  IN p_logID INT,
  IN p_cost INT,
  IN p_nextDueDate DATE
)
BEGIN
  DECLARE v_mech INT;
  DECLARE v_vehicle INT;
  DECLARE v_hasInsurance INT DEFAULT 0;
  /* identity check: you can only act as yourself */
  CALL sp_assert_staff(p_mechanicID);

  SELECT mechanicID, vehicleID INTO v_mech, v_vehicle FROM maintenance WHERE logID = p_logID;
  IF v_mech IS NULL OR v_mech <> p_mechanicID THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Not your maintenance job.';
  END IF;

  UPDATE maintenance SET cost = p_cost, nextDueDate = p_nextDueDate WHERE logID = p_logID;

  SELECT COUNT(*) INTO v_hasInsurance
    FROM insurance
   WHERE vehicleID = v_vehicle AND CURDATE() BETWEEN startDate AND endDate;
  IF v_hasInsurance > 0 THEN
    UPDATE vehicle SET status = 'available' WHERE vehicleID = v_vehicle;
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_mech_start_maintenance$$
CREATE PROCEDURE sp_mech_start_maintenance(
  IN p_mechanicID INT,
  IN p_vehicleID INT,
  IN p_type VARCHAR(50),
  IN p_odometer INT
)
BEGIN
  DECLARE v_status VARCHAR(20);
  DECLARE v_logID INT;
  /* identity check: you can only act as yourself */
  CALL sp_assert_staff(p_mechanicID);

  SELECT status INTO v_status FROM vehicle WHERE vehicleID = p_vehicleID;
  IF v_status IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vehicle not found.';
  END IF;
  IF v_status = 'in use' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vehicle is on a trip.';
  END IF;

  INSERT INTO log(date_time, staffID) VALUES (NOW(), p_mechanicID);
  SET v_logID = LAST_INSERT_ID();

  INSERT INTO maintenance(logID, staffID, vehicleID, driverID, mechanicID,
                          odometer, type, cost, nextDueDate)
  VALUES (v_logID, p_mechanicID, p_vehicleID, NULL, p_mechanicID,
          p_odometer, p_type, 0, NULL);

  UPDATE vehicle SET status = 'under maintenance' WHERE vehicleID = p_vehicleID;

  SELECT v_logID AS maintenanceLogID;
END$$

DROP PROCEDURE IF EXISTS sp_mech_update_maintenance$$
CREATE PROCEDURE sp_mech_update_maintenance(
  IN p_mechanicID INT,
  IN p_logID INT,
  IN p_type VARCHAR(50),
  IN p_cost INT,
  IN p_odometer INT
)
BEGIN
  DECLARE v_mech INT;
  DECLARE v_due DATE;
  /* identity check: you can only act as yourself */
  CALL sp_assert_staff(p_mechanicID);
  SELECT mechanicID, nextDueDate INTO v_mech, v_due FROM maintenance WHERE logID = p_logID;
  IF v_mech IS NULL OR v_mech <> p_mechanicID THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Not your maintenance job.';
  END IF;
  IF v_due IS NOT NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Job is already closed.';
  END IF;
  UPDATE maintenance
     SET type = COALESCE(p_type, type),
         cost = COALESCE(p_cost, cost),
         odometer = COALESCE(p_odometer, odometer)
   WHERE logID = p_logID;
END$$

/* NEW: HR registers non-driving staff (mechanic / finance / hr). Until now only
   drivers could be registered by a procedure, so there was no way to create the
   staff rows that mechanic and finance accounts are built from. */
DROP PROCEDURE IF EXISTS sp_hr_register_staff$$
CREATE PROCEDURE sp_hr_register_staff(
  IN p_firstName VARCHAR(50),
  IN p_lastName VARCHAR(50),
  IN p_email VARCHAR(50),
  IN p_phone VARCHAR(12),
  IN p_address VARCHAR(50),
  IN p_dateOfAppointment DATE,
  IN p_DOB DATE,
  IN p_role VARCHAR(10),
  IN p_branch VARCHAR(50),
  IN p_salary INT
)
BEGIN
  DECLARE v_staffID INT;

  IF p_role IS NULL OR p_role NOT IN ('finance', 'hr', 'mechanic') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Role must be finance, hr or mechanic.';
  END IF;
  IF p_role = 'hr' AND NOT fn_is_root() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only root can register HR staff.';
  END IF;
  IF EXISTS (SELECT 1 FROM staff WHERE email = LOWER(TRIM(p_email)) OR phone = TRIM(p_phone)) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Email or phone already in use.';
  END IF;

  INSERT INTO staff(firstName, lastName, email, phone, Staff_address,
                    dateOfAppointment, DOB, isActive)
  VALUES (p_firstName, p_lastName, p_email, p_phone, p_address,
          p_dateOfAppointment, p_DOB, 1);
  SET v_staffID = LAST_INSERT_ID();

  INSERT INTO nonDriving(staffID, role, branch, salary)
  VALUES (v_staffID, p_role, p_branch, p_salary);

  SELECT v_staffID AS staffID;
END$$

DELIMITER ;
