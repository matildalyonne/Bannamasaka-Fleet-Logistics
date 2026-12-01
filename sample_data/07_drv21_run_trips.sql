/* 07_drv21_run_trips.sql
   RUN AS: drv21 (Paul Ssemwogerere)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 98: Kampala,UG -> Fort Portal,UG (300 km, 5250 kg) on UF981DS
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(21, @t, TIMESTAMP(CURDATE() - INTERVAL 70 DAY, '14:40:00'), 'Kampala,UG', 114592);
CALL sp_drv_log_fuel(21, @t, 50, 5000);
CALL sp_drv_log_fuel(21, @t, 51, 4700);
CALL sp_drv_complete_trip(21, @t, TIMESTAMP(CURDATE() - INTERVAL 70 DAY, '14:40:00') + INTERVAL 455 MINUTE, 'Fort Portal,UG', 114895);

-- trip 87: Kampala,UG -> Fort Portal,UG (300 km, 6900 kg) on UF981DS
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(21, @t, TIMESTAMP(CURDATE() - INTERVAL 52 DAY, '06:10:00'), 'Kampala,UG', 114907);
CALL sp_drv_log_fuel(21, @t, 109, 4700);
CALL sp_drv_complete_trip(21, @t, TIMESTAMP(CURDATE() - INTERVAL 52 DAY, '06:10:00') + INTERVAL 444 MINUTE, 'Fort Portal,UG', 115210);

-- trip 48: Masaka,UG -> Kampala,UG (130 km, 5250 kg) on UF981DS
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(21, @t, TIMESTAMP(CURDATE() - INTERVAL 42 DAY, '07:45:00'), 'Masaka,UG', 115213);
CALL sp_drv_log_fuel(21, @t, 22, 4700);
CALL sp_drv_log_fuel(21, @t, 22, 4800);
CALL sp_drv_complete_trip(21, @t, TIMESTAMP(CURDATE() - INTERVAL 42 DAY, '07:45:00') + INTERVAL 251 MINUTE, 'Kampala,UG', 115348);

-- trip 24: Kampala,UG -> Jinja,UG (80 km, 11400 kg) on UF981DS
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(21, @t, TIMESTAMP(CURDATE() - INTERVAL 25 DAY, '05:30:00'), 'Kampala,UG', 115360);
CALL sp_drv_log_fuel(21, @t, 23, 5200);
CALL sp_drv_complete_trip(21, @t, TIMESTAMP(CURDATE() - INTERVAL 25 DAY, '05:30:00') + INTERVAL 197 MINUTE, 'Jinja,UG', 115443);

-- trip 40: Masaka,UG -> Kampala,UG (130 km, 10700 kg) on UF981DS
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(21, @t, TIMESTAMP(CURDATE() - INTERVAL 19 DAY, '13:30:00'), 'Masaka,UG', 115452);
CALL sp_drv_log_fuel(21, @t, 41, 5300);
CALL sp_drv_complete_trip(21, @t, TIMESTAMP(CURDATE() - INTERVAL 19 DAY, '13:30:00') + INTERVAL 261 MINUTE, 'Kampala,UG', 115588);

-- trip 41: Kampala,UG -> Mbale,UG (230 km, 11950 kg) on UF981DS
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(21, @t, TIMESTAMP(CURDATE() - INTERVAL 14 DAY, '14:15:00'), 'Kampala,UG', 115590);
CALL sp_drv_log_fuel(21, @t, 74, 4800);
CALL sp_drv_complete_trip(21, @t, TIMESTAMP(CURDATE() - INTERVAL 14 DAY, '14:15:00') + INTERVAL 377 MINUTE, 'Mbale,UG', 115819);

-- trip 64: Kampala,UG -> Fort Portal,UG (300 km, 3350 kg) on UF981DS
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(21, @t, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '08:45:00'), 'Kampala,UG', 115821);
CALL sp_drv_log_fuel(21, @t, 95, 4800);
CALL sp_drv_complete_trip(21, @t, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '08:45:00') + INTERVAL 446 MINUTE, 'Fort Portal,UG', 116125);

-- spotted a fault on the way back
CALL sp_drv_report_vehicle_issue(21, 12, 'Engine warning light on');
