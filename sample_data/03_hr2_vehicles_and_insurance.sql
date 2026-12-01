/* 03_hr2_vehicles_and_insurance.sql
   RUN AS: hr2 (HR)
   25 vehicles with one insurance policy each.
   Vehicle 24 will get an open engine job later; vehicle 25 has an EXPIRED policy and stays parked;
   vehicle 22's policy ends in 18 days.
*/
USE bfl;

CALL sp_hr_register_vehicle('UC283HZ', 'Piaggio', 'Ape Cargo', 'JDTDMD7423657', 2017, 'Grey', 'tri-cycle', 'available', 300, 12);
CALL sp_hr_add_insurance(1, 'UAP', 'ALUCC5141', CURDATE() - INTERVAL 227 DAY, CURDATE() + INTERVAL 138 DAY, 380000);
CALL sp_hr_register_vehicle('UE137HN', 'Bajaj', 'RE Maxima Cargo', 'HASGEB4180406', 2013, 'Yellow', 'tri-cycle', 'available', 400, 19);
CALL sp_hr_add_insurance(2, 'ICEA LION', 'EFMNM1861', CURDATE() - INTERVAL 185 DAY, CURDATE() + INTERVAL 180 DAY, 380000);
CALL sp_hr_register_vehicle('UF741ES', 'TVS', 'King Cargo', 'GSRJLD0443390', 2021, 'Silver', 'tri-cycle', 'available', 800, 12);
CALL sp_hr_add_insurance(3, 'Britam', 'DCLWU4538', CURDATE() - INTERVAL 307 DAY, CURDATE() + INTERVAL 58 DAY, 290000);
CALL sp_hr_register_vehicle('UF326BC', 'Mitsubishi', 'Canter FE', 'WTZACM0631170', 2022, 'White', 'short distance', 'available', 1500, 85);
CALL sp_hr_add_insurance(4, 'Sanlam', 'ZDEGC8190', CURDATE() - INTERVAL 242 DAY, CURDATE() + INTERVAL 123 DAY, 1220000);
CALL sp_hr_register_vehicle('UD009ZU', 'Isuzu', 'NKR 55', 'HSCKWC9281065', 2024, 'Orange', 'short distance', 'available', 2000, 70);
CALL sp_hr_add_insurance(5, 'Jubilee', 'GNVVK4101', CURDATE() - INTERVAL 326 DAY, CURDATE() + INTERVAL 39 DAY, 1290000);
CALL sp_hr_register_vehicle('UF971UG', 'Mitsubishi', 'Canter FE85', 'JGNSPP4306394', 2024, 'Red', 'short distance', 'available', 5000, 110);
CALL sp_hr_add_insurance(6, 'Britam', 'FJDNE0535', CURDATE() - INTERVAL 248 DAY, CURDATE() + INTERVAL 117 DAY, 1360000);
CALL sp_hr_register_vehicle('UE920EA', 'Mitsubishi', 'Canter FE85', 'JAAEXX1038006', 2023, 'Green', 'short distance', 'available', 7000, 130);
CALL sp_hr_add_insurance(7, 'ICEA LION', 'FHFGN2671', CURDATE() - INTERVAL 155 DAY, CURDATE() + INTERVAL 210 DAY, 1640000);
CALL sp_hr_register_vehicle('UC897LF', 'Mitsubishi', 'Canter FE85', 'YGXDAH1232723', 2021, 'Green', 'short distance', 'available', 6750, 130);
CALL sp_hr_add_insurance(8, 'ICEA LION', 'ZDDAK9721', CURDATE() - INTERVAL 288 DAY, CURDATE() + INTERVAL 77 DAY, 1440000);
CALL sp_hr_register_vehicle('UB588KH', 'Hino', '300 816', 'SLHNCT8557918', 2018, 'Blue', 'short distance', 'available', 5750, 100);
CALL sp_hr_add_insurance(9, 'Sanlam', 'WYUFY7781', CURDATE() - INTERVAL 298 DAY, CURDATE() + INTERVAL 67 DAY, 1330000);
CALL sp_hr_register_vehicle('UG263PJ', 'Mitsubishi', 'Canter FE85', 'BUZMXL7586455', 2013, 'Red', 'short distance', 'available', 4000, 150);
CALL sp_hr_add_insurance(10, 'Jubilee', 'KENRP4515', CURDATE() - INTERVAL 169 DAY, CURDATE() + INTERVAL 196 DAY, 1190000);
CALL sp_hr_register_vehicle('UF218XS', 'Hino', '300 816', 'YAJHDA0223702', 2022, 'Grey', 'short distance', 'available', 4250, 150);
CALL sp_hr_add_insurance(11, 'Jubilee', 'KDSZP3050', CURDATE() - INTERVAL 215 DAY, CURDATE() + INTERVAL 150 DAY, 1170000);
CALL sp_hr_register_vehicle('UF981DS', 'FAW', 'CA3250', 'NUFBNH6482123', 2015, 'Green', 'long distance', 'available', 13500, 430);
CALL sp_hr_add_insurance(12, 'ICEA LION', 'JGJAK2684', CURDATE() - INTERVAL 218 DAY, CURDATE() + INTERVAL 147 DAY, 2850000);
CALL sp_hr_register_vehicle('UC001KU', 'FAW', 'CA3250', 'SGZSUZ5631798', 2021, 'Silver', 'long distance', 'available', 20000, 420);
CALL sp_hr_add_insurance(13, 'ICEA LION', 'MENMG3745', CURDATE() - INTERVAL 271 DAY, CURDATE() + INTERVAL 94 DAY, 3850000);
CALL sp_hr_register_vehicle('UE568EA', 'Isuzu', 'FVR 34', 'BNXVRC5496694', 2017, 'White', 'long distance', 'available', 29500, 410);
CALL sp_hr_add_insurance(14, 'ICEA LION', 'SKATV6570', CURDATE() - INTERVAL 183 DAY, CURDATE() + INTERVAL 182 DAY, 3820000);
CALL sp_hr_register_vehicle('UA547EE', 'Hino', '700 FM', 'MZKVVT3790422', 2023, 'Silver', 'long distance', 'available', 24000, 390);
CALL sp_hr_add_insurance(15, 'Sanlam', 'ZWNFC6666', CURDATE() - INTERVAL 188 DAY, CURDATE() + INTERVAL 177 DAY, 5110000);
CALL sp_hr_register_vehicle('UH282NR', 'Scania', 'R410', 'GFBKKP3028829', 2022, 'Yellow', 'long distance', 'available', 26000, 370);
CALL sp_hr_add_insurance(16, 'Jubilee', 'KWNRX5947', CURDATE() - INTERVAL 164 DAY, CURDATE() + INTERVAL 201 DAY, 3870000);
CALL sp_hr_register_vehicle('UD323YR', 'Isuzu', 'FVR 34', 'PFASPM4119991', 2013, 'Red', 'long distance', 'available', 25500, 340);
CALL sp_hr_add_insurance(17, 'Pioneer', 'FKUSR8626', CURDATE() - INTERVAL 298 DAY, CURDATE() + INTERVAL 67 DAY, 4250000);
CALL sp_hr_register_vehicle('UB975UR', 'Scania', 'R410', 'CBZBGF4308077', 2019, 'White', 'long distance', 'available', 20000, 400);
CALL sp_hr_add_insurance(18, 'Pioneer', 'ECEEL0947', CURDATE() - INTERVAL 191 DAY, CURDATE() + INTERVAL 174 DAY, 3800000);
CALL sp_hr_register_vehicle('UA062UY', 'Scania', 'R410', 'UXKCRP7291722', 2020, 'Grey', 'long distance', 'available', 17000, 280);
CALL sp_hr_add_insurance(19, 'Jubilee', 'ENCKK7805', CURDATE() - INTERVAL 272 DAY, CURDATE() + INTERVAL 93 DAY, 3590000);
CALL sp_hr_register_vehicle('UC260GM', 'Scania', 'R410', 'MFFEJL5228441', 2024, 'Red', 'long distance', 'available', 21000, 300);
CALL sp_hr_add_insurance(20, 'Pioneer', 'JXVAC0696', CURDATE() - INTERVAL 203 DAY, CURDATE() + INTERVAL 162 DAY, 4070000);
CALL sp_hr_register_vehicle('UD133WA', 'Scania', 'R410', 'XKXXGY9743819', 2015, 'Grey', 'long distance', 'available', 20500, 360);
CALL sp_hr_add_insurance(21, 'UAP', 'AAMCT9866', CURDATE() - INTERVAL 146 DAY, CURDATE() + INTERVAL 219 DAY, 4450000);
CALL sp_hr_register_vehicle('UF552NW', 'Shacman', 'F3000', 'BFEKUD0912357', 2022, 'Silver', 'long distance', 'available', 13500, 250);
CALL sp_hr_add_insurance(22, 'UAP', 'ULYRY6936', CURDATE() - INTERVAL 347 DAY, CURDATE() + INTERVAL 18 DAY, 3770000);
CALL sp_hr_register_vehicle('UE294LH', 'Mercedes', 'Actros 2640', 'SNPWFB3056842', 2022, 'Silver', 'long distance', 'available', 28500, 450);
CALL sp_hr_add_insurance(23, 'ICEA LION', 'FDEZW8769', CURDATE() - INTERVAL 314 DAY, CURDATE() + INTERVAL 51 DAY, 3600000);
CALL sp_hr_register_vehicle('UG277JS', 'Scania', 'R410', 'RDXGWN4498783', 2024, 'White', 'long distance', 'under maintenance', 12500, 280);
CALL sp_hr_add_insurance(24, 'UAP', 'UXBHY5642', CURDATE() - INTERVAL 298 DAY, CURDATE() + INTERVAL 67 DAY, 3230000);
CALL sp_hr_register_vehicle('UB436GB', 'Mercedes', 'Actros 2640', 'XYRDXK2282297', 2017, 'Green', 'long distance', 'under maintenance', 23000, 310);
CALL sp_hr_add_insurance(25, 'Pioneer', 'SEPSE0241', CURDATE() - INTERVAL 385 DAY, CURDATE() - INTERVAL 20 DAY, 2580000);
