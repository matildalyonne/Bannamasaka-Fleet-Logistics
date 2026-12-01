/* 98_verify_counts.sql
   RUN AS: root
   Row counts and a few sanity checks after the load.
*/
USE bfl;

SELECT 'staff' AS what, COUNT(*) AS n FROM staff UNION ALL SELECT 'drivers', COUNT(*) FROM driver
UNION ALL SELECT 'non-driving', COUNT(*) FROM nonDriving UNION ALL SELECT 'vehicles', COUNT(*) FROM vehicle
UNION ALL SELECT 'customers', COUNT(*) FROM customer UNION ALL SELECT 'routes', COUNT(*) FROM route
UNION ALL SELECT 'insurance policies', COUNT(*) FROM insurance UNION ALL SELECT 'trips', COUNT(*) FROM trip
UNION ALL SELECT 'payments', COUNT(*) FROM payment UNION ALL SELECT 'fuel logs', COUNT(*) FROM fuelLog
UNION ALL SELECT 'maintenance rows', COUNT(*) FROM maintenance UNION ALL SELECT 'log rows', COUNT(*) FROM `log`
UNION ALL SELECT 'audit_log rows', COUNT(*) FROM audit_log UNION ALL SELECT 'logins recorded', COUNT(*) FROM login_log;
SELECT status AS trip_status, COUNT(*) AS trips, SUM(price) AS total_price, SUM(fine) AS total_fines FROM trip GROUP BY status;
SELECT status AS payment_status, COUNT(*) AS payments, SUM(amount) AS total FROM payment GROUP BY status;
SELECT status AS vehicle_status, COUNT(*) AS vehicles FROM vehicle GROUP BY status;
SELECT d.staffID, s.firstName, s.lastName, d.trafficViolations, d.licenseExpiry, d.totalwage FROM driver d JOIN staff s USING (staffID) ORDER BY d.staffID;
