/* 99_error_tests.sql
   RUN AS: root   (after the whole load, on the loaded database)

   Self-checking. Every test tries something that must be refused (or, in the last group, must
   still work), reads the error MySQL gives, and compares it with what was expected.
   Each test runs inside a transaction that is rolled back, so no data changes.
   (Auto-increment counters do move on, so don't re-run the sample-data load after this
   without rebuilding the database.)

   Groups:  CHECK constraint | Trigger | Procedure rule | Must succeed
   Output:  1) PASS/FAIL totals   2) any failures   3) the full list
*/
USE bfl;

-- rows the tests lean on, found from the loaded data
SET @v_avail   = (SELECT MIN(vehicleID) FROM vehicle WHERE status = 'available'
                  AND EXISTS (SELECT 1 FROM insurance i WHERE i.vehicleID = vehicle.vehicleID AND CURDATE() BETWEEN i.startDate AND i.endDate)
                  AND maxWeight >= 1500);
SET @t_enroute = (SELECT MIN(tripID) FROM trip WHERE status = 'en route');
SET @d_enroute = (SELECT driverID FROM trip WHERE tripID = @t_enroute);
SET @v_inuse   = (SELECT vehicleID FROM trip WHERE tripID = @t_enroute);
SET @t_done    = (SELECT MIN(tripID) FROM trip WHERE status = 'completed');
SET @d_done    = (SELECT driverID FROM trip WHERE tripID = @t_done);
SET @c_done    = (SELECT customerID FROM trip WHERE tripID = @t_done);
SET @c_other   = (SELECT MIN(customerID) FROM customer WHERE customerID <> @c_done);
SET @p_done    = (SELECT MIN(paymentID) FROM payment WHERE tripID = @t_done AND status = 'completed');
SET @t_pending = (SELECT MIN(tripID) FROM trip WHERE status = 'pending');
SET @d_pending = (SELECT driverID FROM trip WHERE tripID = @t_pending);
SET @p_pending = (SELECT MIN(paymentID) FROM payment WHERE status = 'pending');
SET @p_failed  = (SELECT MIN(paymentID) FROM payment WHERE status = 'failed');
SET @d_viol    = (SELECT MIN(staffID) FROM driver WHERE trafficViolations > 3);
SET @d_exp     = (SELECT MIN(staffID) FROM driver WHERE licenseExpiry < CURDATE());
SET @d_good    = (SELECT MIN(d.staffID) FROM driver d WHERE d.licenseExpiry >= CURDATE() AND d.trafficViolations <= 3
                  AND NOT EXISTS (SELECT 1 FROM trip t WHERE t.driverID = d.staffID AND t.status IN ('pending','en route')));
SET @d_other   = (SELECT MIN(staffID) FROM driver WHERE staffID <> @d_enroute);
SET @mech_job  = (SELECT MIN(logID) FROM maintenance WHERE mechanicID = 5);
SET @fuel_log  = (SELECT MIN(logID) FROM fuelLog);
SET @plate1    = (SELECT numberPlate FROM vehicle WHERE vehicleID = 1);
SET @email10   = (SELECT email FROM staff WHERE staffID = 10);

DROP TEMPORARY TABLE IF EXISTS t_results;
CREATE TEMPORARY TABLE t_results (
  testNo INT AUTO_INCREMENT PRIMARY KEY, area VARCHAR(20), test VARCHAR(90),
  expected VARCHAR(70), actual VARCHAR(255), verdict VARCHAR(4));

DELIMITER $$
DROP PROCEDURE IF EXISTS t_expect$$
CREATE PROCEDURE t_expect(IN p_area VARCHAR(20), IN p_test VARCHAR(90), IN p_setup TEXT, IN p_sql TEXT, IN p_expected VARCHAR(70))
main: BEGIN
  DECLARE v_msg TEXT DEFAULT NULL;
  DECLARE v_rest TEXT; DECLARE v_stmt TEXT;
  DECLARE CONTINUE HANDLER FOR SQLEXCEPTION BEGIN GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT; END;

  START TRANSACTION;
  SET v_rest = COALESCE(p_setup, '');
  WHILE v_rest <> '' DO
    SET v_stmt = SUBSTRING_INDEX(v_rest, ' ;; ', 1);
    IF LOCATE(' ;; ', v_rest) = 0 THEN SET v_rest = ''; ELSE SET v_rest = SUBSTRING(v_rest, LOCATE(' ;; ', v_rest) + 4); END IF;
    SET @t_sql = v_stmt; PREPARE s1 FROM @t_sql; EXECUTE s1; DEALLOCATE PREPARE s1;
    IF v_msg IS NOT NULL THEN
      ROLLBACK;
      INSERT INTO t_results(area, test, expected, actual, verdict) VALUES (p_area, p_test, p_expected, CONCAT('TEST SETUP FAILED: ', LEFT(v_msg, 200)), 'FAIL');
      LEAVE main;
    END IF;
  END WHILE;

  SET @t_sql = p_sql; PREPARE s2 FROM @t_sql; EXECUTE s2; DEALLOCATE PREPARE s2;
  ROLLBACK;

  INSERT INTO t_results(area, test, expected, actual, verdict)
  VALUES (p_area, p_test, p_expected, COALESCE(LEFT(v_msg, 250), '(no error)'),
          IF(p_expected = 'OK', IF(v_msg IS NULL, 'PASS', 'FAIL'),
             IF(v_msg IS NOT NULL AND LOCATE(LOWER(p_expected), LOWER(v_msg)) > 0, 'PASS', 'FAIL')));
END$$
DELIMITER ;

CALL t_expect('CHECK constraint', 'staff: malformed email', NULL, 'INSERT INTO staff(firstName,lastName,email,phone,Staff_address,dateOfAppointment,DOB) VALUES (''Test'',''Person'',''not-an-email'',''256700999001'',''Kampala,UG'',''2024-01-01'',''1990-01-01'')', 'chk_email');
CALL t_expect('CHECK constraint', 'staff: phone has 11 digits', NULL, 'INSERT INTO staff(firstName,lastName,email,phone,Staff_address,dateOfAppointment,DOB) VALUES (''Test'',''Person'',''test.person@bfl.example'',''25670099900'',''Kampala,UG'',''2024-01-01'',''1990-01-01'')', 'chk_phone');
CALL t_expect('CHECK constraint', 'staff: address without a comma', NULL, 'INSERT INTO staff(firstName,lastName,email,phone,Staff_address,dateOfAppointment,DOB) VALUES (''Test'',''Person'',''test.person@bfl.example'',''256700999001'',''Kampala'',''2024-01-01'',''1990-01-01'')', 'chk_address');
CALL t_expect('CHECK constraint', 'vehicle: number plate wrong shape', NULL, 'INSERT INTO vehicle(numberPlate,brand,model,VIN,year,color,type,status,maxWeight,fuelCapacity) VALUES (''UAB12CD'',''Test'',''Model'',''TESTVN1234567'',2020,''White'',''short distance'',''available'',1000,50)', 'chk_numberPlate');
CALL t_expect('CHECK constraint', 'vehicle: VIN wrong shape', NULL, 'INSERT INTO vehicle(numberPlate,brand,model,VIN,year,color,type,status,maxWeight,fuelCapacity) VALUES (''UZ999ZZ'',''Test'',''Model'',''ABC123'',2020,''White'',''short distance'',''available'',1000,50)', 'chk_VIN');
CALL t_expect('CHECK constraint', 'vehicle: maxWeight updated to 0', NULL, 'UPDATE vehicle SET maxWeight = 0 WHERE vehicleID = 1', 'max_weight');
CALL t_expect('CHECK constraint', 'vehicle: fuelCapacity updated to 0', NULL, 'UPDATE vehicle SET fuelCapacity = 0 WHERE vehicleID = 1', 'chk_fuelCapacity');
CALL t_expect('CHECK constraint', 'vehicle: odometer negative', NULL, 'UPDATE vehicle SET odometer = -1 WHERE vehicleID = 1', 'chk_vehicle_odometer');
CALL t_expect('CHECK constraint', 'non-driving staff: salary 150,000 (minimum is 200,000)', 'INSERT INTO staff(firstName,lastName,email,phone,Staff_address,dateOfAppointment,DOB) VALUES (''Test'',''Person'',''test.person@bfl.example'',''256700999001'',''Kampala,UG'',''2024-01-01'',''1990-01-01'')', 'INSERT INTO nonDriving(staffID,role,branch,salary) VALUES (LAST_INSERT_ID(),''mechanic'',''Kampala'',150000)', 'chk_salary');
CALL t_expect('CHECK constraint', 'driver: licence number has 7 digits', 'INSERT INTO staff(firstName,lastName,email,phone,Staff_address,dateOfAppointment,DOB) VALUES (''Test'',''Person'',''test.person@bfl.example'',''256700999001'',''Kampala,UG'',''2024-01-01'',''1990-01-01'')', 'INSERT INTO driver(staffID,licenseNumber,code,distance,medical,trafficViolations,totalwage,licenseExpiry) VALUES (LAST_INSERT_ID(),''1234567'',''C'',''long'',''A'',0,0,CURDATE() + INTERVAL 1 YEAR)', 'license_check');
CALL t_expect('CHECK constraint', 'driver: totalwage negative', NULL, 'UPDATE driver SET totalwage = -5 WHERE staffID = 10', 'wage_chk');
CALL t_expect('CHECK constraint', 'customer: location without a comma', NULL, 'INSERT INTO customer(name,location,phone,email,natureOfCompany) VALUES (''Test Ltd'',''Kampala'',''256719999001'',''test@test.example'',''test'')', 'chk_location');
CALL t_expect('CHECK constraint', 'customer: malformed email', NULL, 'INSERT INTO customer(name,location,phone,email,natureOfCompany) VALUES (''Test Ltd'',''Kampala,UG'',''256719999001'',''bad-email'',''test'')', 'chk_email_customer');
CALL t_expect('CHECK constraint', 'customer: phone has 11 digits', NULL, 'INSERT INTO customer(name,location,phone,email,natureOfCompany) VALUES (''Test Ltd'',''Kampala,UG'',''25671999900'',''test@test.example'',''test'')', 'chk_phone_customer');
CALL t_expect('CHECK constraint', 'trip: negative start odometer', NULL, 'UPDATE trip SET odometerStart = -1 WHERE tripID = @t_done', 'chk_odometerStart');
CALL t_expect('CHECK constraint', 'trip: negative finish odometer (trip still en route)', NULL, 'UPDATE trip SET odometerFinish = -1 WHERE tripID = @t_enroute', 'chk_odometerFinish');
CALL t_expect('CHECK constraint', 'trip: finish odometer equal to start', NULL, 'UPDATE trip SET odometerFinish = odometerStart WHERE tripID = @t_done', 'odometer_check');
CALL t_expect('CHECK constraint', 'trip: finish time equal to start time', NULL, 'UPDATE trip SET finishTime = startTime WHERE tripID = @t_done', 'chk_finishTime');
CALL t_expect('CHECK constraint', 'trip: start location without a comma', NULL, 'UPDATE trip SET startLocation = ''NoComma'' WHERE tripID = @t_done', 'chk_startlocation');
CALL t_expect('CHECK constraint', 'trip: finish location without a comma', NULL, 'UPDATE trip SET finishLocation = ''NoComma'' WHERE tripID = @t_done', 'chk_finishLocation');
CALL t_expect('CHECK constraint', 'fuel log: litres 0', NULL, 'UPDATE fuelLog SET litres = 0 WHERE logID = @fuel_log', 'chk_litres');
CALL t_expect('CHECK constraint', 'fuel log: cost per litre 0', NULL, 'UPDATE fuelLog SET costPerLitre = 0 WHERE logID = @fuel_log', 'chk_costPerLitre');
CALL t_expect('CHECK constraint', 'fuel log: total cost 0', NULL, 'UPDATE fuelLog SET totalCost = 0 WHERE logID = @fuel_log', 'chk_totalCost');
CALL t_expect('CHECK constraint', 'maintenance: negative odometer', NULL, 'UPDATE maintenance SET odometer = -1 WHERE logID = @mech_job', 'chk_odometer');
CALL t_expect('CHECK constraint', 'maintenance: negative cost', NULL, 'UPDATE maintenance SET cost = -1 WHERE logID = @mech_job', 'Check constraint ''cost''');
CALL t_expect('CHECK constraint', 'insurance: policy number wrong shape', NULL, 'UPDATE insurance SET policyNumber = ''bad'' WHERE policyID = 1', 'chk_policyNumber');
CALL t_expect('CHECK constraint', 'insurance: premium 0', NULL, 'UPDATE insurance SET premiumAmount = 0 WHERE policyID = 1', 'chk_premium');
CALL t_expect('CHECK constraint', 'payment: amount 0', NULL, 'UPDATE payment SET amount = 0 WHERE paymentID = 1', 'chk_amount');
CALL t_expect('Trigger', 'staff: appointment date in the future', NULL, 'INSERT INTO staff(firstName,lastName,email,phone,Staff_address,dateOfAppointment,DOB) VALUES (''Test'',''Person'',''test.person@bfl.example'',''256700999001'',''Kampala,UG'',''2999-01-01'',''1990-01-01'')', 'cannot be in the future');
CALL t_expect('Trigger', 'staff: under 18 at appointment', NULL, 'INSERT INTO staff(firstName,lastName,email,phone,Staff_address,dateOfAppointment,DOB) VALUES (''Young'',''Person'',''young.person@bfl.example'',''256700999003'',''Kampala,UG'',CURDATE(),CURDATE() - INTERVAL 17 YEAR)', 'at least 18');
CALL t_expect('Trigger', 'staff: appointed before they were born', NULL, 'INSERT INTO staff(firstName,lastName,email,phone,Staff_address,dateOfAppointment,DOB) VALUES (''Test'',''Person'',''test.person@bfl.example'',''256700999001'',''Kampala,UG'',''1999-01-01'',''2000-01-01'')', 'at least 18');
CALL t_expect('Trigger', 'staff: change date of birth', NULL, 'UPDATE staff SET DOB = ''1980-01-01'' WHERE staffID = 10', 'DOB cannot be changed');
CALL t_expect('Trigger', 'staff: delete someone who has trips', NULL, 'DELETE FROM staff WHERE staffID = 10', 'associated trips');
CALL t_expect('Trigger', 'staff: delete someone with maintenance records', NULL, 'DELETE FROM staff WHERE staffID = 5', 'maintenance records');
CALL t_expect('Trigger', 'driver: staff member is already non-driving', NULL, 'INSERT INTO driver(staffID,licenseNumber,code,distance,medical,trafficViolations,totalwage,licenseExpiry) VALUES (5,''55555555'',''C'',''long'',''A'',0,0,CURDATE() + INTERVAL 1 YEAR)', 'already a non-driving');
CALL t_expect('Trigger', 'non-driving: staff member is already a driver', NULL, 'INSERT INTO nonDriving(staffID,role,branch,salary) VALUES (10,''mechanic'',''Kampala'',300000)', 'both driving and non driving');
CALL t_expect('Trigger', 'driver: raise totalwage by hand', NULL, 'UPDATE driver SET totalwage = totalwage + 1000 WHERE staffID = 10', 'only increase through the system');
CALL t_expect('Trigger', 'driver: lower traffic violations', NULL, 'UPDATE driver SET trafficViolations = 0 WHERE staffID = @d_viol', 'cannot decrease');
CALL t_expect('Trigger', 'vehicle: empty number plate', NULL, 'INSERT INTO vehicle(numberPlate,brand,model,VIN,year,color,type,status,maxWeight,fuelCapacity) VALUES ('''',''Test'',''Model'',''TESTVN1234567'',2020,''White'',''short distance'',''available'',1000,50)', 'cannot be null or empty');
CALL t_expect('Trigger', 'vehicle: maxWeight 0 on insert', NULL, 'INSERT INTO vehicle(numberPlate,brand,model,VIN,year,color,type,status,maxWeight,fuelCapacity) VALUES (''UZ999ZZ'',''Test'',''Model'',''TESTVN1234567'',2020,''White'',''short distance'',''available'',0,50)', 'maxWeight must be greater than 0');
CALL t_expect('Trigger', 'vehicle: fuelCapacity 0 on insert', NULL, 'INSERT INTO vehicle(numberPlate,brand,model,VIN,year,color,type,status,maxWeight,fuelCapacity) VALUES (''UZ999ZZ'',''Test'',''Model'',''TESTVN1234567'',2020,''White'',''short distance'',''available'',1000,0)', 'fuelCapacity must be greater than 0');
CALL t_expect('Trigger', 'vehicle: make available with expired insurance', NULL, 'UPDATE vehicle SET status = ''available'' WHERE vehicleID = 25', 'valid insurance');
CALL t_expect('Trigger', 'vehicle: make available with overdue maintenance', 'INSERT INTO log(date_time, staffID) VALUES (NOW(), 5) ;; INSERT INTO maintenance(logID,staffID,vehicleID,driverID,mechanicID,odometer,type,cost,nextDueDate) VALUES (LAST_INSERT_ID(),5,24,NULL,5,1000,''test'',0,CURDATE() - INTERVAL 1 DAY)', 'UPDATE vehicle SET status = ''available'' WHERE vehicleID = 24', 'overdue maintenance');
CALL t_expect('Trigger', 'trip: vehicle is not available', NULL, 'INSERT INTO trip(startTime,startLocation,odometerStart,vehicleID,driverID,routeID,customerID,status) VALUES (NOW(),''Kampala,UG'',0,25,10,1,1,''pending'')', 'Vehicle is not available');
CALL t_expect('Trigger', 'trip: driver already on a trip', NULL, 'INSERT INTO trip(startTime,startLocation,odometerStart,vehicleID,driverID,routeID,customerID,status) VALUES (NOW(),''Kampala,UG'',0,@v_avail,@d_enroute,1,1,''pending'')', 'already in an ongoing trip');
CALL t_expect('Trigger', 'trip: reopen a completed trip', NULL, 'UPDATE trip SET status = ''pending'' WHERE tripID = @t_done', 'Cannot change status of a completed trip');
CALL t_expect('Trigger', 'trip: complete without finish time or odometer', NULL, 'UPDATE trip SET status = ''completed'' WHERE tripID = @t_enroute', 'required to complete');
CALL t_expect('Trigger', 'trip: complete with a finish time in the future', NULL, 'UPDATE trip SET status = ''completed'', finishTime = NOW() + INTERVAL 5 DAY, odometerFinish = odometerStart + 50 WHERE tripID = @t_enroute', 'Invalid completion');
CALL t_expect('Trigger', 'trip: complete with finish odometer below start', NULL, 'UPDATE trip SET status = ''completed'', finishTime = NOW(), odometerFinish = odometerStart - 5 WHERE tripID = @t_enroute', 'Invalid completion');
CALL t_expect('Trigger', 'fuel log: litres 0 on insert', 'INSERT INTO log(date_time, staffID) VALUES (NOW(), @d_enroute)', 'INSERT INTO fuelLog(logID,tripID,driverID,litres,costPerLitre,totalCost) VALUES (LAST_INSERT_ID(),@t_enroute,@d_enroute,0,5000,0)', 'must be greater than 0');
CALL t_expect('Trigger', 'fuel log: trip is not en route', 'INSERT INTO log(date_time, staffID) VALUES (NOW(), @d_done)', 'INSERT INTO fuelLog(logID,tripID,driverID,litres,costPerLitre,totalCost) VALUES (LAST_INSERT_ID(),@t_done,@d_done,10,5000,50000)', 'en route');
CALL t_expect('Trigger', 'fuel log: more litres than the tank holds', 'INSERT INTO log(date_time, staffID) VALUES (NOW(), @d_enroute)', 'INSERT INTO fuelLog(logID,tripID,driverID,litres,costPerLitre,totalCost) VALUES (LAST_INSERT_ID(),@t_enroute,@d_enroute,99999,5000,1)', 'fuel capacity');
CALL t_expect('Trigger', 'fuel log: logged by a different driver', 'INSERT INTO log(date_time, staffID) VALUES (NOW(), @d_other)', 'INSERT INTO fuelLog(logID,tripID,driverID,litres,costPerLitre,totalCost) VALUES (LAST_INSERT_ID(),@t_enroute,@d_other,5,5000,25000)', 'must match the trip driver');
CALL t_expect('Trigger', 'audit log: edit an entry', NULL, 'UPDATE audit_log SET tableName = ''x'' WHERE auditID = 1', 'cannot be updated');
CALL t_expect('Trigger', 'audit log: delete an entry', NULL, 'DELETE FROM audit_log WHERE auditID = 1', 'append-only');
CALL t_expect('Procedure rule', 'book: unknown customer', NULL, 'CALL sp_cust_book_trip(99999, NOW() + INTERVAL 1 DAY, ''Kampala,UG'', ''Jinja,UG'', 1000, 80, 2, @v_avail, @d_good)', 'Customer not found');
CALL t_expect('Procedure rule', 'book: unknown route', NULL, 'CALL sp_cust_book_trip(1, NOW() + INTERVAL 1 DAY, ''Kampala,UG'', ''Jinja,UG'', 1000, 80, 99999, @v_avail, @d_good)', 'Route not found');
CALL t_expect('Procedure rule', 'book: weight 0', NULL, 'CALL sp_cust_book_trip(1, NOW() + INTERVAL 1 DAY, ''Kampala,UG'', ''Jinja,UG'', 0, 80, 2, @v_avail, @d_good)', 'Weight must be positive');
CALL t_expect('Procedure rule', 'book: distance 0', NULL, 'CALL sp_cust_book_trip(1, NOW() + INTERVAL 1 DAY, ''Kampala,UG'', ''Jinja,UG'', 1000, 0, 2, @v_avail, @d_good)', 'Distance must be positive');
CALL t_expect('Procedure rule', 'book: pickup time in the past', NULL, 'CALL sp_cust_book_trip(1, NOW() - INTERVAL 1 HOUR, ''Kampala,UG'', ''Jinja,UG'', 1000, 80, 2, @v_avail, @d_good)', 'cannot be in the past');
CALL t_expect('Procedure rule', 'book: vehicle not available', NULL, 'CALL sp_cust_book_trip(1, NOW() + INTERVAL 1 DAY, ''Kampala,UG'', ''Jinja,UG'', 1000, 80, 2, 25, @d_good)', 'Vehicle is not available');
CALL t_expect('Procedure rule', 'book: load heavier than the vehicle can carry', NULL, 'CALL sp_cust_book_trip(1, NOW() + INTERVAL 1 DAY, ''Kampala,UG'', ''Jinja,UG'', 99999999, 80, 2, @v_avail, @d_good)', 'cannot carry the requested weight');
CALL t_expect('Procedure rule', 'book: driver with 4 violations', NULL, 'CALL sp_cust_book_trip(1, NOW() + INTERVAL 1 DAY, ''Kampala,UG'', ''Jinja,UG'', 1000, 80, 2, @v_avail, @d_viol)', 'not eligible');
CALL t_expect('Procedure rule', 'book: driver with an expired licence', NULL, 'CALL sp_cust_book_trip(1, NOW() + INTERVAL 1 DAY, ''Kampala,UG'', ''Jinja,UG'', 1000, 80, 2, @v_avail, @d_exp)', 'not eligible');
CALL t_expect('Procedure rule', 'customer: edit a completed trip', NULL, 'CALL sp_cust_edit_trip(@c_done, @t_done, NULL, NULL)', 'Completed trips cannot be edited');
CALL t_expect('Procedure rule', 'customer: edit someone else''s trip', NULL, 'CALL sp_cust_edit_trip(@c_other, @t_done, NULL, NULL)', 'does not belong');
CALL t_expect('Procedure rule', 'customer: cancel a completed trip', NULL, 'CALL sp_cust_cancel_trip(@c_done, @t_done)', 'cannot be cancelled');
CALL t_expect('Procedure rule', 'customer: pay a payment that is already completed', NULL, 'CALL sp_cust_make_payment(@p_done, 100)', 'already completed');
CALL t_expect('Procedure rule', 'customer: pay more than is owed', NULL, 'CALL sp_cust_make_payment(@p_pending, 999999999)', 'Overpayment');
CALL t_expect('Procedure rule', 'customer: pay 0', NULL, 'CALL sp_cust_make_payment(@p_pending, 0)', 'Amount must be positive');
CALL t_expect('Procedure rule', 'driver: start a trip that is not pending', NULL, 'CALL sp_drv_start_trip(@d_done, @t_done, NOW(), ''Kampala,UG'', 100)', 'cannot be started');
CALL t_expect('Procedure rule', 'driver: complete a trip that is not en route', NULL, 'CALL sp_drv_complete_trip(@d_pending, @t_pending, NOW(), ''Jinja,UG'', 999)', 'cannot be completed');
CALL t_expect('Procedure rule', 'driver: log fuel on a trip that is not en route', NULL, 'CALL sp_drv_log_fuel(@d_pending, @t_pending, 10, 5000)', 'en route trip');
CALL t_expect('Procedure rule', 'mechanic: service a vehicle that is on a trip', NULL, 'CALL sp_mech_start_maintenance(5, @v_inuse, ''test'', 100)', 'on a trip');
CALL t_expect('Procedure rule', 'mechanic: complete another mechanic''s job', NULL, 'CALL sp_mech_complete_maintenance(6, @mech_job, 0, CURDATE())', 'Not your maintenance job');
CALL t_expect('Procedure rule', 'finance: payment dated in the future', NULL, 'CALL sp_fin_record_payment(@t_done, 1000, ''cash'', CURDATE() + INTERVAL 1 DAY)', 'cannot be in the future');
CALL t_expect('Procedure rule', 'finance: payment of 0', NULL, 'CALL sp_fin_record_payment(@t_done, 0, ''cash'', CURDATE())', 'Amount must be positive');
CALL t_expect('Procedure rule', 'finance: edit a completed payment without a reason', NULL, 'CALL sp_fin_update_payment(@p_done, NULL, ''cash'', NULL, NULL)', 'Reason required');
CALL t_expect('Procedure rule', 'finance: revert a completed payment', NULL, 'CALL sp_fin_set_payment_status(@p_done, ''pending'')', 'cannot be reverted');
CALL t_expect('Procedure rule', 'finance: failed payment straight to completed', NULL, 'CALL sp_fin_set_payment_status(@p_failed, ''completed'')', 'only be retried as pending');
CALL t_expect('Procedure rule', 'finance: invalid payment status', NULL, 'CALL sp_fin_set_payment_status(@p_pending, ''bogus'')', 'Invalid status');
CALL t_expect('Procedure rule', 'finance: fine of 0', NULL, 'CALL sp_fin_add_fine(@t_done, 0, ''test'')', 'must be positive');
CALL t_expect('Procedure rule', 'HR: register driver with an email already in use', NULL, 'CALL sp_hr_register_driver(''A'',''B'',@email10,''256700999002'',''Kampala,UG'',''2024-01-01'',''1990-01-01'',''55555555'',''C'',''long'',''A'',CURDATE() + INTERVAL 1 YEAR)', 'already in use');
CALL t_expect('Procedure rule', 'HR: register vehicle with a plate already in use', NULL, 'CALL sp_hr_register_vehicle(@plate1,''T'',''M'',''ZZZZZZ9999999'',2020,''White'',''short distance'',''available'',1000,50)', 'already registered');
CALL t_expect('Procedure rule', 'HR: vehicle status set to in use by hand', NULL, 'CALL sp_hr_update_vehicle(1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,''in use'',NULL,NULL)', 'in use manually');
CALL t_expect('Procedure rule', 'HR: overlapping insurance policy', NULL, 'CALL sp_hr_add_insurance(1,''X'',''ABCDE1234'',CURDATE() - INTERVAL 10 DAY,CURDATE() + INTERVAL 10 DAY,1000)', 'Overlapping');
CALL t_expect('Procedure rule', 'HR: insurance ends before it starts', NULL, 'CALL sp_hr_add_insurance(1,''X'',''ABCDE1235'',CURDATE() + INTERVAL 10 DAY,CURDATE() + INTERVAL 5 DAY,1000)', 'End date must be after');
CALL t_expect('Procedure rule', 'HR: renew licence to a past date', NULL, 'CALL sp_hr_renew_license(10, CURDATE() - INTERVAL 1 DAY)', 'must be in the future');
CALL t_expect('Procedure rule', 'HR: violation for a driver that does not exist', NULL, 'CALL sp_hr_record_violation(99999, ''test'')', 'Driver not found');
CALL t_expect('Procedure rule', 'HR: register staff with an invalid role', NULL, 'CALL sp_hr_register_staff(''A'',''B'',''a.b@bfl.example'',''256700999004'',''Kampala,UG'',''2024-01-01'',''1990-01-01'',''janitor'',''Kampala'',300000)', 'Role must be');
CALL t_expect('Must succeed', 'valid staff member is accepted', NULL, 'INSERT INTO staff(firstName,lastName,email,phone,Staff_address,dateOfAppointment,DOB) VALUES (''Test'',''Person'',''test.person@bfl.example'',''256700999001'',''Kampala,UG'',''2024-01-01'',''1990-01-01'')', 'OK');
CALL t_expect('Must succeed', 'valid vehicle is accepted (plate lower-cased is fixed to upper case)', NULL, 'INSERT INTO vehicle(numberPlate,brand,model,VIN,year,color,type,status,maxWeight,fuelCapacity) VALUES (''uz888zz'',''Test'',''Model'',''GOODVN1234567'',2020,''White'',''short distance'',''available'',1000,50)', 'OK');
CALL t_expect('Must succeed', 'valid customer is accepted', NULL, 'INSERT INTO customer(name,location,phone,email,natureOfCompany) VALUES (''Test Ltd'',''Kampala,UG'',''256719999001'',''test@test.example'',''test'')', 'OK');
CALL t_expect('Must succeed', 'valid payment amount edit on a pending payment', NULL, 'UPDATE payment SET amount = amount WHERE paymentID = @p_pending', 'OK');

DROP PROCEDURE t_expect;

SELECT verdict, COUNT(*) AS tests FROM t_results GROUP BY verdict;
SELECT testNo, area, test, expected, actual FROM t_results WHERE verdict = 'FAIL' ORDER BY testNo;
SELECT testNo, area, test, expected, actual, verdict FROM t_results ORDER BY testNo;
