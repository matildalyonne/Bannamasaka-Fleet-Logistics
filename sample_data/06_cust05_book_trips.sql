/* 06_cust05_book_trips.sql
   RUN AS: cust5 (Lake Victoria Fisheries)
   Books 10 trips. Pickup times are slotted 7 hours apart per driver so no two bookings overlap;
   the driver records the real (past) times when starting each trip.
*/
USE bfl;


-- trip 36 [completed] drv10 / UC283HZ / Kampala,UG -> Entebbe,UG / 130 kg / 40 km / UGX 110500
CALL sp_cust_book_trip(5, NOW() + INTERVAL 7 HOUR, 'Kampala,UG', 'Entebbe,UG', 130, 40, 1, 1, 10);

-- trip 37 [enroute] drv11 / UE137HN / Kololo,UG -> Kampala,UG / 80 kg / 16 km / UGX 74500
CALL sp_cust_book_trip(5, NOW() + INTERVAL 28 HOUR, 'Kololo,UG', 'Kampala,UG', 80, 16, 10, 2, 11);

-- trip 38 [completed] drv12 / UF741ES / Kampala,UG -> Kololo,UG / 80 kg / 17 km / UGX 76000
CALL sp_cust_book_trip(5, NOW() + INTERVAL 7 HOUR, 'Kampala,UG', 'Kololo,UG', 80, 17, 10, 3, 12);

-- trip 39 [completed] drv17 / UC897LF / Jinja,UG -> Kampala,UG / 3150 kg / 80 km / UGX 172000
CALL sp_cust_book_trip(5, NOW() + INTERVAL 7 HOUR, 'Jinja,UG', 'Kampala,UG', 3150, 80, 2, 8, 17);

-- trip 40 [completed] drv21 / UF981DS / Masaka,UG -> Kampala,UG / 10700 kg / 130 km / UGX 250500
CALL sp_cust_book_trip(5, NOW() + INTERVAL 35 HOUR, 'Masaka,UG', 'Kampala,UG', 10700, 130, 3, 12, 21);

-- trip 41 [completed] drv21 / UF981DS / Kampala,UG -> Mbale,UG / 11950 kg / 230 km / UGX 401000
CALL sp_cust_book_trip(5, NOW() + INTERVAL 42 HOUR, 'Kampala,UG', 'Mbale,UG', 11950, 230, 5, 12, 21);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 401000);   -- pays in full up front

-- trip 42 [completed] drv23 / UE568EA / Kampala,UG -> Gulu,UG / 14900 kg / 340 km / UGX 567500
CALL sp_cust_book_trip(5, NOW() + INTERVAL 14 HOUR, 'Kampala,UG', 'Gulu,UG', 14900, 340, 6, 14, 23);

-- trip 43 [completed] drv23 / UF552NW / Kampala,UG -> Fort Portal,UG / 10600 kg / 300 km / UGX 505500
CALL sp_cust_book_trip(5, NOW() + INTERVAL 35 HOUR, 'Kampala,UG', 'Fort Portal,UG', 10600, 300, 7, 22, 23);

-- trip 44 [completed] drv25 / UH282NR / Kampala,UG -> Jinja,UG / 15800 kg / 80 km / UGX 178000
CALL sp_cust_book_trip(5, NOW() + INTERVAL 42 HOUR, 'Kampala,UG', 'Jinja,UG', 15800, 80, 2, 16, 25);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 178000);   -- pays in full up front

-- trip 45 [completed] drv26 / UD323YR / Kampala,UG -> Fort Portal,UG / 17250 kg / 300 km / UGX 509000
CALL sp_cust_book_trip(5, NOW() + INTERVAL 28 HOUR, 'Kampala,UG', 'Fort Portal,UG', 17250, 300, 7, 17, 26);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 509000);   -- pays in full up front
