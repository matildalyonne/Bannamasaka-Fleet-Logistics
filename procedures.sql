USE bfl;
ALTER TABLE staff
  ADD COLUMN isActive TINYINT(1) NOT NULL DEFAULT 1;

ALTER TABLE driver
  ADD COLUMN licenseExpiry DATE NULL;

ALTER TABLE trip
  ADD COLUMN weight INT NULL,
  ADD COLUMN distance INT NULL,
  ADD COLUMN price INT NULL,
  ADD COLUMN fine INT NOT NULL DEFAULT 0,
  MODIFY COLUMN status ENUM('pending','completed','en route','cancelled') NOT NULL;

ALTER TABLE payment
  ADD COLUMN reason VARCHAR(255) NULL;



DELIMITER $$

/* =========
   CUSTOMER
   =========*/

DROP PROCEDURE IF EXISTS sp_cust_register$$
CREATE PROCEDURE sp_cust_register(
  IN p_name VARCHAR(50),
  IN p_location VARCHAR(50),
  IN p_phone VARCHAR(12),
  IN p_email VARCHAR(50),
  IN p_nature VARCHAR(50)
)
BEGIN
  DECLARE v_exists INT DEFAULT 0;
  SELECT COUNT(*) INTO v_exists FROM customer WHERE email = p_email OR phone = p_phone;
  IF v_exists > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer with this email or phone already exists.';
  END IF;
  INSERT INTO customer(name, location, phone, email, natureOfCompany)
  VALUES (p_name, p_location, p_phone, p_email, p_nature);
  SELECT LAST_INSERT_ID() AS customerID;
END$$

DROP PROCEDURE IF EXISTS sp_cust_update_profile$$
CREATE PROCEDURE sp_cust_update_profile(
  IN p_customerID INT,
  IN p_phone VARCHAR(12),
  IN p_email VARCHAR(50),
  IN p_location VARCHAR(50)
)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM customer WHERE customerID = p_customerID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer not found.';
  END IF;
  UPDATE customer
     SET phone    = COALESCE(p_phone, phone),
         email    = COALESCE(p_email, email),
         location = COALESCE(p_location, location)
   WHERE customerID = p_customerID;
END$$


DROP PROCEDURE IF EXISTS sp_cust_get_quote$$
CREATE PROCEDURE sp_cust_get_quote(
  IN p_distance INT,
  IN p_weight INT
)
BEGIN
  SELECT v.vehicleID, v.numberPlate, v.brand, v.model, v.type, v.maxWeight,
         (50000 + 1500 * p_distance + 500 * CEIL(p_weight / 1000)) AS price
    FROM vehicle v
   WHERE v.status = 'available'
     AND v.maxWeight >= p_weight
     AND EXISTS (
       SELECT 1 FROM insurance i
        WHERE i.vehicleID = v.vehicleID
          AND CURDATE() BETWEEN i.startDate AND i.endDate
     )
     AND NOT EXISTS (
       SELECT 1 FROM maintenance m
        WHERE m.vehicleID = v.vehicleID
          AND m.nextDueDate IS NOT NULL
          AND m.nextDueDate < CURDATE()
     )
   ORDER BY price;
END$$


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

DROP PROCEDURE IF EXISTS sp_cust_change_payment_method$$
CREATE PROCEDURE sp_cust_change_payment_method(
  IN p_paymentID INT,
  IN p_method VARCHAR(20)
)
BEGIN
  DECLARE v_status VARCHAR(20);
  DECLARE v_price INT;
  DECLARE v_tripID INT;
  SELECT status INTO v_status FROM payment WHERE paymentID = p_paymentID;
  IF v_status IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment not found.';
  END IF;
  IF p_amount IS NOT NULL AND p_amount <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Amount must be positive.';
  END IF;
  IF v_status <> 'pending' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only pending payments can change method.';
  END IF;
  IF p_method NOT IN ('cash','card','mobile money') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid payment method.';
  END IF;
  UPDATE payment SET method = p_method WHERE paymentID = p_paymentID;
END$$

/* ============================================================
   DRIVER
   ============================================================ */

DROP PROCEDURE IF EXISTS sp_drv_available_trips$$
CREATE PROCEDURE sp_drv_available_trips(IN p_driverID INT)
BEGIN
  DECLARE v_expiry DATE;
  DECLARE v_violations INT DEFAULT 0;
  DECLARE v_distance VARCHAR(10);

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

DROP PROCEDURE IF EXISTS sp_drv_withdraw_from_trip$$
CREATE PROCEDURE sp_drv_withdraw_from_trip(IN p_driverID INT, IN p_tripID INT)
BEGIN
  DECLARE v_status VARCHAR(20);
  DECLARE v_driver INT;
  SELECT status, driverID INTO v_status, v_driver FROM trip WHERE tripID = p_tripID;
  IF v_status IS NULL OR v_status <> 'pending' OR v_driver <> p_driverID THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot withdraw from this trip.';
  END IF;
  UPDATE trip SET driverID = NULL WHERE tripID = p_tripID;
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
  INSERT INTO log(date_time, staffID) VALUES (NOW(), p_driverID);
  SET v_logID = LAST_INSERT_ID();
  INSERT INTO maintenance(logID, staffID, vehicleID, driverID, mechanicID,
                          odometer, type, cost, nextDueDate)
  VALUES (v_logID, p_driverID, p_vehicleID, p_driverID, NULL,
          0, CONCAT('defect report: ', p_description), 0, NULL);
END$$

/* ============================================================
   MECHANIC
   ============================================================ */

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


  /*== FINANCE==*/
DROP PROCEDURE IF EXISTS sp_fin_record_payment$$
CREATE PROCEDURE sp_fin_record_payment(
  IN p_tripID INT,
  IN p_amount INT,
  IN p_method VARCHAR(20),
  IN p_date DATE
)
BEGIN
  DECLARE v_status VARCHAR(20);
  DECLARE v_tripID INT;
  DECLARE v_price INT;
  IF p_date > CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment date cannot be in the future.';
  END IF;
  IF p_amount <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Amount must be positive.';
  END IF;
  SELECT tripID, COALESCE(price,0) INTO v_tripID, v_price
    FROM trip WHERE tripID = p_tripID;
  IF v_tripID IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trip not found.';
  END IF;
  SET v_status = 'pending';
  IF p_amount >= v_price THEN
    SET v_status = 'completed';
  END IF;
  INSERT INTO payment(tripID, amount, method, date, status)
  VALUES (p_tripID, p_amount, p_method, p_date, v_status);
END$$

DROP PROCEDURE IF EXISTS sp_fin_update_payment$$
CREATE PROCEDURE sp_fin_update_payment(
  IN p_paymentID INT,
  IN p_amount INT,
  IN p_method VARCHAR(20),
  IN p_date DATE,
  IN p_reason VARCHAR(255)
)
BEGIN
  DECLARE v_status VARCHAR(20);
  SELECT status INTO v_status FROM payment WHERE paymentID = p_paymentID;
  IF v_status IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment not found.';
  END IF;
  IF p_amount IS NOT NULL AND p_amount <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Amount must be positive.';
  END IF;
  IF p_date IS NOT NULL AND p_date > CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment date cannot be in the future.';
  END IF;
  IF v_status = 'completed' AND (p_reason IS NULL OR p_reason = '') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Reason required for editing completed payment.';
  END IF;
  UPDATE payment
     SET amount = COALESCE(p_amount, amount),
         method = COALESCE(p_method, method),
         date   = COALESCE(p_date, date),
         reason = COALESCE(p_reason, reason)
   WHERE paymentID = p_paymentID;
END$$

DROP PROCEDURE IF EXISTS sp_fin_set_payment_status$$
CREATE PROCEDURE sp_fin_set_payment_status(
  IN p_paymentID INT,
  IN p_status VARCHAR(20)
)
BEGIN
  DECLARE v_current VARCHAR(20);
  SELECT status INTO v_current FROM payment WHERE paymentID = p_paymentID;
  IF v_current IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment not found.';
  END IF;
  IF p_status NOT IN ('pending','completed','failed') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid status.';
  END IF;
  IF v_current = 'completed' AND p_status <> 'completed' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Completed payment cannot be reverted.';
  END IF;
  IF v_current = 'failed' AND p_status <> 'pending' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Failed payment can only be retried as pending.';
  END IF;
  UPDATE payment SET status = p_status WHERE paymentID = p_paymentID;
END$$

DROP PROCEDURE IF EXISTS sp_fin_void_payment$$
CREATE PROCEDURE sp_fin_void_payment(IN p_paymentID INT, IN p_reason VARCHAR(255))
BEGIN
  DECLARE v_status VARCHAR(20);
  DECLARE v_tripID INT;
  DECLARE v_amount INT;
  SELECT status, tripID, amount INTO v_status, v_tripID, v_amount
    FROM payment WHERE paymentID = p_paymentID;
  IF v_status IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment not found.';
  END IF;
  IF v_status IN ('pending','failed') THEN
    DELETE FROM payment WHERE paymentID = p_paymentID;
  ELSE
    INSERT INTO payment(tripID, amount, method, date, status, reason)
    VALUES (v_tripID, v_amount, 'cash', CURDATE(), 'failed',
            CONCAT('reversal: ', COALESCE(p_reason,'')));
  END IF;
END$$


DROP PROCEDURE IF EXISTS sp_fin_add_fine$$
CREATE PROCEDURE sp_fin_add_fine(
  IN p_tripID INT,
  IN p_amount INT,
  IN p_reason VARCHAR(255)
)
BEGIN
  IF p_amount <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fine amount must be positive.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM trip WHERE tripID = p_tripID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trip not found.';
  END IF;
  UPDATE trip SET fine = fine + p_amount WHERE tripID = p_tripID;
END$$


DROP PROCEDURE IF EXISTS sp_fin_waive_fine$$
CREATE PROCEDURE sp_fin_waive_fine(IN p_tripID INT)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM trip WHERE tripID = p_tripID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trip not found.';
  END IF;
  UPDATE trip SET fine = 0 WHERE tripID = p_tripID;
END$$

/* ============================================================
   HR - DRIVERS
   ============================================================ */

DROP PROCEDURE IF EXISTS sp_hr_register_driver$$
CREATE PROCEDURE sp_hr_register_driver(
  IN p_firstName VARCHAR(50),
  IN p_lastName VARCHAR(50),
  IN p_email VARCHAR(50),
  IN p_phone VARCHAR(12),
  IN p_address VARCHAR(50),
  IN p_dateOfAppointment DATE,
  IN p_DOB DATE,
  IN p_licenseNumber VARCHAR(10),
  IN p_code VARCHAR(10),
  IN p_distance VARCHAR(10),
  IN p_medical VARCHAR(5),
  IN p_licenseExpiry DATE
)
BEGIN
  DECLARE v_staffID INT;
  DECLARE v_exists INT DEFAULT 0;

  SELECT COUNT(*) INTO v_exists FROM staff WHERE email = p_email OR phone = p_phone;
  IF v_exists > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Email or phone already in use.';
  END IF;

  INSERT INTO staff(firstName, lastName, email, phone, Staff_address,
                    dateOfAppointment, DOB, isActive)
  VALUES (p_firstName, p_lastName, p_email, p_phone, p_address,
          p_dateOfAppointment, p_DOB, 1);
  SET v_staffID = LAST_INSERT_ID();

  INSERT INTO driver(staffID, licenseNumber, code, distance, medical,
                     trafficViolations, totalwage, licenseExpiry)
  VALUES (v_staffID, p_licenseNumber, p_code, p_distance, p_medical,
          0, 0, p_licenseExpiry);

  SELECT v_staffID AS staffID;
END$$

DROP PROCEDURE IF EXISTS sp_hr_update_driver_distance$$
CREATE PROCEDURE sp_hr_update_driver_distance(
  IN p_driverID INT,
  IN p_distance VARCHAR(10)
)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM driver WHERE staffID = p_driverID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Driver not found.';
  END IF;
  UPDATE driver SET distance = p_distance WHERE staffID = p_driverID;
END$$

DROP PROCEDURE IF EXISTS sp_hr_renew_license$$
CREATE PROCEDURE sp_hr_renew_license(
  IN p_driverID INT,
  IN p_newExpiry DATE
)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM driver WHERE staffID = p_driverID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Driver not found.';
  END IF;
  IF p_newExpiry < CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'New expiry must be in the future.';
  END IF;
  UPDATE driver SET licenseExpiry = p_newExpiry WHERE staffID = p_driverID;
END$$


DROP PROCEDURE IF EXISTS sp_hr_record_violation$$
CREATE PROCEDURE sp_hr_record_violation(
  IN p_driverID INT,
  IN p_description VARCHAR(255)
)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM driver WHERE staffID = p_driverID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Driver not found.';
  END IF;
  UPDATE driver SET trafficViolations = trafficViolations + 1 WHERE staffID = p_driverID;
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

  IF v_trips = 0 AND v_fuel = 0 THEN
    DELETE FROM driver WHERE staffID = p_driverID;
    DELETE FROM staff WHERE staffID = p_driverID;
  ELSE
    UPDATE staff SET isActive = 0 WHERE staffID = p_driverID;
  END IF;
END$$

/* ============================================================
   HR - VEHICLES
   ============================================================ */

DROP PROCEDURE IF EXISTS sp_hr_register_vehicle$$
CREATE PROCEDURE sp_hr_register_vehicle(
  IN p_numberPlate VARCHAR(8),
  IN p_brand VARCHAR(50),
  IN p_model VARCHAR(50),
  IN p_VIN VARCHAR(50),
  IN p_year YEAR,
  IN p_color VARCHAR(20),
  IN p_type VARCHAR(20),
  IN p_status VARCHAR(20),
  IN p_maxWeight INT,
  IN p_fuelCapacity INT
)
BEGIN
  IF EXISTS (SELECT 1 FROM vehicle WHERE numberPlate = p_numberPlate OR VIN = p_VIN) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Plate or VIN already registered.';
  END IF;
  IF p_status = 'in use' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Status cannot be set to in use manually.';
  END IF;
  INSERT INTO vehicle(numberPlate, brand, model, VIN, year, color, type,
                      status, maxWeight, fuelCapacity)
  VALUES (p_numberPlate, p_brand, p_model, p_VIN, p_year, p_color, p_type,
          p_status, p_maxWeight, p_fuelCapacity);
  SELECT LAST_INSERT_ID() AS vehicleID;
END$$

DROP PROCEDURE IF EXISTS sp_hr_update_vehicle$$
CREATE PROCEDURE sp_hr_update_vehicle(
  IN p_vehicleID INT,
  IN p_numberPlate VARCHAR(8),
  IN p_brand VARCHAR(50),
  IN p_model VARCHAR(50),
  IN p_VIN VARCHAR(50),
  IN p_year YEAR,
  IN p_color VARCHAR(20),
  IN p_type VARCHAR(20),
  IN p_status VARCHAR(20),
  IN p_maxWeight INT,
  IN p_fuelCapacity INT
)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM vehicle WHERE vehicleID = p_vehicleID) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vehicle not found.';
  END IF;
  IF p_status = 'in use' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Status cannot be set to in use manually.';
  END IF;
  UPDATE vehicle
     SET numberPlate  = COALESCE(p_numberPlate, numberPlate),
         brand        = COALESCE(p_brand, brand),
         model        = COALESCE(p_model, model),
         VIN          = COALESCE(p_VIN, VIN),
         year         = COALESCE(p_year, year),
         color        = COALESCE(p_color, color),
         type         = COALESCE(p_type, type),
         status       = COALESCE(p_status, status),
         maxWeight    = COALESCE(p_maxWeight, maxWeight),
         fuelCapacity = COALESCE(p_fuelCapacity, fuelCapacity)
   WHERE vehicleID = p_vehicleID;
END$$

DROP PROCEDURE IF EXISTS sp_hr_add_insurance$$
CREATE PROCEDURE sp_hr_add_insurance(
  IN p_vehicleID INT,
  IN p_insurer VARCHAR(50),
  IN p_policyNumber VARCHAR(50),
  IN p_startDate DATE,
  IN p_endDate DATE,
  IN p_premiumAmount INT
)
BEGIN
  IF p_endDate <= p_startDate THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'End date must be after start date.';
  END IF;
  IF EXISTS (
    SELECT 1 FROM insurance
     WHERE vehicleID = p_vehicleID
       AND startDate < p_endDate
       AND p_startDate < endDate
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Overlapping policy for this vehicle.';
  END IF;
  INSERT INTO insurance(vehicleId, insurer, policyNumber, startDate, endDate, premiumAmount)
  VALUES (p_vehicleID, p_insurer, p_policyNumber, p_startDate, p_endDate, p_premiumAmount);
END$$

DROP PROCEDURE IF EXISTS sp_hr_update_insurance$$
CREATE PROCEDURE sp_hr_update_insurance(
  IN p_policyID INT,
  IN p_insurer VARCHAR(50),
  IN p_startDate DATE,
  IN p_endDate DATE,
  IN p_premiumAmount INT
)
BEGIN
  DECLARE v_vehicle INT;
  DECLARE v_status VARCHAR(20);
  DECLARE v_effectiveStart DATE;
  DECLARE v_effectiveEnd DATE;
  DECLARE v_overlap INT DEFAULT 0;

  SELECT vehicleId INTO v_vehicle FROM insurance WHERE policyID = p_policyID;
  IF v_vehicle IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Policy not found.';
  END IF;
  SELECT COALESCE(p_startDate, startDate), COALESCE(p_endDate, endDate)
    INTO v_effectiveStart, v_effectiveEnd
    FROM insurance WHERE policyID = p_policyID;
  IF v_effectiveEnd <= v_effectiveStart THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'End date must be after start date.';
  END IF;

  SELECT COUNT(*) INTO v_overlap
    FROM insurance
   WHERE vehicleId = v_vehicle
     AND policyID <> p_policyID
     AND startDate < v_effectiveEnd
     AND v_effectiveStart < endDate;
  IF v_overlap > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Updated policy overlaps another policy.';
  END IF;

  SELECT status INTO v_status FROM vehicle WHERE vehicleID = v_vehicle;
  IF v_status IN ('available','in use')
     AND (CURDATE() < v_effectiveStart OR CURDATE() > v_effectiveEnd) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Updated policy leaves vehicle uncovered today.';
  END IF;

  UPDATE insurance
     SET insurer = COALESCE(p_insurer, insurer),
         startDate = COALESCE(p_startDate, startDate),
         endDate = COALESCE(p_endDate, endDate),
         premiumAmount = COALESCE(p_premiumAmount, premiumAmount)
   WHERE policyID = p_policyID;
END$$

DELIMITER ;


/* ---- CUSTOMER ---- */
CALL sp_cust_register('Delta Inc','Kampala,UG','256710000004','delta@delta.ug','trading');
SET @cust4 = LAST_INSERT_ID();

CALL sp_cust_update_profile(1, '256710000009', 'acme_new@acme.ug', 'Kampala,UG');

CALL sp_cust_get_quote(120, 1500);

CALL sp_cust_book_trip(1, NOW() + INTERVAL 1 DAY, 'Kampala,UG', 'Entebbe,UG', 1500, 120, 1, 1, NULL);
SET @trip_auto = LAST_INSERT_ID();

CALL sp_cust_book_trip(2, NOW() + INTERVAL 2 DAY, 'Entebbe,UG', 'Kampala,UG', 800, 120, 1, 2, 2);
SET @trip_explicit = LAST_INSERT_ID();

CALL sp_cust_edit_trip(1, @trip_auto, NOW() + INTERVAL 3 DAY, 1);

SELECT paymentID INTO @pay_auto FROM payment WHERE tripID = @trip_auto LIMIT 1;
CALL sp_cust_change_payment_method(@pay_auto, 'card');

CALL sp_cust_make_payment(@pay_auto, 20000);
CALL sp_cust_make_payment(@pay_auto, (SELECT price - 20000 FROM trip WHERE tripID = @trip_auto));

CALL sp_cust_cancel_trip(2, @trip_explicit);

/* ---- DRIVER ---- */
CALL sp_drv_available_trips(1);
CALL sp_drv_accept_trip(3, @trip_auto);
CALL sp_drv_withdraw_from_trip(3, @trip_auto);
CALL sp_drv_accept_trip(1, @trip_auto);
CALL sp_drv_correct_trip_entry(1, @trip_auto, NOW() + INTERVAL 3 DAY, 'Kampala,UG', NULL, NULL, NULL);
CALL sp_drv_start_trip(1, @trip_auto, NOW(), 'Kampala,UG', 5000);
CALL sp_drv_log_fuel(1, @trip_auto, 30, 5000);
CALL sp_cust_edit_trip(1, @trip_auto, NOW() + INTERVAL 1 HOUR, 1);   -- en-route fine path
CALL sp_drv_complete_trip(1, @trip_auto, NOW() + INTERVAL 5 HOUR, 'Entebbe,UG', 5150);
CALL sp_drv_report_vehicle_issue(2, 3, 'brake squeal');

/* ---- MECHANIC ---- */
CALL sp_mech_start_maintenance(4, 3, 'brake overhaul', 5200);
SET @maint_log = LAST_INSERT_ID();
CALL sp_mech_update_maintenance(4, @maint_log, 'brake overhaul + pads', 200000, 5200);
CALL sp_mech_complete_maintenance(4, @maint_log, 250000, CURDATE() + INTERVAL 180 DAY);

/* ---- FINANCE ---- */
CALL sp_fin_record_payment(@trip_auto, 10000, 'mobile money', CURDATE());
CALL sp_fin_record_payment(@trip_auto, (SELECT price FROM trip WHERE tripID = @trip_auto), 'card', CURDATE());

SELECT paymentID INTO @completed_pay FROM payment WHERE tripID = @trip_auto AND status = 'completed' LIMIT 1;
CALL sp_fin_update_payment(@completed_pay, NULL, 'cash', NULL, 'customer switched to cash');

SELECT paymentID INTO @other_pay FROM payment WHERE tripID = @trip_explicit LIMIT 1;
CALL sp_fin_set_payment_status(@other_pay, 'pending');

SELECT paymentID INTO @void_pay FROM payment WHERE tripID = @trip_explicit AND status = 'pending' LIMIT 1;
CALL sp_fin_void_payment(@void_pay, 'duplicate');

CALL sp_fin_void_payment(@completed_pay, 'customer refund');

CALL sp_fin_add_fine(@trip_auto, 15000, 'late delivery');
CALL sp_fin_waive_fine(@trip_auto);

/* ---- HR DRIVERS ---- */
CALL sp_hr_register_driver('Kyle','New','kyle@bfl.ug','256700000011','Kampala,UG','2024-05-01','1995-05-05','10000011','C','long','A','2028-05-05');
SET @new_driver = LAST_INSERT_ID();
CALL sp_hr_update_driver_distance(@new_driver, 'medium');
CALL sp_hr_renew_license(@new_driver, '2029-12-31');
CALL sp_hr_record_violation(@new_driver, 'speeding');
CALL sp_hr_remove_driver(@new_driver);
CALL sp_hr_remove_driver(1);
UPDATE staff SET isActive = 1 WHERE staffID = 1;

/* ---- HR VEHICLES ---- */
CALL sp_hr_register_vehicle('UV678WX','Tata','LPT','ABCDEF1234572',2023,'White','short distance','available',2500,100);
SET @new_vehicle = LAST_INSERT_ID();
CALL sp_hr_update_vehicle(@new_vehicle, NULL, NULL, NULL, NULL, NULL, 'Red', NULL, NULL, NULL, NULL);
CALL sp_hr_add_insurance(@new_vehicle, 'UAP', 'AAAAA0099', CURDATE() + INTERVAL 1 DAY, CURDATE() + INTERVAL 366 DAY, 450000);
SELECT policyID INTO @new_policy FROM insurance WHERE policyNumber = 'AAAAA0099';
CALL sp_hr_update_insurance(@new_policy, 'Jubilee', CURDATE(), CURDATE() + INTERVAL 367 DAY, 470000);