/* 07_drv24_run_trips.sql
   RUN AS: drv24 (Andrew Birungi)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 65: Arua,UG -> Kampala,UG (480 km, 17850 kg) on UA547EE
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(24, @t, TIMESTAMP(CURDATE() - INTERVAL 34 DAY, '13:20:00'), 'Arua,UG', 111858);
CALL sp_drv_log_fuel(24, @t, 146, 5300);
CALL sp_drv_complete_trip(24, @t, TIMESTAMP(CURDATE() - INTERVAL 34 DAY, '13:20:00') + INTERVAL 646 MINUTE, 'Kampala,UG', 112341);

-- trip 88: Kampala,UG -> Mbarara,UG (270 km, 8150 kg) on UA547EE
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(24, @t, TIMESTAMP(CURDATE() - INTERVAL 29 DAY, '06:40:00'), 'Kampala,UG', 112341);
CALL sp_drv_log_fuel(24, @t, 87, 5300);
CALL sp_drv_complete_trip(24, @t, TIMESTAMP(CURDATE() - INTERVAL 29 DAY, '06:40:00') + INTERVAL 416 MINUTE, 'Mbarara,UG', 112615);

-- trip 66: Kampala,UG -> Masaka,UG (130 km, 12050 kg) on UE294LH
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(24, @t, TIMESTAMP(CURDATE() - INTERVAL 13 DAY, '12:30:00'), 'Kampala,UG', 34669);
CALL sp_drv_log_fuel(24, @t, 20, 5300);
CALL sp_drv_log_fuel(24, @t, 20, 4700);
CALL sp_drv_complete_trip(24, @t, TIMESTAMP(CURDATE() - INTERVAL 13 DAY, '12:30:00') + INTERVAL 239 MINUTE, 'Masaka,UG', 34807);

-- trip 103: Jinja,UG -> Kampala,UG (80 km, 3800 kg) on UE294LH
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(24, @t, TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '11:00:00'), 'Jinja,UG', 34807);
CALL sp_drv_log_fuel(24, @t, 28, 4800);
CALL sp_drv_complete_trip(24, @t, TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '11:00:00') + INTERVAL 171 MINUTE, 'Kampala,UG', 34891);

-- spotted a fault on the way back
CALL sp_drv_report_vehicle_issue(24, 23, 'Brakes feel spongy');
