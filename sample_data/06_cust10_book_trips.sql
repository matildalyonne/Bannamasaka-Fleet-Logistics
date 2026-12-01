/* 06_cust10_book_trips.sql
   RUN AS: cust10 (Mbale Grain Millers)
   Books 12 trips. Pickup times are slotted 7 hours apart per driver so no two bookings overlap;
   the driver records the real (past) times when starting each trip.
*/
USE bfl;


-- trip 90 [completed] drv10 / UC283HZ / Kampala,UG -> Kawempe,UG / 80 kg / 12 km / UGX 68500
CALL sp_cust_book_trip(10, NOW() + INTERVAL 14 HOUR, 'Kampala,UG', 'Kawempe,UG', 80, 12, 10, 1, 10);

-- trip 91 [completed] drv10 / UC283HZ / Kampala,UG -> Bugolobi,UG / 130 kg / 15 km / UGX 73000
CALL sp_cust_book_trip(10, NOW() + INTERVAL 21 HOUR, 'Kampala,UG', 'Bugolobi,UG', 130, 15, 10, 1, 10);

-- trip 92 [completed] drv11 / UE137HN / Mukono,UG -> Kampala,UG / 380 kg / 22 km / UGX 83500
CALL sp_cust_book_trip(10, NOW() + INTERVAL 7 HOUR, 'Mukono,UG', 'Kampala,UG', 380, 22, 9, 2, 11);

-- trip 93 [completed] drv11 / UE137HN / Entebbe,UG -> Kampala,UG / 80 kg / 40 km / UGX 110500
CALL sp_cust_book_trip(10, NOW() + INTERVAL 14 HOUR, 'Entebbe,UG', 'Kampala,UG', 80, 40, 1, 2, 11);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 110500);   -- pays in full up front

-- trip 94 [completed] drv13 / UF326BC / Entebbe,UG -> Kampala,UG / 800 kg / 40 km / UGX 110500
CALL sp_cust_book_trip(10, NOW() + INTERVAL 42 HOUR, 'Entebbe,UG', 'Kampala,UG', 800, 40, 1, 4, 13);

-- trip 95 [completed] drv15 / UF971UG / Kampala,UG -> Jinja,UG / 3750 kg / 80 km / UGX 172000
CALL sp_cust_book_trip(10, NOW() + INTERVAL 7 HOUR, 'Kampala,UG', 'Jinja,UG', 3750, 80, 2, 6, 15);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 172000);   -- pays in full up front

-- trip 96 [completed] drv15 / UF971UG / Kampala,UG -> Mbale,UG / 3900 kg / 230 km / UGX 397000
CALL sp_cust_book_trip(10, NOW() + INTERVAL 35 HOUR, 'Kampala,UG', 'Mbale,UG', 3900, 230, 5, 6, 15);

-- trip 97 [completed] drv17 / UC897LF / Mbarara,UG -> Kampala,UG / 5050 kg / 270 km / UGX 458000
CALL sp_cust_book_trip(10, NOW() + INTERVAL 28 HOUR, 'Mbarara,UG', 'Kampala,UG', 5050, 270, 4, 8, 17);

-- trip 98 [completed] drv21 / UF981DS / Kampala,UG -> Fort Portal,UG / 5250 kg / 300 km / UGX 503000
CALL sp_cust_book_trip(10, NOW() + INTERVAL 7 HOUR, 'Kampala,UG', 'Fort Portal,UG', 5250, 300, 7, 12, 21);

-- trip 99 [completed] drv22 / UC001KU / Gulu,UG -> Kampala,UG / 13500 kg / 340 km / UGX 567000
CALL sp_cust_book_trip(10, NOW() + INTERVAL 14 HOUR, 'Gulu,UG', 'Kampala,UG', 13500, 340, 6, 13, 22);

-- trip 100 [pending] drv25 / UH282NR / Kampala,UG -> Arua,UG / 6950 kg / 480 km / UGX 773500
CALL sp_cust_book_trip(10, NOW() + INTERVAL 56 HOUR, 'Kampala,UG', 'Arua,UG', 6950, 480, 8, 16, 25);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 773500);   -- pays in full up front

-- trip 101 [completed] drv28 / UA062UY / Kampala,UG -> Gulu,UG / 11950 kg / 340 km / UGX 566000
CALL sp_cust_book_trip(10, NOW() + INTERVAL 14 HOUR, 'Kampala,UG', 'Gulu,UG', 11950, 340, 6, 19, 28);
