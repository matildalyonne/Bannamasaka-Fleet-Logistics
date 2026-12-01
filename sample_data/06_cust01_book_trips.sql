/* 06_cust01_book_trips.sql
   RUN AS: cust1 (Mukwano Traders Ltd)
   Books 11 trips. Pickup times are slotted 7 hours apart per driver so no two bookings overlap;
   the driver records the real (past) times when starting each trip.
*/
USE bfl;


-- trip 1 [completed] drv10 / UC283HZ / Makindye,UG -> Kampala,UG / 130 kg / 21 km / UGX 82000
CALL sp_cust_book_trip(1, NOW() + INTERVAL 28 HOUR, 'Makindye,UG', 'Kampala,UG', 130, 21, 10, 1, 10);

-- trip 2 [completed] drv12 / UF741ES / Kampala,UG -> Kololo,UG / 680 kg / 11 km / UGX 67000
CALL sp_cust_book_trip(1, NOW() + INTERVAL 42 HOUR, 'Kampala,UG', 'Kololo,UG', 680, 11, 10, 3, 12);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 67000);   -- pays in full up front

-- trip 3 [completed] drv13 / UF326BC / Entebbe,UG -> Kampala,UG / 1350 kg / 40 km / UGX 111000
CALL sp_cust_book_trip(1, NOW() + INTERVAL 21 HOUR, 'Entebbe,UG', 'Kampala,UG', 1350, 40, 1, 4, 13);

-- trip 4 [pending] drv15 / UF971UG / Entebbe,UG -> Kampala,UG / 2300 kg / 40 km / UGX 111500
CALL sp_cust_book_trip(1, NOW() + INTERVAL 49 HOUR, 'Entebbe,UG', 'Kampala,UG', 2300, 40, 1, 6, 15);

-- trip 5 [completed] drv16 / UE920EA / Mbale,UG -> Kampala,UG / 1050 kg / 230 km / UGX 396000
CALL sp_cust_book_trip(1, NOW() + INTERVAL 21 HOUR, 'Mbale,UG', 'Kampala,UG', 1050, 230, 5, 7, 16);

-- trip 6 [pending] drv16 / UE920EA / Kampala,UG -> Mbale,UG / 5300 kg / 230 km / UGX 398000
CALL sp_cust_book_trip(1, NOW() + INTERVAL 35 HOUR, 'Kampala,UG', 'Mbale,UG', 5300, 230, 5, 7, 16);
SET @t = (SELECT MAX(tripID) FROM v_cust_my_trips);
CALL sp_cust_edit_trip(1, @t, NOW() + INTERVAL 36 HOUR, NULL);   -- pickup moved back an hour

-- trip 7 [completed] drv17 / UC897LF / Kampala,UG -> Mbarara,UG / 3650 kg / 270 km / UGX 457000
CALL sp_cust_book_trip(1, NOW() + INTERVAL 14 HOUR, 'Kampala,UG', 'Mbarara,UG', 3650, 270, 4, 8, 17);

-- trip 8 [completed] drv18 / UB588KH / Mbale,UG -> Kampala,UG / 4650 kg / 230 km / UGX 397500
CALL sp_cust_book_trip(1, NOW() + INTERVAL 14 HOUR, 'Mbale,UG', 'Kampala,UG', 4650, 230, 5, 9, 18);

-- trip 9 [enroute] drv19 / UG263PJ / Mbarara,UG -> Kampala,UG / 2000 kg / 270 km / UGX 456000
CALL sp_cust_book_trip(1, NOW() + INTERVAL 28 HOUR, 'Mbarara,UG', 'Kampala,UG', 2000, 270, 4, 10, 19);

-- trip 10 [completed] drv26 / UD323YR / Kampala,UG -> Gulu,UG / 20000 kg / 340 km / UGX 570000
CALL sp_cust_book_trip(1, NOW() + INTERVAL 14 HOUR, 'Kampala,UG', 'Gulu,UG', 20000, 340, 6, 17, 26);

-- trip 11 [completed] drv28 / UA062UY / Kampala,UG -> Gulu,UG / 7700 kg / 340 km / UGX 564000
CALL sp_cust_book_trip(1, NOW() + INTERVAL 28 HOUR, 'Kampala,UG', 'Gulu,UG', 7700, 340, 6, 19, 28);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 564000);   -- pays in full up front
