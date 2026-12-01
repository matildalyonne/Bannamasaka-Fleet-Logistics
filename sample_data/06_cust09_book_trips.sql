/* 06_cust09_book_trips.sql
   RUN AS: cust9 (Sunrise Dairy Cooperative)
   Books 9 trips. Pickup times are slotted 7 hours apart per driver so no two bookings overlap;
   the driver records the real (past) times when starting each trip.
*/
USE bfl;


-- trip 81 [completed] drv13 / UF326BC / Kampala,UG -> Entebbe,UG / 400 kg / 40 km / UGX 110500
CALL sp_cust_book_trip(9, NOW() + INTERVAL 49 HOUR, 'Kampala,UG', 'Entebbe,UG', 400, 40, 1, 4, 13);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 110500);   -- pays in full up front

-- trip 82 [completed] drv14 / UD009ZU / Kampala,UG -> Jinja,UG / 1050 kg / 80 km / UGX 171000
CALL sp_cust_book_trip(9, NOW() + INTERVAL 42 HOUR, 'Kampala,UG', 'Jinja,UG', 1050, 80, 2, 5, 14);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 171000);   -- pays in full up front

-- trip 83 [completed] drv15 / UF971UG / Kampala,UG -> Jinja,UG / 4550 kg / 80 km / UGX 172500
CALL sp_cust_book_trip(9, NOW() + INTERVAL 21 HOUR, 'Kampala,UG', 'Jinja,UG', 4550, 80, 2, 6, 15);

-- trip 84 [completed] drv16 / UE920EA / Kampala,UG -> Jinja,UG / 3050 kg / 80 km / UGX 172000
CALL sp_cust_book_trip(9, NOW() + INTERVAL 7 HOUR, 'Kampala,UG', 'Jinja,UG', 3050, 80, 2, 7, 16);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 172000);   -- pays in full up front

-- trip 85 [pending] drv19 / UG263PJ / Kampala,UG -> Masaka,UG / 3900 kg / 130 km / UGX 247000
CALL sp_cust_book_trip(9, NOW() + INTERVAL 35 HOUR, 'Kampala,UG', 'Masaka,UG', 3900, 130, 3, 10, 19);
SET @t = (SELECT MAX(tripID) FROM v_cust_my_trips);
CALL sp_cust_edit_trip(9, @t, NOW() + INTERVAL 36 HOUR, NULL);   -- pickup moved back an hour

-- trip 86 [pending] drv19 / UG263PJ / Kampala,UG -> Masaka,UG / 2000 kg / 130 km / UGX 246000
CALL sp_cust_book_trip(9, NOW() + INTERVAL 42 HOUR, 'Kampala,UG', 'Masaka,UG', 2000, 130, 3, 10, 19);

-- trip 87 [completed] drv21 / UF981DS / Kampala,UG -> Fort Portal,UG / 6900 kg / 300 km / UGX 503500
CALL sp_cust_book_trip(9, NOW() + INTERVAL 14 HOUR, 'Kampala,UG', 'Fort Portal,UG', 6900, 300, 7, 12, 21);

-- trip 88 [completed] drv24 / UA547EE / Kampala,UG -> Mbarara,UG / 8150 kg / 270 km / UGX 459500
CALL sp_cust_book_trip(9, NOW() + INTERVAL 14 HOUR, 'Kampala,UG', 'Mbarara,UG', 8150, 270, 4, 15, 24);

-- trip 89 [completed] drv28 / UA062UY / Kampala,UG -> Masaka,UG / 14700 kg / 130 km / UGX 252500
CALL sp_cust_book_trip(9, NOW() + INTERVAL 21 HOUR, 'Kampala,UG', 'Masaka,UG', 14700, 130, 3, 19, 28);
