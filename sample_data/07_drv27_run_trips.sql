/* 07_drv27_run_trips.sql
   RUN AS: drv27 (Richard Ayebare)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 53: Jinja,UG -> Kampala,UG (80 km, 4550 kg) on UB975UR
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(27, @t, TIMESTAMP(CURDATE() - INTERVAL 14 DAY, '13:00:00'), 'Jinja,UG', 94570);
CALL sp_drv_log_fuel(27, @t, 25, 4700);
CALL sp_drv_complete_trip(27, @t, TIMESTAMP(CURDATE() - INTERVAL 14 DAY, '13:00:00') + INTERVAL 191 MINUTE, 'Kampala,UG', 94652);

-- trip 54: Kampala,UG -> Masaka,UG (130 km, 11750 kg) on UB975UR
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(27, @t, TIMESTAMP(CURDATE() - INTERVAL 8 DAY, '06:30:00'), 'Kampala,UG', 94655);
CALL sp_drv_log_fuel(27, @t, 45, 5300);
CALL sp_drv_complete_trip(27, @t, TIMESTAMP(CURDATE() - INTERVAL 8 DAY, '06:30:00') + INTERVAL 229 MINUTE, 'Masaka,UG', 94787);

-- trip 79: Kampala,UG -> Masaka,UG (130 km, 3300 kg) on UB975UR
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(27, @t, TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '07:30:00'), 'Kampala,UG', 94790);
CALL sp_drv_log_fuel(27, @t, 37, 5000);
CALL sp_drv_complete_trip(27, @t, TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '07:30:00') + INTERVAL 259 MINUTE, 'Masaka,UG', 94924);
