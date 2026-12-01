/* 08_cust03_changes_en_route.sql
   RUN AS: cust3 (Kyambogo Building Supplies)
   Changes made after the driver already left: both attract a fine (cancel UGX 50,000, edit UGX 25,000).
*/
USE bfl;

-- trip 20: customer changes the route while en route (fine)
CALL sp_cust_edit_trip(3, 20, NULL, 1);
