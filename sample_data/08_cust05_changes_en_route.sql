/* 08_cust05_changes_en_route.sql
   RUN AS: cust5 (Lake Victoria Fisheries)
   Changes made after the driver already left: both attract a fine (cancel UGX 50,000, edit UGX 25,000).
*/
USE bfl;

-- trip 37: customer cancels while the truck is already on the road (fine, driver and vehicle released)
CALL sp_cust_cancel_trip(5, 37);
