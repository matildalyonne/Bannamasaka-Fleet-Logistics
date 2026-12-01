/* 07_drv14_run_trips.sql
   RUN AS: drv14 (Geoffrey Byaruhanga)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 59: Kampala,UG -> Jinja,UG (80 km, 1550 kg) on UD009ZU
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(14, @t, TIMESTAMP(CURDATE() - INTERVAL 76 DAY, '09:30:00'), 'Kampala,UG', 169810);
CALL sp_drv_log_fuel(14, @t, 13, 5000);
CALL sp_drv_complete_trip(14, @t, TIMESTAMP(CURDATE() - INTERVAL 76 DAY, '09:30:00') + INTERVAL 206 MINUTE, 'Jinja,UG', 169898);

-- trip 12: Mukono,UG -> Kampala,UG (22 km, 650 kg) on UD009ZU
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(14, @t, TIMESTAMP(CURDATE() - INTERVAL 68 DAY, '11:10:00'), 'Mukono,UG', 169909);
CALL sp_drv_log_fuel(14, @t, 4, 5300);
CALL sp_drv_complete_trip(14, @t, TIMESTAMP(CURDATE() - INTERVAL 68 DAY, '11:10:00') + INTERVAL 111 MINUTE, 'Kampala,UG', 169938);

-- trip 111: Kampala,UG -> Jinja,UG (80 km, 800 kg) on UD009ZU
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(14, @t, TIMESTAMP(CURDATE() - INTERVAL 58 DAY, '07:10:00'), 'Kampala,UG', 169948);
CALL sp_drv_log_fuel(14, @t, 13, 5300);
CALL sp_drv_complete_trip(14, @t, TIMESTAMP(CURDATE() - INTERVAL 58 DAY, '07:10:00') + INTERVAL 180 MINUTE, 'Jinja,UG', 170027);

-- trip 13: Entebbe,UG -> Kampala,UG (40 km, 1800 kg) on UD009ZU
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(14, @t, TIMESTAMP(CURDATE() - INTERVAL 45 DAY, '08:40:00'), 'Entebbe,UG', 170039);
CALL sp_drv_log_fuel(14, @t, 6, 4900);
CALL sp_drv_complete_trip(14, @t, TIMESTAMP(CURDATE() - INTERVAL 45 DAY, '08:40:00') + INTERVAL 156 MINUTE, 'Kampala,UG', 170079);

-- trip 32: Masaka,UG -> Kampala,UG (130 km, 800 kg) on UD009ZU
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(14, @t, TIMESTAMP(CURDATE() - INTERVAL 37 DAY, '12:00:00'), 'Masaka,UG', 170081);
CALL sp_drv_log_fuel(14, @t, 18, 5300);
CALL sp_drv_complete_trip(14, @t, TIMESTAMP(CURDATE() - INTERVAL 37 DAY, '12:00:00') + INTERVAL 289 MINUTE, 'Kampala,UG', 170217);

-- trip 82: Kampala,UG -> Jinja,UG (80 km, 1050 kg) on UD009ZU
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(14, @t, TIMESTAMP(CURDATE() - INTERVAL 24 DAY, '08:10:00'), 'Kampala,UG', 170228);
CALL sp_drv_log_fuel(14, @t, 13, 4800);
CALL sp_drv_complete_trip(14, @t, TIMESTAMP(CURDATE() - INTERVAL 24 DAY, '08:10:00') + INTERVAL 183 MINUTE, 'Jinja,UG', 170311);

-- trip 22: Kampala,UG -> Mukono,UG (22 km, 1800 kg) on UD009ZU
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(14, @t, TIMESTAMP(CURDATE() - INTERVAL 7 DAY, '08:45:00'), 'Kampala,UG', 170311);
CALL sp_drv_log_fuel(14, @t, 4, 5200);
CALL sp_drv_complete_trip(14, @t, TIMESTAMP(CURDATE() - INTERVAL 7 DAY, '08:45:00') + INTERVAL 114 MINUTE, 'Mukono,UG', 170331);

-- spotted a fault on the way back
CALL sp_drv_report_vehicle_issue(14, 5, 'Oil leak under the engine');
