/* 07_drv16_run_trips.sql
   RUN AS: drv16 (Emmanuel Nsubuga)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 84: Kampala,UG -> Jinja,UG (80 km, 3050 kg) on UE920EA
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(16, @t, TIMESTAMP(CURDATE() - INTERVAL 20 DAY, '11:30:00'), 'Kampala,UG', 193892);
CALL sp_drv_log_fuel(16, @t, 12, 4900);
CALL sp_drv_complete_trip(16, @t, TIMESTAMP(CURDATE() - INTERVAL 20 DAY, '11:30:00') + INTERVAL 180 MINUTE, 'Jinja,UG', 193971);

-- trip 112: Kampala,UG -> Entebbe,UG (40 km, 4950 kg) on UE920EA
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(16, @t, TIMESTAMP(CURDATE() - INTERVAL 14 DAY, '13:45:00'), 'Kampala,UG', 193979);
CALL sp_drv_log_fuel(16, @t, 6, 5300);
CALL sp_drv_complete_trip(16, @t, TIMESTAMP(CURDATE() - INTERVAL 14 DAY, '13:45:00') + INTERVAL 152 MINUTE, 'Entebbe,UG', 194025);

-- trip 5: Mbale,UG -> Kampala,UG (230 km, 1050 kg) on UE920EA
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(16, @t, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '11:15:00'), 'Mbale,UG', 194031);
CALL sp_drv_log_fuel(16, @t, 36, 4700);
CALL sp_drv_complete_trip(16, @t, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '11:15:00') + INTERVAL 390 MINUTE, 'Kampala,UG', 194264);
