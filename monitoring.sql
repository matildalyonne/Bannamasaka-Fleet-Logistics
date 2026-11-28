/* =====================================================================
   monitoring.sql - who logged in, what changed, and the monthly review

   RUN AS root, AFTER users.sql. Safe to re-run.

   1. login_log + init_connect : remembers every login (survives restarts)
   2. audit triggers           : every insert / update / delete on the 12 data tables
                                 is written to audit_log with the person's login name
   3. connection_control       : MySQL plugin that counts failed logins per account
   4. root-only review views, and one command for the monthly review:
                                 CALL sp_root_monthly_review();
   5. statement log for short tests: CALL sp_root_statement_log(1); ... (0) to stop

   NOTE ON init_connect: it runs for every login except root. If an account's role
   lacks EXECUTE on sp_log_login, that account cannot connect at all. The grants in
   section 1 cover all seven roles. To switch the login log off in an emergency:
        SET PERSIST init_connect = '';
   ===================================================================== */
USE bfl;

/* ---------------------------------------------------------------------
   1. LOGIN LOG
   --------------------------------------------------------------------- */
CREATE TABLE IF NOT EXISTS login_log (
  loginID    BIGINT PRIMARY KEY AUTO_INCREMENT,
  dbUser     VARCHAR(32)  NOT NULL,
  clientHost VARCHAR(255) NOT NULL,
  loginTime  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_login_user_time (dbUser, loginTime)
);

DELIMITER $$
DROP PROCEDURE IF EXISTS sp_log_login$$
CREATE PROCEDURE sp_log_login()
BEGIN
  /* a logging problem must never stop someone logging in */
  DECLARE CONTINUE HANDLER FOR SQLEXCEPTION BEGIN END;
  INSERT INTO login_log(dbUser, clientHost)
  VALUES (SUBSTRING_INDEX(USER(), '@', 1), SUBSTRING_INDEX(USER(), '@', -1));
END$$
DELIMITER ;

GRANT EXECUTE ON PROCEDURE bfl.sp_log_login TO customer_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_log_login TO driver_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_log_login TO mechanic_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_log_login TO finance_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_log_login TO hr_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_log_login TO registrar_role;
GRANT EXECUTE ON PROCEDURE bfl.sp_log_login TO backup_role;

SET PERSIST init_connect = 'CALL bfl.sp_log_login()';

/* ---------------------------------------------------------------------
   2. AUDIT TRIGGERS (audit_log itself is append-only, see triggers.sql)
   --------------------------------------------------------------------- */
DROP TRIGGER IF EXISTS trg_aud_staff_ai;
CREATE TRIGGER trg_aud_staff_ai AFTER INSERT ON staff FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('insert', 'staff', NEW.staffID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_staff_au;
CREATE TRIGGER trg_aud_staff_au AFTER UPDATE ON staff FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('update', 'staff', NEW.staffID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_staff_ad;
CREATE TRIGGER trg_aud_staff_ad AFTER DELETE ON staff FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('delete', 'staff', OLD.staffID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_nondriving_ai;
CREATE TRIGGER trg_aud_nondriving_ai AFTER INSERT ON nonDriving FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('insert', 'nonDriving', NEW.staffID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_nondriving_au;
CREATE TRIGGER trg_aud_nondriving_au AFTER UPDATE ON nonDriving FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('update', 'nonDriving', NEW.staffID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_nondriving_ad;
CREATE TRIGGER trg_aud_nondriving_ad AFTER DELETE ON nonDriving FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('delete', 'nonDriving', OLD.staffID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_driver_ai;
CREATE TRIGGER trg_aud_driver_ai AFTER INSERT ON driver FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('insert', 'driver', NEW.staffID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_driver_au;
CREATE TRIGGER trg_aud_driver_au AFTER UPDATE ON driver FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('update', 'driver', NEW.staffID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_driver_ad;
CREATE TRIGGER trg_aud_driver_ad AFTER DELETE ON driver FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('delete', 'driver', OLD.staffID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_vehicle_ai;
CREATE TRIGGER trg_aud_vehicle_ai AFTER INSERT ON vehicle FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('insert', 'vehicle', NEW.vehicleID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_vehicle_au;
CREATE TRIGGER trg_aud_vehicle_au AFTER UPDATE ON vehicle FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('update', 'vehicle', NEW.vehicleID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_vehicle_ad;
CREATE TRIGGER trg_aud_vehicle_ad AFTER DELETE ON vehicle FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('delete', 'vehicle', OLD.vehicleID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_customer_ai;
CREATE TRIGGER trg_aud_customer_ai AFTER INSERT ON customer FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('insert', 'customer', NEW.customerID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_customer_au;
CREATE TRIGGER trg_aud_customer_au AFTER UPDATE ON customer FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('update', 'customer', NEW.customerID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_customer_ad;
CREATE TRIGGER trg_aud_customer_ad AFTER DELETE ON customer FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('delete', 'customer', OLD.customerID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_route_ai;
CREATE TRIGGER trg_aud_route_ai AFTER INSERT ON route FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('insert', 'route', NEW.routeID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_route_au;
CREATE TRIGGER trg_aud_route_au AFTER UPDATE ON route FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('update', 'route', NEW.routeID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_route_ad;
CREATE TRIGGER trg_aud_route_ad AFTER DELETE ON route FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('delete', 'route', OLD.routeID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_trip_ai;
CREATE TRIGGER trg_aud_trip_ai AFTER INSERT ON trip FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('insert', 'trip', NEW.tripID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_trip_au;
CREATE TRIGGER trg_aud_trip_au AFTER UPDATE ON trip FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('update', 'trip', NEW.tripID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_trip_ad;
CREATE TRIGGER trg_aud_trip_ad AFTER DELETE ON trip FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('delete', 'trip', OLD.tripID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_log_ai;
CREATE TRIGGER trg_aud_log_ai AFTER INSERT ON log FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('insert', 'log', NEW.logID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_log_au;
CREATE TRIGGER trg_aud_log_au AFTER UPDATE ON log FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('update', 'log', NEW.logID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_log_ad;
CREATE TRIGGER trg_aud_log_ad AFTER DELETE ON log FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('delete', 'log', OLD.logID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_fuellog_ai;
CREATE TRIGGER trg_aud_fuellog_ai AFTER INSERT ON fuelLog FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('insert', 'fuelLog', NEW.logID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_fuellog_au;
CREATE TRIGGER trg_aud_fuellog_au AFTER UPDATE ON fuelLog FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('update', 'fuelLog', NEW.logID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_fuellog_ad;
CREATE TRIGGER trg_aud_fuellog_ad AFTER DELETE ON fuelLog FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('delete', 'fuelLog', OLD.logID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_maintenance_ai;
CREATE TRIGGER trg_aud_maintenance_ai AFTER INSERT ON maintenance FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('insert', 'maintenance', NEW.logID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_maintenance_au;
CREATE TRIGGER trg_aud_maintenance_au AFTER UPDATE ON maintenance FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('update', 'maintenance', NEW.logID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_maintenance_ad;
CREATE TRIGGER trg_aud_maintenance_ad AFTER DELETE ON maintenance FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('delete', 'maintenance', OLD.logID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_insurance_ai;
CREATE TRIGGER trg_aud_insurance_ai AFTER INSERT ON insurance FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('insert', 'insurance', NEW.policyID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_insurance_au;
CREATE TRIGGER trg_aud_insurance_au AFTER UPDATE ON insurance FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('update', 'insurance', NEW.policyID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_insurance_ad;
CREATE TRIGGER trg_aud_insurance_ad AFTER DELETE ON insurance FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('delete', 'insurance', OLD.policyID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_payment_ai;
CREATE TRIGGER trg_aud_payment_ai AFTER INSERT ON payment FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('insert', 'payment', NEW.paymentID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_payment_au;
CREATE TRIGGER trg_aud_payment_au AFTER UPDATE ON payment FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('update', 'payment', NEW.paymentID, fn_actor_staff(), NOW(), USER());

DROP TRIGGER IF EXISTS trg_aud_payment_ad;
CREATE TRIGGER trg_aud_payment_ad AFTER DELETE ON payment FOR EACH ROW
  INSERT INTO audit_log(action, tableName, recordID, userID, timestamp, dbUser)
  VALUES ('delete', 'payment', OLD.paymentID, fn_actor_staff(), NOW(), USER());
/* ---------------------------------------------------------------------
   3. FAILED-LOGIN COUNTER (MySQL's connection_control plugin)
   Windows loads connection_control.dll, Linux connection_control.so; picked automatically.
   --------------------------------------------------------------------- */
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_tmp_install_connection_control$$
CREATE PROCEDURE sp_tmp_install_connection_control()
BEGIN
  DECLARE v_lib VARCHAR(40) DEFAULT IF(@@version_compile_os LIKE 'Win%', 'connection_control.dll', 'connection_control.so');
  IF NOT EXISTS (SELECT 1 FROM information_schema.PLUGINS WHERE PLUGIN_NAME = 'CONNECTION_CONTROL') THEN
    CALL sp_acct_exec(CONCAT('INSTALL PLUGIN CONNECTION_CONTROL SONAME ', QUOTE(v_lib)));
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.PLUGINS WHERE PLUGIN_NAME = 'CONNECTION_CONTROL_FAILED_LOGIN_ATTEMPTS') THEN
    CALL sp_acct_exec(CONCAT('INSTALL PLUGIN CONNECTION_CONTROL_FAILED_LOGIN_ATTEMPTS SONAME ', QUOTE(v_lib)));
  END IF;
END$$
DELIMITER ;
CALL sp_tmp_install_connection_control();
DROP PROCEDURE sp_tmp_install_connection_control;

/* the plugin slows repeated wrong passwords; cap the delay at one minute */
SET PERSIST connection_control_max_connection_delay = 60000;

/* ---------------------------------------------------------------------
   4. ROOT-ONLY REVIEW VIEWS (not granted to any role)
   --------------------------------------------------------------------- */
CREATE OR REPLACE VIEW v_root_accounts AS
SELECT u.User AS loginName, u.Host AS allowedFrom,
       (u.account_locked = 'Y')   AS isLocked,
       (u.password_expired = 'Y') AS passwordExpired,
       u.password_last_changed, u.password_lifetime,
       (SELECT GROUP_CONCAT(re.FROM_USER) FROM mysql.role_edges re
         WHERE re.TO_USER = u.User AND re.TO_HOST = u.Host) AS roles,
       (SELECT MAX(l.loginTime) FROM login_log l WHERE l.dbUser = u.User) AS lastLogin
FROM mysql.user u
WHERE u.User NOT IN ('mysql.sys', 'mysql.session', 'mysql.infoschema')
  AND u.User NOT LIKE '%\_role';

CREATE OR REPLACE VIEW v_root_role_assignments AS
SELECT re.TO_USER AS loginName, re.TO_HOST AS allowedFrom, re.FROM_USER AS role
FROM mysql.role_edges re;

/* anything that holds more than its role should: global rights, whole-schema rights, or
   rights on a base table. Allowed: root, the three MySQL system accounts, backup_role. */
CREATE OR REPLACE VIEW v_root_danger_accounts AS
SELECT GRANTEE AS account, 'global' AS scope, GROUP_CONCAT(PRIVILEGE_TYPE) AS privileges
FROM information_schema.USER_PRIVILEGES
WHERE PRIVILEGE_TYPE <> 'USAGE'
  AND GRANTEE NOT IN ('''root''@''localhost''', '''mysql.sys''@''localhost''',
                      '''mysql.session''@''localhost''', '''mysql.infoschema''@''localhost''',
                      '''backup_role''@''%''')
GROUP BY GRANTEE
UNION ALL
SELECT GRANTEE, CONCAT('schema ', TABLE_SCHEMA), GROUP_CONCAT(PRIVILEGE_TYPE)
FROM information_schema.SCHEMA_PRIVILEGES
WHERE GRANTEE NOT IN ('''root''@''localhost''', '''mysql.sys''@''localhost''',
                      '''mysql.session''@''localhost''', '''mysql.infoschema''@''localhost''',
                      '''backup_role''@''%''')
GROUP BY GRANTEE, TABLE_SCHEMA
UNION ALL
SELECT tp.GRANTEE, CONCAT('table ', tp.TABLE_SCHEMA, '.', tp.TABLE_NAME), GROUP_CONCAT(tp.PRIVILEGE_TYPE)
FROM information_schema.TABLE_PRIVILEGES tp
JOIN information_schema.TABLES t
  ON t.TABLE_SCHEMA = tp.TABLE_SCHEMA AND t.TABLE_NAME = tp.TABLE_NAME
WHERE t.TABLE_TYPE = 'BASE TABLE' AND tp.TABLE_SCHEMA = 'bfl'
  AND tp.GRANTEE NOT IN ('''root''@''localhost''', '''backup_role''@''%''')
GROUP BY tp.GRANTEE, tp.TABLE_SCHEMA, tp.TABLE_NAME;

CREATE OR REPLACE VIEW v_root_open_hosts AS
SELECT User AS loginName, Host AS allowedFrom
FROM mysql.user
WHERE Host = '%' AND User NOT LIKE '%\_role';

CREATE OR REPLACE VIEW v_root_inactive_accounts AS
SELECT loginName, allowedFrom, isLocked, lastLogin
FROM v_root_accounts
WHERE lastLogin IS NULL OR lastLogin < NOW() - INTERVAL 30 DAY;

CREATE OR REPLACE VIEW v_root_connected_accounts AS
SELECT USER AS loginName, HOST AS clientHost, CURRENT_CONNECTIONS, TOTAL_CONNECTIONS
FROM performance_schema.accounts
WHERE USER IS NOT NULL;

CREATE OR REPLACE VIEW v_root_failed_logins AS
SELECT USERHOST AS account, FAILED_ATTEMPTS
FROM information_schema.CONNECTION_CONTROL_FAILED_LOGIN_ATTEMPTS;

CREATE OR REPLACE VIEW v_root_statement_log AS
SELECT event_time, user_host, command_type, CAST(argument AS CHAR) AS statementText
FROM mysql.general_log
ORDER BY event_time DESC
LIMIT 500;

DELIMITER $$

/* one command for the monthly review */
DROP PROCEDURE IF EXISTS sp_root_monthly_review$$
CREATE PROCEDURE sp_root_monthly_review()
BEGIN
  SELECT '1. ACCOUNTS: status, roles, last login' AS section;
  SELECT * FROM v_root_accounts ORDER BY loginName;
  SELECT '2. ROLE ASSIGNMENTS' AS section;
  SELECT * FROM v_root_role_assignments ORDER BY loginName;
  SELECT '3. DANGER LIST (should be empty)' AS section;
  SELECT * FROM v_root_danger_accounts;
  SELECT '4. ACCOUNTS ALLOWED FROM ANY HOST (%): check against account_policy' AS section;
  SELECT * FROM v_root_open_hosts ORDER BY loginName;
  SELECT '5. INACTIVE 30+ DAYS OR NEVER LOGGED IN' AS section;
  SELECT * FROM v_root_inactive_accounts ORDER BY loginName;
  SELECT '6. FAILED LOGINS SINCE SERVER START' AS section;
  SELECT * FROM v_root_failed_logins;
  SELECT '7. CONNECTED SINCE SERVER START' AS section;
  SELECT * FROM v_root_connected_accounts ORDER BY loginName;
END$$

/* record every statement, for short tests only: it slows the server and grows fast */
DROP PROCEDURE IF EXISTS sp_root_statement_log$$
CREATE PROCEDURE sp_root_statement_log(IN p_on TINYINT)
BEGIN
  IF p_on = 1 THEN
    SET GLOBAL log_output = 'TABLE';
    SET GLOBAL general_log = 'ON';
  ELSE
    SET GLOBAL general_log = 'OFF';
  END IF;
END$$

DELIMITER ;
