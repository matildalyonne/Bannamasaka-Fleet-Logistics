BFL SAMPLE DATA
===============

What it loads
  2 HR, 2 finance, 5 mechanics, 20 drivers  (29 staff, 29 logins)
  25 vehicles, each with an insurance policy
  12 customers (they sign themselves up; root approves)
  10 routes
  116 trips: 90 completed, 5 en route, 17 pending, 4 cancelled
  121 payments (cash / card / mobile money, some prepaid, deposits, a failed attempt, fines)
  fuel logs for every trip that left, maintenance jobs on most vehicles, driver defect reports,
  traffic violations, a licence renewal.

Every row goes in THROUGH the procedures, by the login that would really do it:
  root          routes, the two HR staff, approving customers
  hr1 / hr2     staff, drivers, vehicles, insurance, violations, licence renewal
  registrar     customer sign-up (the public login)
  cust1..cust12 book / edit / cancel / prepay their own trips
  drv10..drv28  start trips, log fuel, complete trips, report faults
  fin3 / fin4   reconcile payments, deposits, fines
  mech5..mech9  service the vehicles

BEFORE YOU START
  A fresh bfl database that has had, in this order: tables, constraints, triggers, views,
  procedures, update.sql, users.sql, monitoring.sql.
  The files lean on IDs that a fresh database hands out in order (staff 1-29, vehicles 1-25,
  customers 1-12, trips 1-116, payments 1-121), so do not load into a database that already has rows.

HOW TO RUN
  Everything at once (asks for the root password, then walks manifest.csv top to bottom):
      Linux / Mac :  HOST=127.0.0.1 PORT=3306 ./run_sample_data.sh
      Windows     :  run_sample_data.bat
  The runner also changes each new login's default password at its first login (they are created
  expired). Every step's output goes to sample_data_load.log; it stops at the first failure.

  By hand, one window per person (this is what the demo is about):
      1. mysql -u root -p bfl < 01_root_setup.sql
      2. first login of hr1 and hr2 (forced password change):
           mysql -u hr1 -p --bind-address=127.0.0.10 --connect-expired-password
           ALTER USER USER() IDENTIFIED BY 'NewPassw0rd!' REPLACE '<default password>';
         The default passwords are printed by sp_hr_create_account and listed in manifest.csv.
      3. then run each file below as the login named in its header, in numeric order.
  Demo passwords after the first-login change:  Bfl#<login>_2026!   e.g. Bfl#drv12_2026!
  Customers keep the password they signed up with:  Cust#<n>_2026!   e.g. Cust#3_2026!
  registrar: Registrar#Demo2026
  HR, finance and mechanics only connect from their allowed addresses (127.0.0.10, 127.0.0.11,
  127.0.1.x): add  --bind-address=<that address>  to the mysql command. manifest.csv has them.

ORDER AND WHO RUNS WHAT
  01_root_setup.sql                    root       routes, 2 HR staff + logins, registrar password
  02_hr1_staff_and_logins.sql          hr1        finance, mechanics, drivers + their logins
  03_hr2_vehicles_and_insurance.sql    hr2        25 vehicles + policies
  04_registrar_customer_signup.sql     registrar  12 sign-ups (logins locked)
  05_root_approve_customers.sql        root       unlocks them
  06_cust01..12_book_trips.sql         each customer
  07_drv10..28_run_trips.sql           each driver (drv29 has an expired licence, so no file)
  08_cust03/05_changes_en_route.sql    two customers  cancel / edit AFTER the truck left (fines)
  09_fin3 / 09_fin4_payments.sql       finance
  10_mech5..9_maintenance.sql          each mechanic
  11_hr2_violations_and_licences.sql   hr2
  98_verify_counts.sql                 root       row counts and status summaries
  99_error_tests.sql                   root       self-checking error tests (see below)

WHAT IS DELIBERATELY IN THERE (so the views and rules have something to show)
  - drv27: licence expires in 12 days.   drv29: licence already expired, cannot be given trips.
  - drv28: reaches 4 traffic violations, so is no longer eligible.
  - Vehicle 25: insurance EXPIRED, parked 'under maintenance', the mechanic's job cannot free it.
  - Vehicle 24: engine job left open.  Two more vehicles have open jobs.  Vehicle 22: insurance ends in 18 days.
  - 5 vehicles are 'in use' on trips that are still en route.
  - Two customer changes after departure: one cancel (fine UGX 50,000, collected) and one route change (fine waived).
  - A bounced deposit that was retried, and one that bounced and was not.

TIMES
  Trips are booked for the near future (the booking rule), then the driver records the real, past
  start and finish times, so completed trips are spread over about the last 4 months. Everything
  is relative to the day you run the load. Fuel logs, maintenance rows and audit entries carry
  the real load time because the procedures stamp NOW().

99_error_tests.sql  (run as root after the load)
  94 tests, each rolled back, so no data changes:
    28 CHECK constraints | 27 triggers | 35 procedure rules | 4 things that must still work
  It prints PASS/FAIL totals, then any failures, then the full list with the error text received.
  Auto-increment counters move on, so rebuild before loading the sample data again.
