/* 06_cust12_book_trips.sql
   RUN AS: cust12 (Entebbe Flower Farms)
   Books 11 trips. Pickup times are slotted 7 hours apart per driver so no two bookings overlap;
   the driver records the real (past) times when starting each trip.
*/
USE bfl;


-- trip 106 [completed] drv12 / UF741ES / Mukono,UG -> Kampala,UG / 480 kg / 22 km / UGX 83500
CALL sp_cust_book_trip(12, NOW() + INTERVAL 28 HOUR, 'Mukono,UG', 'Kampala,UG', 480, 22, 9, 3, 12);

-- trip 107 [pending] drv12 / UF741ES / Mukono,UG -> Kampala,UG / 480 kg / 22 km / UGX 83500
CALL sp_cust_book_trip(12, NOW() + INTERVAL 63 HOUR, 'Mukono,UG', 'Kampala,UG', 480, 22, 9, 3, 12);
SET @t = (SELECT MAX(tripID) FROM v_cust_my_trips);
CALL sp_cust_edit_trip(12, @t, NOW() + INTERVAL 64 HOUR, NULL);   -- pickup moved back an hour

-- trip 108 [completed] drv13 / UF326BC / Kampala,UG -> Masaka,UG / 900 kg / 130 km / UGX 245500
CALL sp_cust_book_trip(12, NOW() + INTERVAL 7 HOUR, 'Kampala,UG', 'Masaka,UG', 900, 130, 3, 4, 13);

-- trip 109 [completed] drv13 / UF326BC / Kampala,UG -> Entebbe,UG / 1300 kg / 40 km / UGX 111000
CALL sp_cust_book_trip(12, NOW() + INTERVAL 35 HOUR, 'Kampala,UG', 'Entebbe,UG', 1300, 40, 1, 4, 13);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 111000);   -- pays in full up front

-- trip 110 [pending] drv13 / UF326BC / Entebbe,UG -> Kampala,UG / 1250 kg / 40 km / UGX 111000
CALL sp_cust_book_trip(12, NOW() + INTERVAL 56 HOUR, 'Entebbe,UG', 'Kampala,UG', 1250, 40, 1, 4, 13);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 111000);   -- pays in full up front

-- trip 111 [completed] drv14 / UD009ZU / Kampala,UG -> Jinja,UG / 800 kg / 80 km / UGX 170500
CALL sp_cust_book_trip(12, NOW() + INTERVAL 21 HOUR, 'Kampala,UG', 'Jinja,UG', 800, 80, 2, 5, 14);

-- trip 112 [completed] drv16 / UE920EA / Kampala,UG -> Entebbe,UG / 4950 kg / 40 km / UGX 112500
CALL sp_cust_book_trip(12, NOW() + INTERVAL 14 HOUR, 'Kampala,UG', 'Entebbe,UG', 4950, 40, 1, 7, 16);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 112500);   -- pays in full up front

-- trip 113 [completed] drv22 / UD133WA / Mbarara,UG -> Kampala,UG / 8350 kg / 270 km / UGX 459500
CALL sp_cust_book_trip(12, NOW() + INTERVAL 28 HOUR, 'Mbarara,UG', 'Kampala,UG', 8350, 270, 4, 21, 22);

-- trip 114 [completed] drv22 / UD133WA / Fort Portal,UG -> Kampala,UG / 3150 kg / 300 km / UGX 502000
CALL sp_cust_book_trip(12, NOW() + INTERVAL 35 HOUR, 'Fort Portal,UG', 'Kampala,UG', 3150, 300, 7, 21, 22);

-- trip 115 [completed] drv26 / UD323YR / Arua,UG -> Kampala,UG / 8150 kg / 480 km / UGX 774500
CALL sp_cust_book_trip(12, NOW() + INTERVAL 21 HOUR, 'Arua,UG', 'Kampala,UG', 8150, 480, 8, 17, 26);

-- trip 116 [completed] drv26 / UD323YR / Mbarara,UG -> Kampala,UG / 24550 kg / 270 km / UGX 467500
CALL sp_cust_book_trip(12, NOW() + INTERVAL 35 HOUR, 'Mbarara,UG', 'Kampala,UG', 24550, 270, 4, 17, 26);
