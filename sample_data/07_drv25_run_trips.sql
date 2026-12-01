/* 07_drv25_run_trips.sql
   RUN AS: drv25 (Joel Kyomuhendo)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 52: Mbarara,UG -> Kampala,UG (270 km, 20300 kg) on UH282NR
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(25, @t, TIMESTAMP(CURDATE() - INTERVAL 68 DAY, '12:20:00'), 'Mbarara,UG', 212697);
CALL sp_drv_log_fuel(25, @t, 97, 5200);
CALL sp_drv_complete_trip(25, @t, TIMESTAMP(CURDATE() - INTERVAL 68 DAY, '12:20:00') + INTERVAL 424 MINUTE, 'Kampala,UG', 212966);

-- trip 104: Kampala,UG -> Gulu,UG (340 km, 20700 kg) on UH282NR
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(25, @t, TIMESTAMP(CURDATE() - INTERVAL 53 DAY, '09:30:00'), 'Kampala,UG', 212971);
CALL sp_drv_log_fuel(25, @t, 104, 4800);
CALL sp_drv_complete_trip(25, @t, TIMESTAMP(CURDATE() - INTERVAL 53 DAY, '09:30:00') + INTERVAL 489 MINUTE, 'Gulu,UG', 213310);

-- trip 76: Kampala,UG -> Arua,UG (480 km, 25000 kg) on UH282NR
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(25, @t, TIMESTAMP(CURDATE() - INTERVAL 44 DAY, '12:00:00'), 'Kampala,UG', 213313);
CALL sp_drv_log_fuel(25, @t, 166, 4800);
CALL sp_drv_complete_trip(25, @t, TIMESTAMP(CURDATE() - INTERVAL 44 DAY, '12:00:00') + INTERVAL 641 MINUTE, 'Arua,UG', 213798);

-- trip 105: Arua,UG -> Kampala,UG (480 km, 7600 kg) on UH282NR
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(25, @t, TIMESTAMP(CURDATE() - INTERVAL 27 DAY, '10:10:00'), 'Arua,UG', 213808);
CALL sp_drv_log_fuel(25, @t, 172, 5100);
CALL sp_drv_complete_trip(25, @t, TIMESTAMP(CURDATE() - INTERVAL 27 DAY, '10:10:00') + INTERVAL 654 MINUTE, 'Kampala,UG', 214295);

-- trip 77: Kampala,UG -> Fort Portal,UG (300 km, 23450 kg) on UH282NR
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(25, @t, TIMESTAMP(CURDATE() - INTERVAL 14 DAY, '14:20:00'), 'Kampala,UG', 214305);
CALL sp_drv_log_fuel(25, @t, 89, 5000);
CALL sp_drv_complete_trip(25, @t, TIMESTAMP(CURDATE() - INTERVAL 14 DAY, '14:20:00') + INTERVAL 429 MINUTE, 'Fort Portal,UG', 214609);

-- trip 44: Kampala,UG -> Jinja,UG (80 km, 15800 kg) on UH282NR
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(25, @t, TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '08:45:00'), 'Kampala,UG', 214615);
CALL sp_drv_log_fuel(25, @t, 25, 4900);
CALL sp_drv_complete_trip(25, @t, TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '08:45:00') + INTERVAL 160 MINUTE, 'Jinja,UG', 214695);

-- trip 27: Masaka,UG -> Kampala,UG (130 km, 25050 kg) on UH282NR
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(25, @t, NOW() - INTERVAL 2 HOUR, 'Masaka,UG', 214704);   -- still on the road
CALL sp_drv_log_fuel(25, @t, 20, 5100);
