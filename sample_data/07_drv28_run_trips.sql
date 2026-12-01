/* 07_drv28_run_trips.sql
   RUN AS: drv28 (Julius Mugerwa)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 68: Jinja,UG -> Kampala,UG (80 km, 7950 kg) on UA062UY
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(28, @t, TIMESTAMP(CURDATE() - INTERVAL 49 DAY, '07:20:00'), 'Jinja,UG', 210795);
CALL sp_drv_log_fuel(28, @t, 23, 4900);
CALL sp_drv_complete_trip(28, @t, TIMESTAMP(CURDATE() - INTERVAL 49 DAY, '07:20:00') + INTERVAL 159 MINUTE, 'Kampala,UG', 210880);

-- trip 101: Kampala,UG -> Gulu,UG (340 km, 11950 kg) on UA062UY
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(28, @t, TIMESTAMP(CURDATE() - INTERVAL 34 DAY, '12:15:00'), 'Kampala,UG', 210885);
CALL sp_drv_log_fuel(28, @t, 121, 5000);
CALL sp_drv_complete_trip(28, @t, TIMESTAMP(CURDATE() - INTERVAL 34 DAY, '12:15:00') + INTERVAL 506 MINUTE, 'Gulu,UG', 211223);

-- trip 89: Kampala,UG -> Masaka,UG (130 km, 14700 kg) on UA062UY
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(28, @t, TIMESTAMP(CURDATE() - INTERVAL 24 DAY, '11:45:00'), 'Kampala,UG', 211230);
CALL sp_drv_log_fuel(28, @t, 38, 5000);
CALL sp_drv_complete_trip(28, @t, TIMESTAMP(CURDATE() - INTERVAL 24 DAY, '11:45:00') + INTERVAL 244 MINUTE, 'Masaka,UG', 211361);

-- trip 11: Kampala,UG -> Gulu,UG (340 km, 7700 kg) on UA062UY
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(28, @t, TIMESTAMP(CURDATE() - INTERVAL 19 DAY, '09:00:00'), 'Kampala,UG', 211373);
CALL sp_drv_log_fuel(28, @t, 113, 5000);
CALL sp_drv_complete_trip(28, @t, TIMESTAMP(CURDATE() - INTERVAL 19 DAY, '09:00:00') + INTERVAL 487 MINUTE, 'Gulu,UG', 211716);

-- trip 80: Kampala,UG -> Fort Portal,UG (300 km, 10400 kg) on UA062UY
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(28, @t, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '11:00:00'), 'Kampala,UG', 211717);
CALL sp_drv_log_fuel(28, @t, 92, 5100);
CALL sp_drv_complete_trip(28, @t, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '11:00:00') + INTERVAL 459 MINUTE, 'Fort Portal,UG', 212024);

-- spotted a fault on the way back
CALL sp_drv_report_vehicle_issue(28, 19, 'Oil leak under the engine');
