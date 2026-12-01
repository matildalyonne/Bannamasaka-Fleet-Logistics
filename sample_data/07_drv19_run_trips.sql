/* 07_drv19_run_trips.sql
   RUN AS: drv19 (Simon Atim)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 16: Kampala,UG -> Mbale,UG (230 km, 1800 kg) on UG263PJ
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(19, @t, TIMESTAMP(CURDATE() - INTERVAL 16 DAY, '12:20:00'), 'Kampala,UG', 212720);
CALL sp_drv_log_fuel(19, @t, 35, 5000);
CALL sp_drv_complete_trip(19, @t, TIMESTAMP(CURDATE() - INTERVAL 16 DAY, '12:20:00') + INTERVAL 424 MINUTE, 'Mbale,UG', 212955);

-- trip 74: Jinja,UG -> Kampala,UG (80 km, 3150 kg) on UG263PJ
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(19, @t, TIMESTAMP(CURDATE() - INTERVAL 9 DAY, '10:45:00'), 'Jinja,UG', 212962);
CALL sp_drv_log_fuel(19, @t, 13, 5200);
CALL sp_drv_complete_trip(19, @t, TIMESTAMP(CURDATE() - INTERVAL 9 DAY, '10:45:00') + INTERVAL 181 MINUTE, 'Kampala,UG', 213044);

-- trip 62: Kampala,UG -> Mbale,UG (230 km, 1150 kg) on UG263PJ
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(19, @t, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '14:40:00'), 'Kampala,UG', 213055);
CALL sp_drv_log_fuel(19, @t, 39, 5100);
CALL sp_drv_complete_trip(19, @t, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '14:40:00') + INTERVAL 419 MINUTE, 'Mbale,UG', 213286);

-- trip 9: Mbarara,UG -> Kampala,UG (270 km, 2000 kg) on UG263PJ
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(19, @t, NOW() - INTERVAL 3 HOUR, 'Mbarara,UG', 213298);   -- still on the road
CALL sp_drv_log_fuel(19, @t, 21, 5200);
