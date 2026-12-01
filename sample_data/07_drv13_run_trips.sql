/* 07_drv13_run_trips.sql
   RUN AS: drv13 (Patrick Kiggundu)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 108: Kampala,UG -> Masaka,UG (130 km, 900 kg) on UF326BC
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(13, @t, TIMESTAMP(CURDATE() - INTERVAL 56 DAY, '05:15:00'), 'Kampala,UG', 145015);
CALL sp_drv_log_fuel(13, @t, 21, 5000);
CALL sp_drv_complete_trip(13, @t, TIMESTAMP(CURDATE() - INTERVAL 56 DAY, '05:15:00') + INTERVAL 274 MINUTE, 'Masaka,UG', 145143);

-- trip 72: Kampala,UG -> Masaka,UG (130 km, 1350 kg) on UF326BC
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(13, @t, TIMESTAMP(CURDATE() - INTERVAL 54 DAY, '06:00:00'), 'Kampala,UG', 145144);
CALL sp_drv_log_fuel(13, @t, 20, 4700);
CALL sp_drv_complete_trip(13, @t, TIMESTAMP(CURDATE() - INTERVAL 54 DAY, '06:00:00') + INTERVAL 280 MINUTE, 'Masaka,UG', 145276);

-- trip 3: Entebbe,UG -> Kampala,UG (40 km, 1350 kg) on UF326BC
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(13, @t, TIMESTAMP(CURDATE() - INTERVAL 49 DAY, '14:20:00'), 'Entebbe,UG', 145284);
CALL sp_drv_log_fuel(13, @t, 6, 5300);
CALL sp_drv_complete_trip(13, @t, TIMESTAMP(CURDATE() - INTERVAL 49 DAY, '14:20:00') + INTERVAL 145 MINUTE, 'Kampala,UG', 145322);

-- trip 31: Kampala,UG -> Mukono,UG (22 km, 750 kg) on UF326BC
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(13, @t, TIMESTAMP(CURDATE() - INTERVAL 38 DAY, '08:15:00'), 'Kampala,UG', 145331);
CALL sp_drv_log_fuel(13, @t, 4, 4900);
CALL sp_drv_complete_trip(13, @t, TIMESTAMP(CURDATE() - INTERVAL 38 DAY, '08:15:00') + INTERVAL 136 MINUTE, 'Mukono,UG', 145360);

-- trip 109: Kampala,UG -> Entebbe,UG (40 km, 1300 kg) on UF326BC
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(13, @t, TIMESTAMP(CURDATE() - INTERVAL 33 DAY, '12:10:00'), 'Kampala,UG', 145360);
CALL sp_drv_log_fuel(13, @t, 7, 5100);
CALL sp_drv_complete_trip(13, @t, TIMESTAMP(CURDATE() - INTERVAL 33 DAY, '12:10:00') + INTERVAL 122 MINUTE, 'Entebbe,UG', 145400);

-- trip 94: Entebbe,UG -> Kampala,UG (40 km, 800 kg) on UF326BC
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(13, @t, TIMESTAMP(CURDATE() - INTERVAL 25 DAY, '08:00:00'), 'Entebbe,UG', 145407);
CALL sp_drv_log_fuel(13, @t, 6, 4700);
CALL sp_drv_complete_trip(13, @t, TIMESTAMP(CURDATE() - INTERVAL 25 DAY, '08:00:00') + INTERVAL 123 MINUTE, 'Kampala,UG', 145451);

-- trip 81: Kampala,UG -> Entebbe,UG (40 km, 400 kg) on UF326BC
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(13, @t, TIMESTAMP(CURDATE() - INTERVAL 8 DAY, '05:45:00'), 'Kampala,UG', 145461);
CALL sp_drv_log_fuel(13, @t, 6, 5100);
CALL sp_drv_complete_trip(13, @t, TIMESTAMP(CURDATE() - INTERVAL 8 DAY, '05:45:00') + INTERVAL 152 MINUTE, 'Entebbe,UG', 145508);

-- spotted a fault on the way back
CALL sp_drv_report_vehicle_issue(13, 4, 'Brakes feel spongy');
