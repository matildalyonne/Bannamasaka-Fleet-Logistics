/* 10_mech6_maintenance.sql
   RUN AS: mech6 (Peter Kizza)
   Services vehicles 6-10: start the job, then complete it with cost and next due date.
   The job is looked up from the mechanic's own view. Vehicles still on a trip are skipped;
   a vehicle with no valid insurance stays 'under maintenance' even after its job is done.
*/
USE bfl;


-- vehicle 6: on the road, skipped

-- vehicle 7 (UE920EA): Clutch replacement
CALL sp_mech_start_maintenance(6, 7, 'Clutch replacement', 194266);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 7);
CALL sp_mech_complete_maintenance(6, @job, 1240000, CURDATE() + INTERVAL 136 DAY);

-- vehicle 8 (UC897LF): Clutch replacement
CALL sp_mech_start_maintenance(6, 8, 'Clutch replacement', 50151);
-- left open on purpose: the vehicle stays 'under maintenance'

-- vehicle 9 (UB588KH): Repair: Oil leak under the engine
CALL sp_mech_start_maintenance(6, 9, 'Repair: Oil leak under the engine', 146744);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 9);
CALL sp_mech_complete_maintenance(6, @job, 400000, CURDATE() + INTERVAL 143 DAY);

-- vehicle 10: on the road, skipped
