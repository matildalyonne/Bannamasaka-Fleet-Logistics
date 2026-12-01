/* 06_cust03_book_trips.sql
   RUN AS: cust3 (Kyambogo Building Supplies)
   Books 10 trips. Pickup times are slotted 7 hours apart per driver so no two bookings overlap;
   the driver records the real (past) times when starting each trip.
*/
USE bfl;


-- trip 20 [enroute] drv12 / UF741ES / Nakawa,UG -> Kampala,UG / 230 kg / 24 km / UGX 86500
CALL sp_cust_book_trip(3, NOW() + INTERVAL 56 HOUR, 'Nakawa,UG', 'Kampala,UG', 230, 24, 10, 3, 12);

-- trip 21 [pending] drv13 / UF326BC / Jinja,UG -> Kampala,UG / 550 kg / 80 km / UGX 170500
CALL sp_cust_book_trip(3, NOW() + INTERVAL 63 HOUR, 'Jinja,UG', 'Kampala,UG', 550, 80, 2, 4, 13);
SET @t = (SELECT MAX(tripID) FROM v_cust_my_trips);
CALL sp_cust_edit_trip(3, @t, NOW() + INTERVAL 64 HOUR, NULL);   -- pickup moved back an hour

-- trip 22 [completed] drv14 / UD009ZU / Kampala,UG -> Mukono,UG / 1800 kg / 22 km / UGX 84000
CALL sp_cust_book_trip(3, NOW() + INTERVAL 49 HOUR, 'Kampala,UG', 'Mukono,UG', 1800, 22, 9, 5, 14);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 84000);   -- pays in full up front

-- trip 23 [completed] drv17 / UC897LF / Mbale,UG -> Kampala,UG / 2550 kg / 230 km / UGX 396500
CALL sp_cust_book_trip(3, NOW() + INTERVAL 21 HOUR, 'Mbale,UG', 'Kampala,UG', 2550, 230, 5, 8, 17);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 396500);   -- pays in full up front

-- trip 24 [completed] drv21 / UF981DS / Kampala,UG -> Jinja,UG / 11400 kg / 80 km / UGX 176000
CALL sp_cust_book_trip(3, NOW() + INTERVAL 28 HOUR, 'Kampala,UG', 'Jinja,UG', 11400, 80, 2, 12, 21);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 176000);   -- pays in full up front

-- trip 25 [pending] drv21 / UF981DS / Mbale,UG -> Kampala,UG / 11350 kg / 230 km / UGX 401000
CALL sp_cust_book_trip(3, NOW() + INTERVAL 63 HOUR, 'Mbale,UG', 'Kampala,UG', 11350, 230, 5, 12, 21);

-- trip 26 [completed] drv23 / UE568EA / Kampala,UG -> Mbale,UG / 19850 kg / 230 km / UGX 405000
CALL sp_cust_book_trip(3, NOW() + INTERVAL 7 HOUR, 'Kampala,UG', 'Mbale,UG', 19850, 230, 5, 14, 23);

-- trip 27 [enroute] drv25 / UH282NR / Masaka,UG -> Kampala,UG / 25050 kg / 130 km / UGX 258000
CALL sp_cust_book_trip(3, NOW() + INTERVAL 49 HOUR, 'Masaka,UG', 'Kampala,UG', 25050, 130, 3, 16, 25);

-- trip 28 [completed] drv26 / UD323YR / Kampala,UG -> Gulu,UG / 15100 kg / 340 km / UGX 568000
CALL sp_cust_book_trip(3, NOW() + INTERVAL 7 HOUR, 'Kampala,UG', 'Gulu,UG', 15100, 340, 6, 17, 26);

-- trip 29 [cancelled] drv27 / UB975UR / Kampala,UG -> Gulu,UG / 16100 kg / 340 km / UGX 568500
CALL sp_cust_book_trip(3, NOW() + INTERVAL 300 HOUR, 'Kampala,UG', 'Gulu,UG', 16100, 340, 6, 18, 27);
SET @t = (SELECT MAX(tripID) FROM v_cust_my_trips);
CALL sp_cust_cancel_trip(3, @t);   -- changed their mind: free cancel while pending
