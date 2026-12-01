/* 10_mech9_maintenance.sql
   RUN AS: mech9 (Charles Musoke)
   Services vehicles 21-25: start the job, then complete it with cost and next due date.
   The job is looked up from the mechanic's own view. Vehicles still on a trip are skipped;
   a vehicle with no valid insurance stays 'under maintenance' even after its job is done.
*/
USE bfl;


-- vehicle 21: on the road, skipped

-- vehicle 22 (UF552NW): Repair: Clutch slipping on hills
CALL sp_mech_start_maintenance(9, 22, 'Repair: Clutch slipping on hills', 165451);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 22);
CALL sp_mech_complete_maintenance(9, @job, 420000, CURDATE() + INTERVAL 94 DAY);

-- vehicle 23 (UE294LH): Repair: Brakes feel spongy
CALL sp_mech_start_maintenance(9, 23, 'Repair: Brakes feel spongy', 34901);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 23);
CALL sp_mech_complete_maintenance(9, @job, 450000, CURDATE() + INTERVAL 63 DAY);

-- vehicle 24 (UG277JS): Tyre set replacement
CALL sp_mech_start_maintenance(9, 24, 'Tyre set replacement', 109112);
-- left open on purpose: the vehicle stays 'under maintenance'

-- vehicle 25 (UB436GB): Suspension overhaul
CALL sp_mech_start_maintenance(9, 25, 'Suspension overhaul', 134280);
SET @job = (SELECT MAX(logID) FROM v_mech_my_jobs WHERE vehicleID = 25);
CALL sp_mech_complete_maintenance(9, @job, 3490000, CURDATE() + INTERVAL 114 DAY);
