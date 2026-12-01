/* 09_fin3_payments.sql
   RUN AS: fin3 (Fatuma Nabirye)
   Reconciles payments for completed trips (right method and the date the money arrived).
   A reason is required to edit a completed payment. Odd trip numbers.
*/
USE bfl;

CALL sp_fin_update_payment(1, NULL, 'mobile money', CURDATE() - INTERVAL 17 DAY, 'Reconciled against receipt');   -- trip 1
CALL sp_fin_update_payment(3, NULL, 'cash', CURDATE() - INTERVAL 40 DAY, 'Reconciled against receipt');   -- trip 3
CALL sp_fin_update_payment(5, NULL, 'mobile money', CURDATE(), 'Reconciled against receipt');   -- trip 5
CALL sp_fin_update_payment(7, NULL, 'card', CURDATE() - INTERVAL 22 DAY, 'Reconciled against receipt');   -- trip 7
CALL sp_fin_update_payment(11, NULL, 'mobile money', CURDATE() - INTERVAL 14 DAY, 'Reconciled against receipt');   -- trip 11
CALL sp_fin_update_payment(13, NULL, 'cash', CURDATE() - INTERVAL 42 DAY, 'Reconciled against receipt');   -- trip 13
CALL sp_fin_update_payment(17, NULL, 'card', CURDATE() - INTERVAL 20 DAY, 'Reconciled against receipt');   -- trip 17
CALL sp_fin_update_payment(23, NULL, 'card', CURDATE() - INTERVAL 19 DAY, 'Reconciled against receipt');   -- trip 23
CALL sp_fin_update_payment(31, NULL, 'mobile money', CURDATE() - INTERVAL 33 DAY, 'Reconciled against receipt');   -- trip 31
CALL sp_fin_update_payment(35, NULL, 'card', CURDATE() - INTERVAL 32 DAY, 'Reconciled against receipt');   -- trip 35
CALL sp_fin_update_payment(39, NULL, 'cash', CURDATE() - INTERVAL 39 DAY, 'Reconciled against receipt');   -- trip 39
CALL sp_fin_update_payment(41, NULL, 'card', CURDATE() - INTERVAL 10 DAY, 'Reconciled against receipt');   -- trip 41
CALL sp_fin_update_payment(43, NULL, 'mobile money', CURDATE(), 'Reconciled against receipt');   -- trip 43
CALL sp_fin_update_payment(45, NULL, 'cash', CURDATE() - INTERVAL 16 DAY, 'Reconciled against receipt');   -- trip 45
CALL sp_fin_update_payment(47, NULL, 'mobile money', CURDATE() - INTERVAL 38 DAY, 'Reconciled against receipt');   -- trip 47
CALL sp_fin_update_payment(49, NULL, 'cash', CURDATE() - INTERVAL 54 DAY, 'Reconciled against receipt');   -- trip 49
CALL sp_fin_update_payment(53, NULL, 'card', CURDATE() - INTERVAL 12 DAY, 'Reconciled against receipt');   -- trip 53
CALL sp_fin_update_payment(57, NULL, 'mobile money', CURDATE() - INTERVAL 51 DAY, 'Reconciled against receipt');   -- trip 57
CALL sp_fin_update_payment(59, NULL, 'mobile money', CURDATE() - INTERVAL 74 DAY, 'Reconciled against receipt');   -- trip 59
CALL sp_fin_update_payment(61, NULL, 'mobile money', CURDATE() - INTERVAL 37 DAY, 'Reconciled against receipt');   -- trip 61
CALL sp_fin_update_payment(65, NULL, 'mobile money', CURDATE() - INTERVAL 30 DAY, 'Reconciled against receipt');   -- trip 65
CALL sp_fin_update_payment(69, NULL, 'mobile money', CURDATE(), 'Reconciled against receipt');   -- trip 69
CALL sp_fin_update_payment(73, NULL, 'card', CURDATE() - INTERVAL 29 DAY, 'Reconciled against receipt');   -- trip 73
CALL sp_fin_update_payment(75, NULL, 'card', CURDATE() - INTERVAL 13 DAY, 'Reconciled against receipt');   -- trip 75
CALL sp_fin_update_payment(77, NULL, 'mobile money', CURDATE() - INTERVAL 13 DAY, 'Reconciled against receipt');   -- trip 77
CALL sp_fin_update_payment(79, NULL, 'mobile money', CURDATE(), 'Reconciled against receipt');   -- trip 79
CALL sp_fin_update_payment(81, NULL, 'cash', CURDATE(), 'Reconciled against receipt');   -- trip 81
CALL sp_fin_update_payment(83, NULL, 'mobile money', CURDATE() - INTERVAL 17 DAY, 'Reconciled against receipt');   -- trip 83
CALL sp_fin_update_payment(87, NULL, 'cash', CURDATE() - INTERVAL 47 DAY, 'Reconciled against receipt');   -- trip 87
CALL sp_fin_update_payment(89, NULL, 'card', CURDATE() - INTERVAL 15 DAY, 'Reconciled against receipt');   -- trip 89
CALL sp_fin_update_payment(91, NULL, 'mobile money', CURDATE() - INTERVAL 31 DAY, 'Reconciled against receipt');   -- trip 91
CALL sp_fin_update_payment(93, NULL, 'card', CURDATE() - INTERVAL 16 DAY, 'Reconciled against receipt');   -- trip 93
CALL sp_fin_update_payment(95, NULL, 'mobile money', CURDATE() - INTERVAL 42 DAY, 'Reconciled against receipt');   -- trip 95
CALL sp_fin_update_payment(97, NULL, 'mobile money', CURDATE() - INTERVAL 3 DAY, 'Reconciled against receipt');   -- trip 97
CALL sp_fin_update_payment(99, NULL, 'cash', CURDATE() - INTERVAL 48 DAY, 'Reconciled against receipt');   -- trip 99
CALL sp_fin_update_payment(101, NULL, 'mobile money', CURDATE() - INTERVAL 31 DAY, 'Reconciled against receipt');   -- trip 101
CALL sp_fin_update_payment(103, NULL, 'mobile money', CURDATE(), 'Reconciled against receipt');   -- trip 103
CALL sp_fin_update_payment(105, NULL, 'mobile money', CURDATE() - INTERVAL 19 DAY, 'Reconciled against receipt');   -- trip 105
CALL sp_fin_update_payment(109, NULL, 'mobile money', CURDATE() - INTERVAL 30 DAY, 'Reconciled against receipt');   -- trip 109
CALL sp_fin_update_payment(111, NULL, 'card', CURDATE() - INTERVAL 55 DAY, 'Reconciled against receipt');   -- trip 111
CALL sp_fin_update_payment(113, NULL, 'card', CURDATE() - INTERVAL 15 DAY, 'Reconciled against receipt');   -- trip 113
CALL sp_fin_update_payment(115, NULL, 'mobile money', CURDATE() - INTERVAL 36 DAY, 'Reconciled against receipt');   -- trip 115
