/* 07_drv17_run_trips.sql
   RUN AS: drv17 (Francis Ochieng)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 39: Jinja,UG -> Kampala,UG (80 km, 3150 kg) on UC897LF
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(17, @t, TIMESTAMP(CURDATE() - INTERVAL 40 DAY, '06:00:00'), 'Jinja,UG', 49260);
CALL sp_drv_log_fuel(17, @t, 12, 5000);
CALL sp_drv_complete_trip(17, @t, TIMESTAMP(CURDATE() - INTERVAL 40 DAY, '06:00:00') + INTERVAL 202 MINUTE, 'Kampala,UG', 49342);

-- trip 7: Kampala,UG -> Mbarara,UG (270 km, 3650 kg) on UC897LF
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(17, @t, TIMESTAMP(CURDATE() - INTERVAL 29 DAY, '06:30:00'), 'Kampala,UG', 49352);
CALL sp_drv_log_fuel(17, @t, 41, 5000);
CALL sp_drv_complete_trip(17, @t, TIMESTAMP(CURDATE() - INTERVAL 29 DAY, '06:30:00') + INTERVAL 473 MINUTE, 'Mbarara,UG', 49627);

-- trip 23: Mbale,UG -> Kampala,UG (230 km, 2550 kg) on UC897LF
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(17, @t, TIMESTAMP(CURDATE() - INTERVAL 20 DAY, '12:45:00'), 'Mbale,UG', 49632);
CALL sp_drv_log_fuel(17, @t, 20, 5100);
CALL sp_drv_log_fuel(17, @t, 20, 5200);
CALL sp_drv_complete_trip(17, @t, TIMESTAMP(CURDATE() - INTERVAL 20 DAY, '12:45:00') + INTERVAL 408 MINUTE, 'Kampala,UG', 49862);

-- trip 97: Mbarara,UG -> Kampala,UG (270 km, 5050 kg) on UC897LF
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(17, @t, TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '07:30:00'), 'Mbarara,UG', 49867);
CALL sp_drv_log_fuel(17, @t, 47, 5100);
CALL sp_drv_complete_trip(17, @t, TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '07:30:00') + INTERVAL 454 MINUTE, 'Kampala,UG', 50139);
