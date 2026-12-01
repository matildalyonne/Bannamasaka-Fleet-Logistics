/* 10_mech5_maintenance.sql
   RUN AS: mech5 (Moses Wasswa)
   Services vehicles 1-5: start the job, then complete it with cost and next due date.
   The job is looked up from the mechanic's own view. Vehicles still on a trip are skipped;
   a vehicle with no valid insurance stays 'under maintenance' even after its job is done.
*/
USE bfl;


-- vehicle 1 (UC283HZ): Tyre replacement
CALL sp_mech_start_maintenance(5, 1, 'Tyre replacement', 34223);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 1);
CALL sp_mech_complete_maintenance(5, @job, 230000, CURDATE() + INTERVAL 40 DAY);

-- vehicle 2 (UE137HN): Oil change
CALL sp_mech_start_maintenance(5, 2, 'Oil change', 27579);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 2);
CALL sp_mech_complete_maintenance(5, @job, 70000, CURDATE() + INTERVAL 90 DAY);

-- vehicle 3: on the road, skipped

-- vehicle 4 (UF326BC): Repair: Brakes feel spongy
CALL sp_mech_start_maintenance(5, 4, 'Repair: Brakes feel spongy', 145518);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 4);
CALL sp_mech_complete_maintenance(5, @job, 400000, CURDATE() + INTERVAL 56 DAY);

-- vehicle 5 (UD009ZU): Repair: Oil leak under the engine
CALL sp_mech_start_maintenance(5, 5, 'Repair: Oil leak under the engine', 170331);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 5);
CALL sp_mech_complete_maintenance(5, @job, 760000, CURDATE() + INTERVAL 91 DAY);
