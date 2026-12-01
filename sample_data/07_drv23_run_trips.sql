/* 07_drv23_run_trips.sql
   RUN AS: drv23 (Henry Lutaaya)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 26: Kampala,UG -> Mbale,UG (230 km, 19850 kg) on UE568EA
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(23, @t, TIMESTAMP(CURDATE() - INTERVAL 60 DAY, '08:30:00'), 'Kampala,UG', 150065);
CALL sp_drv_log_fuel(23, @t, 79, 5200);
CALL sp_drv_complete_trip(23, @t, TIMESTAMP(CURDATE() - INTERVAL 60 DAY, '08:30:00') + INTERVAL 354 MINUTE, 'Mbale,UG', 150300);

-- trip 42: Kampala,UG -> Gulu,UG (340 km, 14900 kg) on UE568EA
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(23, @t, TIMESTAMP(CURDATE() - INTERVAL 42 DAY, '10:20:00'), 'Kampala,UG', 150309);
CALL sp_drv_log_fuel(23, @t, 104, 4800);
CALL sp_drv_complete_trip(23, @t, TIMESTAMP(CURDATE() - INTERVAL 42 DAY, '10:20:00') + INTERVAL 474 MINUTE, 'Gulu,UG', 150654);

-- trip 50: Jinja,UG -> Kampala,UG (80 km, 4600 kg) on UE568EA
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(23, @t, TIMESTAMP(CURDATE() - INTERVAL 37 DAY, '11:00:00'), 'Jinja,UG', 150654);
CALL sp_drv_log_fuel(23, @t, 24, 4800);
CALL sp_drv_complete_trip(23, @t, TIMESTAMP(CURDATE() - INTERVAL 37 DAY, '11:00:00') + INTERVAL 168 MINUTE, 'Kampala,UG', 150739);

-- trip 75: Arua,UG -> Kampala,UG (480 km, 5250 kg) on UF552NW
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(23, @t, TIMESTAMP(CURDATE() - INTERVAL 20 DAY, '10:30:00'), 'Arua,UG', 164648);
CALL sp_drv_log_fuel(23, @t, 161, 4800);
CALL sp_drv_complete_trip(23, @t, TIMESTAMP(CURDATE() - INTERVAL 20 DAY, '10:30:00') + INTERVAL 639 MINUTE, 'Kampala,UG', 165129);

-- trip 43: Kampala,UG -> Fort Portal,UG (300 km, 10600 kg) on UF552NW
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(23, @t, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '05:45:00'), 'Kampala,UG', 165140);
CALL sp_drv_log_fuel(23, @t, 101, 5300);
CALL sp_drv_complete_trip(23, @t, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '05:45:00') + INTERVAL 453 MINUTE, 'Fort Portal,UG', 165442);

-- spotted a fault on the way back
CALL sp_drv_report_vehicle_issue(23, 22, 'Clutch slipping on hills');
