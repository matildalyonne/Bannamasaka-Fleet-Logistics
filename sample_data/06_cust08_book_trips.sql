/* 06_cust08_book_trips.sql
   RUN AS: cust8 (Bugolobi Pharma Distributors)
   Books 12 trips. Pickup times are slotted 7 hours apart per driver so no two bookings overlap;
   the driver records the real (past) times when starting each trip.
*/
USE bfl;


-- trip 69 [completed] drv10 / UC283HZ / Kampala,UG -> Bugolobi,UG / 130 kg / 7 km / UGX 61000
CALL sp_cust_book_trip(8, NOW() + INTERVAL 35 HOUR, 'Kampala,UG', 'Bugolobi,UG', 130, 7, 10, 1, 10);

-- trip 70 [completed] drv12 / UF741ES / Kampala,UG -> Entebbe,UG / 430 kg / 40 km / UGX 110500
CALL sp_cust_book_trip(8, NOW() + INTERVAL 35 HOUR, 'Kampala,UG', 'Entebbe,UG', 430, 40, 1, 3, 12);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 110500);   -- pays in full up front

-- trip 71 [cancelled] drv12 / UF741ES / Kampala,UG -> Nsambya,UG / 680 kg / 11 km / UGX 67000
CALL sp_cust_book_trip(8, NOW() + INTERVAL 300 HOUR, 'Kampala,UG', 'Nsambya,UG', 680, 11, 10, 3, 12);
SET @t = (SELECT MAX(tripID) FROM v_cust_my_trips);
CALL sp_cust_cancel_trip(8, @t);   -- changed their mind: free cancel while pending

-- trip 72 [completed] drv13 / UF326BC / Kampala,UG -> Masaka,UG / 1350 kg / 130 km / UGX 246000
CALL sp_cust_book_trip(8, NOW() + INTERVAL 14 HOUR, 'Kampala,UG', 'Masaka,UG', 1350, 130, 3, 4, 13);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 246000);   -- pays in full up front

-- trip 73 [completed] drv15 / UF971UG / Kampala,UG -> Mbale,UG / 4150 kg / 230 km / UGX 397500
CALL sp_cust_book_trip(8, NOW() + INTERVAL 14 HOUR, 'Kampala,UG', 'Mbale,UG', 4150, 230, 5, 6, 15);

-- trip 74 [completed] drv19 / UG263PJ / Jinja,UG -> Kampala,UG / 3150 kg / 80 km / UGX 172000
CALL sp_cust_book_trip(8, NOW() + INTERVAL 14 HOUR, 'Jinja,UG', 'Kampala,UG', 3150, 80, 2, 10, 19);

-- trip 75 [completed] drv23 / UF552NW / Arua,UG -> Kampala,UG / 5250 kg / 480 km / UGX 773000
CALL sp_cust_book_trip(8, NOW() + INTERVAL 28 HOUR, 'Arua,UG', 'Kampala,UG', 5250, 480, 8, 22, 23);

-- trip 76 [completed] drv25 / UH282NR / Kampala,UG -> Arua,UG / 25000 kg / 480 km / UGX 782500
CALL sp_cust_book_trip(8, NOW() + INTERVAL 21 HOUR, 'Kampala,UG', 'Arua,UG', 25000, 480, 8, 16, 25);

-- trip 77 [completed] drv25 / UH282NR / Kampala,UG -> Fort Portal,UG / 23450 kg / 300 km / UGX 512000
CALL sp_cust_book_trip(8, NOW() + INTERVAL 35 HOUR, 'Kampala,UG', 'Fort Portal,UG', 23450, 300, 7, 16, 25);

-- trip 78 [pending] drv26 / UD323YR / Mbarara,UG -> Kampala,UG / 23050 kg / 270 km / UGX 467000
CALL sp_cust_book_trip(8, NOW() + INTERVAL 42 HOUR, 'Mbarara,UG', 'Kampala,UG', 23050, 270, 4, 17, 26);
SET @t = (SELECT MAX(tripID) FROM v_cust_my_trips);
CALL sp_cust_edit_trip(8, @t, NOW() + INTERVAL 43 HOUR, NULL);   -- pickup moved back an hour
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 467000);   -- pays in full up front

-- trip 79 [completed] drv27 / UB975UR / Kampala,UG -> Masaka,UG / 3300 kg / 130 km / UGX 247000
CALL sp_cust_book_trip(8, NOW() + INTERVAL 21 HOUR, 'Kampala,UG', 'Masaka,UG', 3300, 130, 3, 18, 27);

-- trip 80 [completed] drv28 / UA062UY / Kampala,UG -> Fort Portal,UG / 10400 kg / 300 km / UGX 505500
CALL sp_cust_book_trip(8, NOW() + INTERVAL 35 HOUR, 'Kampala,UG', 'Fort Portal,UG', 10400, 300, 7, 19, 28);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 505500);   -- pays in full up front
