
USE bfl;
DELIMITER //

CREATE TRIGGER trg_staff_before_insert
BEFORE INSERT ON staff
FOR EACH ROW
BEGIN
   SET NEW.firstName = TRIM(NEW.firstName);
   SET NEW.lastName = TRIM(NEW.lastName);
   SET NEW.email = LOWER(NEW.email);
   SET NEW.phone = TRIM(NEW.phone);  
   SET NEW.Staff_address = TRIM(NEW.Staff_address);

   IF NEW.dateOfAppointment > CURRENT_DATE THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Date of appointment cannot be in the future.';
   END IF;

   IF NEW.dateOfAppointment <= NEW.DOB OR TIMESTAMPDIFF(YEAR, NEW.DOB, NEW.dateOfAppointment) < 18 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Staff must be at least 18 at appointment';
    END IF;

END//

CREATE TRIGGER trg_staff_bu
BEFORE UPDATE ON staff
FOR EACH ROW
BEGIN
    IF NOT (NEW.DOB <=> OLD.DOB) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'DOB cannot be changed after creation';
    END IF;
END//

CREATE TRIGGER trg_staff_bd
BEFORE DELETE ON staff
FOR EACH ROW
BEGIN
    DECLARE v_cnt INT DEFAULT 0;

    SELECT COUNT(*) INTO v_cnt
    FROM trip
    WHERE driverID = OLD.staffID;
    if v_cnt > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot delete staff with associated trips.';
    END IF;

    SELECT COUNT(*) INTO v_cnt
    FROM fuelLog
    WHERE driverID = OLD.staffID;
    if v_cnt > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot delete staff with associated fuel logs.';
    END IF;
    
    SELECT COUNT(*) INTO v_cnt
    FROM maintenance
    WHERE staffID = OLD.staffID;
    if v_cnt > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot delete staff with associated maintenance records.';
    END IF;
END//

CREATE TRIGGER trg_driver_bi
BEFORE INSERT ON driver
FOR EACH ROW
BEGIN
    DECLARE v_is_nondriving INT DEFAULT 0;
    SET NEW.licenseNumber = TRIM(NEW.licenseNumber);

    SELECT COUNT(*) INTO v_is_nondriving
    FROM nondriving
    WHERE staffID = NEW.staffID;    
    IF v_is_nondriving > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Staff member is already a non-driving staff.';
    END IF;

    IF NEW.licenseNumber IS NULL OR NEW.licenseNumber = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'License number cannot be null or empty.';
    END IF;
END//

CREATE TRIGGER trg_driver_bu
BEFORE UPDATE ON driver
FOR EACH ROW
begin
    IF NEW.totalwage > OLD.totalwage AND COALESCE(@allow_wage_increase, 0) <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'totalwage can only increase through the system';
    END IF;
    
    IF NEW.trafficViolations < OLD.trafficViolations THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Traffic violations cannot decrease';
    END IF;
end//

CREATE TRIGGER trg_nondriving_bi
BEFORE INSERT ON nonDriving
FOR EACH ROW
BEGIN
    DECLARE v_is_driver INT DEFAULT 0;

    SELECT COUNT(*) INTO v_is_driver
    FROM driver
    WHERE staffID = NEW.staffID;    
    IF v_is_driver > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Staff member cannot be both driving and non driving staff.';
    END IF;
END//

CREATE TRIGGER trg_vehicle_bi
BEFORE INSERT ON vehicle
FOR EACH ROW
BEGIN
    SET NEW.numberPlate = UPPER(TRIM(NEW.numberPlate));
    SET NEW.VIN = TRIM(NEW.VIN);

    IF NEW.maxWeight <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'maxWeight must be greater than 0.';
    END IF;

    IF NEW.fuelCapacity <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'fuelCapacity must be greater than 0.';
    END IF;

    if NEW.numberPlate IS NULL OR NEW.numberPlate = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'numberPlate cannot be null or empty.';
    END IF;
END//

CREATE TRIGGER trg_vehicle_bu
BEFORE UPDATE ON vehicle
FOR EACH ROW
BEGIN
   DECLARE v_has_insurance INT DEFAULT 0;
   declare v_next_due DATE DEFAULT NULL;

   set NEW.numberPlate = UPPER(TRIM(NEW.numberPlate));
   SET NEW.VIN = UPPER(TRIM(NEW.VIN));

   IF NEW.status <> OLD.status AND NEW.status IN ('available', 'in use') THEN
       SELECT COUNT(*) INTO v_has_insurance
       FROM insurance
       WHERE vehicleID = OLD.vehicleID AND CURRENT_DATE BETWEEN startDate AND endDate;

       IF v_has_insurance = 0 THEN
           SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vehicle must have valid insurance to be available or in use.';
       END IF;

       SELECT nextDueDate INTO v_next_due
       FROM maintenance
       WHERE vehicleID = OLD.vehicleID ORDER BY logID DESC LIMIT 1;

       IF v_next_due IS NOT NULL AND v_next_due < CURRENT_DATE THEN
           SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vehicle has overdue maintenance and cannot be set to available or in use.';
       END IF;
   END IF;
end//   

CREATE TRIGGER trg_trip_bi
BEFORE INSERT ON trip
FOR EACH ROW
BEGIN
    DECLARE v_veh_status VARCHAR(20);
    DECLARE v_overlap INT DEFAULT 0;
 
    SELECT status INTO v_veh_status
    FROM vehicle
    WHERE vehicleID = NEW.vehicleID;
    if v_veh_status IS NULL OR v_veh_status <> 'available' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vehicle is not available.';
    END IF;    

    select COUNT(*) INTO v_overlap
    from trip
    where status = 'en route' and (vehicleID = NEW.vehicleID or driverID = NEW.driverID);
    if v_overlap > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vehicle or driver is already in an ongoing trip.';
    END IF;
end//

CREATE TRIGGER trg_trip_bu
BEFORE UPDATE ON trip
FOR EACH ROW
BEGIN
   IF OLD.status = 'completed' AND NEW.status <> 'completed' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot change status of a completed trip.';
   END IF;

   IF NEW.status = 'completed' THEN
      IF NEW.finishTime IS NULL OR NEW.odometerFinish IS NULL THEN
         SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Finish time and finish odometer are required to complete a trip.';
      END IF;

      IF NEW.finishTime > NOW()
         OR NEW.finishTime < NEW.startTime
         OR NEW.odometerFinish < NEW.odometerStart THEN
         SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid completion time or odometer reading';
      END IF;
   END IF;
END//   
      
CREATE TRIGGER trg_trip_au
AFTER UPDATE ON trip
FOR EACH ROW
BEGIN
    
    IF IF OLD.status <> NEW.status AND NEW.status = 'en route' THEN
        UPDATE vehicle SET status = 'in use' WHERE vehicleID = NEW.vehicleID;
    END IF;

    IF OLD.status <> NEW.status AND NEW.status = 'COMPLETED' THEN
        UPDATE vehicle SET status = 'available', odometer = NEW.odometerFinish WHERE vehicleID = NEW.vehicleID;
    END IF;
END//

CREATE TRIGGER trg_fuellog_bi
BEFORE INSERT ON fuelLog
FOR EACH ROW
BEGIN
   DECLARE v_trip_status VARCHAR(20);
   DECLARE v_trip_driver INT;
   DECLARE v_trip_vehicle INT;
   DECLARE v_fuel_capacity INT;

   IF NEW.litres <= 0 OR NEW.costPerLitre <= 0 OR NEW.totalCost <= 0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Litres, cost per litre, and total cost must be greater than 0.';
   END IF;

   SELECT status, driverID, vehicleID
   INTO v_trip_status, v_trip_driver, v_trip_vehicle
   FROM trip
   WHERE tripID = NEW.tripID;

   IF v_trip_status IS NULL OR v_trip_status <> 'en route' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fuel log can only be added for trips that are en route.';
   END IF;

   SELECT fuelCapacity INTO v_fuel_capacity
   FROM vehicle
   WHERE vehicleID = v_trip_vehicle;

   IF NEW.litres > v_fuel_capacity THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Litres cannot exceed vehicle fuel capacity.';
   END IF;

   IF NEW.driverID <> v_trip_driver THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'DriverID must match the trip driver.';
   END IF;
END//

CREATE TRIGGER trg_audit_log_bu
BEFORE UPDATE ON audit_log
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Audit log entries cannot be updated.';
END//

CREATE TRIGGER trg_audit_log_bd
BEFORE DELETE ON audit_log
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'audit_log is append-only and cannot be deleted';
END//

DELIMITER ;