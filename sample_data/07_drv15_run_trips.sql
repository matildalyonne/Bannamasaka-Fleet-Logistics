/* 07_drv15_run_trips.sql
   RUN AS: drv15 (Denis Ssekandi)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 95: Kampala,UG -> Jinja,UG (80 km, 3750 kg) on UF971UG
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(15, @t, TIMESTAMP(CURDATE() - INTERVAL 49 DAY, '12:45:00'), 'Kampala,UG', 61755);
CALL sp_drv_log_fuel(15, @t, 14, 4700);
CALL sp_drv_complete_trip(15, @t, TIMESTAMP(CURDATE() - INTERVAL 49 DAY, '12:45:00') + INTERVAL 207 MINUTE, 'Jinja,UG', 61835);

-- trip 73: Kampala,UG -> Mbale,UG (230 km, 4150 kg) on UF971UG
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(15, @t, TIMESTAMP(CURDATE() - INTERVAL 35 DAY, '12:10:00'), 'Kampala,UG', 61843);
CALL sp_drv_log_fuel(15, @t, 42, 4800);
CALL sp_drv_complete_trip(15, @t, TIMESTAMP(CURDATE() - INTERVAL 35 DAY, '12:10:00') + INTERVAL 398 MINUTE, 'Mbale,UG', 62071);

-- trip 83: Kampala,UG -> Jinja,UG (80 km, 4550 kg) on UF971UG
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(15, @t, TIMESTAMP(CURDATE() - INTERVAL 26 DAY, '10:30:00'), 'Kampala,UG', 62072);
CALL sp_drv_log_fuel(15, @t, 12, 5300);
CALL sp_drv_complete_trip(15, @t, TIMESTAMP(CURDATE() - INTERVAL 26 DAY, '10:30:00') + INTERVAL 174 MINUTE, 'Jinja,UG', 62154);

-- trip 14: Mbale,UG -> Kampala,UG (230 km, 3450 kg) on UF971UG
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(15, @t, TIMESTAMP(CURDATE() - INTERVAL 8 DAY, '14:15:00'), 'Mbale,UG', 62162);
CALL sp_drv_log_fuel(15, @t, 41, 5100);
CALL sp_drv_complete_trip(15, @t, TIMESTAMP(CURDATE() - INTERVAL 8 DAY, '14:15:00') + INTERVAL 389 MINUTE, 'Kampala,UG', 62399);

-- trip 96: Kampala,UG -> Mbale,UG (230 km, 3900 kg) on UF971UG
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(15, @t, TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '12:20:00'), 'Kampala,UG', 62405);
CALL sp_drv_log_fuel(15, @t, 37, 4800);
CALL sp_drv_complete_trip(15, @t, TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '12:20:00') + INTERVAL 411 MINUTE, 'Mbale,UG', 62643);

-- trip 33: Mbarara,UG -> Kampala,UG (270 km, 1250 kg) on UF971UG
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(15, @t, NOW() - INTERVAL 2 HOUR, 'Mbarara,UG', 62654);   -- still on the road
CALL sp_drv_log_fuel(15, @t, 21, 5300);

-- spotted a fault on the way back
CALL sp_drv_report_vehicle_issue(15, 6, 'Air conditioning not working');
