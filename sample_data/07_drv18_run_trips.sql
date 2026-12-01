/* 07_drv18_run_trips.sql
   RUN AS: drv18 (Kenneth Ouma)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 61: Mbale,UG -> Kampala,UG (230 km, 5100 kg) on UB588KH
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(18, @t, TIMESTAMP(CURDATE() - INTERVAL 40 DAY, '10:10:00'), 'Mbale,UG', 146021);
CALL sp_drv_log_fuel(18, @t, 39, 5000);
CALL sp_drv_complete_trip(18, @t, TIMESTAMP(CURDATE() - INTERVAL 40 DAY, '10:10:00') + INTERVAL 419 MINUTE, 'Kampala,UG', 146252);

-- trip 8: Mbale,UG -> Kampala,UG (230 km, 4650 kg) on UB588KH
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(18, @t, TIMESTAMP(CURDATE() - INTERVAL 24 DAY, '05:40:00'), 'Mbale,UG', 146252);
CALL sp_drv_log_fuel(18, @t, 39, 5100);
CALL sp_drv_complete_trip(18, @t, TIMESTAMP(CURDATE() - INTERVAL 24 DAY, '05:40:00') + INTERVAL 421 MINUTE, 'Kampala,UG', 146487);

-- trip 46: Mbale,UG -> Kampala,UG (230 km, 1100 kg) on UB588KH
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(18, @t, TIMESTAMP(CURDATE() - INTERVAL 7 DAY, '06:15:00'), 'Mbale,UG', 146493);
CALL sp_drv_log_fuel(18, @t, 19, 5100);
CALL sp_drv_log_fuel(18, @t, 20, 5100);
CALL sp_drv_complete_trip(18, @t, TIMESTAMP(CURDATE() - INTERVAL 7 DAY, '06:15:00') + INTERVAL 422 MINUTE, 'Kampala,UG', 146729);

-- spotted a fault on the way back
CALL sp_drv_report_vehicle_issue(18, 9, 'Oil leak under the engine');
