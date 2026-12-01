/* 07_drv22_run_trips.sql
   RUN AS: drv22 (Fred Tendo)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 49: Kampala,UG -> Jinja,UG (80 km, 18100 kg) on UC001KU
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(22, @t, TIMESTAMP(CURDATE() - INTERVAL 61 DAY, '10:00:00'), 'Kampala,UG', 179261);
CALL sp_drv_log_fuel(22, @t, 29, 4900);
CALL sp_drv_complete_trip(22, @t, TIMESTAMP(CURDATE() - INTERVAL 61 DAY, '10:00:00') + INTERVAL 159 MINUTE, 'Jinja,UG', 179347);

-- trip 99: Gulu,UG -> Kampala,UG (340 km, 13500 kg) on UC001KU
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(22, @t, TIMESTAMP(CURDATE() - INTERVAL 50 DAY, '07:10:00'), 'Gulu,UG', 179348);
CALL sp_drv_log_fuel(22, @t, 53, 4900);
CALL sp_drv_log_fuel(22, @t, 53, 5200);
CALL sp_drv_complete_trip(22, @t, TIMESTAMP(CURDATE() - INTERVAL 50 DAY, '07:10:00') + INTERVAL 471 MINUTE, 'Kampala,UG', 179690);

-- trip 35: Kampala,UG -> Mbarara,UG (270 km, 8750 kg) on UC001KU
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(22, @t, TIMESTAMP(CURDATE() - INTERVAL 41 DAY, '09:45:00'), 'Kampala,UG', 179695);
CALL sp_drv_log_fuel(22, @t, 43, 4700);
CALL sp_drv_log_fuel(22, @t, 43, 5300);
CALL sp_drv_complete_trip(22, @t, TIMESTAMP(CURDATE() - INTERVAL 41 DAY, '09:45:00') + INTERVAL 392 MINUTE, 'Mbarara,UG', 179964);

-- trip 113: Mbarara,UG -> Kampala,UG (270 km, 8350 kg) on UD133WA
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(22, @t, TIMESTAMP(CURDATE() - INTERVAL 23 DAY, '08:45:00'), 'Mbarara,UG', 50008);
CALL sp_drv_log_fuel(22, @t, 78, 5200);
CALL sp_drv_complete_trip(22, @t, TIMESTAMP(CURDATE() - INTERVAL 23 DAY, '08:45:00') + INTERVAL 413 MINUTE, 'Kampala,UG', 50276);

-- trip 114: Fort Portal,UG -> Kampala,UG (300 km, 3150 kg) on UD133WA
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(22, @t, TIMESTAMP(CURDATE() - INTERVAL 8 DAY, '07:10:00'), 'Fort Portal,UG', 50283);
CALL sp_drv_log_fuel(22, @t, 103, 5200);
CALL sp_drv_complete_trip(22, @t, TIMESTAMP(CURDATE() - INTERVAL 8 DAY, '07:10:00') + INTERVAL 453 MINUTE, 'Kampala,UG', 50587);

-- trip 19: Masaka,UG -> Kampala,UG (130 km, 10100 kg) on UD133WA
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(22, @t, NOW() - INTERVAL 1 HOUR, 'Masaka,UG', 50592);   -- still on the road
CALL sp_drv_log_fuel(22, @t, 20, 5200);

-- spotted a fault on the way back
CALL sp_drv_report_vehicle_issue(22, 21, 'Air conditioning not working');
