/* =====================================================================
   users.sql - roles, privileges, accounts and password rules for bfl

   RUN AS root, AFTER update.sql. Safe to re-run.

   WHAT THIS BUILDS
   - Password strength rule (Medium: 8+ chars, upper, lower, number, symbol)
   - account_policy: which host each kind of login may connect from
   - Five roles (customer, driver, mechanic, finance, hr) that hold ALL privileges:
     SELECT on that role's views, EXECUTE on that role's procedures. Nothing else.
   - Procedures that create / lock / unlock / approve / re-role / offboard logins
   - 'registrar' login (customers use it to sign up) and 'backup_svc' (read-only)

   FIRST-TIME SETUP (as root)
     1. Run this file. Note the two random passwords it prints (registrar, backup_svc).
     2. Create the first HR person and their login:
          CALL sp_hr_register_staff('Given','Surname','hr@bfl.ug','256700000001',
               'Kampala,UG','2024-01-01','1990-01-01','hr','Kampala',500000);
          CALL sp_hr_create_account(<staffID returned>);
        It prints the login name and default password. HR logs in from their
        allowed address and is forced to change the password.
     3. HR then creates drivers / mechanics / finance with sp_hr_register_driver or
        sp_hr_register_staff, followed by sp_hr_create_account(staffID).
     4. Customers sign up with the registrar login (sp_cust_register_account). Their
        login stays LOCKED until root runs sp_root_approve_customer(customerID).

   HOW A USER CHANGES THEIR OWN PASSWORD (needs no privileges; the old one is required):
        ALTER USER USER() IDENTIFIED BY 'NewPassw0rd!' REPLACE 'OldPassword';

   LOGIN NAMES: <prefix><id>, e.g. drv12, mech4, fin5, hr2, cust7 (see account_policy).
   ===================================================================== */
USE bfl;

/* ---------------------------------------------------------------------
   1. PASSWORD STRENGTH (validate_password component, Medium)
   --------------------------------------------------------------------- */
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_tmp_install_validate_password$$
CREATE PROCEDURE sp_tmp_install_validate_password()
BEGIN
  IF NOT EXISTS (SELECT 1 FROM mysql.component WHERE component_urn = 'file://component_validate_password') THEN
    INSTALL COMPONENT 'file://component_validate_password';
  END IF;
END$$
DELIMITER ;
CALL sp_tmp_install_validate_password();
DROP PROCEDURE sp_tmp_install_validate_password;

SET PERSIST validate_password.policy = 'MEDIUM';
SET PERSIST validate_password.length = 8;
SET PERSIST validate_password.mixed_case_count = 1;
SET PERSIST validate_password.number_count = 1;
SET PERSIST validate_password.special_char_count = 1;

/* ---------------------------------------------------------------------
   2. ACCOUNT POLICY (root edits this table; nobody else can see it)
   hostPattern: '%' = any host, '127.0.1.%' = a whole subnet, '127.0.0.10' = one computer.
   Demo values use loopback addresses; swap in real addresses for a real deployment.
   passwordLifetimeDays: NULL = never expires, 90 = must change every three months.
   --------------------------------------------------------------------- */
CREATE TABLE IF NOT EXISTS account_policy (
  role                 VARCHAR(10) PRIMARY KEY,
  roleName             VARCHAR(30) NOT NULL,
  userPrefix           VARCHAR(8)  NOT NULL,
  hostPattern          VARCHAR(60) NOT NULL,
  passwordLifetimeDays INT NULL
);

INSERT IGNORE INTO account_policy (role, roleName, userPrefix, hostPattern, passwordLifetimeDays) VALUES
  ('customer', 'customer_role', 'cust', '%',          NULL),
  ('driver',   'driver_role',   'drv',  '%',          NULL),
  ('mechanic', 'mechanic_role', 'mech', '127.0.1.%',  NULL),
  ('finance',  'finance_role',  'fin',  '127.0.0.11', 90),
  ('hr',       'hr_role',       'hr',   '127.0.0.10', 90);

/* ---------------------------------------------------------------------
   3. ROLES
   --------------------------------------------------------------------- */
CREATE ROLE IF NOT EXISTS 'customer_role', 'driver_role', 'mechanic_role',
                          'finance_role', 'hr_role', 'registrar_role', 'backup_role';

/* ---------------------------------------------------------------------
   4. ACCOUNT PROCEDURES (all owned by root, so they run with full rights;
      every one validates its inputs and limits who it can touch)
   --------------------------------------------------------------------- */
DELIMITER $$

/* default first-login password: surname initial + first name + 123 + '!', padded with '!' to 8 */
DROP FUNCTION IF EXISTS fn_default_password$$
CREATE FUNCTION fn_default_password(p_first VARCHAR(50), p_last VARCHAR(50)) RETURNS VARCHAR(80)
  DETERMINISTIC NO SQL
BEGIN
  DECLARE v_first VARCHAR(50) DEFAULT REPLACE(TRIM(p_first), ' ', '');
  DECLARE v_last  VARCHAR(50) DEFAULT REPLACE(TRIM(p_last), ' ', '');
  DECLARE v_pw VARCHAR(80);
  SET v_pw = CONCAT(UPPER(LEFT(v_last, 1)), UPPER(LEFT(v_first, 1)), LOWER(SUBSTRING(v_first, 2)), '123!');
  WHILE CHAR_LENGTH(v_pw) < 8 DO
    SET v_pw = CONCAT(v_pw, '!');
  END WHILE;
  RETURN v_pw;
END$$

/* internal: create the MySQL login with every password rule from the plan */
DROP PROCEDURE IF EXISTS sp_acct_create$$
CREATE PROCEDURE sp_acct_create(
  IN p_role VARCHAR(10),
  IN p_username VARCHAR(32),
  IN p_password VARCHAR(255),
  IN p_expire_now TINYINT,
  IN p_locked TINYINT
)
BEGIN
  DECLARE v_roleName VARCHAR(30) DEFAULT NULL;
  DECLARE v_host VARCHAR(60) DEFAULT NULL;
  DECLARE v_life INT DEFAULT NULL;
  DECLARE v_acct VARCHAR(140);

  SELECT roleName, hostPattern, passwordLifetimeDays
    INTO v_roleName, v_host, v_life
    FROM account_policy WHERE role = p_role;
  IF v_roleName IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown account type.';
  END IF;

  SET v_acct = CONCAT(QUOTE(p_username), '@', QUOTE(v_host));

  CALL sp_acct_exec(CONCAT(
    'CREATE USER ', v_acct, ' IDENTIFIED BY ', QUOTE(p_password),
    ' PASSWORD HISTORY 3 PASSWORD REQUIRE CURRENT',
    ' FAILED_LOGIN_ATTEMPTS 3 PASSWORD_LOCK_TIME 1',
    IF(v_life IS NULL, '', CONCAT(' PASSWORD EXPIRE INTERVAL ', v_life, ' DAY')),
    IF(p_locked = 1, ' ACCOUNT LOCK', '')));

  IF p_expire_now = 1 THEN
    CALL sp_acct_exec(CONCAT('ALTER USER ', v_acct, ' PASSWORD EXPIRE'));
  END IF;

  CALL sp_acct_exec(CONCAT('GRANT ', QUOTE(v_roleName), ' TO ', v_acct));
  CALL sp_acct_exec(CONCAT('SET DEFAULT ROLE ', QUOTE(v_roleName), ' TO ', v_acct));
END$$

/* internal: lock or unlock a login by name */
DROP PROCEDURE IF EXISTS sp_acct_set_lock$$
CREATE PROCEDURE sp_acct_set_lock(IN p_dbUser VARCHAR(32), IN p_lock TINYINT)
BEGIN
  DECLARE v_host VARCHAR(255) DEFAULT NULL;
  IF p_dbUser IN ('root', 'mysql.sys', 'mysql.session', 'mysql.infoschema') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'That account cannot be locked or unlocked here.';
  END IF;
  SELECT Host INTO v_host FROM mysql.user WHERE User = p_dbUser LIMIT 1;
  IF v_host IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No such login.';
  END IF;
  CALL sp_acct_exec(CONCAT('ALTER USER ', QUOTE(p_dbUser), '@', QUOTE(v_host),
                           IF(p_lock = 1, ' ACCOUNT LOCK', ' ACCOUNT UNLOCK')));
END$$

/* internal: HR-scoped lock/unlock of a staff login */
DROP PROCEDURE IF EXISTS sp_acct_set_staff_lock$$
CREATE PROCEDURE sp_acct_set_staff_lock(IN p_staffID INT, IN p_lock TINYINT)
BEGIN
  DECLARE v_user VARCHAR(32) DEFAULT NULL;
  DECLARE v_active TINYINT DEFAULT NULL;

  SELECT db_user, isActive INTO v_user, v_active FROM staff WHERE staffID = p_staffID;
  IF v_user IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This staff member has no login.';
  END IF;
  IF NOT fn_is_root() THEN
    IF NOT (EXISTS (SELECT 1 FROM driver WHERE staffID = p_staffID)
            OR EXISTS (SELECT 1 FROM nonDriving WHERE staffID = p_staffID AND role IN ('mechanic', 'finance'))) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'HR can only lock or unlock drivers, mechanics and finance.';
    END IF;
  END IF;
  IF p_lock = 0 AND v_active <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Inactive staff cannot be unlocked.';
  END IF;
  CALL sp_acct_set_lock(v_user, p_lock);
END$$

/* HR: create the login for an existing staff member. The login type comes from the
   staff record itself (driver / mechanic / finance), so HR cannot pick a role. Only
   root can create an HR login. Prints the default password once, for hand-over. */
DROP PROCEDURE IF EXISTS sp_hr_create_account$$
CREATE PROCEDURE sp_hr_create_account(IN p_staffID INT)
BEGIN
  DECLARE v_first VARCHAR(50) DEFAULT NULL;
  DECLARE v_last VARCHAR(50);
  DECLARE v_active TINYINT;
  DECLARE v_existing VARCHAR(32);
  DECLARE v_role VARCHAR(10) DEFAULT NULL;
  DECLARE v_prefix VARCHAR(8);
  DECLARE v_user VARCHAR(32);
  DECLARE v_pw VARCHAR(80);

  SELECT firstName, lastName, isActive, db_user
    INTO v_first, v_last, v_active, v_existing
    FROM staff WHERE staffID = p_staffID;
  IF v_first IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Staff member not found.';
  END IF;
  IF v_active <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Staff member is inactive.';
  END IF;
  IF v_existing IS NOT NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This staff member already has a login.';
  END IF;

  IF EXISTS (SELECT 1 FROM driver WHERE staffID = p_staffID) THEN
    SET v_role = 'driver';
  ELSE
    SELECT role INTO v_role FROM nonDriving WHERE staffID = p_staffID;
  END IF;
  IF v_role IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Staff member is neither a driver nor non-driving staff.';
  END IF;
  IF v_role = 'hr' AND NOT fn_is_root() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only root can create HR logins.';
  END IF;

  SELECT userPrefix INTO v_prefix FROM account_policy WHERE role = v_role;
  SET v_user = CONCAT(v_prefix, p_staffID);
  SET v_pw = fn_default_password(v_first, v_last);
  IF VALIDATE_PASSWORD_STRENGTH(v_pw) < 75 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'The default password for this name does not meet the password policy.';
  END IF;

  CALL sp_acct_create(v_role, v_user, v_pw, 1, 0);
  UPDATE staff SET db_user = v_user WHERE staffID = p_staffID;

  SELECT v_user AS loginName, hostPattern AS allowedFrom, v_pw AS defaultPassword,
         'Must be changed at first login' AS note
    FROM account_policy WHERE role = v_role;
END$$

DROP PROCEDURE IF EXISTS sp_hr_lock_account$$
CREATE PROCEDURE sp_hr_lock_account(IN p_staffID INT)
BEGIN
  CALL sp_acct_set_staff_lock(p_staffID, 1);
END$$

DROP PROCEDURE IF EXISTS sp_hr_unlock_account$$
CREATE PROCEDURE sp_hr_unlock_account(IN p_staffID INT)
BEGIN
  CALL sp_acct_set_staff_lock(p_staffID, 0);
END$$

/* customer sign-up (used by the 'registrar' login). The login is created LOCKED:
   root unlocking it is the approval. The customer chooses their own password. */
DROP PROCEDURE IF EXISTS sp_cust_register_account$$
CREATE PROCEDURE sp_cust_register_account(
  IN p_name VARCHAR(50),
  IN p_location VARCHAR(50),
  IN p_phone VARCHAR(12),
  IN p_email VARCHAR(50),
  IN p_nature VARCHAR(50),
  IN p_password VARCHAR(255)
)
BEGIN
  DECLARE v_id INT DEFAULT NULL;
  DECLARE v_user VARCHAR(32);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    IF v_id IS NOT NULL THEN
      DELETE FROM customer WHERE customerID = v_id;
    END IF;
    RESIGNAL;
  END;

  IF p_password IS NULL OR VALIDATE_PASSWORD_STRENGTH(p_password) < 75 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Password needs 8+ characters with upper case, lower case, a number and a symbol.';
  END IF;
  IF EXISTS (SELECT 1 FROM customer WHERE email = p_email OR phone = p_phone) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer with this email or phone already exists.';
  END IF;

  INSERT INTO customer(name, location, phone, email, natureOfCompany)
  VALUES (p_name, p_location, p_phone, p_email, p_nature);
  SET v_id = LAST_INSERT_ID();
  SET v_user = CONCAT('cust', v_id);

  CALL sp_acct_create('customer', v_user, p_password, 0, 1);
  UPDATE customer SET db_user = v_user WHERE customerID = v_id;

  SELECT v_id AS customerID, v_user AS loginName, 'Locked until root approves' AS status;
END$$

/* ----- root-only procedures (not granted to any role) ----- */
DROP PROCEDURE IF EXISTS sp_root_approve_customer$$
CREATE PROCEDURE sp_root_approve_customer(IN p_customerID INT)
BEGIN
  DECLARE v_user VARCHAR(32) DEFAULT NULL;
  SELECT db_user INTO v_user FROM customer WHERE customerID = p_customerID;
  IF v_user IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer not found or has no login.';
  END IF;
  CALL sp_acct_set_lock(v_user, 0);
END$$

DROP PROCEDURE IF EXISTS sp_root_set_account_lock$$
CREATE PROCEDURE sp_root_set_account_lock(IN p_dbUser VARCHAR(32), IN p_lock TINYINT)
BEGIN
  CALL sp_acct_set_lock(p_dbUser, p_lock);
END$$

/* change a login's role: revokes the old role, grants the new one, moves the login to
   the new role's allowed host and password lifetime. (Changing the person's records,
   e.g. driver -> mechanic, is a separate HR job.) */
DROP PROCEDURE IF EXISTS sp_root_change_role$$
CREATE PROCEDURE sp_root_change_role(IN p_dbUser VARCHAR(32), IN p_newRole VARCHAR(10))
BEGIN
  DECLARE v_host VARCHAR(255) DEFAULT NULL;
  DECLARE v_old VARCHAR(30) DEFAULT NULL;
  DECLARE v_newName VARCHAR(30) DEFAULT NULL;
  DECLARE v_newHost VARCHAR(60);
  DECLARE v_life INT;

  IF p_dbUser IN ('root', 'mysql.sys', 'mysql.session', 'mysql.infoschema') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'That account cannot be changed here.';
  END IF;
  SELECT Host INTO v_host FROM mysql.user WHERE User = p_dbUser LIMIT 1;
  IF v_host IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No such login.';
  END IF;
  SELECT roleName, hostPattern, passwordLifetimeDays INTO v_newName, v_newHost, v_life
    FROM account_policy WHERE role = p_newRole;
  IF v_newName IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown account type.';
  END IF;
  SELECT FROM_USER INTO v_old FROM mysql.role_edges WHERE TO_USER = p_dbUser AND TO_HOST = v_host LIMIT 1;

  IF v_old IS NOT NULL THEN
    CALL sp_acct_exec(CONCAT('REVOKE ', QUOTE(v_old), ' FROM ', QUOTE(p_dbUser), '@', QUOTE(v_host)));
  END IF;
  IF v_newHost <> v_host THEN
    CALL sp_acct_exec(CONCAT('RENAME USER ', QUOTE(p_dbUser), '@', QUOTE(v_host),
                             ' TO ', QUOTE(p_dbUser), '@', QUOTE(v_newHost)));
    SET v_host = v_newHost;
  END IF;
  CALL sp_acct_exec(CONCAT('GRANT ', QUOTE(v_newName), ' TO ', QUOTE(p_dbUser), '@', QUOTE(v_host)));
  CALL sp_acct_exec(CONCAT('SET DEFAULT ROLE ', QUOTE(v_newName), ' TO ', QUOTE(p_dbUser), '@', QUOTE(v_host)));
  CALL sp_acct_exec(CONCAT('ALTER USER ', QUOTE(p_dbUser), '@', QUOTE(v_host),
                           IF(v_life IS NULL, ' PASSWORD EXPIRE DEFAULT',
                              CONCAT(' PASSWORD EXPIRE INTERVAL ', v_life, ' DAY'))));
END$$

/* leaver: lock the login (kept for auditing) and deactivate the staff record */
DROP PROCEDURE IF EXISTS sp_root_offboard_account$$
CREATE PROCEDURE sp_root_offboard_account(IN p_dbUser VARCHAR(32))
BEGIN
  CALL sp_acct_set_lock(p_dbUser, 1);
  UPDATE staff SET isActive = 0 WHERE db_user = p_dbUser;
END$$

/* later: really remove a locked login */
DROP PROCEDURE IF EXISTS sp_root_drop_account$$
CREATE PROCEDURE sp_root_drop_account(IN p_dbUser VARCHAR(32))
BEGIN
  DECLARE v_host VARCHAR(255) DEFAULT NULL;
  DECLARE v_locked VARCHAR(1) DEFAULT NULL;
  IF p_dbUser IN ('root', 'mysql.sys', 'mysql.session', 'mysql.infoschema') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'That account cannot be dropped here.';
  END IF;
  SELECT Host, account_locked INTO v_host, v_locked FROM mysql.user WHERE User = p_dbUser LIMIT 1;
  IF v_host IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No such login.';
  END IF;
  IF v_locked <> 'Y' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lock the login first (sp_root_offboard_account).';
  END IF;
  CALL sp_acct_exec(CONCAT('DROP USER ', QUOTE(p_dbUser), '@', QUOTE(v_host)));
  UPDATE staff SET db_user = NULL WHERE db_user = p_dbUser;
  UPDATE customer SET db_user = NULL WHERE db_user = p_dbUser;
END$$

/* "what can I use?" - every role gets this */
DROP PROCEDURE IF EXISTS sp_my_access$$
CREATE PROCEDURE sp_my_access()
BEGIN
  DECLARE v_user VARCHAR(32) DEFAULT fn_login_name();
  IF fn_is_root() THEN
    SELECT 'view' AS kind, table_name AS name
      FROM information_schema.views WHERE table_schema = 'bfl'
    UNION
    SELECT 'procedure', routine_name
      FROM information_schema.routines WHERE routine_schema = 'bfl' AND routine_type = 'PROCEDURE'
    ORDER BY 1, 2;
  ELSE
    SELECT 'view' AS kind, tp.TABLE_NAME AS name
      FROM information_schema.TABLE_PRIVILEGES tp
      JOIN mysql.role_edges re
        ON tp.GRANTEE = CONCAT('''', re.FROM_USER, '''@''', re.FROM_HOST, '''')
     WHERE re.TO_USER = v_user AND tp.TABLE_SCHEMA = 'bfl' AND tp.PRIVILEGE_TYPE = 'SELECT'
    UNION
    SELECT 'procedure', pp.Routine_name
      FROM mysql.procs_priv pp
      JOIN mysql.role_edges re
        ON pp.User = re.FROM_USER AND pp.Host = re.FROM_HOST
     WHERE re.TO_USER = v_user AND pp.Db = 'bfl' AND pp.Routine_type = 'PROCEDURE'
       AND FIND_IN_SET('Execute', pp.Proc_priv) > 0
    ORDER BY 1, 2;
  END IF;
END$$

DELIMITER ;

/* HR can see whether a login is locked / expired (drivers, mechanics, finance only) */
CREATE OR REPLACE VIEW v_hr_account_status AS
SELECT s.staffID, s.firstName, s.lastName,
       CASE WHEN d.staffID IS NOT NULL THEN 'driver' ELSE n.role END AS staffRole,
       s.db_user AS loginName,
       (u.account_locked = 'Y')   AS isLocked,
       (u.password_expired = 'Y') AS passwordExpired,
       u.password_last_changed
FROM staff s
LEFT JOIN driver d ON d.staffID = s.staffID
LEFT JOIN nonDriving n ON n.staffID = s.staffID
LEFT JOIN mysql.user u ON u.User = s.db_user
WHERE s.db_user IS NOT NULL
  AND (d.staffID IS NOT NULL OR n.role IN ('mechanic', 'finance'));

/* ---------------------------------------------------------------------
   5. PRIVILEGES: everything goes to the roles, never to people
   --------------------------------------------------------------------- */
/* ----- CUSTOMER ----- */
GRANT SELECT ON bfl.v_cust_my_payments TO customer_role;
GRANT SELECT ON bfl.v_cust_my_profile TO customer_role;
GRANT SELECT ON bfl.v_cust_my_trips TO customer_role;
GRANT SELECT ON bfl.v_ref_routes TO customer_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_cust_book_trip TO customer_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_cust_cancel_trip TO customer_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_cust_change_payment_method TO customer_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_cust_edit_trip TO customer_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_cust_get_quote TO customer_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_cust_make_payment TO customer_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_cust_update_profile TO customer_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_my_access TO customer_role;

/* ----- DRIVER ----- */
GRANT SELECT ON bfl.v_driver_my_current_trip TO driver_role;
GRANT SELECT ON bfl.v_driver_my_earnings TO driver_role;
GRANT SELECT ON bfl.v_driver_my_fuel_logs TO driver_role;
GRANT SELECT ON bfl.v_driver_my_profile TO driver_role;
GRANT SELECT ON bfl.v_driver_my_trips TO driver_role;
GRANT SELECT ON bfl.v_driver_my_upcoming_trips TO driver_role;
GRANT SELECT ON bfl.v_driver_my_vehicle TO driver_role;
GRANT SELECT ON bfl.v_driver_my_violations TO driver_role;
GRANT SELECT ON bfl.v_ref_routes TO driver_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_drv_accept_trip TO driver_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_drv_available_trips TO driver_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_drv_complete_trip TO driver_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_drv_correct_trip_entry TO driver_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_drv_log_fuel TO driver_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_drv_report_vehicle_issue TO driver_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_drv_start_trip TO driver_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_drv_withdraw_from_trip TO driver_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_my_access TO driver_role;

/* ----- MECHANIC ----- */
GRANT SELECT ON bfl.v_mech_due_soon TO mechanic_role;
GRANT SELECT ON bfl.v_mech_my_jobs TO mechanic_role;
GRANT SELECT ON bfl.v_mech_vehicle_history TO mechanic_role;
GRANT SELECT ON bfl.v_mech_vehicle_mileage TO mechanic_role;
GRANT SELECT ON bfl.v_mech_vehicle_status TO mechanic_role;
GRANT SELECT ON bfl.v_mech_workshop TO mechanic_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_mech_complete_maintenance TO mechanic_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_mech_start_maintenance TO mechanic_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_mech_update_maintenance TO mechanic_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_my_access TO mechanic_role;

/* ----- FINANCE ----- */
GRANT SELECT ON bfl.v_fin_customer_accounts TO finance_role;
GRANT SELECT ON bfl.v_fin_driver_wages TO finance_role;
GRANT SELECT ON bfl.v_fin_failed_payments TO finance_role;
GRANT SELECT ON bfl.v_fin_fuel_costs TO finance_role;
GRANT SELECT ON bfl.v_fin_insurance_costs TO finance_role;
GRANT SELECT ON bfl.v_fin_maintenance_costs TO finance_role;
GRANT SELECT ON bfl.v_fin_outstanding TO finance_role;
GRANT SELECT ON bfl.v_fin_payments TO finance_role;
GRANT SELECT ON bfl.v_fin_payroll TO finance_role;
GRANT SELECT ON bfl.v_fin_revenue_summary TO finance_role;
GRANT SELECT ON bfl.v_fin_trip_profitability TO finance_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_fin_add_fine TO finance_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_fin_record_payment TO finance_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_fin_set_payment_status TO finance_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_fin_update_payment TO finance_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_fin_void_payment TO finance_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_fin_waive_fine TO finance_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_my_access TO finance_role;

/* ----- HR ----- */
GRANT SELECT ON bfl.v_hr_account_status TO hr_role;
GRANT SELECT ON bfl.v_hr_driver_compliance TO hr_role;
GRANT SELECT ON bfl.v_hr_insurance TO hr_role;
GRANT SELECT ON bfl.v_hr_staff_directory TO hr_role;
GRANT SELECT ON bfl.v_hr_vehicles TO hr_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_hr_add_insurance TO hr_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_hr_create_account TO hr_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_hr_lock_account TO hr_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_hr_record_violation TO hr_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_hr_register_driver TO hr_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_hr_register_staff TO hr_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_hr_register_vehicle TO hr_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_hr_remove_driver TO hr_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_hr_renew_license TO hr_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_hr_unlock_account TO hr_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_hr_update_driver_distance TO hr_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_hr_update_insurance TO hr_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_hr_update_vehicle TO hr_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_my_access TO hr_role;

/* ----- REGISTRAR: can only sign a customer up ----- */
GRANT EXECUTE ON PROCEDURE bfl.sp_cust_register_account TO registrar_role;

/* ----- BACKUP: read-only. SHOW_ROUTINE lets mysqldump read procedures; RELOAD and
         REPLICATION CLIENT let it rotate/record the binary log; SELECT on the mysql
         schema lets it save accounts and grants. No write rights anywhere. ----- */
GRANT SELECT, SHOW VIEW, TRIGGER, EVENT, LOCK TABLES ON bfl.* TO backup_role;
GRANT SHOW_ROUTINE, RELOAD, REPLICATION CLIENT ON *.* TO backup_role;
GRANT SELECT ON mysql.* TO backup_role;

/* ---------------------------------------------------------------------
   6. SERVICE LOGINS (random passwords, printed once - write them down,
      then store the backup one with mysql_config_editor, see backup.bat)
   --------------------------------------------------------------------- */
CREATE USER IF NOT EXISTS 'registrar'@'%' IDENTIFIED BY RANDOM PASSWORD
  WITH MAX_USER_CONNECTIONS 5 MAX_QUERIES_PER_HOUR 500;
GRANT 'registrar_role' TO 'registrar'@'%';
SET DEFAULT ROLE 'registrar_role' TO 'registrar'@'%';

CREATE USER IF NOT EXISTS 'backup_svc'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT 'backup_role' TO 'backup_svc'@'localhost';
SET DEFAULT ROLE 'backup_role' TO 'backup_svc'@'localhost';
