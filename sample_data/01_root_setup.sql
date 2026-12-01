/* 01_root_setup.sql
   RUN AS: root
   Routes, the public sign-up password, and the two HR staff + their logins.
   (Only root can register HR staff. Routes have no procedure, so root enters them.)
*/
USE bfl;

-- demo password for the public sign-up login (users.sql generated a random one)
ALTER USER 'registrar'@'%' IDENTIFIED BY 'Registrar#Demo2026';

INSERT INTO route(name, stopOvers, inspectionPoint) VALUES
  ('Kampala-Entebbe', 1, 'Abayita Ababiri weighbridge'),
  ('Kampala-Jinja', 2, 'Njeru checkpoint'),
  ('Kampala-Masaka', 2, 'Lukaya weighbridge'),
  ('Kampala-Mbarara', 3, 'Kyazanga weighbridge'),
  ('Kampala-Mbale', 3, 'Bugiri checkpoint'),
  ('Kampala-Gulu', 3, 'Karuma checkpoint'),
  ('Kampala-Fort Portal', 3, 'Kyenjojo checkpoint'),
  ('Kampala-Arua', 4, 'Pakwach checkpoint'),
  ('Kampala-Mukono', 1, 'Seeta checkpoint'),
  ('Kampala City Loop', 0, 'Busega checkpoint');

CALL sp_hr_register_staff('Grace', 'Nakato', 'grace.nakato@bfl.example', '256705541240', 'Entebbe,UG', '2022-07-20', '1978-03-29', 'hr', 'Kampala', 2050000);
CALL sp_hr_register_staff('Brian', 'Kamya', 'brian.kamya@bfl.example', '256735641989', 'Masaka,UG', '2024-05-05', '1976-06-04', 'hr', 'Kampala', 1900000);
CALL sp_hr_create_account(1);   -- login hr1
CALL sp_hr_create_account(2);   -- login hr2
