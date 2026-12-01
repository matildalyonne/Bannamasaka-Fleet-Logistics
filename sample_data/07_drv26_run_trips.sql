/* 07_drv26_run_trips.sql
   RUN AS: drv26 (Martin Ssebunya)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 28: Kampala,UG -> Gulu,UG (340 km, 15100 kg) on UD323YR
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(26, @t, TIMESTAMP(CURDATE() - INTERVAL 47 DAY, '10:00:00'), 'Kampala,UG', 100795);
CALL sp_drv_log_fuel(26, @t, 99, 5000);
CALL sp_drv_complete_trip(26, @t, TIMESTAMP(CURDATE() - INTERVAL 47 DAY, '10:00:00') + INTERVAL 495 MINUTE, 'Gulu,UG', 101138);

-- trip 10: Kampala,UG -> Gulu,UG (340 km, 20000 kg) on UD323YR
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(26, @t, TIMESTAMP(CURDATE() - INTERVAL 43 DAY, '12:40:00'), 'Kampala,UG', 101142);
CALL sp_drv_log_fuel(26, @t, 123, 5000);
CALL sp_drv_complete_trip(26, @t, TIMESTAMP(CURDATE() - INTERVAL 43 DAY, '12:40:00') + INTERVAL 482 MINUTE, 'Gulu,UG', 101487);

-- trip 115: Arua,UG -> Kampala,UG (480 km, 8150 kg) on UD323YR
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(26, @t, TIMESTAMP(CURDATE() - INTERVAL 36 DAY, '07:45:00'), 'Arua,UG', 101498);
CALL sp_drv_log_fuel(26, @t, 153, 5000);
CALL sp_drv_complete_trip(26, @t, TIMESTAMP(CURDATE() - INTERVAL 36 DAY, '07:45:00') + INTERVAL 680 MINUTE, 'Kampala,UG', 101985);

-- trip 45: Kampala,UG -> Fort Portal,UG (300 km, 17250 kg) on UD323YR
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(26, @t, TIMESTAMP(CURDATE() - INTERVAL 23 DAY, '14:15:00'), 'Kampala,UG', 101994);
CALL sp_drv_log_fuel(26, @t, 53, 5300);
CALL sp_drv_log_fuel(26, @t, 53, 5100);
CALL sp_drv_complete_trip(26, @t, TIMESTAMP(CURDATE() - INTERVAL 23 DAY, '14:15:00') + INTERVAL 426 MINUTE, 'Fort Portal,UG', 102299);

-- trip 116: Mbarara,UG -> Kampala,UG (270 km, 24550 kg) on UD323YR
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(26, @t, TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '06:10:00'), 'Mbarara,UG', 102304);
CALL sp_drv_log_fuel(26, @t, 95, 5100);
CALL sp_drv_complete_trip(26, @t, TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '06:10:00') + INTERVAL 415 MINUTE, 'Kampala,UG', 102582);
