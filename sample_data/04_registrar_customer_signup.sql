/* 04_registrar_customer_signup.sql
   RUN AS: registrar (the public sign-up login)
   12 customers sign up. Each login is created LOCKED until root approves (next file).
*/
USE bfl;

CALL sp_cust_register_account('Mukwano Traders Ltd', 'Kampala,UG', '256719364678', 'accounts@mukwano.example', 'Wholesale trading', 'Cust#1_2026!');
CALL sp_cust_register_account('Nile Agro Processors', 'Jinja,UG', '256717401218', 'accounts@nile.example', 'Agro-processing', 'Cust#2_2026!');
CALL sp_cust_register_account('Kyambogo Building Supplies', 'Kampala,UG', '256710708127', 'accounts@kyambogo.example', 'Construction materials', 'Cust#3_2026!');
CALL sp_cust_register_account('Pearl Beverages Uganda', 'Mukono,UG', '256710516136', 'accounts@pearl.example', 'Beverage distribution', 'Cust#4_2026!');
CALL sp_cust_register_account('Lake Victoria Fisheries', 'Entebbe,UG', '256718208476', 'accounts@lake.example', 'Fish processing', 'Cust#5_2026!');
CALL sp_cust_register_account('Rwenzori Coffee Exporters', 'Fort Portal,UG', '256713185686', 'accounts@rwenzori.example', 'Coffee export', 'Cust#6_2026!');
CALL sp_cust_register_account('Kampala Hardware Centre', 'Kampala,UG', '256714743511', 'accounts@kampala.example', 'Hardware retail', 'Cust#7_2026!');
CALL sp_cust_register_account('Bugolobi Pharma Distributors', 'Kampala,UG', '256712074687', 'accounts@bugolobi.example', 'Pharmaceutical distribution', 'Cust#8_2026!');
CALL sp_cust_register_account('Sunrise Dairy Cooperative', 'Mbarara,UG', '256714002668', 'accounts@sunrise.example', 'Dairy cooperative', 'Cust#9_2026!');
CALL sp_cust_register_account('Mbale Grain Millers', 'Mbale,UG', '256711926185', 'accounts@mbale.example', 'Grain milling', 'Cust#10_2026!');
CALL sp_cust_register_account('Jinja Steel Works', 'Jinja,UG', '256711754116', 'accounts@jinja.example', 'Steel manufacturing', 'Cust#11_2026!');
CALL sp_cust_register_account('Entebbe Flower Farms', 'Entebbe,UG', '256716771311', 'accounts@entebbe.example', 'Floriculture export', 'Cust#12_2026!');
