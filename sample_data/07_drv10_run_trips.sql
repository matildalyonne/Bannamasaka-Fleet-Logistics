/* 07_drv10_run_trips.sql
   RUN AS: drv10 (Ronald Mugisha)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 36: Kampala,UG -> Entebbe,UG (40 km, 130 kg) on UC283HZ
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(10, @t, TIMESTAMP(CURDATE() - INTERVAL 49 DAY, '12:00:00'), 'Kampala,UG', 34078);
CALL sp_drv_log_fuel(10, @t, 4, 5200);
CALL sp_drv_complete_trip(10, @t, TIMESTAMP(CURDATE() - INTERVAL 49 DAY, '12:00:00') + INTERVAL 166 MINUTE, 'Entebbe,UG', 34122);

-- trip 90: Kampala,UG -> Kawempe,UG (12 km, 80 kg) on UC283HZ
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(10, @t, TIMESTAMP(CURDATE() - INTERVAL 41 DAY, '06:20:00'), 'Kampala,UG', 34128);
CALL sp_drv_log_fuel(10, @t, 4, 4800);
CALL sp_drv_complete_trip(10, @t, TIMESTAMP(CURDATE() - INTERVAL 41 DAY, '06:20:00') + INTERVAL 103 MINUTE, 'Kawempe,UG', 34143);

-- trip 91: Kampala,UG -> Bugolobi,UG (15 km, 130 kg) on UC283HZ
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(10, @t, TIMESTAMP(CURDATE() - INTERVAL 36 DAY, '07:00:00'), 'Kampala,UG', 34155);
CALL sp_drv_log_fuel(10, @t, 4, 4700);
CALL sp_drv_complete_trip(10, @t, TIMESTAMP(CURDATE() - INTERVAL 36 DAY, '07:00:00') + INTERVAL 137 MINUTE, 'Bugolobi,UG', 34173);

-- trip 1: Makindye,UG -> Kampala,UG (21 km, 130 kg) on UC283HZ
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(10, @t, TIMESTAMP(CURDATE() - INTERVAL 20 DAY, '14:00:00'), 'Makindye,UG', 34178);
CALL sp_drv_log_fuel(10, @t, 4, 5100);
CALL sp_drv_complete_trip(10, @t, TIMESTAMP(CURDATE() - INTERVAL 20 DAY, '14:00:00') + INTERVAL 106 MINUTE, 'Kampala,UG', 34201);

-- trip 69: Kampala,UG -> Bugolobi,UG (7 km, 130 kg) on UC283HZ
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(10, @t, TIMESTAMP(CURDATE() - INTERVAL 7 DAY, '10:15:00'), 'Kampala,UG', 34206);
CALL sp_drv_log_fuel(10, @t, 4, 5000);
CALL sp_drv_complete_trip(10, @t, TIMESTAMP(CURDATE() - INTERVAL 7 DAY, '10:15:00') + INTERVAL 79 MINUTE, 'Bugolobi,UG', 34212);
