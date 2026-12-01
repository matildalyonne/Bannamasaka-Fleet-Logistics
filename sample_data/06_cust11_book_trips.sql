/* 06_cust11_book_trips.sql
   RUN AS: cust11 (Jinja Steel Works)
   Books 4 trips. Pickup times are slotted 7 hours apart per driver so no two bookings overlap;
   the driver records the real (past) times when starting each trip.
*/
USE bfl;


-- trip 102 [completed] drv20 / UF218XS / Entebbe,UG -> Kampala,UG / 1050 kg / 40 km / UGX 111000
CALL sp_cust_book_trip(11, NOW() + INTERVAL 21 HOUR, 'Entebbe,UG', 'Kampala,UG', 1050, 40, 1, 11, 20);

-- trip 103 [completed] drv24 / UE294LH / Jinja,UG -> Kampala,UG / 3800 kg / 80 km / UGX 172000
CALL sp_cust_book_trip(11, NOW() + INTERVAL 28 HOUR, 'Jinja,UG', 'Kampala,UG', 3800, 80, 2, 23, 24);

-- trip 104 [completed] drv25 / UH282NR / Kampala,UG -> Gulu,UG / 20700 kg / 340 km / UGX 570500
CALL sp_cust_book_trip(11, NOW() + INTERVAL 14 HOUR, 'Kampala,UG', 'Gulu,UG', 20700, 340, 6, 16, 25);

-- trip 105 [completed] drv25 / UH282NR / Arua,UG -> Kampala,UG / 7600 kg / 480 km / UGX 774000
CALL sp_cust_book_trip(11, NOW() + INTERVAL 28 HOUR, 'Arua,UG', 'Kampala,UG', 7600, 480, 8, 16, 25);
