use bfl;

alter Table staff
add constraint chk_email check (regexp_like(email, '^[^@ ]+@[^@ ]+[.][^@ ]{2,}$')),
add constraint chk_phone check (phone regexp '^[0-9]{12}$'),
add constraint chk_address check (Staff_address like '%_%,%');

alter Table vehicle
add constraint chk_numberPlate check (regexp_like(numberPlate, '^[A-Z]{2}[0-9]{3}[A-Z]{2}$', 'c')),
add constraint chk_VIN check (regexp_like(VIN, '^[A-Z]{6}[0-9]{7}$', 'c')),
add constraint max_weight check (maxWeight > 0),
add constraint chk_fuelCapacity check (fuelCapacity > 0);

alter table nondriving
add constraint chk_salary check (salary > 199999);

alter TABLE driver
add constraint license_check check (licenseNumber regexp '^[0-9]{8}$'),
add CONSTRAINT wage_chk check (totalwage >= 0);

alter table customer
add constraint chk_location check (location like '%_%,%'),
add constraint chk_email_customer check (regexp_like(email, '^[^@ ]+@[^@ ]+[.][^@ ]{2,}$')),
add constraint chk_phone_customer check (phone regexp '^[0-9]{12}$');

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
add constraint chk_policyNumber check (regexp_like(policyNumber, '^[A-Z]{5}[0-9]{4}$', 'c')),
add constraint chk_premium check (premiumAmount > 0);

alter table payment
add constraint chk_amount check (amount > 0);

use bfl;

alter table staff    drop check chk_email, drop check chk_phone;
alter table vehicle  drop check chk_numberPlate, drop check chk_VIN;
alter table driver   drop check license_check;
alter table customer drop check chk_phone_customer, drop check chk_email_customer;
alter table insurance drop check chk_policyNumber;