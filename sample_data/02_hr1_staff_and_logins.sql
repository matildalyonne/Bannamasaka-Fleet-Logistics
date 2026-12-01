/* 02_hr1_staff_and_logins.sql
   RUN AS: hr1 (HR)
   Registers 2 finance, 5 mechanics and 20 drivers and creates each one's login.
   Every create_account prints the login name and its default first-login password.
*/
USE bfl;

-- ---------------- finance
CALL sp_hr_register_staff('Fatuma', 'Nabirye', 'fatuma.nabirye@bfl.example', '256736532133', 'Nansana,UG', '2016-10-23', '1973-02-23', 'finance', 'Kampala', 1900000);
CALL sp_hr_create_account(3);
CALL sp_hr_register_staff('Joseph', 'Ssali', 'joseph.ssali@bfl.example', '256794492194', 'Mpigi,UG', '2018-11-24', '1976-02-27', 'finance', 'Kampala', 2100000);
CALL sp_hr_create_account(4);

-- ---------------- mechanics
CALL sp_hr_register_staff('Moses', 'Wasswa', 'moses.wasswa@bfl.example', '256724050878', 'Entebbe,UG', '2019-10-05', '1996-02-18', 'mechanic', 'Kampala', 900000);
CALL sp_hr_create_account(5);
CALL sp_hr_register_staff('Peter', 'Kizza', 'peter.kizza@bfl.example', '256728216310', 'Kampala,UG', '2023-12-18', '1990-08-21', 'mechanic', 'Kampala', 950000);
CALL sp_hr_create_account(6);
CALL sp_hr_register_staff('Samuel', 'Okello', 'samuel.okello@bfl.example', '256792439753', 'Kampala,UG', '2021-05-08', '1989-12-27', 'mechanic', 'Jinja', 1300000);
CALL sp_hr_create_account(7);
CALL sp_hr_register_staff('Robert', 'Opio', 'robert.opio@bfl.example', '256732032535', 'Mukono,UG', '2019-03-22', '1995-04-04', 'mechanic', 'Mbarara', 950000);
CALL sp_hr_create_account(8);
CALL sp_hr_register_staff('Charles', 'Musoke', 'charles.musoke@bfl.example', '256704376767', 'Mpigi,UG', '2019-01-22', '1991-05-18', 'mechanic', 'Kampala', 1150000);
CALL sp_hr_create_account(9);

-- ---------------- drivers
CALL sp_hr_register_driver('Ronald', 'Mugisha', 'ronald.mugisha@bfl.example', '256776178466', 'Lugazi,UG', '2022-09-07', '2000-08-20', '41939605', 'A', 'short', 'B', CURDATE() + INTERVAL 907 DAY);
CALL sp_hr_create_account(10);
CALL sp_hr_register_driver('Isaac', 'Lubega', 'isaac.lubega@bfl.example', '256769079547', 'Lugazi,UG', '2019-08-14', '1989-04-06', '78135555', 'A', 'short', 'B', CURDATE() + INTERVAL 1286 DAY);
CALL sp_hr_create_account(11);
CALL sp_hr_register_driver('Daniel', 'Tumusiime', 'daniel.tumusiime@bfl.example', '256717582537', 'Masaka,UG', '2019-07-19', '1994-08-31', '58569301', 'A', 'short', 'A', CURDATE() + INTERVAL 1218 DAY);
CALL sp_hr_create_account(12);
CALL sp_hr_register_driver('Patrick', 'Kiggundu', 'patrick.kiggundu@bfl.example', '256704584249', 'Masaka,UG', '2018-03-27', '1987-10-05', '34802050', 'B1', 'short', 'B', CURDATE() + INTERVAL 815 DAY);
CALL sp_hr_create_account(13);
CALL sp_hr_register_driver('Geoffrey', 'Byaruhanga', 'geoffrey.byaruhanga@bfl.example', '256733703518', 'Mpigi,UG', '2018-02-21', '1975-07-21', '11304929', 'B1', 'medium', 'B', CURDATE() + INTERVAL 312 DAY);
CALL sp_hr_create_account(14);
CALL sp_hr_register_driver('Denis', 'Ssekandi', 'denis.ssekandi@bfl.example', '256723097367', 'Masaka,UG', '2016-04-02', '1980-11-24', '69398716', 'C1', 'short', 'B', CURDATE() + INTERVAL 691 DAY);
CALL sp_hr_create_account(15);
CALL sp_hr_register_driver('Emmanuel', 'Nsubuga', 'emmanuel.nsubuga@bfl.example', '256747638690', 'Entebbe,UG', '2023-11-26', '1990-08-01', '96794689', 'C1E', 'medium', 'A', CURDATE() + INTERVAL 867 DAY);
CALL sp_hr_create_account(16);
CALL sp_hr_register_driver('Francis', 'Ochieng', 'francis.ochieng@bfl.example', '256758487062', 'Masaka,UG', '2021-08-10', '1997-02-12', '57848108', 'C1', 'medium', 'C', CURDATE() + INTERVAL 1248 DAY);
CALL sp_hr_create_account(17);
CALL sp_hr_register_driver('Kenneth', 'Ouma', 'kenneth.ouma@bfl.example', '256751422380', 'Entebbe,UG', '2020-05-05', '1986-04-23', '55734353', 'C1E', 'short', 'A', CURDATE() + INTERVAL 449 DAY);
CALL sp_hr_create_account(18);
CALL sp_hr_register_driver('Simon', 'Atim', 'simon.atim@bfl.example', '256705610769', 'Nansana,UG', '2022-08-23', '2000-12-17', '20346320', 'C1', 'medium', 'B', CURDATE() + INTERVAL 713 DAY);
CALL sp_hr_create_account(19);
CALL sp_hr_register_driver('David', 'Mukasa', 'david.mukasa@bfl.example', '256754904867', 'Kampala,UG', '2024-10-29', '1999-03-01', '84519034', 'C1E', 'medium', 'C', CURDATE() + INTERVAL 1581 DAY);
CALL sp_hr_create_account(20);
CALL sp_hr_register_driver('Paul', 'Ssemwogerere', 'paul.ssemwogerere@bfl.example', '256750647823', 'Jinja,UG', '2017-09-07', '1982-11-06', '04991939', 'C', 'long', 'C', CURDATE() + INTERVAL 1598 DAY);
CALL sp_hr_create_account(21);
CALL sp_hr_register_driver('Fred', 'Tendo', 'fred.tendo@bfl.example', '256714334337', 'Mukono,UG', '2019-01-14', '1979-02-12', '83434694', 'CE', 'long', 'A', CURDATE() + INTERVAL 1062 DAY);
CALL sp_hr_create_account(22);
CALL sp_hr_register_driver('Henry', 'Lutaaya', 'henry.lutaaya@bfl.example', '256720077728', 'Kampala,UG', '2017-06-30', '1979-10-13', '34395075', 'C', 'long', 'B', CURDATE() + INTERVAL 759 DAY);
CALL sp_hr_create_account(23);
CALL sp_hr_register_driver('Andrew', 'Birungi', 'andrew.birungi@bfl.example', '256750404423', 'Kampala,UG', '2017-09-22', '1992-08-04', '03408247', 'CE', 'long', 'A', CURDATE() + INTERVAL 469 DAY);
CALL sp_hr_create_account(24);
CALL sp_hr_register_driver('Joel', 'Kyomuhendo', 'joel.kyomuhendo@bfl.example', '256766897590', 'Masaka,UG', '2023-06-19', '1985-07-15', '43476602', 'C', 'long', 'B', CURDATE() + INTERVAL 1155 DAY);
CALL sp_hr_create_account(25);
CALL sp_hr_register_driver('Martin', 'Ssebunya', 'martin.ssebunya@bfl.example', '256703306204', 'Entebbe,UG', '2023-07-12', '1976-11-22', '22926458', 'CE', 'long', 'C', CURDATE() + INTERVAL 40 DAY);  -- licence expires in 12 days
CALL sp_hr_create_account(26);
CALL sp_hr_register_driver('Richard', 'Ayebare', 'richard.ayebare@bfl.example', '256701824058', 'Nansana,UG', '2020-03-16', '1972-02-11', '94847025', 'C', 'long', 'B', CURDATE() + INTERVAL 12 DAY);
CALL sp_hr_create_account(27);
CALL sp_hr_register_driver('Julius', 'Mugerwa', 'julius.mugerwa@bfl.example', '256712989404', 'Masaka,UG', '2022-05-27', '1976-07-27', '26546325', 'CE', 'long', 'B', CURDATE() + INTERVAL 1114 DAY);
CALL sp_hr_create_account(28);
CALL sp_hr_register_driver('Vincent', 'Akello', 'vincent.akello@bfl.example', '256762587151', 'Lugazi,UG', '2021-05-05', '1994-05-17', '08996826', 'C1', 'medium', 'B', CURDATE() - INTERVAL 20 DAY);  -- licence already expired (cannot be given trips)
CALL sp_hr_create_account(29);
