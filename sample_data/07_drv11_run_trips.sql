/* 07_drv11_run_trips.sql
   RUN AS: drv11 (Isaac Lubega)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 92: Mukono,UG -> Kampala,UG (22 km, 380 kg) on UE137HN
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(11, @t, TIMESTAMP(CURDATE() - INTERVAL 22 DAY, '09:45:00'), 'Mukono,UG', 27462);
CALL sp_drv_log_fuel(11, @t, 4, 4700);
CALL sp_drv_complete_trip(11, @t, TIMESTAMP(CURDATE() - INTERVAL 22 DAY, '09:45:00') + INTERVAL 130 MINUTE, 'Kampala,UG', 27491);

-- trip 93: Entebbe,UG -> Kampala,UG (40 km, 80 kg) on UE137HN
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(11, @t, TIMESTAMP(CURDATE() - INTERVAL 17 DAY, '09:15:00'), 'Entebbe,UG', 27502);
CALL sp_drv_log_fuel(11, @t, 4, 4700);
CALL sp_drv_complete_trip(11, @t, TIMESTAMP(CURDATE() - INTERVAL 17 DAY, '09:15:00') + INTERVAL 179 MINUTE, 'Kampala,UG', 27543);

-- trip 56: Kampala,UG -> Nakawa,UG (17 km, 180 kg) on UE137HN
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(11, @t, TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '05:30:00'), 'Kampala,UG', 27548);
CALL sp_drv_log_fuel(11, @t, 4, 4900);
CALL sp_drv_complete_trip(11, @t, TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '05:30:00') + INTERVAL 121 MINUTE, 'Nakawa,UG', 27572);

-- trip 37: Kololo,UG -> Kampala,UG (16 km, 80 kg) on UE137HN
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(11, @t, NOW() - INTERVAL 2 HOUR, 'Kololo,UG', 27580);   -- still on the road
CALL sp_drv_log_fuel(11, @t, 4, 4900);
