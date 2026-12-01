/* 10_mech8_maintenance.sql
   RUN AS: mech8 (Robert Opio)
   Services vehicles 16-20: start the job, then complete it with cost and next due date.
   The job is looked up from the mechanic's own view. Vehicles still on a trip are skipped;
   a vehicle with no valid insurance stays 'under maintenance' even after its job is done.
*/
USE bfl;


-- vehicle 16: on the road, skipped

-- vehicle 17 (UD323YR): Tyre set replacement
CALL sp_mech_start_maintenance(8, 17, 'Tyre set replacement', 102593);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 17);
CALL sp_mech_complete_maintenance(8, @job, 6360000, CURDATE() + INTERVAL 49 DAY);

-- vehicle 18 (UB975UR): Gearbox repair
CALL sp_mech_start_maintenance(8, 18, 'Gearbox repair', 94924);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 18);
CALL sp_mech_complete_maintenance(8, @job, 2600000, CURDATE() + INTERVAL 132 DAY);

-- vehicle 19 (UA062UY): Repair: Oil leak under the engine
CALL sp_mech_start_maintenance(8, 19, 'Repair: Oil leak under the engine', 212028);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 19);
CALL sp_mech_complete_maintenance(8, @job, 280000, CURDATE() + INTERVAL 85 DAY);

-- vehicle 20 (UC260GM): Gearbox repair
CALL sp_mech_start_maintenance(8, 20, 'Gearbox repair', 129645);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 20);
CALL sp_mech_complete_maintenance(8, @job, 3580000, CURDATE() + INTERVAL 62 DAY);
