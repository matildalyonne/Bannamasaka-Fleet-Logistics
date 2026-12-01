/* 10_mech7_maintenance.sql
   RUN AS: mech7 (Samuel Okello)
   Services vehicles 11-15: start the job, then complete it with cost and next due date.
   The job is looked up from the mechanic's own view. Vehicles still on a trip are skipped;
   a vehicle with no valid insurance stays 'under maintenance' even after its job is done.
*/
USE bfl;


-- vehicle 11 (UF218XS): Full service
CALL sp_mech_start_maintenance(7, 11, 'Full service', 48083);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 11);
CALL sp_mech_complete_maintenance(7, @job, 570000, CURDATE() + INTERVAL 41 DAY);

-- vehicle 12 (UF981DS): Repair: Engine warning light on
CALL sp_mech_start_maintenance(7, 12, 'Repair: Engine warning light on', 116139);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 12);
CALL sp_mech_complete_maintenance(7, @job, 650000, CURDATE() + INTERVAL 81 DAY);

-- vehicle 13 (UC001KU): Full service
CALL sp_mech_start_maintenance(7, 13, 'Full service', 179969);
-- left open on purpose: the vehicle stays 'under maintenance'

-- vehicle 14 (UE568EA): Gearbox repair
CALL sp_mech_start_maintenance(7, 14, 'Gearbox repair', 150739);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 14);
CALL sp_mech_complete_maintenance(7, @job, 3150000, CURDATE() + INTERVAL 49 DAY);

-- vehicle 15 (UA547EE): Tyre set replacement
CALL sp_mech_start_maintenance(7, 15, 'Tyre set replacement', 112619);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 15);
CALL sp_mech_complete_maintenance(7, @job, 6350000, CURDATE() + INTERVAL 108 DAY);
