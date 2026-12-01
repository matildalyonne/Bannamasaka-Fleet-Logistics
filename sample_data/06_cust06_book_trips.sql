/* 06_cust06_book_trips.sql
   RUN AS: cust6 (Rwenzori Coffee Exporters)
   Books 10 trips. Pickup times are slotted 7 hours apart per driver so no two bookings overlap;
   the driver records the real (past) times when starting each trip.
*/
USE bfl;


-- trip 46 [completed] drv18 / UB588KH / Mbale,UG -> Kampala,UG / 1100 kg / 230 km / UGX 396000
CALL sp_cust_book_trip(6, NOW() + INTERVAL 21 HOUR, 'Mbale,UG', 'Kampala,UG', 1100, 230, 5, 9, 18);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 396000);   -- pays in full up front

-- trip 47 [completed] drv20 / UF218XS / Kampala,UG -> Mbale,UG / 2550 kg / 230 km / UGX 396500
CALL sp_cust_book_trip(6, NOW() + INTERVAL 7 HOUR, 'Kampala,UG', 'Mbale,UG', 2550, 230, 5, 11, 20);

-- trip 48 [completed] drv21 / UF981DS / Masaka,UG -> Kampala,UG / 5250 kg / 130 km / UGX 248000
CALL sp_cust_book_trip(6, NOW() + INTERVAL 21 HOUR, 'Masaka,UG', 'Kampala,UG', 5250, 130, 3, 12, 21);

-- trip 49 [completed] drv22 / UC001KU / Kampala,UG -> Jinja,UG / 18100 kg / 80 km / UGX 179500
CALL sp_cust_book_trip(6, NOW() + INTERVAL 7 HOUR, 'Kampala,UG', 'Jinja,UG', 18100, 80, 2, 13, 22);

-- trip 50 [completed] drv23 / UE568EA / Jinja,UG -> Kampala,UG / 4600 kg / 80 km / UGX 172500
CALL sp_cust_book_trip(6, NOW() + INTERVAL 21 HOUR, 'Jinja,UG', 'Kampala,UG', 4600, 80, 2, 14, 23);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 172500);   -- pays in full up front

-- trip 51 [pending] drv23 / UF552NW / Kampala,UG -> Fort Portal,UG / 8450 kg / 300 km / UGX 504500
CALL sp_cust_book_trip(6, NOW() + INTERVAL 42 HOUR, 'Kampala,UG', 'Fort Portal,UG', 8450, 300, 7, 22, 23);

-- trip 52 [completed] drv25 / UH282NR / Mbarara,UG -> Kampala,UG / 20300 kg / 270 km / UGX 465500
CALL sp_cust_book_trip(6, NOW() + INTERVAL 7 HOUR, 'Mbarara,UG', 'Kampala,UG', 20300, 270, 4, 16, 25);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 465500);   -- pays in full up front

-- trip 53 [completed] drv27 / UB975UR / Jinja,UG -> Kampala,UG / 4550 kg / 80 km / UGX 172500
CALL sp_cust_book_trip(6, NOW() + INTERVAL 7 HOUR, 'Jinja,UG', 'Kampala,UG', 4550, 80, 2, 18, 27);

-- trip 54 [completed] drv27 / UB975UR / Kampala,UG -> Masaka,UG / 11750 kg / 130 km / UGX 251000
CALL sp_cust_book_trip(6, NOW() + INTERVAL 14 HOUR, 'Kampala,UG', 'Masaka,UG', 11750, 130, 3, 18, 27);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 251000);   -- pays in full up front

-- trip 55 [pending] drv27 / UB975UR / Kampala,UG -> Arua,UG / 16450 kg / 480 km / UGX 778500
CALL sp_cust_book_trip(6, NOW() + INTERVAL 28 HOUR, 'Kampala,UG', 'Arua,UG', 16450, 480, 8, 18, 27);
SET @t = (SELECT MAX(tripID) FROM v_cust_my_trips);
CALL sp_cust_edit_trip(6, @t, NOW() + INTERVAL 29 HOUR, NULL);   -- pickup moved back an hour
