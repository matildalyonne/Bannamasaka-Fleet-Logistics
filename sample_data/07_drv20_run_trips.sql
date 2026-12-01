/* 07_drv20_run_trips.sql
   RUN AS: drv20 (David Mukasa)
   Works through their booked trips oldest first: start, log fuel, complete.
   The trip to work on is looked up from their own view (next pending one), not hard-coded.
   Recorded times are in the past; fuel-log timestamps are the real load time (the procedure stamps NOW()).
*/
USE bfl;


-- trip 47: Kampala,UG -> Mbale,UG (230 km, 2550 kg) on UF218XS
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(20, @t, TIMESTAMP(CURDATE() - INTERVAL 40 DAY, '12:45:00'), 'Kampala,UG', 47695);
CALL sp_drv_log_fuel(20, @t, 18, 5300);
CALL sp_drv_log_fuel(20, @t, 19, 4900);
CALL sp_drv_complete_trip(20, @t, TIMESTAMP(CURDATE() - INTERVAL 40 DAY, '12:45:00') + INTERVAL 414 MINUTE, 'Mbale,UG', 47932);

-- trip 17: Kampala,UG -> Jinja,UG (80 km, 1900 kg) on UF218XS
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(20, @t, TIMESTAMP(CURDATE() - INTERVAL 25 DAY, '06:40:00'), 'Kampala,UG', 47941);
CALL sp_drv_log_fuel(20, @t, 12, 5200);
CALL sp_drv_complete_trip(20, @t, TIMESTAMP(CURDATE() - INTERVAL 25 DAY, '06:40:00') + INTERVAL 181 MINUTE, 'Jinja,UG', 48025);

-- trip 102: Entebbe,UG -> Kampala,UG (40 km, 1050 kg) on UF218XS
SET @t = (SELECT tripID FROM v_driver_my_trips WHERE status = 'pending' ORDER BY startTime LIMIT 1);
CALL sp_drv_start_trip(20, @t, TIMESTAMP(CURDATE() - INTERVAL 7 DAY, '11:30:00'), 'Entebbe,UG', 48031);
CALL sp_drv_log_fuel(20, @t, 6, 5100);
CALL sp_drv_complete_trip(20, @t, TIMESTAMP(CURDATE() - INTERVAL 7 DAY, '11:30:00') + INTERVAL 153 MINUTE, 'Kampala,UG', 48073);
