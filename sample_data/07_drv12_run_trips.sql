/* 07_drv12_run_trips.sql
   RUN AS: drv12 (Daniel Tumusiime)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 38: Kampala,UG -> Kololo,UG (17 km, 80 kg) on UF741ES
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(12, @t, TIMESTAMP(CURDATE() - INTERVAL 69 DAY, '13:15:00'), 'Kampala,UG', 24948);
CALL sp_drv_log_fuel(12, @t, 4, 5000);
CALL sp_drv_complete_trip(12, @t, TIMESTAMP(CURDATE() - INTERVAL 69 DAY, '13:15:00') + INTERVAL 118 MINUTE, 'Kololo,UG', 24970);

-- trip 57: Kampala,UG -> Makindye,UG (14 km, 680 kg) on UF741ES
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(12, @t, TIMESTAMP(CURDATE() - INTERVAL 57 DAY, '09:00:00'), 'Kampala,UG', 24974);
CALL sp_drv_log_fuel(12, @t, 4, 4700);
CALL sp_drv_complete_trip(12, @t, TIMESTAMP(CURDATE() - INTERVAL 57 DAY, '09:00:00') + INTERVAL 108 MINUTE, 'Makindye,UG', 24992);

-- trip 30: Industrial Area,UG -> Kampala,UG (14 km, 430 kg) on UF741ES
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(12, @t, TIMESTAMP(CURDATE() - INTERVAL 53 DAY, '12:45:00'), 'Industrial Area,UG', 25002);
CALL sp_drv_log_fuel(12, @t, 4, 4800);
CALL sp_drv_complete_trip(12, @t, TIMESTAMP(CURDATE() - INTERVAL 53 DAY, '12:45:00') + INTERVAL 101 MINUTE, 'Kampala,UG', 25024);

-- trip 106: Mukono,UG -> Kampala,UG (22 km, 480 kg) on UF741ES
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(12, @t, TIMESTAMP(CURDATE() - INTERVAL 43 DAY, '10:30:00'), 'Mukono,UG', 25024);
CALL sp_drv_log_fuel(12, @t, 4, 4700);
CALL sp_drv_complete_trip(12, @t, TIMESTAMP(CURDATE() - INTERVAL 43 DAY, '10:30:00') + INTERVAL 131 MINUTE, 'Kampala,UG', 25044);

-- trip 70: Kampala,UG -> Entebbe,UG (40 km, 430 kg) on UF741ES
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(12, @t, TIMESTAMP(CURDATE() - INTERVAL 28 DAY, '06:40:00'), 'Kampala,UG', 25044);
CALL sp_drv_log_fuel(12, @t, 4, 5000);
CALL sp_drv_complete_trip(12, @t, TIMESTAMP(CURDATE() - INTERVAL 28 DAY, '06:40:00') + INTERVAL 160 MINUTE, 'Entebbe,UG', 25085);

-- trip 2: Kampala,UG -> Kololo,UG (11 km, 680 kg) on UF741ES
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(12, @t, TIMESTAMP(CURDATE() - INTERVAL 20 DAY, '12:40:00'), 'Kampala,UG', 25092);
CALL sp_drv_log_fuel(12, @t, 4, 4700);
CALL sp_drv_complete_trip(12, @t, TIMESTAMP(CURDATE() - INTERVAL 20 DAY, '12:40:00') + INTERVAL 86 MINUTE, 'Kololo,UG', 25102);

-- trip 58: Nakawa,UG -> Kampala,UG (12 km, 230 kg) on UF741ES
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(12, @t, TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '11:15:00'), 'Nakawa,UG', 25102);
CALL sp_drv_log_fuel(12, @t, 4, 4900);
CALL sp_drv_complete_trip(12, @t, TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '11:15:00') + INTERVAL 124 MINUTE, 'Kampala,UG', 25112);

-- trip 20: Nakawa,UG -> Kampala,UG (24 km, 230 kg) on UF741ES
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(12, @t, NOW() - INTERVAL 3 HOUR, 'Nakawa,UG', 25119);   -- still on the road
CALL sp_drv_log_fuel(12, @t, 4, 4700);

-- spotted a fault on the way back
CALL sp_drv_report_vehicle_issue(12, 3, 'Brakes feel spongy');
