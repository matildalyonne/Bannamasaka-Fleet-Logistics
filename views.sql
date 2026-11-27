
USE bfl;

/* ================= DRIVER VIEWS ================= */

/* 1. Driver Profile */
CREATE OR REPLACE VIEW v_driver_my_profile AS
SELECT d.staffID, s.firstName, s.lastName, s.phone,
       d.licenseNumber, d.code, d.distance, d.medical
FROM driver d
JOIN staff s ON d.staffID = s.staffID;

/* 2. Driver Trips */
CREATE OR REPLACE VIEW v_driver_my_trips AS
SELECT t.tripID, t.driverID, r.name AS routeName,
       v.numberPlate, v.model, c.name AS customerName,
       t.startTime, t.finishTime, t.status
FROM trip t
JOIN route r ON t.routeID = r.routeID
JOIN vehicle v ON t.vehicleID = v.vehicleID
JOIN customer c ON t.customerID = c.customerID;

/* 3. Current Trip */
CREATE OR REPLACE VIEW v_driver_my_current_trip AS
SELECT * FROM v_driver_my_trips
WHERE status = 'en route';

/* 4. Upcoming Trips */
CREATE OR REPLACE VIEW v_driver_my_upcoming_trips AS
SELECT * FROM v_driver_my_trips
WHERE status = 'pending';

/* 5. Driver Fuel Logs */
CREATE OR REPLACE VIEW v_driver_my_fuel_logs AS
SELECT f.logID, f.tripID, f.driverID, f.litres,
       f.totalCost, l.date_time
FROM fuelLog f
JOIN log l ON f.logID = l.logID;

/* 6. Driver Earnings */
CREATE OR REPLACE VIEW v_driver_my_earnings AS
SELECT staffID, totalwage
FROM driver;

/* 7. Driver Violations */
CREATE OR REPLACE VIEW v_driver_my_violations AS
SELECT staffID, trafficViolations
FROM driver;

/* 8. Driver Vehicle */
CREATE OR REPLACE VIEW v_driver_my_vehicle AS
SELECT t.driverID, v.vehicleID, v.numberPlate,
       v.model, v.maxWeight, v.status
FROM trip t
JOIN vehicle v ON t.vehicleID = v.vehicleID
WHERE t.status IN ('pending', 'en route');

/* 9. Routes */
CREATE OR REPLACE VIEW v_ref_routes AS
SELECT routeID, name, stopOvers, inspectionPoint
FROM route;


/* ================= MECHANIC VIEWS ================= */

/* 10. Vehicle Status */
CREATE OR REPLACE VIEW v_mech_vehicle_status AS
SELECT vehicleID, numberPlate, brand, model, status
FROM vehicle;

/* 11. Vehicles Due for Maintenance */
CREATE OR REPLACE VIEW v_mech_due_soon AS
SELECT vehicleID, type, nextDueDate, cost
FROM maintenance
WHERE nextDueDate <= DATE_ADD(CURDATE(), INTERVAL 30 DAY);

/* 12. Vehicles in Workshop */
CREATE OR REPLACE VIEW v_mech_workshop AS
SELECT vehicleID, numberPlate, model, status
FROM vehicle
WHERE status = 'under maintenance';

/* 13. Vehicle Maintenance History */
CREATE OR REPLACE VIEW v_mech_vehicle_history AS
SELECT m.vehicleID, m.type, m.odometer,
       m.cost, m.nextDueDate, l.date_time
FROM maintenance m
JOIN log l ON m.logID = l.logID;

/* 14. Mechanic Jobs */
CREATE OR REPLACE VIEW v_mech_my_jobs AS
SELECT mechanicID, vehicleID, type, cost, nextDueDate
FROM maintenance;

/* 15. Vehicle Mileage */
CREATE OR REPLACE VIEW v_mech_vehicle_mileage AS
SELECT vehicleID, MAX(odometerFinish) AS latestOdometer
FROM trip
GROUP BY vehicleID;


/* ================= FINANCE VIEWS ================= */

/* 16. Payments */
CREATE OR REPLACE VIEW v_fin_payments AS
SELECT p.paymentID, p.tripID, c.name AS customerName,
       p.amount, p.method, p.status, p.date
FROM payment p
JOIN trip t ON p.tripID = t.tripID
JOIN customer c ON t.customerID = c.customerID;

/* 17. Pending Payments */
CREATE OR REPLACE VIEW v_fin_outstanding AS
SELECT paymentID, tripID, amount, status
FROM payment
WHERE status = 'pending';

/* 18. Failed Payments */
CREATE OR REPLACE VIEW v_fin_failed_payments AS
SELECT paymentID, tripID, amount, method, date
FROM payment
WHERE status = 'failed';

/* 19. Revenue Summary */
CREATE OR REPLACE VIEW v_fin_revenue_summary AS
SELECT method, SUM(amount) AS totalRevenue
FROM payment
WHERE status = 'completed'
GROUP BY method;

/* 20. Trip Profitability */
CREATE OR REPLACE VIEW v_fin_trip_profitability AS
SELECT t.tripID, t.vehicleID, SUM(p.amount) AS revenue
FROM trip t
LEFT JOIN payment p ON t.tripID = p.tripID
AND p.status = 'completed'
GROUP BY t.tripID, t.vehicleID;

/* 21. Fuel Costs */
CREATE OR REPLACE VIEW v_fin_fuel_costs AS
SELECT driverID, tripID, SUM(totalCost) AS totalFuelCost
FROM fuelLog
GROUP BY driverID, tripID;

/* 22. Maintenance Costs */
CREATE OR REPLACE VIEW v_fin_maintenance_costs AS
SELECT vehicleID, SUM(cost) AS totalMaintenanceCost
FROM maintenance
GROUP BY vehicleID;

/* 23. Insurance Costs */
CREATE OR REPLACE VIEW v_fin_insurance_costs AS
SELECT policyID, vehicleID, insurer, premiumAmount,
       startDate, endDate
FROM insurance;

/* 24. Staff Payroll */
CREATE OR REPLACE VIEW v_fin_payroll AS
SELECT s.staffID, s.firstName, s.lastName,
       n.role, n.branch, n.salary
FROM staff s
JOIN nonDriving n ON s.staffID = n.staffID;

/* 25. Driver Wages */
CREATE OR REPLACE VIEW v_fin_driver_wages AS
SELECT staffID, totalwage
FROM driver;

/* 26. Customer Accounts */
CREATE OR REPLACE VIEW v_fin_customer_accounts AS
SELECT c.customerID, c.name, COUNT(t.tripID) AS totalTrips
FROM customer c
LEFT JOIN trip t ON c.customerID = t.customerID
GROUP BY c.customerID, c.name;


/* ================= AUDITOR / ADMIN VIEWS ================= */

/* 27. Audit Activity */
CREATE OR REPLACE VIEW v_audit_activity AS
SELECT a.auditID, s.firstName, s.lastName,
       a.tableName, a.action, a.recordID, a.timestamp
FROM audit_log a
LEFT JOIN staff s ON a.userID = s.staffID;

/* 28. Audit By Table */
CREATE OR REPLACE VIEW v_audit_by_table AS
SELECT tableName, COUNT(*) AS totalActivities
FROM audit_log
GROUP BY tableName;

/* 29. Audit By User */
CREATE OR REPLACE VIEW v_audit_by_user AS
SELECT userID, COUNT(*) AS totalActivities
FROM audit_log
GROUP BY userID;

/* 30. Recent Deletions */
CREATE OR REPLACE VIEW v_audit_recent_deletes AS
SELECT * FROM audit_log
WHERE action = 'delete';

/* 31. Audit Staff Logs */
CREATE OR REPLACE VIEW v_audit_staff_logs AS
SELECT userID, tableName, action, recordID, timestamp
FROM audit_log;

/* 32. Completed Trips Without Payment */
CREATE OR REPLACE VIEW v_audit_data_quality AS
SELECT t.tripID, t.customerID, t.vehicleID, t.status
FROM trip t
WHERE t.status = 'completed'
AND t.tripID NOT IN (
    SELECT tripID FROM payment
    WHERE status = 'completed'
);


/* ================= CUSTOMER VIEWS ================= */

/* 33. Customer Profile */
CREATE OR REPLACE VIEW v_cust_my_profile AS
SELECT customerID, name, phone, email, location
FROM customer;

/* 34. Customer Trips */
CREATE OR REPLACE VIEW v_cust_my_trips AS
SELECT t.tripID, t.customerID, r.name AS routeName,
       t.startTime, t.finishTime, t.status,
       s.firstName AS driverFirstName
FROM trip t
JOIN route r ON t.routeID = r.routeID
LEFT JOIN driver d ON t.driverID = d.staffID
LEFT JOIN staff s ON d.staffID = s.staffID;

/* 35. Customer Payments */
CREATE OR REPLACE VIEW v_cust_my_payments AS
SELECT tripID, amount, method, date, status
FROM payment;
