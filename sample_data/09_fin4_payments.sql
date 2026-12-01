/* 09_fin4_payments.sql
   RUN AS: fin4 (Joseph Ssali)
   Reconciles payments for completed trips (right method and the date the money arrived).
   A reason is required to edit a completed payment. Even trip numbers, plus deposits, fines and a failed attempt.
*/
USE bfl;

CALL sp_fin_update_payment(2, NULL, 'cash', CURDATE() - INTERVAL 19 DAY, 'Reconciled against receipt');   -- trip 2
CALL sp_fin_update_payment(8, NULL, 'card', CURDATE() - INTERVAL 19 DAY, 'Reconciled against receipt');   -- trip 8
CALL sp_fin_update_payment(10, NULL, 'card', CURDATE() - INTERVAL 34 DAY, 'Reconciled against receipt');   -- trip 10
CALL sp_fin_update_payment(12, NULL, 'mobile money', CURDATE() - INTERVAL 65 DAY, 'Reconciled against receipt');   -- trip 12
CALL sp_fin_update_payment(14, NULL, 'mobile money', CURDATE(), 'Reconciled against receipt');   -- trip 14
CALL sp_fin_update_payment(16, NULL, 'card', CURDATE() - INTERVAL 8 DAY, 'Reconciled against receipt');   -- trip 16
CALL sp_fin_update_payment(22, NULL, 'cash', CURDATE() - INTERVAL 3 DAY, 'Reconciled against receipt');   -- trip 22
CALL sp_fin_update_payment(24, NULL, 'mobile money', CURDATE() - INTERVAL 23 DAY, 'Reconciled against receipt');   -- trip 24
CALL sp_fin_update_payment(26, NULL, 'card', CURDATE() - INTERVAL 58 DAY, 'Reconciled against receipt');   -- trip 26
CALL sp_fin_update_payment(28, NULL, 'cash', CURDATE() - INTERVAL 41 DAY, 'Reconciled against receipt');   -- trip 28
CALL sp_fin_update_payment(30, NULL, 'mobile money', CURDATE() - INTERVAL 52 DAY, 'Reconciled against receipt');   -- trip 30
CALL sp_fin_update_payment(32, NULL, 'card', CURDATE() - INTERVAL 28 DAY, 'Reconciled against receipt');   -- trip 32
CALL sp_fin_update_payment(36, NULL, 'cash', CURDATE() - INTERVAL 48 DAY, 'Reconciled against receipt');   -- trip 36
CALL sp_fin_update_payment(38, NULL, 'card', CURDATE() - INTERVAL 65 DAY, 'Reconciled against receipt');   -- trip 38
CALL sp_fin_update_payment(40, NULL, 'card', CURDATE() - INTERVAL 15 DAY, 'Reconciled against receipt');   -- trip 40
CALL sp_fin_update_payment(42, NULL, 'cash', CURDATE() - INTERVAL 37 DAY, 'Reconciled against receipt');   -- trip 42
CALL sp_fin_update_payment(44, NULL, 'cash', CURDATE() - INTERVAL 4 DAY, 'Reconciled against receipt');   -- trip 44
CALL sp_fin_update_payment(46, NULL, 'mobile money', CURDATE() - INTERVAL 4 DAY, 'Reconciled against receipt');   -- trip 46
CALL sp_fin_update_payment(48, NULL, 'card', CURDATE() - INTERVAL 36 DAY, 'Reconciled against receipt');   -- trip 48
CALL sp_fin_update_payment(50, NULL, 'card', CURDATE() - INTERVAL 35 DAY, 'Reconciled against receipt');   -- trip 50
CALL sp_fin_update_payment(52, NULL, 'mobile money', CURDATE() - INTERVAL 62 DAY, 'Reconciled against receipt');   -- trip 52
CALL sp_fin_update_payment(54, NULL, 'mobile money', CURDATE(), 'Reconciled against receipt');   -- trip 54
CALL sp_fin_update_payment(56, NULL, 'mobile money', CURDATE(), 'Reconciled against receipt');   -- trip 56
CALL sp_fin_update_payment(58, NULL, 'cash', CURDATE() - INTERVAL 1 DAY, 'Reconciled against receipt');   -- trip 58
CALL sp_fin_update_payment(62, NULL, 'card', CURDATE() - INTERVAL 5 DAY, 'Reconciled against receipt');   -- trip 62
CALL sp_fin_update_payment(64, NULL, 'mobile money', CURDATE(), 'Reconciled against receipt');   -- trip 64
CALL sp_fin_update_payment(66, NULL, 'mobile money', CURDATE() - INTERVAL 13 DAY, 'Reconciled against receipt');   -- trip 66
CALL sp_fin_update_payment(68, NULL, 'mobile money', CURDATE() - INTERVAL 43 DAY, 'Reconciled against receipt');   -- trip 68
CALL sp_fin_update_payment(70, NULL, 'cash', CURDATE() - INTERVAL 26 DAY, 'Reconciled against receipt');   -- trip 70
CALL sp_fin_update_payment(72, NULL, 'card', CURDATE() - INTERVAL 47 DAY, 'Reconciled against receipt');   -- trip 72
CALL sp_fin_update_payment(74, NULL, 'cash', CURDATE() - INTERVAL 3 DAY, 'Reconciled against receipt');   -- trip 74
CALL sp_fin_update_payment(76, NULL, 'mobile money', CURDATE() - INTERVAL 44 DAY, 'Reconciled against receipt');   -- trip 76
CALL sp_fin_update_payment(80, NULL, 'mobile money', CURDATE() - INTERVAL 4 DAY, 'Reconciled against receipt');   -- trip 80
CALL sp_fin_update_payment(82, NULL, 'cash', CURDATE() - INTERVAL 23 DAY, 'Reconciled against receipt');   -- trip 82
CALL sp_fin_update_payment(84, NULL, 'cash', CURDATE() - INTERVAL 12 DAY, 'Reconciled against receipt');   -- trip 84
CALL sp_fin_update_payment(88, NULL, 'mobile money', CURDATE() - INTERVAL 28 DAY, 'Reconciled against receipt');   -- trip 88
CALL sp_fin_update_payment(90, NULL, 'mobile money', CURDATE() - INTERVAL 39 DAY, 'Reconciled against receipt');   -- trip 90
CALL sp_fin_update_payment(92, NULL, 'cash', CURDATE() - INTERVAL 15 DAY, 'Reconciled against receipt');   -- trip 92
CALL sp_fin_update_payment(94, NULL, 'card', CURDATE() - INTERVAL 18 DAY, 'Reconciled against receipt');   -- trip 94
CALL sp_fin_update_payment(96, NULL, 'mobile money', CURDATE() - INTERVAL 5 DAY, 'Reconciled against receipt');   -- trip 96
CALL sp_fin_update_payment(98, NULL, 'card', CURDATE() - INTERVAL 66 DAY, 'Reconciled against receipt');   -- trip 98
CALL sp_fin_update_payment(102, NULL, 'cash', CURDATE() - INTERVAL 5 DAY, 'Reconciled against receipt');   -- trip 102
CALL sp_fin_update_payment(104, NULL, 'mobile money', CURDATE() - INTERVAL 52 DAY, 'Reconciled against receipt');   -- trip 104
CALL sp_fin_update_payment(106, NULL, 'mobile money', CURDATE() - INTERVAL 41 DAY, 'Reconciled against receipt');   -- trip 106
CALL sp_fin_update_payment(108, NULL, 'mobile money', CURDATE() - INTERVAL 53 DAY, 'Reconciled against receipt');   -- trip 108
CALL sp_fin_update_payment(112, NULL, 'mobile money', CURDATE() - INTERVAL 11 DAY, 'Reconciled against receipt');   -- trip 112
CALL sp_fin_update_payment(114, NULL, 'cash', CURDATE() - INTERVAL 3 DAY, 'Reconciled against receipt');   -- trip 114
CALL sp_fin_update_payment(116, NULL, 'mobile money', CURDATE(), 'Reconciled against receipt');   -- trip 116

-- deposits (30%) on upcoming trips: recorded as pending because they are below the trip price
CALL sp_fin_record_payment(107, 25050, 'mobile money', CURDATE());   -- payment 117
CALL sp_fin_record_payment(21, 51150, 'mobile money', CURDATE());   -- payment 118
CALL sp_fin_record_payment(4, 33450, 'mobile money', CURDATE());   -- payment 119
CALL sp_fin_record_payment(60, 136950, 'mobile money', CURDATE());   -- payment 120
CALL sp_fin_set_payment_status(117, 'completed');   -- deposit cleared
CALL sp_fin_set_payment_status(118, 'failed');      -- bounced
CALL sp_fin_set_payment_status(118, 'pending');     -- customer retries
CALL sp_fin_set_payment_status(119, 'failed');      -- bounced, not retried yet

-- fines
CALL sp_fin_record_payment(37, 50000, 'cash', CURDATE());   -- payment 121: cancellation fine, trip 37
CALL sp_fin_set_payment_status(121, 'completed');
CALL sp_fin_waive_fine(20);   -- goodwill: route-change fine waived on trip 20
CALL sp_fin_add_fine(39, 30000, 'Late delivery');   -- trip 39
CALL sp_fin_add_fine(115, 30000, 'Late delivery');   -- trip 115
