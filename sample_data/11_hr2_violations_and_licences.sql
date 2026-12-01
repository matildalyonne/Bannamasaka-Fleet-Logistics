/* 11_hr2_violations_and_licences.sql
   RUN AS: hr2 (HR)
   Traffic violations (one driver reaches 4 and becomes ineligible for trips), a licence renewal,
   a driver upgraded to long distance, and a vehicle re-colour.
*/
USE bfl;

CALL sp_hr_record_violation(26, 'Illegal overtaking at Mukono');   -- drv26
CALL sp_hr_record_violation(23, 'Driving without reflective jacket');   -- drv23
CALL sp_hr_record_violation(14, 'Overloading at Lukaya weighbridge');   -- drv14
CALL sp_hr_record_violation(18, 'Overloading at Lukaya weighbridge');   -- drv18
CALL sp_hr_record_violation(12, 'Driving without reflective jacket');   -- drv12
CALL sp_hr_record_violation(12, 'Speeding on Jinja road');   -- drv12
CALL sp_hr_record_violation(24, 'Expired road licence sticker');   -- drv24
CALL sp_hr_record_violation(22, 'Speeding on Jinja road');   -- drv22
CALL sp_hr_record_violation(22, 'Driving without reflective jacket');   -- drv22
CALL sp_hr_record_violation(28, 'Speeding on Jinja road');   -- drv28: 4th violation makes them ineligible
CALL sp_hr_record_violation(28, 'Overloading at Lukaya weighbridge');   -- drv28: 4th violation makes them ineligible
CALL sp_hr_record_violation(28, 'Expired road licence sticker');   -- drv28: 4th violation makes them ineligible
CALL sp_hr_record_violation(28, 'Illegal overtaking at Mukono');   -- drv28: 4th violation makes them ineligible

CALL sp_hr_renew_license(26, CURDATE() + INTERVAL 3 YEAR);   -- drv26 renewed ahead of expiry
CALL sp_hr_update_driver_distance(16, 'long');   -- drv16 upgraded to long distance
CALL sp_hr_update_vehicle(4, NULL, NULL, NULL, NULL, NULL, 'Blue', NULL, NULL, NULL, NULL);   -- vehicle 4 repainted
