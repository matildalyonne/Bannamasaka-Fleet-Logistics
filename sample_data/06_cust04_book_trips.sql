/* 06_cust04_book_trips.sql
   RUN AS: cust4 (Pearl Beverages Uganda)
   Books 6 trips. Pickup times are slotted 7 hours apart per driver so no two bookings overlap;
   the driver records the real (past) times when starting each trip.
*/
USE bfl;


-- trip 30 [completed] drv12 / UF741ES / Industrial Area,UG -> Kampala,UG / 430 kg / 14 km / UGX 71500
CALL sp_cust_book_trip(4, NOW() + INTERVAL 21 HOUR, 'Industrial Area,UG', 'Kampala,UG', 430, 14, 10, 3, 12);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 71500);   -- pays in full up front

-- trip 31 [completed] drv13 / UF326BC / Kampala,UG -> Mukono,UG / 750 kg / 22 km / UGX 83500
CALL sp_cust_book_trip(4, NOW() + INTERVAL 28 HOUR, 'Kampala,UG', 'Mukono,UG', 750, 22, 9, 4, 13);

-- trip 32 [completed] drv14 / UD009ZU / Masaka,UG -> Kampala,UG / 800 kg / 130 km / UGX 245500
CALL sp_cust_book_trip(4, NOW() + INTERVAL 35 HOUR, 'Masaka,UG', 'Kampala,UG', 800, 130, 3, 5, 14);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 245500);   -- pays in full up front

-- trip 33 [enroute] drv15 / UF971UG / Mbarara,UG -> Kampala,UG / 1250 kg / 270 km / UGX 456000
CALL sp_cust_book_trip(4, NOW() + INTERVAL 42 HOUR, 'Mbarara,UG', 'Kampala,UG', 1250, 270, 4, 6, 15);

-- trip 34 [pending] drv17 / UC897LF / Masaka,UG -> Kampala,UG / 6050 kg / 130 km / UGX 248500
CALL sp_cust_book_trip(4, NOW() + INTERVAL 35 HOUR, 'Masaka,UG', 'Kampala,UG', 6050, 130, 3, 8, 17);

-- trip 35 [completed] drv22 / UC001KU / Kampala,UG -> Mbarara,UG / 8750 kg / 270 km / UGX 459500
CALL sp_cust_book_trip(4, NOW() + INTERVAL 21 HOUR, 'Kampala,UG', 'Mbarara,UG', 8750, 270, 4, 13, 22);
