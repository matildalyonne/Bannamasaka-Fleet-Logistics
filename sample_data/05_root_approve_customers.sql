/* 05_root_approve_customers.sql
   RUN AS: root
   Approves the 12 sign-ups (unlocks their logins).
*/
USE bfl;

CALL sp_root_approve_customer(1);
CALL sp_root_approve_customer(2);
CALL sp_root_approve_customer(3);
CALL sp_root_approve_customer(4);
CALL sp_root_approve_customer(5);
CALL sp_root_approve_customer(6);
CALL sp_root_approve_customer(7);
CALL sp_root_approve_customer(8);
CALL sp_root_approve_customer(9);
CALL sp_root_approve_customer(10);
CALL sp_root_approve_customer(11);
CALL sp_root_approve_customer(12);
