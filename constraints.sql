use bfl;

alter Table staff
add constraint chk_email check (email like '%_@__%.__%'),
add constraint chk_phone check (phone like '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
add constraint chk_address check (Staff_address like '%_%,%');

alter Table vehicle
add constraint chk_numberPlate check (numberPlate like '[A-Z][A-Z][0-9][0-9][0-9][A-Z][A-Z]'),
add constraint chk_VIN check (VIN like '[A-Z][A-Z][A-Z][A-Z][A-Z][A-Z][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
add constraint max_weight check (maxWeight > 0),
add constraint chk_fuelCapacity check (fuelCapacity > 0);

alter table nondriving
add constraint chk_salary check (salary > 199999);

alter TABLE driver
add CONSTRAINT license_check check (licenseNumber like '[0-9],[0-9],[0-9],[0-9],[0-9],[0-9],[0-9],[0-9]'),
add CONSTRAINT wage_chk check (totalwage >= 0);

alter table customer
add constraint chk_location check (location like '%_%,%'),
add constraint chk_email_customer check (email like '%_@__%.__%'),
add constraint chk_phone_customer check (phone like '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]');

alter Table trip
add constraint chk_startlocation check (startLocation like '%_%,%'),
add constraint chk_finishLocation check (finishLocation like '%_%,%'),
add constraint chk_odometerStart check (odometerStart >= 0),
add constraint chk_odometerFinish check (odometerFinish >= 0),
add constraint odometer_check check (odometerFinish > odometerStart),
add constraint chk_finishTime check (finishTime > startTime);

alter table fuelLog
add constraint chk_litres check (litres > 0),
add constraint chk_costPerLitre check (costPerLitre > 0),
add constraint chk_totalCost check (totalCost > 0);

alter TABLE maintenance
add constraint chk_odometer check (odometer >= 0),
add constraint cost check (cost >= 0);

alter Table insurance
add constraint chk_policyNumber check (policyNumber like '[A-Z][A-Z][A-Z][A-Z][A-Z][0-9][0-9][0-9][0-9]'),
add constraint chk_premium check (premiumAmount > 0);

alter table payment
add constraint chk_amount check (amount > 0);

