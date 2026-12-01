/* 06_cust07_book_trips.sql
   RUN AS: cust7 (Kampala Hardware Centre)
   Books 13 trips. Pickup times are slotted 7 hours apart per driver so no two bookings overlap;
   the driver records the real (past) times when starting each trip.
*/
USE bfl;


-- trip 56 [completed] drv11 / UE137HN / Kampala,UG -> Nakawa,UG / 180 kg / 17 km / UGX 76000
CALL sp_cust_book_trip(7, NOW() + INTERVAL 21 HOUR, 'Kampala,UG', 'Nakawa,UG', 180, 17, 10, 2, 11);

-- trip 57 [completed] drv12 / UF741ES / Kampala,UG -> Makindye,UG / 680 kg / 14 km / UGX 71500
CALL sp_cust_book_trip(7, NOW() + INTERVAL 14 HOUR, 'Kampala,UG', 'Makindye,UG', 680, 14, 10, 3, 12);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 71500);   -- pays in full up front

-- trip 58 [completed] drv12 / UF741ES / Nakawa,UG -> Kampala,UG / 230 kg / 12 km / UGX 68500
CALL sp_cust_book_trip(7, NOW() + INTERVAL 49 HOUR, 'Nakawa,UG', 'Kampala,UG', 230, 12, 10, 3, 12);

-- trip 59 [completed] drv14 / UD009ZU / Kampala,UG -> Jinja,UG / 1550 kg / 80 km / UGX 171000
CALL sp_cust_book_trip(7, NOW() + INTERVAL 7 HOUR, 'Kampala,UG', 'Jinja,UG', 1550, 80, 2, 5, 14);

-- trip 60 [pending] drv15 / UF971UG / Kampala,UG -> Mbarara,UG / 2550 kg / 270 km / UGX 456500
CALL sp_cust_book_trip(7, NOW() + INTERVAL 56 HOUR, 'Kampala,UG', 'Mbarara,UG', 2550, 270, 4, 6, 15);

-- trip 61 [completed] drv18 / UB588KH / Mbale,UG -> Kampala,UG / 5100 kg / 230 km / UGX 398000
CALL sp_cust_book_trip(7, NOW() + INTERVAL 7 HOUR, 'Mbale,UG', 'Kampala,UG', 5100, 230, 5, 9, 18);

-- trip 62 [completed] drv19 / UG263PJ / Kampala,UG -> Mbale,UG / 1150 kg / 230 km / UGX 396000
CALL sp_cust_book_trip(7, NOW() + INTERVAL 21 HOUR, 'Kampala,UG', 'Mbale,UG', 1150, 230, 5, 10, 19);

-- trip 63 [cancelled] drv20 / UF218XS / Jinja,UG -> Kampala,UG / 2250 kg / 80 km / UGX 171500
CALL sp_cust_book_trip(7, NOW() + INTERVAL 300 HOUR, 'Jinja,UG', 'Kampala,UG', 2250, 80, 2, 11, 20);
SET @t = (SELECT MAX(tripID) FROM v_cust_my_trips);
CALL sp_cust_cancel_trip(7, @t);   -- changed their mind: free cancel while pending

-- trip 64 [completed] drv21 / UF981DS / Kampala,UG -> Fort Portal,UG / 3350 kg / 300 km / UGX 502000
CALL sp_cust_book_trip(7, NOW() + INTERVAL 49 HOUR, 'Kampala,UG', 'Fort Portal,UG', 3350, 300, 7, 12, 21);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 502000);   -- pays in full up front

-- trip 65 [completed] drv24 / UA547EE / Arua,UG -> Kampala,UG / 17850 kg / 480 km / UGX 779000
CALL sp_cust_book_trip(7, NOW() + INTERVAL 7 HOUR, 'Arua,UG', 'Kampala,UG', 17850, 480, 8, 15, 24);

-- trip 66 [completed] drv24 / UE294LH / Kampala,UG -> Masaka,UG / 12050 kg / 130 km / UGX 251500
CALL sp_cust_book_trip(7, NOW() + INTERVAL 21 HOUR, 'Kampala,UG', 'Masaka,UG', 12050, 130, 3, 23, 24);

-- trip 67 [pending] drv25 / UH282NR / Kampala,UG -> Jinja,UG / 13150 kg / 80 km / UGX 177000
CALL sp_cust_book_trip(7, NOW() + INTERVAL 63 HOUR, 'Kampala,UG', 'Jinja,UG', 13150, 80, 2, 16, 25);

-- trip 68 [completed] drv28 / UA062UY / Jinja,UG -> Kampala,UG / 7950 kg / 80 km / UGX 174000
CALL sp_cust_book_trip(7, NOW() + INTERVAL 7 HOUR, 'Jinja,UG', 'Kampala,UG', 7950, 80, 2, 19, 28);
