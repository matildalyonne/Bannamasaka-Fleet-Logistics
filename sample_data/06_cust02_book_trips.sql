/* 06_cust02_book_trips.sql
   RUN AS: cust2 (Nile Agro Processors)
   Books 8 trips. Pickup times are slotted 7 hours apart per driver so no two bookings overlap;
   the driver records the real (past) times when starting each trip.
*/
USE bfl;


-- trip 12 [completed] drv14 / UD009ZU / Mukono,UG -> Kampala,UG / 650 kg / 22 km / UGX 83500
CALL sp_cust_book_trip(2, NOW() + INTERVAL 14 HOUR, 'Mukono,UG', 'Kampala,UG', 650, 22, 9, 5, 14);

-- trip 13 [completed] drv14 / UD009ZU / Entebbe,UG -> Kampala,UG / 1800 kg / 40 km / UGX 111000
CALL sp_cust_book_trip(2, NOW() + INTERVAL 28 HOUR, 'Entebbe,UG', 'Kampala,UG', 1800, 40, 1, 5, 14);

-- trip 14 [completed] drv15 / UF971UG / Mbale,UG -> Kampala,UG / 3450 kg / 230 km / UGX 397000
CALL sp_cust_book_trip(2, NOW() + INTERVAL 28 HOUR, 'Mbale,UG', 'Kampala,UG', 3450, 230, 5, 6, 15);
SET @p = (SELECT MAX(paymentID) FROM v_cust_my_payments);
CALL sp_cust_make_payment(@p, 397000);   -- pays in full up front

-- trip 15 [pending] drv16 / UE920EA / Mbarara,UG -> Kampala,UG / 2650 kg / 270 km / UGX 456500
CALL sp_cust_book_trip(2, NOW() + INTERVAL 28 HOUR, 'Mbarara,UG', 'Kampala,UG', 2650, 270, 4, 7, 16);

-- trip 16 [completed] drv19 / UG263PJ / Kampala,UG -> Mbale,UG / 1800 kg / 230 km / UGX 396000
CALL sp_cust_book_trip(2, NOW() + INTERVAL 7 HOUR, 'Kampala,UG', 'Mbale,UG', 1800, 230, 5, 10, 19);

-- trip 17 [completed] drv20 / UF218XS / Kampala,UG -> Jinja,UG / 1900 kg / 80 km / UGX 171000
CALL sp_cust_book_trip(2, NOW() + INTERVAL 14 HOUR, 'Kampala,UG', 'Jinja,UG', 1900, 80, 2, 11, 20);

-- trip 18 [pending] drv21 / UF981DS / Masaka,UG -> Kampala,UG / 13000 kg / 130 km / UGX 251500
CALL sp_cust_book_trip(2, NOW() + INTERVAL 56 HOUR, 'Masaka,UG', 'Kampala,UG', 13000, 130, 3, 12, 21);

-- trip 19 [enroute] drv22 / UD133WA / Masaka,UG -> Kampala,UG / 10100 kg / 130 km / UGX 250500
CALL sp_cust_book_trip(2, NOW() + INTERVAL 42 HOUR, 'Masaka,UG', 'Kampala,UG', 10100, 130, 3, 21, 22);
