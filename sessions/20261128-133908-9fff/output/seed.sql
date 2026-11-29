-- seed.sql - PawCare Clinic Network (PostgreSQL)
-- Generated deterministically by DBA Agent (Stage 6B) from validated sample records; do not edit by hand.
-- Approved design fingerprint (SHA-256): 2999ba3374da3ebb486ebea74475653bb8004bdbb21cab44ad2fe2400caa1eef
-- Run AFTER schema.sql, on the empty database it created. 629 row(s) in 69 table(s).
-- Parents are inserted before children, so all foreign keys hold while loading.

BEGIN;

-- branch: 8 row(s)
INSERT INTO "branch" ("branch_id", "name", "address", "phone", "timezone", "status") VALUES (1, 'Northside Veterinary Clinic', '107 Willow Avenue, Brookfield', '+12025551201', 'Europe/Berlin', 'setup');
INSERT INTO "branch" ("branch_id", "name", "address", "phone", "timezone", "status") VALUES (2, 'Lakeside Veterinary Clinic', '114 Willow Avenue, Brookfield', '+12025551202', 'Europe/Berlin', 'active');
INSERT INTO "branch" ("branch_id", "name", "address", "phone", "timezone", "status") VALUES (3, 'Hillside Veterinary Clinic', '121 Willow Avenue, Brookfield', '+12025551203', 'Europe/Berlin', 'inactive');
INSERT INTO "branch" ("branch_id", "name", "address", "phone", "timezone", "status") VALUES (4, 'Central Veterinary Clinic', '128 Willow Avenue, Brookfield', '+12025551204', 'Europe/Berlin', 'setup');
INSERT INTO "branch" ("branch_id", "name", "address", "phone", "timezone", "status") VALUES (5, 'Riverside Veterinary Clinic', '135 Willow Avenue, Brookfield', '+12025551205', 'Europe/Berlin', 'active');
INSERT INTO "branch" ("branch_id", "name", "address", "phone", "timezone", "status") VALUES (6, 'Parkview Veterinary Clinic', '142 Willow Avenue, Brookfield', '+12025551206', 'Europe/Berlin', 'inactive');
INSERT INTO "branch" ("branch_id", "name", "address", "phone", "timezone", "status") VALUES (7, 'Westgate Veterinary Clinic', '149 Willow Avenue, Brookfield', '+12025551207', 'Europe/Berlin', 'setup');
INSERT INTO "branch" ("branch_id", "name", "address", "phone", "timezone", "status") VALUES (8, 'Oakwood Veterinary Clinic', '156 Willow Avenue, Brookfield', '+12025551208', 'Europe/Berlin', 'active');
SELECT setval(pg_get_serial_sequence('"branch"', 'branch_id'), (SELECT MAX("branch_id") FROM "branch"));

-- branch_hours: 8 row(s)
INSERT INTO "branch_hours" ("branch_hours_id", "weekday", "opens_at", "closes_at", "closes_next_day", "effective_from", "effective_to", "branch_id") VALUES (1, 6, '08:00:00', '17:00:00', FALSE, '2026-01-01', NULL, 1);
INSERT INTO "branch_hours" ("branch_hours_id", "weekday", "opens_at", "closes_at", "closes_next_day", "effective_from", "effective_to", "branch_id") VALUES (2, 0, '08:00:00', '17:00:00', FALSE, '2026-01-01', '2027-11-15', 2);
INSERT INTO "branch_hours" ("branch_hours_id", "weekday", "opens_at", "closes_at", "closes_next_day", "effective_from", "effective_to", "branch_id") VALUES (3, 1, '08:00:00', '17:00:00', FALSE, '2026-01-01', '2027-11-15', 3);
INSERT INTO "branch_hours" ("branch_hours_id", "weekday", "opens_at", "closes_at", "closes_next_day", "effective_from", "effective_to", "branch_id") VALUES (4, 2, '08:00:00', '17:00:00', FALSE, '2026-01-01', '2027-11-15', 4);
INSERT INTO "branch_hours" ("branch_hours_id", "weekday", "opens_at", "closes_at", "closes_next_day", "effective_from", "effective_to", "branch_id") VALUES (5, 3, '08:00:00', '17:00:00', FALSE, '2026-01-01', '2027-11-15', 5);
INSERT INTO "branch_hours" ("branch_hours_id", "weekday", "opens_at", "closes_at", "closes_next_day", "effective_from", "effective_to", "branch_id") VALUES (6, 4, '08:00:00', '17:00:00', FALSE, '2026-01-01', '2027-11-15', 6);
INSERT INTO "branch_hours" ("branch_hours_id", "weekday", "opens_at", "closes_at", "closes_next_day", "effective_from", "effective_to", "branch_id") VALUES (7, 5, '08:00:00', '17:00:00', FALSE, '2026-01-01', '2027-11-15', 7);
INSERT INTO "branch_hours" ("branch_hours_id", "weekday", "opens_at", "closes_at", "closes_next_day", "effective_from", "effective_to", "branch_id") VALUES (8, 6, '08:00:00', '17:00:00', FALSE, '2026-01-01', '2027-11-15', 8);
SELECT setval(pg_get_serial_sequence('"branch_hours"', 'branch_hours_id'), (SELECT MAX("branch_hours_id") FROM "branch_hours"));

-- branch_closure: 8 row(s)
INSERT INTO "branch_closure" ("branch_closure_id", "start_at", "end_at", "reason", "branch_id") VALUES (1, '2026-12-01 09:00:00+00:00', '2026-12-01 18:00:00+00:00', 'Annual wellness consultation', 1);
INSERT INTO "branch_closure" ("branch_closure_id", "start_at", "end_at", "reason", "branch_id") VALUES (2, '2026-12-02 09:00:00+00:00', '2026-12-02 18:00:00+00:00', 'Routine follow-up', 2);
INSERT INTO "branch_closure" ("branch_closure_id", "start_at", "end_at", "reason", "branch_id") VALUES (3, '2026-12-03 09:00:00+00:00', '2026-12-03 18:00:00+00:00', 'Vaccination appointment', 3);
INSERT INTO "branch_closure" ("branch_closure_id", "start_at", "end_at", "reason", "branch_id") VALUES (4, '2026-12-04 09:00:00+00:00', '2026-12-04 18:00:00+00:00', 'Skin irritation review', 4);
INSERT INTO "branch_closure" ("branch_closure_id", "start_at", "end_at", "reason", "branch_id") VALUES (5, '2026-12-05 09:00:00+00:00', '2026-12-05 18:00:00+00:00', 'Dental examination', 5);
INSERT INTO "branch_closure" ("branch_closure_id", "start_at", "end_at", "reason", "branch_id") VALUES (6, '2026-12-06 09:00:00+00:00', '2026-12-06 18:00:00+00:00', 'Diagnostic blood test', 6);
INSERT INTO "branch_closure" ("branch_closure_id", "start_at", "end_at", "reason", "branch_id") VALUES (7, '2026-12-07 09:00:00+00:00', '2026-12-07 18:00:00+00:00', 'Ear examination', 7);
INSERT INTO "branch_closure" ("branch_closure_id", "start_at", "end_at", "reason", "branch_id") VALUES (8, '2026-12-08 09:00:00+00:00', '2026-12-08 18:00:00+00:00', 'Postoperative check', 8);
SELECT setval(pg_get_serial_sequence('"branch_closure"', 'branch_closure_id'), (SELECT MAX("branch_closure_id") FROM "branch_closure"));

-- staff: 24 row(s)
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (1, 'Nadia Bennett', '2000000001', '+12025551201', NULL, '2020-05-01', NULL, 11.00, 'veterinarian', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (2, 'Owen Chen', '2000000002', '+12025551202', 'staff2@pawcare.example.org', '2020-05-01', '2027-11-15', 12.00, 'veterinarian', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (3, 'Lena Hughes', '2000000003', '+12025551203', 'staff3@pawcare.example.org', '2020-05-01', '2027-11-15', 13.00, 'veterinarian', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (4, 'Mateo Rivera', '2000000004', '+12025551204', 'staff4@pawcare.example.org', '2020-05-01', '2027-11-15', 14.00, 'veterinarian', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (5, 'Clara Morgan', '2000000005', '+12025551205', 'staff5@pawcare.example.org', '2020-05-01', '2027-11-15', 15.00, 'veterinarian', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (6, 'Ethan Okafor', '2000000006', '+12025551206', 'staff6@pawcare.example.org', '2020-05-01', '2027-11-15', 16.00, 'veterinarian', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (7, 'Amira Wilson', '2000000007', '+12025551207', 'staff7@pawcare.example.org', '2020-05-01', '2027-11-15', 17.00, 'veterinarian', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (8, 'Noah Kim', '2000000008', '+12025551208', 'staff8@pawcare.example.org', '2020-05-01', '2027-11-15', 18.00, 'veterinarian', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (9, 'Lily Gomez', '2000000009', '+12025551209', 'staff9@pawcare.example.org', '2020-05-01', '2027-11-15', 19.00, 'manager', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (10, 'Felix Patel', '2000000010', '+12025551210', 'staff10@pawcare.example.org', '2020-05-01', '2027-11-15', 20.00, 'manager', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (11, 'Sofia Fischer', '2000000011', '+12025551211', 'staff11@pawcare.example.org', '2020-05-01', '2027-11-15', 21.00, 'manager', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (12, 'Lucas Walker', '2000000012', '+12025551212', 'staff12@pawcare.example.org', '2020-05-01', '2027-11-15', 22.00, 'manager', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (13, 'Nadia Bennett', '2000000013', '+12025551213', 'staff13@pawcare.example.org', '2020-05-01', '2027-11-15', 23.00, 'manager', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (14, 'Owen Chen', '2000000014', '+12025551214', 'staff14@pawcare.example.org', '2020-05-01', '2027-11-15', 24.00, 'manager', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (15, 'Lena Hughes', '2000000015', '+12025551215', 'staff15@pawcare.example.org', '2020-05-01', '2027-11-15', 25.00, 'manager', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (16, 'Mateo Rivera', '2000000016', '+12025551216', 'staff16@pawcare.example.org', '2020-05-01', '2027-11-15', 26.00, 'manager', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (17, 'Clara Morgan', '2000000017', '+12025551217', 'staff17@pawcare.example.org', '2020-05-01', '2027-11-15', 27.00, 'nurse', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (18, 'Ethan Okafor', '2000000018', '+12025551218', 'staff18@pawcare.example.org', '2020-05-01', '2027-11-15', 28.00, 'nurse', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (19, 'Amira Wilson', '2000000019', '+12025551219', 'staff19@pawcare.example.org', '2020-05-01', '2027-11-15', 29.00, 'nurse', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (20, 'Noah Kim', '2000000020', '+12025551220', 'staff20@pawcare.example.org', '2020-05-01', '2027-11-15', 30.00, 'nurse', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (21, 'Lily Gomez', '2000000021', '+12025551221', 'staff21@pawcare.example.org', '2020-05-01', '2027-11-15', 31.00, 'receptionist', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (22, 'Felix Patel', '2000000022', '+12025551222', 'staff22@pawcare.example.org', '2020-05-01', '2027-11-15', 32.00, 'receptionist', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (23, 'Sofia Fischer', '2000000023', '+12025551223', 'staff23@pawcare.example.org', '2020-05-01', '2027-11-15', 33.00, 'receptionist', TRUE);
INSERT INTO "staff" ("staff_id", "full_name", "national_id", "phone", "email", "hire_date", "employment_end", "salary", "primary_role", "active") VALUES (24, 'Lucas Walker', '2000000024', '+12025551224', 'staff24@pawcare.example.org', '2020-05-01', '2027-11-15', 34.00, 'receptionist', TRUE);
SELECT setval(pg_get_serial_sequence('"staff"', 'staff_id'), (SELECT MAX("staff_id") FROM "staff"));

-- staff_role: 25 row(s)
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (1, 'veterinarian', '2026-01-01', NULL, 1);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (2, 'veterinarian', '2026-01-01', '2027-11-15', 2);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (3, 'veterinarian', '2026-01-01', '2027-11-15', 3);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (4, 'veterinarian', '2026-01-01', '2027-11-15', 4);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (5, 'veterinarian', '2026-01-01', '2027-11-15', 5);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (6, 'veterinarian', '2026-01-01', '2027-11-15', 6);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (7, 'veterinarian', '2026-01-01', '2027-11-15', 7);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (8, 'veterinarian', '2026-01-01', '2027-11-15', 8);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (9, 'manager', '2026-01-01', '2027-11-15', 9);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (10, 'manager', '2026-01-01', '2027-11-15', 10);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (11, 'manager', '2026-01-01', '2027-11-15', 11);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (12, 'manager', '2026-01-01', '2027-11-15', 12);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (13, 'manager', '2026-01-01', '2027-11-15', 13);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (14, 'manager', '2026-01-01', '2027-11-15', 14);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (15, 'manager', '2026-01-01', '2027-11-15', 15);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (16, 'manager', '2026-01-01', '2027-11-15', 16);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (17, 'nurse', '2026-01-01', '2027-11-15', 17);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (18, 'nurse', '2026-01-01', '2027-11-15', 18);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (19, 'nurse', '2026-01-01', '2027-11-15', 19);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (20, 'nurse', '2026-01-01', '2027-11-15', 20);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (21, 'receptionist', '2026-01-01', '2027-11-15', 21);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (22, 'receptionist', '2026-01-01', '2027-11-15', 22);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (23, 'receptionist', '2026-01-01', '2027-11-15', 23);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (24, 'receptionist', '2026-01-01', '2027-11-15', 24);
INSERT INTO "staff_role" ("staff_role_id", "role_name", "valid_from", "valid_to", "staff_id") VALUES (25, 'network_admin', '2026-01-01', '2027-11-15', 9);
SELECT setval(pg_get_serial_sequence('"staff_role"', 'staff_role_id'), (SELECT MAX("staff_role_id") FROM "staff_role"));

-- staff_branch_assignment: 24 row(s)
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (1, '2026-01-01', NULL, 1, 1);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (2, '2026-01-01', '2027-11-15', 2, 2);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (3, '2026-01-01', '2027-11-15', 3, 3);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (4, '2026-01-01', '2027-11-15', 4, 4);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (5, '2026-01-01', '2027-11-15', 5, 5);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (6, '2026-01-01', '2027-11-15', 6, 6);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (7, '2026-01-01', '2027-11-15', 7, 7);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (8, '2026-01-01', '2027-11-15', 8, 8);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (9, '2026-01-01', '2027-11-15', 9, 1);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (10, '2026-01-01', '2027-11-15', 10, 2);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (11, '2026-01-01', '2027-11-15', 11, 3);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (12, '2026-01-01', '2027-11-15', 12, 4);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (13, '2026-01-01', '2027-11-15', 13, 5);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (14, '2026-01-01', '2027-11-15', 14, 6);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (15, '2026-01-01', '2027-11-15', 15, 7);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (16, '2026-01-01', '2027-11-15', 16, 8);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (17, '2026-01-01', '2027-11-15', 17, 1);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (18, '2026-01-01', '2027-11-15', 18, 2);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (19, '2026-01-01', '2027-11-15', 19, 3);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (20, '2026-01-01', '2027-11-15', 20, 4);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (21, '2026-01-01', '2027-11-15', 21, 5);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (22, '2026-01-01', '2027-11-15', 22, 6);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (23, '2026-01-01', '2027-11-15', 23, 7);
INSERT INTO "staff_branch_assignment" ("staff_branch_assignment_id", "start_date", "end_date", "staff_id", "branch_id") VALUES (24, '2026-01-01', '2027-11-15', 24, 8);
SELECT setval(pg_get_serial_sequence('"staff_branch_assignment"', 'staff_branch_assignment_id'), (SELECT MAX("staff_branch_assignment_id") FROM "staff_branch_assignment"));

-- veterinarian: 8 row(s)
INSERT INTO "veterinarian" ("veterinarian_id", "license_number", "years_experience", "staff_id") VALUES (1, 'VET-60001', 3, 1);
INSERT INTO "veterinarian" ("veterinarian_id", "license_number", "years_experience", "staff_id") VALUES (2, 'VET-60002', 4, 2);
INSERT INTO "veterinarian" ("veterinarian_id", "license_number", "years_experience", "staff_id") VALUES (3, 'VET-60003', 5, 3);
INSERT INTO "veterinarian" ("veterinarian_id", "license_number", "years_experience", "staff_id") VALUES (4, 'VET-60004', 6, 4);
INSERT INTO "veterinarian" ("veterinarian_id", "license_number", "years_experience", "staff_id") VALUES (5, 'VET-60005', 7, 5);
INSERT INTO "veterinarian" ("veterinarian_id", "license_number", "years_experience", "staff_id") VALUES (6, 'VET-60006', 8, 6);
INSERT INTO "veterinarian" ("veterinarian_id", "license_number", "years_experience", "staff_id") VALUES (7, 'VET-60007', 9, 7);
INSERT INTO "veterinarian" ("veterinarian_id", "license_number", "years_experience", "staff_id") VALUES (8, 'VET-60008', 10, 8);
SELECT setval(pg_get_serial_sequence('"veterinarian"', 'veterinarian_id'), (SELECT MAX("veterinarian_id") FROM "veterinarian"));

-- specialty: 8 row(s)
INSERT INTO "specialty" ("specialty_id", "name", "description") VALUES (1, 'General practice', NULL);
INSERT INTO "specialty" ("specialty_id", "name", "description") VALUES (2, 'Surgery', 'Routine specialty service details for clinic record 2');
INSERT INTO "specialty" ("specialty_id", "name", "description") VALUES (3, 'Dermatology', 'Routine specialty service details for clinic record 3');
INSERT INTO "specialty" ("specialty_id", "name", "description") VALUES (4, 'Dentistry', 'Routine specialty service details for clinic record 4');
INSERT INTO "specialty" ("specialty_id", "name", "description") VALUES (5, 'Internal medicine', 'Routine specialty service details for clinic record 5');
INSERT INTO "specialty" ("specialty_id", "name", "description") VALUES (6, 'Radiology', 'Routine specialty service details for clinic record 6');
INSERT INTO "specialty" ("specialty_id", "name", "description") VALUES (7, 'Cardiology', 'Routine specialty service details for clinic record 7');
INSERT INTO "specialty" ("specialty_id", "name", "description") VALUES (8, 'Emergency medicine', 'Routine specialty service details for clinic record 8');
SELECT setval(pg_get_serial_sequence('"specialty"', 'specialty_id'), (SELECT MAX("specialty_id") FROM "specialty"));

-- vet_specialty: 8 row(s)
INSERT INTO "vet_specialty" ("vet_specialty_id", "assigned_on", "veterinarian_id", "specialty_id") VALUES (1, '2026-01-01', 1, 1);
INSERT INTO "vet_specialty" ("vet_specialty_id", "assigned_on", "veterinarian_id", "specialty_id") VALUES (2, '2026-01-01', 2, 2);
INSERT INTO "vet_specialty" ("vet_specialty_id", "assigned_on", "veterinarian_id", "specialty_id") VALUES (3, '2026-01-01', 3, 3);
INSERT INTO "vet_specialty" ("vet_specialty_id", "assigned_on", "veterinarian_id", "specialty_id") VALUES (4, '2026-01-01', 4, 4);
INSERT INTO "vet_specialty" ("vet_specialty_id", "assigned_on", "veterinarian_id", "specialty_id") VALUES (5, '2026-01-01', 5, 5);
INSERT INTO "vet_specialty" ("vet_specialty_id", "assigned_on", "veterinarian_id", "specialty_id") VALUES (6, '2026-01-01', 6, 6);
INSERT INTO "vet_specialty" ("vet_specialty_id", "assigned_on", "veterinarian_id", "specialty_id") VALUES (7, '2026-01-01', 7, 7);
INSERT INTO "vet_specialty" ("vet_specialty_id", "assigned_on", "veterinarian_id", "specialty_id") VALUES (8, '2026-01-01', 8, 8);
SELECT setval(pg_get_serial_sequence('"vet_specialty"', 'vet_specialty_id'), (SELECT MAX("vet_specialty_id") FROM "vet_specialty"));

-- vet_schedule: 8 row(s)
INSERT INTO "vet_schedule" ("vet_schedule_id", "weekday", "start_time", "end_time", "ends_next_day", "effective_from", "effective_to", "veterinarian_id", "branch_id") VALUES (1, 6, '08:00:00', '17:00:00', FALSE, '2026-01-01', NULL, 1, 1);
INSERT INTO "vet_schedule" ("vet_schedule_id", "weekday", "start_time", "end_time", "ends_next_day", "effective_from", "effective_to", "veterinarian_id", "branch_id") VALUES (2, 0, '08:00:00', '17:00:00', FALSE, '2026-01-01', '2027-11-15', 2, 2);
INSERT INTO "vet_schedule" ("vet_schedule_id", "weekday", "start_time", "end_time", "ends_next_day", "effective_from", "effective_to", "veterinarian_id", "branch_id") VALUES (3, 1, '08:00:00', '17:00:00', FALSE, '2026-01-01', '2027-11-15', 3, 3);
INSERT INTO "vet_schedule" ("vet_schedule_id", "weekday", "start_time", "end_time", "ends_next_day", "effective_from", "effective_to", "veterinarian_id", "branch_id") VALUES (4, 2, '08:00:00', '17:00:00', FALSE, '2026-01-01', '2027-11-15', 4, 4);
INSERT INTO "vet_schedule" ("vet_schedule_id", "weekday", "start_time", "end_time", "ends_next_day", "effective_from", "effective_to", "veterinarian_id", "branch_id") VALUES (5, 3, '08:00:00', '17:00:00', FALSE, '2026-01-01', '2027-11-15', 5, 5);
INSERT INTO "vet_schedule" ("vet_schedule_id", "weekday", "start_time", "end_time", "ends_next_day", "effective_from", "effective_to", "veterinarian_id", "branch_id") VALUES (6, 4, '08:00:00', '17:00:00', FALSE, '2026-01-01', '2027-11-15', 6, 6);
INSERT INTO "vet_schedule" ("vet_schedule_id", "weekday", "start_time", "end_time", "ends_next_day", "effective_from", "effective_to", "veterinarian_id", "branch_id") VALUES (7, 5, '08:00:00', '17:00:00', FALSE, '2026-01-01', '2027-11-15', 7, 7);
INSERT INTO "vet_schedule" ("vet_schedule_id", "weekday", "start_time", "end_time", "ends_next_day", "effective_from", "effective_to", "veterinarian_id", "branch_id") VALUES (8, 6, '08:00:00', '17:00:00', FALSE, '2026-01-01', '2027-11-15', 8, 8);
SELECT setval(pg_get_serial_sequence('"vet_schedule"', 'vet_schedule_id'), (SELECT MAX("vet_schedule_id") FROM "vet_schedule"));

-- branch_management: 8 row(s)
INSERT INTO "branch_management" ("branch_management_id", "starts_at", "ends_at", "interim", "branch_id", "manager_staff_id") VALUES (1, '2026-11-01 09:00:00+00:00', NULL, TRUE, 1, 9);
INSERT INTO "branch_management" ("branch_management_id", "starts_at", "ends_at", "interim", "branch_id", "manager_staff_id") VALUES (2, '2026-11-02 09:00:00+00:00', '2026-11-02 18:00:00+00:00', FALSE, 2, 10);
INSERT INTO "branch_management" ("branch_management_id", "starts_at", "ends_at", "interim", "branch_id", "manager_staff_id") VALUES (3, '2026-11-03 09:00:00+00:00', '2026-11-03 18:00:00+00:00', TRUE, 3, 11);
INSERT INTO "branch_management" ("branch_management_id", "starts_at", "ends_at", "interim", "branch_id", "manager_staff_id") VALUES (4, '2026-11-04 09:00:00+00:00', '2026-11-04 18:00:00+00:00', FALSE, 4, 12);
INSERT INTO "branch_management" ("branch_management_id", "starts_at", "ends_at", "interim", "branch_id", "manager_staff_id") VALUES (5, '2026-11-05 09:00:00+00:00', '2026-11-05 18:00:00+00:00', TRUE, 5, 13);
INSERT INTO "branch_management" ("branch_management_id", "starts_at", "ends_at", "interim", "branch_id", "manager_staff_id") VALUES (6, '2026-11-06 09:00:00+00:00', '2026-11-06 18:00:00+00:00', FALSE, 6, 14);
INSERT INTO "branch_management" ("branch_management_id", "starts_at", "ends_at", "interim", "branch_id", "manager_staff_id") VALUES (7, '2026-11-07 09:00:00+00:00', '2026-11-07 18:00:00+00:00', TRUE, 7, 15);
INSERT INTO "branch_management" ("branch_management_id", "starts_at", "ends_at", "interim", "branch_id", "manager_staff_id") VALUES (8, '2026-11-08 09:00:00+00:00', '2026-11-08 18:00:00+00:00', FALSE, 8, 16);
SELECT setval(pg_get_serial_sequence('"branch_management"', 'branch_management_id'), (SELECT MAX("branch_management_id") FROM "branch_management"));

-- app_account: 24 row(s)
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (1, 'clinicuser01', NULL, NULL, 'active', 1);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (2, 'clinicuser02', '$argon2id$v=19$m=65536,t=3,p=1$ZGVtb3NhbHQ$ZGVtb2hhc2g', '2026-11-02 10:00:00+00:00', 'disabled', 2);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (3, 'clinicuser03', NULL, '2026-11-03 10:00:00+00:00', 'locked', 3);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (4, 'clinicuser04', NULL, '2026-11-04 10:00:00+00:00', 'active', 4);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (5, 'clinicuser05', NULL, '2026-11-05 10:00:00+00:00', 'disabled', 5);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (6, 'clinicuser06', NULL, '2026-11-06 10:00:00+00:00', 'locked', 6);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (7, 'clinicuser07', NULL, '2026-11-07 10:00:00+00:00', 'active', 7);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (8, 'clinicuser08', NULL, '2026-11-08 10:00:00+00:00', 'disabled', 8);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (9, 'clinicuser09', NULL, '2026-11-09 10:00:00+00:00', 'locked', 9);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (10, 'clinicuser10', NULL, '2026-11-10 10:00:00+00:00', 'active', 10);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (11, 'clinicuser11', NULL, '2026-11-11 10:00:00+00:00', 'disabled', 11);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (12, 'clinicuser12', NULL, '2026-11-12 10:00:00+00:00', 'locked', 12);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (13, 'clinicuser13', NULL, '2026-11-13 10:00:00+00:00', 'active', 13);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (14, 'clinicuser14', NULL, '2026-11-14 10:00:00+00:00', 'disabled', 14);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (15, 'clinicuser15', NULL, '2026-11-15 10:00:00+00:00', 'locked', 15);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (16, 'clinicuser16', NULL, '2026-11-16 10:00:00+00:00', 'active', 16);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (17, 'clinicuser17', NULL, '2026-11-17 10:00:00+00:00', 'disabled', 17);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (18, 'clinicuser18', NULL, '2026-11-18 10:00:00+00:00', 'locked', 18);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (19, 'clinicuser19', NULL, '2026-11-19 10:00:00+00:00', 'active', 19);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (20, 'clinicuser20', NULL, '2026-11-20 10:00:00+00:00', 'disabled', 20);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (21, 'clinicuser21', NULL, '2026-11-01 10:00:00+00:00', 'locked', 21);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (22, 'clinicuser22', NULL, '2026-11-02 10:00:00+00:00', 'active', 22);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (23, 'clinicuser23', NULL, '2026-11-03 10:00:00+00:00', 'disabled', 23);
INSERT INTO "app_account" ("app_account_id", "username", "credential_hash", "last_login", "status", "staff_id") VALUES (24, 'clinicuser24', NULL, '2026-11-04 10:00:00+00:00', 'locked', 24);
SELECT setval(pg_get_serial_sequence('"app_account"', 'app_account_id'), (SELECT MAX("app_account_id") FROM "app_account"));

-- role_permission: 8 row(s)
INSERT INTO "role_permission" ("role_permission_id", "role_name", "permission_code", "access_scope") VALUES (1, 'veterinarian', 'manage_appointments', 'own');
INSERT INTO "role_permission" ("role_permission_id", "role_name", "permission_code", "access_scope") VALUES (2, 'nurse', 'read_medical_history', 'branch');
INSERT INTO "role_permission" ("role_permission_id", "role_name", "permission_code", "access_scope") VALUES (3, 'receptionist', 'update_stock', 'network');
INSERT INTO "role_permission" ("role_permission_id", "role_name", "permission_code", "access_scope") VALUES (4, 'manager', 'review_invoices', 'patient');
INSERT INTO "role_permission" ("role_permission_id", "role_name", "permission_code", "access_scope") VALUES (5, 'network_admin', 'view_reports', 'own');
INSERT INTO "role_permission" ("role_permission_id", "role_name", "permission_code", "access_scope") VALUES (6, 'veterinarian', 'edit_schedules', 'branch');
INSERT INTO "role_permission" ("role_permission_id", "role_name", "permission_code", "access_scope") VALUES (7, 'nurse', 'issue_refunds', 'network');
INSERT INTO "role_permission" ("role_permission_id", "role_name", "permission_code", "access_scope") VALUES (8, 'receptionist', 'manage_users', 'patient');
SELECT setval(pg_get_serial_sequence('"role_permission"', 'role_permission_id'), (SELECT MAX("role_permission_id") FROM "role_permission"));

-- owner: 8 row(s)
INSERT INTO "owner" ("owner_id", "full_name", "national_id", "email", "preferred_contact", "registered_on", "loyalty_tier", "active") VALUES (1, 'Nadia Bennett', '3000000001', NULL, 'sms', '2022-08-15', 'none', TRUE);
INSERT INTO "owner" ("owner_id", "full_name", "national_id", "email", "preferred_contact", "registered_on", "loyalty_tier", "active") VALUES (2, 'Owen Chen', '3000000002', 'owner2@pawcare.example.org', 'email', '2022-08-15', 'silver', TRUE);
INSERT INTO "owner" ("owner_id", "full_name", "national_id", "email", "preferred_contact", "registered_on", "loyalty_tier", "active") VALUES (3, 'Lena Hughes', '3000000003', 'owner3@pawcare.example.org', 'phone', '2022-08-15', 'gold', TRUE);
INSERT INTO "owner" ("owner_id", "full_name", "national_id", "email", "preferred_contact", "registered_on", "loyalty_tier", "active") VALUES (4, 'Mateo Rivera', '3000000004', 'owner4@pawcare.example.org', 'sms', '2022-08-15', 'none', TRUE);
INSERT INTO "owner" ("owner_id", "full_name", "national_id", "email", "preferred_contact", "registered_on", "loyalty_tier", "active") VALUES (5, 'Clara Morgan', '3000000005', 'owner5@pawcare.example.org', 'email', '2022-08-15', 'silver', TRUE);
INSERT INTO "owner" ("owner_id", "full_name", "national_id", "email", "preferred_contact", "registered_on", "loyalty_tier", "active") VALUES (6, 'Ethan Okafor', '3000000006', 'owner6@pawcare.example.org', 'phone', '2022-08-15', 'gold', TRUE);
INSERT INTO "owner" ("owner_id", "full_name", "national_id", "email", "preferred_contact", "registered_on", "loyalty_tier", "active") VALUES (7, 'Amira Wilson', '3000000007', 'owner7@pawcare.example.org', 'sms', '2022-08-15', 'none', TRUE);
INSERT INTO "owner" ("owner_id", "full_name", "national_id", "email", "preferred_contact", "registered_on", "loyalty_tier", "active") VALUES (8, 'Noah Kim', '3000000008', 'owner8@pawcare.example.org', 'email', '2022-08-15', 'silver', TRUE);
SELECT setval(pg_get_serial_sequence('"owner"', 'owner_id'), (SELECT MAX("owner_id") FROM "owner"));

-- owner_phone: 8 row(s)
INSERT INTO "owner_phone" ("owner_phone_id", "phone_number", "is_primary", "active", "owner_id") VALUES (1, '+12025551201', TRUE, TRUE, 1);
INSERT INTO "owner_phone" ("owner_phone_id", "phone_number", "is_primary", "active", "owner_id") VALUES (2, '+12025551202', TRUE, TRUE, 2);
INSERT INTO "owner_phone" ("owner_phone_id", "phone_number", "is_primary", "active", "owner_id") VALUES (3, '+12025551203', TRUE, TRUE, 3);
INSERT INTO "owner_phone" ("owner_phone_id", "phone_number", "is_primary", "active", "owner_id") VALUES (4, '+12025551204', TRUE, TRUE, 4);
INSERT INTO "owner_phone" ("owner_phone_id", "phone_number", "is_primary", "active", "owner_id") VALUES (5, '+12025551205', TRUE, TRUE, 5);
INSERT INTO "owner_phone" ("owner_phone_id", "phone_number", "is_primary", "active", "owner_id") VALUES (6, '+12025551206', TRUE, TRUE, 6);
INSERT INTO "owner_phone" ("owner_phone_id", "phone_number", "is_primary", "active", "owner_id") VALUES (7, '+12025551207', TRUE, TRUE, 7);
INSERT INTO "owner_phone" ("owner_phone_id", "phone_number", "is_primary", "active", "owner_id") VALUES (8, '+12025551208', TRUE, TRUE, 8);
SELECT setval(pg_get_serial_sequence('"owner_phone"', 'owner_phone_id'), (SELECT MAX("owner_phone_id") FROM "owner_phone"));

-- owner_address: 8 row(s)
INSERT INTO "owner_address" ("owner_address_id", "address", "is_primary", "starts_on", "ends_on", "owner_id") VALUES (1, '107 Willow Avenue, Brookfield', TRUE, '2026-01-01', NULL, 1);
INSERT INTO "owner_address" ("owner_address_id", "address", "is_primary", "starts_on", "ends_on", "owner_id") VALUES (2, '114 Willow Avenue, Brookfield', TRUE, '2026-01-01', '2027-11-15', 2);
INSERT INTO "owner_address" ("owner_address_id", "address", "is_primary", "starts_on", "ends_on", "owner_id") VALUES (3, '121 Willow Avenue, Brookfield', TRUE, '2026-01-01', '2027-11-15', 3);
INSERT INTO "owner_address" ("owner_address_id", "address", "is_primary", "starts_on", "ends_on", "owner_id") VALUES (4, '128 Willow Avenue, Brookfield', TRUE, '2026-01-01', '2027-11-15', 4);
INSERT INTO "owner_address" ("owner_address_id", "address", "is_primary", "starts_on", "ends_on", "owner_id") VALUES (5, '135 Willow Avenue, Brookfield', TRUE, '2026-01-01', '2027-11-15', 5);
INSERT INTO "owner_address" ("owner_address_id", "address", "is_primary", "starts_on", "ends_on", "owner_id") VALUES (6, '142 Willow Avenue, Brookfield', TRUE, '2026-01-01', '2027-11-15', 6);
INSERT INTO "owner_address" ("owner_address_id", "address", "is_primary", "starts_on", "ends_on", "owner_id") VALUES (7, '149 Willow Avenue, Brookfield', TRUE, '2026-01-01', '2027-11-15', 7);
INSERT INTO "owner_address" ("owner_address_id", "address", "is_primary", "starts_on", "ends_on", "owner_id") VALUES (8, '156 Willow Avenue, Brookfield', TRUE, '2026-01-01', '2027-11-15', 8);
SELECT setval(pg_get_serial_sequence('"owner_address"', 'owner_address_id'), (SELECT MAX("owner_address_id") FROM "owner_address"));

-- owner_contact_permission: 8 row(s)
INSERT INTO "owner_contact_permission" ("owner_contact_permission_id", "channel", "allowed", "effective_on", "owner_id") VALUES (1, 'sms', TRUE, '2026-01-01', 1);
INSERT INTO "owner_contact_permission" ("owner_contact_permission_id", "channel", "allowed", "effective_on", "owner_id") VALUES (2, 'email', FALSE, '2026-01-01', 2);
INSERT INTO "owner_contact_permission" ("owner_contact_permission_id", "channel", "allowed", "effective_on", "owner_id") VALUES (3, 'phone', TRUE, '2026-01-01', 3);
INSERT INTO "owner_contact_permission" ("owner_contact_permission_id", "channel", "allowed", "effective_on", "owner_id") VALUES (4, 'sms', FALSE, '2026-01-01', 4);
INSERT INTO "owner_contact_permission" ("owner_contact_permission_id", "channel", "allowed", "effective_on", "owner_id") VALUES (5, 'email', TRUE, '2026-01-01', 5);
INSERT INTO "owner_contact_permission" ("owner_contact_permission_id", "channel", "allowed", "effective_on", "owner_id") VALUES (6, 'phone', FALSE, '2026-01-01', 6);
INSERT INTO "owner_contact_permission" ("owner_contact_permission_id", "channel", "allowed", "effective_on", "owner_id") VALUES (7, 'sms', TRUE, '2026-01-01', 7);
INSERT INTO "owner_contact_permission" ("owner_contact_permission_id", "channel", "allowed", "effective_on", "owner_id") VALUES (8, 'email', FALSE, '2026-01-01', 8);
SELECT setval(pg_get_serial_sequence('"owner_contact_permission"', 'owner_contact_permission_id'), (SELECT MAX("owner_contact_permission_id") FROM "owner_contact_permission"));

-- species: 8 row(s)
INSERT INTO "species" ("species_id", "name") VALUES (1, 'Dog');
INSERT INTO "species" ("species_id", "name") VALUES (2, 'Cat');
INSERT INTO "species" ("species_id", "name") VALUES (3, 'Rabbit');
INSERT INTO "species" ("species_id", "name") VALUES (4, 'Bird');
INSERT INTO "species" ("species_id", "name") VALUES (5, 'Reptile');
INSERT INTO "species" ("species_id", "name") VALUES (6, 'Hamster');
INSERT INTO "species" ("species_id", "name") VALUES (7, 'Ferret');
INSERT INTO "species" ("species_id", "name") VALUES (8, 'Turtle');
SELECT setval(pg_get_serial_sequence('"species"', 'species_id'), (SELECT MAX("species_id") FROM "species"));

-- breed: 8 row(s)
INSERT INTO "breed" ("breed_id", "name", "species_id") VALUES (1, 'Labrador Retriever', 1);
INSERT INTO "breed" ("breed_id", "name", "species_id") VALUES (2, 'Domestic Shorthair', 2);
INSERT INTO "breed" ("breed_id", "name", "species_id") VALUES (3, 'Holland Lop', 3);
INSERT INTO "breed" ("breed_id", "name", "species_id") VALUES (4, 'Cockatiel', 4);
INSERT INTO "breed" ("breed_id", "name", "species_id") VALUES (5, 'Bearded Dragon', 5);
INSERT INTO "breed" ("breed_id", "name", "species_id") VALUES (6, 'Syrian Hamster', 6);
INSERT INTO "breed" ("breed_id", "name", "species_id") VALUES (7, 'Domestic Ferret', 7);
INSERT INTO "breed" ("breed_id", "name", "species_id") VALUES (8, 'Red Eared Slider', 8);
SELECT setval(pg_get_serial_sequence('"breed"', 'breed_id'), (SELECT MAX("breed_id") FROM "breed"));

-- pet: 12 row(s)
INSERT INTO "pet" ("pet_id", "name", "sex", "birth_date", "birth_approximate", "color", "neutered", "microchip", "deceased_on", "allergy_status", "ownership_status", "active", "species_id", "breed_id") VALUES (1, 'Milo', 'female', NULL, FALSE, NULL, FALSE, NULL, NULL, 'known', 'owned', TRUE, 1, 1);
INSERT INTO "pet" ("pet_id", "name", "sex", "birth_date", "birth_approximate", "color", "neutered", "microchip", "deceased_on", "allergy_status", "ownership_status", "active", "species_id", "breed_id") VALUES (2, 'Luna', 'male', '2020-02-12', FALSE, 'Color for clinic record 2', TRUE, 'Microchip for clinic record 2', NULL, 'known', 'owned', TRUE, 2, 2);
INSERT INTO "pet" ("pet_id", "name", "sex", "birth_date", "birth_approximate", "color", "neutered", "microchip", "deceased_on", "allergy_status", "ownership_status", "active", "species_id", "breed_id") VALUES (3, 'Bella', 'female', '2020-03-12', FALSE, 'Color for clinic record 3', FALSE, 'Microchip for clinic record 3', NULL, 'known', 'owned', TRUE, 3, 3);
INSERT INTO "pet" ("pet_id", "name", "sex", "birth_date", "birth_approximate", "color", "neutered", "microchip", "deceased_on", "allergy_status", "ownership_status", "active", "species_id", "breed_id") VALUES (4, 'Max', 'male', '2020-04-12', FALSE, 'Color for clinic record 4', TRUE, 'Microchip for clinic record 4', NULL, 'known', 'owned', TRUE, 4, 4);
INSERT INTO "pet" ("pet_id", "name", "sex", "birth_date", "birth_approximate", "color", "neutered", "microchip", "deceased_on", "allergy_status", "ownership_status", "active", "species_id", "breed_id") VALUES (5, 'Coco', 'female', '2020-05-12', FALSE, 'Color for clinic record 5', FALSE, 'Microchip for clinic record 5', NULL, 'known', 'owned', TRUE, 5, 5);
INSERT INTO "pet" ("pet_id", "name", "sex", "birth_date", "birth_approximate", "color", "neutered", "microchip", "deceased_on", "allergy_status", "ownership_status", "active", "species_id", "breed_id") VALUES (6, 'Charlie', 'male', '2020-06-12', FALSE, 'Color for clinic record 6', TRUE, 'Microchip for clinic record 6', NULL, 'known', 'owned', TRUE, 6, 6);
INSERT INTO "pet" ("pet_id", "name", "sex", "birth_date", "birth_approximate", "color", "neutered", "microchip", "deceased_on", "allergy_status", "ownership_status", "active", "species_id", "breed_id") VALUES (7, 'Ruby', 'female', '2020-07-12', FALSE, 'Color for clinic record 7', FALSE, 'Microchip for clinic record 7', NULL, 'known', 'owned', TRUE, 7, 7);
INSERT INTO "pet" ("pet_id", "name", "sex", "birth_date", "birth_approximate", "color", "neutered", "microchip", "deceased_on", "allergy_status", "ownership_status", "active", "species_id", "breed_id") VALUES (8, 'Leo', 'male', '2020-08-12', FALSE, 'Color for clinic record 8', TRUE, 'Microchip for clinic record 8', NULL, 'known', 'owned', TRUE, 8, 8);
INSERT INTO "pet" ("pet_id", "name", "sex", "birth_date", "birth_approximate", "color", "neutered", "microchip", "deceased_on", "allergy_status", "ownership_status", "active", "species_id", "breed_id") VALUES (9, 'Nala', 'female', '2020-01-12', FALSE, 'Color for clinic record 9', FALSE, 'Microchip for clinic record 9', NULL, 'unknown', 'awaiting_owner', TRUE, 1, 1);
INSERT INTO "pet" ("pet_id", "name", "sex", "birth_date", "birth_approximate", "color", "neutered", "microchip", "deceased_on", "allergy_status", "ownership_status", "active", "species_id", "breed_id") VALUES (10, 'Simba', 'male', '2020-02-12', FALSE, 'Color for clinic record 10', TRUE, 'Microchip for clinic record 10', NULL, 'none', 'unidentified', TRUE, 2, 2);
INSERT INTO "pet" ("pet_id", "name", "sex", "birth_date", "birth_approximate", "color", "neutered", "microchip", "deceased_on", "allergy_status", "ownership_status", "active", "species_id", "breed_id") VALUES (11, 'Mochi', 'unknown', '2020-03-12', FALSE, 'Color for clinic record 11', FALSE, 'Microchip for clinic record 11', NULL, 'unknown', 'awaiting_owner', TRUE, 3, 3);
INSERT INTO "pet" ("pet_id", "name", "sex", "birth_date", "birth_approximate", "color", "neutered", "microchip", "deceased_on", "allergy_status", "ownership_status", "active", "species_id", "breed_id") VALUES (12, 'Poppy', 'male', '2020-04-12', FALSE, 'Color for clinic record 12', NULL, 'Microchip for clinic record 12', '2026-11-24', 'none', 'unidentified', TRUE, 4, NULL);
SELECT setval(pg_get_serial_sequence('"pet"', 'pet_id'), (SELECT MAX("pet_id") FROM "pet"));

-- pet_ownership: 12 row(s)
INSERT INTO "pet_ownership" ("pet_ownership_id", "starts_on", "ends_on", "is_primary", "pet_id", "owner_id") VALUES (1, '2022-01-01', NULL, TRUE, 1, 1);
INSERT INTO "pet_ownership" ("pet_ownership_id", "starts_on", "ends_on", "is_primary", "pet_id", "owner_id") VALUES (2, '2022-01-01', NULL, TRUE, 2, 2);
INSERT INTO "pet_ownership" ("pet_ownership_id", "starts_on", "ends_on", "is_primary", "pet_id", "owner_id") VALUES (3, '2022-01-01', NULL, TRUE, 3, 3);
INSERT INTO "pet_ownership" ("pet_ownership_id", "starts_on", "ends_on", "is_primary", "pet_id", "owner_id") VALUES (4, '2022-01-01', NULL, TRUE, 4, 4);
INSERT INTO "pet_ownership" ("pet_ownership_id", "starts_on", "ends_on", "is_primary", "pet_id", "owner_id") VALUES (5, '2022-01-01', NULL, TRUE, 5, 5);
INSERT INTO "pet_ownership" ("pet_ownership_id", "starts_on", "ends_on", "is_primary", "pet_id", "owner_id") VALUES (6, '2022-01-01', NULL, TRUE, 6, 6);
INSERT INTO "pet_ownership" ("pet_ownership_id", "starts_on", "ends_on", "is_primary", "pet_id", "owner_id") VALUES (7, '2022-01-01', NULL, TRUE, 7, 7);
INSERT INTO "pet_ownership" ("pet_ownership_id", "starts_on", "ends_on", "is_primary", "pet_id", "owner_id") VALUES (8, '2022-01-01', NULL, TRUE, 8, 8);
INSERT INTO "pet_ownership" ("pet_ownership_id", "starts_on", "ends_on", "is_primary", "pet_id", "owner_id") VALUES (9, '2022-01-01', '2025-11-30', TRUE, 9, 1);
INSERT INTO "pet_ownership" ("pet_ownership_id", "starts_on", "ends_on", "is_primary", "pet_id", "owner_id") VALUES (10, '2022-01-01', '2025-11-30', TRUE, 10, 2);
INSERT INTO "pet_ownership" ("pet_ownership_id", "starts_on", "ends_on", "is_primary", "pet_id", "owner_id") VALUES (11, '2022-01-01', '2025-11-30', TRUE, 11, 3);
INSERT INTO "pet_ownership" ("pet_ownership_id", "starts_on", "ends_on", "is_primary", "pet_id", "owner_id") VALUES (12, '2022-01-01', '2025-11-30', TRUE, 12, 4);
SELECT setval(pg_get_serial_sequence('"pet_ownership"', 'pet_ownership_id'), (SELECT MAX("pet_ownership_id") FROM "pet_ownership"));

-- pet_allergy: 8 row(s)
INSERT INTO "pet_allergy" ("pet_allergy_id", "allergen", "severity", "notes", "first_noted_on", "pet_id") VALUES (1, 'Chicken protein', 'mild', NULL, NULL, 1);
INSERT INTO "pet_allergy" ("pet_allergy_id", "allergen", "severity", "notes", "first_noted_on", "pet_id") VALUES (2, 'Pollen', 'moderate', 'Care instructions and relevant follow-up for visit 2', '2026-01-01', 2);
INSERT INTO "pet_allergy" ("pet_allergy_id", "allergen", "severity", "notes", "first_noted_on", "pet_id") VALUES (3, 'Beef', 'severe', 'Care instructions and relevant follow-up for visit 3', '2026-01-01', 3);
INSERT INTO "pet_allergy" ("pet_allergy_id", "allergen", "severity", "notes", "first_noted_on", "pet_id") VALUES (4, 'Dust mites', 'unknown', 'Care instructions and relevant follow-up for visit 4', '2026-01-01', 4);
INSERT INTO "pet_allergy" ("pet_allergy_id", "allergen", "severity", "notes", "first_noted_on", "pet_id") VALUES (5, 'Penicillin', 'mild', 'Care instructions and relevant follow-up for visit 5', '2026-01-01', 5);
INSERT INTO "pet_allergy" ("pet_allergy_id", "allergen", "severity", "notes", "first_noted_on", "pet_id") VALUES (6, 'Flea bites', 'moderate', 'Care instructions and relevant follow-up for visit 6', '2026-01-01', 6);
INSERT INTO "pet_allergy" ("pet_allergy_id", "allergen", "severity", "notes", "first_noted_on", "pet_id") VALUES (7, 'Dairy protein', 'severe', 'Care instructions and relevant follow-up for visit 7', '2026-01-01', 7);
INSERT INTO "pet_allergy" ("pet_allergy_id", "allergen", "severity", "notes", "first_noted_on", "pet_id") VALUES (8, 'Grass', 'unknown', 'Care instructions and relevant follow-up for visit 8', '2026-01-01', 8);
SELECT setval(pg_get_serial_sequence('"pet_allergy"', 'pet_allergy_id'), (SELECT MAX("pet_allergy_id") FROM "pet_allergy"));

-- appointment: 12 row(s)
INSERT INTO "appointment" ("appointment_id", "starts_at", "duration_minutes", "reason", "status", "is_emergency", "created_at", "booked_source", "cancel_reason", "cancel_initiator", "pet_id", "booking_owner_id", "branch_id", "booked_vet_id", "effective_vet_id", "actual_vet_id") VALUES (1, '2026-11-01 09:00:00+00:00', 15, 'Annual wellness consultation', 'completed', FALSE, '2026-10-01 10:00:00+00:00', 'receptionist', NULL, NULL, 1, NULL, 1, 1, 1, 1);
INSERT INTO "appointment" ("appointment_id", "starts_at", "duration_minutes", "reason", "status", "is_emergency", "created_at", "booked_source", "cancel_reason", "cancel_initiator", "pet_id", "booking_owner_id", "branch_id", "booked_vet_id", "effective_vet_id", "actual_vet_id") VALUES (2, '2026-11-02 09:00:00+00:00', 30, 'Routine follow-up', 'completed', FALSE, '2026-10-02 10:00:00+00:00', 'receptionist', 'Cancel Reason for clinic record 2', 'clinic', 2, 2, 2, 2, 2, 2);
INSERT INTO "appointment" ("appointment_id", "starts_at", "duration_minutes", "reason", "status", "is_emergency", "created_at", "booked_source", "cancel_reason", "cancel_initiator", "pet_id", "booking_owner_id", "branch_id", "booked_vet_id", "effective_vet_id", "actual_vet_id") VALUES (3, '2026-11-03 09:00:00+00:00', 60, 'Vaccination appointment', 'completed', FALSE, '2026-10-03 10:00:00+00:00', 'receptionist', 'Cancel Reason for clinic record 3', 'owner', 3, 3, 3, 3, 3, 3);
INSERT INTO "appointment" ("appointment_id", "starts_at", "duration_minutes", "reason", "status", "is_emergency", "created_at", "booked_source", "cancel_reason", "cancel_initiator", "pet_id", "booking_owner_id", "branch_id", "booked_vet_id", "effective_vet_id", "actual_vet_id") VALUES (4, '2026-11-04 09:00:00+00:00', 15, 'Skin irritation review', 'completed', FALSE, '2026-10-04 10:00:00+00:00', 'receptionist', 'Cancel Reason for clinic record 4', 'clinic', 4, 4, 4, 4, 4, 4);
INSERT INTO "appointment" ("appointment_id", "starts_at", "duration_minutes", "reason", "status", "is_emergency", "created_at", "booked_source", "cancel_reason", "cancel_initiator", "pet_id", "booking_owner_id", "branch_id", "booked_vet_id", "effective_vet_id", "actual_vet_id") VALUES (5, '2026-11-05 09:00:00+00:00', 30, 'Dental examination', 'completed', FALSE, '2026-10-05 10:00:00+00:00', 'receptionist', 'Cancel Reason for clinic record 5', 'owner', 5, 5, 5, 5, 5, 5);
INSERT INTO "appointment" ("appointment_id", "starts_at", "duration_minutes", "reason", "status", "is_emergency", "created_at", "booked_source", "cancel_reason", "cancel_initiator", "pet_id", "booking_owner_id", "branch_id", "booked_vet_id", "effective_vet_id", "actual_vet_id") VALUES (6, '2026-11-06 09:00:00+00:00', 60, 'Diagnostic blood test', 'completed', FALSE, '2026-10-06 10:00:00+00:00', 'receptionist', 'Cancel Reason for clinic record 6', 'clinic', 6, 6, 6, 6, 6, 6);
INSERT INTO "appointment" ("appointment_id", "starts_at", "duration_minutes", "reason", "status", "is_emergency", "created_at", "booked_source", "cancel_reason", "cancel_initiator", "pet_id", "booking_owner_id", "branch_id", "booked_vet_id", "effective_vet_id", "actual_vet_id") VALUES (7, '2026-11-07 09:00:00+00:00', 15, 'Ear examination', 'completed', FALSE, '2026-10-07 10:00:00+00:00', 'receptionist', 'Cancel Reason for clinic record 7', 'owner', 7, 7, 7, 7, 7, 7);
INSERT INTO "appointment" ("appointment_id", "starts_at", "duration_minutes", "reason", "status", "is_emergency", "created_at", "booked_source", "cancel_reason", "cancel_initiator", "pet_id", "booking_owner_id", "branch_id", "booked_vet_id", "effective_vet_id", "actual_vet_id") VALUES (8, '2026-11-08 09:00:00+00:00', 30, 'Postoperative check', 'completed', FALSE, '2026-10-08 10:00:00+00:00', 'receptionist', 'Cancel Reason for clinic record 8', 'clinic', 8, 8, 8, 8, 8, 8);
INSERT INTO "appointment" ("appointment_id", "starts_at", "duration_minutes", "reason", "status", "is_emergency", "created_at", "booked_source", "cancel_reason", "cancel_initiator", "pet_id", "booking_owner_id", "branch_id", "booked_vet_id", "effective_vet_id", "actual_vet_id") VALUES (9, '2026-11-08 09:00:00+00:00', 60, 'Annual wellness consultation', 'scheduled', FALSE, '2026-10-09 10:00:00+00:00', 'owner', 'Cancel Reason for clinic record 9', 'owner', 1, 1, 1, 1, 1, NULL);
INSERT INTO "appointment" ("appointment_id", "starts_at", "duration_minutes", "reason", "status", "is_emergency", "created_at", "booked_source", "cancel_reason", "cancel_initiator", "pet_id", "booking_owner_id", "branch_id", "booked_vet_id", "effective_vet_id", "actual_vet_id") VALUES (10, '2026-11-09 09:00:00+00:00', 15, 'Routine follow-up', 'confirmed', FALSE, '2026-10-10 10:00:00+00:00', 'receptionist', 'Cancel Reason for clinic record 10', 'clinic', 2, 2, 2, 2, 2, NULL);
INSERT INTO "appointment" ("appointment_id", "starts_at", "duration_minutes", "reason", "status", "is_emergency", "created_at", "booked_source", "cancel_reason", "cancel_initiator", "pet_id", "booking_owner_id", "branch_id", "booked_vet_id", "effective_vet_id", "actual_vet_id") VALUES (11, '2026-11-10 09:00:00+00:00', 30, 'Vaccination appointment', 'cancelled', FALSE, '2026-10-11 10:00:00+00:00', 'receptionist', 'Owner requested rescheduling', 'owner', 3, 3, 3, 3, 3, NULL);
INSERT INTO "appointment" ("appointment_id", "starts_at", "duration_minutes", "reason", "status", "is_emergency", "created_at", "booked_source", "cancel_reason", "cancel_initiator", "pet_id", "booking_owner_id", "branch_id", "booked_vet_id", "effective_vet_id", "actual_vet_id") VALUES (12, '2026-11-11 09:00:00+00:00', 60, 'Skin irritation review', 'no_show', TRUE, '2026-10-12 10:00:00+00:00', 'walk_in', NULL, NULL, 4, 4, 4, 4, 4, NULL);
SELECT setval(pg_get_serial_sequence('"appointment"', 'appointment_id'), (SELECT MAX("appointment_id") FROM "appointment"));

-- clinical_access_grant: 8 row(s)
INSERT INTO "clinical_access_grant" ("clinical_access_grant_id", "starts_at", "ends_at", "reason", "status", "app_account_id", "pet_id", "appointment_id") VALUES (1, '2026-11-01 09:00:00+00:00', '2026-11-01 18:00:00+00:00', 'Annual wellness consultation', 'active', 1, 1, NULL);
INSERT INTO "clinical_access_grant" ("clinical_access_grant_id", "starts_at", "ends_at", "reason", "status", "app_account_id", "pet_id", "appointment_id") VALUES (2, '2026-11-02 09:00:00+00:00', '2026-11-02 18:00:00+00:00', 'Routine follow-up', 'revoked', 2, 2, 2);
INSERT INTO "clinical_access_grant" ("clinical_access_grant_id", "starts_at", "ends_at", "reason", "status", "app_account_id", "pet_id", "appointment_id") VALUES (3, '2026-11-03 09:00:00+00:00', '2026-11-03 18:00:00+00:00', 'Vaccination appointment', 'expired', 3, 3, 3);
INSERT INTO "clinical_access_grant" ("clinical_access_grant_id", "starts_at", "ends_at", "reason", "status", "app_account_id", "pet_id", "appointment_id") VALUES (4, '2026-11-04 09:00:00+00:00', '2026-11-04 18:00:00+00:00', 'Skin irritation review', 'active', 4, 4, 4);
INSERT INTO "clinical_access_grant" ("clinical_access_grant_id", "starts_at", "ends_at", "reason", "status", "app_account_id", "pet_id", "appointment_id") VALUES (5, '2026-11-05 09:00:00+00:00', '2026-11-05 18:00:00+00:00', 'Dental examination', 'revoked', 5, 5, 5);
INSERT INTO "clinical_access_grant" ("clinical_access_grant_id", "starts_at", "ends_at", "reason", "status", "app_account_id", "pet_id", "appointment_id") VALUES (6, '2026-11-06 09:00:00+00:00', '2026-11-06 18:00:00+00:00', 'Diagnostic blood test', 'expired', 6, 6, 6);
INSERT INTO "clinical_access_grant" ("clinical_access_grant_id", "starts_at", "ends_at", "reason", "status", "app_account_id", "pet_id", "appointment_id") VALUES (7, '2026-11-07 09:00:00+00:00', '2026-11-07 18:00:00+00:00', 'Ear examination', 'active', 7, 7, 7);
INSERT INTO "clinical_access_grant" ("clinical_access_grant_id", "starts_at", "ends_at", "reason", "status", "app_account_id", "pet_id", "appointment_id") VALUES (8, '2026-11-08 09:00:00+00:00', '2026-11-08 18:00:00+00:00', 'Postoperative check', 'revoked', 8, 8, 8);
SELECT setval(pg_get_serial_sequence('"clinical_access_grant"', 'clinical_access_grant_id'), (SELECT MAX("clinical_access_grant_id") FROM "clinical_access_grant"));

-- appointment_change: 8 row(s)
INSERT INTO "appointment_change" ("appointment_change_id", "change_type", "changed_at", "reason", "old_values", "new_values", "appointment_id", "changed_by_staff_id") VALUES (1, 'create', '2026-11-01 10:00:00+00:00', 'Annual wellness consultation', NULL, NULL, 1, NULL);
INSERT INTO "appointment_change" ("appointment_change_id", "change_type", "changed_at", "reason", "old_values", "new_values", "appointment_id", "changed_by_staff_id") VALUES (2, 'reschedule', '2026-11-02 10:00:00+00:00', 'Routine follow-up', '{"status": "confirmed", "record_id": 2}', '{"status": "confirmed", "record_id": 2}', 2, 2);
INSERT INTO "appointment_change" ("appointment_change_id", "change_type", "changed_at", "reason", "old_values", "new_values", "appointment_id", "changed_by_staff_id") VALUES (3, 'cancel', '2026-11-03 10:00:00+00:00', 'Vaccination appointment', '{"status": "confirmed", "record_id": 3}', '{"status": "confirmed", "record_id": 3}', 3, 3);
INSERT INTO "appointment_change" ("appointment_change_id", "change_type", "changed_at", "reason", "old_values", "new_values", "appointment_id", "changed_by_staff_id") VALUES (4, 'reassign', '2026-11-04 10:00:00+00:00', 'Skin irritation review', '{"status": "confirmed", "record_id": 4}', '{"status": "confirmed", "record_id": 4}', 4, 4);
INSERT INTO "appointment_change" ("appointment_change_id", "change_type", "changed_at", "reason", "old_values", "new_values", "appointment_id", "changed_by_staff_id") VALUES (5, 'status', '2026-11-05 10:00:00+00:00', 'Dental examination', '{"status": "confirmed", "record_id": 5}', '{"status": "confirmed", "record_id": 5}', 5, 5);
INSERT INTO "appointment_change" ("appointment_change_id", "change_type", "changed_at", "reason", "old_values", "new_values", "appointment_id", "changed_by_staff_id") VALUES (6, 'create', '2026-11-06 10:00:00+00:00', 'Diagnostic blood test', '{"status": "confirmed", "record_id": 6}', '{"status": "confirmed", "record_id": 6}', 6, 6);
INSERT INTO "appointment_change" ("appointment_change_id", "change_type", "changed_at", "reason", "old_values", "new_values", "appointment_id", "changed_by_staff_id") VALUES (7, 'reschedule', '2026-11-07 10:00:00+00:00', 'Ear examination', '{"status": "confirmed", "record_id": 7}', '{"status": "confirmed", "record_id": 7}', 7, 7);
INSERT INTO "appointment_change" ("appointment_change_id", "change_type", "changed_at", "reason", "old_values", "new_values", "appointment_id", "changed_by_staff_id") VALUES (8, 'cancel', '2026-11-08 10:00:00+00:00', 'Postoperative check', '{"status": "confirmed", "record_id": 8}', '{"status": "confirmed", "record_id": 8}', 8, 8);
SELECT setval(pg_get_serial_sequence('"appointment_change"', 'appointment_change_id'), (SELECT MAX("appointment_change_id") FROM "appointment_change"));

-- scheduling_exception: 8 row(s)
INSERT INTO "scheduling_exception" ("scheduling_exception_id", "reason", "authorized_at", "exception_type", "appointment_id", "authorized_by_staff_id") VALUES (1, 'Annual wellness consultation', '2026-11-01 10:00:00+00:00', 'hours', 1, 1);
INSERT INTO "scheduling_exception" ("scheduling_exception_id", "reason", "authorized_at", "exception_type", "appointment_id", "authorized_by_staff_id") VALUES (2, 'Routine follow-up', '2026-11-02 10:00:00+00:00', 'holiday', 2, 2);
INSERT INTO "scheduling_exception" ("scheduling_exception_id", "reason", "authorized_at", "exception_type", "appointment_id", "authorized_by_staff_id") VALUES (3, 'Vaccination appointment', '2026-11-03 10:00:00+00:00', 'shift', 3, 3);
INSERT INTO "scheduling_exception" ("scheduling_exception_id", "reason", "authorized_at", "exception_type", "appointment_id", "authorized_by_staff_id") VALUES (4, 'Skin irritation review', '2026-11-04 10:00:00+00:00', 'hours', 4, 4);
INSERT INTO "scheduling_exception" ("scheduling_exception_id", "reason", "authorized_at", "exception_type", "appointment_id", "authorized_by_staff_id") VALUES (5, 'Dental examination', '2026-11-05 10:00:00+00:00', 'holiday', 5, 5);
INSERT INTO "scheduling_exception" ("scheduling_exception_id", "reason", "authorized_at", "exception_type", "appointment_id", "authorized_by_staff_id") VALUES (6, 'Diagnostic blood test', '2026-11-06 10:00:00+00:00', 'shift', 6, 6);
INSERT INTO "scheduling_exception" ("scheduling_exception_id", "reason", "authorized_at", "exception_type", "appointment_id", "authorized_by_staff_id") VALUES (7, 'Ear examination', '2026-11-07 10:00:00+00:00', 'hours', 7, 7);
INSERT INTO "scheduling_exception" ("scheduling_exception_id", "reason", "authorized_at", "exception_type", "appointment_id", "authorized_by_staff_id") VALUES (8, 'Postoperative check', '2026-11-08 10:00:00+00:00', 'holiday', 8, 8);
SELECT setval(pg_get_serial_sequence('"scheduling_exception"', 'scheduling_exception_id'), (SELECT MAX("scheduling_exception_id") FROM "scheduling_exception"));

-- medical_record: 8 row(s)
INSERT INTO "medical_record" ("medical_record_id", "chief_complaint", "symptoms", "temperature_c", "weight_kg", "treatment_notes", "followup_on", "status", "created_at", "finalized_at", "appointment_id", "treating_vet_id") VALUES (1, 'Preventive care', NULL, NULL, NULL, NULL, NULL, 'draft', '2026-11-01 10:00:00+00:00', NULL, 1, 1);
INSERT INTO "medical_record" ("medical_record_id", "chief_complaint", "symptoms", "temperature_c", "weight_kg", "treatment_notes", "followup_on", "status", "created_at", "finalized_at", "appointment_id", "treating_vet_id") VALUES (2, 'Intermittent itching', 'Stable appetite and activity; findings documented at the consultation', 38.50, 6.250, 'Examination completed; care plan discussed with the owner', '2027-11-15', 'finalized', '2026-11-02 10:00:00+00:00', '2026-11-02 12:00:00+00:00', 2, 2);
INSERT INTO "medical_record" ("medical_record_id", "chief_complaint", "symptoms", "temperature_c", "weight_kg", "treatment_notes", "followup_on", "status", "created_at", "finalized_at", "appointment_id", "treating_vet_id") VALUES (3, 'Vaccination visit', 'Stable appetite and activity; findings documented at the consultation', 38.50, 7.250, 'Examination completed; care plan discussed with the owner', '2027-11-15', 'draft', '2026-11-03 10:00:00+00:00', NULL, 3, 3);
INSERT INTO "medical_record" ("medical_record_id", "chief_complaint", "symptoms", "temperature_c", "weight_kg", "treatment_notes", "followup_on", "status", "created_at", "finalized_at", "appointment_id", "treating_vet_id") VALUES (4, 'Dental discomfort', 'Stable appetite and activity; findings documented at the consultation', 38.50, 8.250, 'Examination completed; care plan discussed with the owner', '2027-11-15', 'finalized', '2026-11-04 10:00:00+00:00', '2026-11-04 12:00:00+00:00', 4, 4);
INSERT INTO "medical_record" ("medical_record_id", "chief_complaint", "symptoms", "temperature_c", "weight_kg", "treatment_notes", "followup_on", "status", "created_at", "finalized_at", "appointment_id", "treating_vet_id") VALUES (5, 'Mild digestive symptoms', 'Stable appetite and activity; findings documented at the consultation', 38.50, 9.250, 'Examination completed; care plan discussed with the owner', '2027-11-15', 'draft', '2026-11-05 10:00:00+00:00', NULL, 5, 5);
INSERT INTO "medical_record" ("medical_record_id", "chief_complaint", "symptoms", "temperature_c", "weight_kg", "treatment_notes", "followup_on", "status", "created_at", "finalized_at", "appointment_id", "treating_vet_id") VALUES (6, 'Routine laboratory test', 'Stable appetite and activity; findings documented at the consultation', 38.50, 10.250, 'Examination completed; care plan discussed with the owner', '2027-11-15', 'finalized', '2026-11-06 10:00:00+00:00', '2026-11-06 12:00:00+00:00', 6, 6);
INSERT INTO "medical_record" ("medical_record_id", "chief_complaint", "symptoms", "temperature_c", "weight_kg", "treatment_notes", "followup_on", "status", "created_at", "finalized_at", "appointment_id", "treating_vet_id") VALUES (7, 'Ear scratching', 'Stable appetite and activity; findings documented at the consultation', 38.50, 11.250, 'Examination completed; care plan discussed with the owner', '2027-11-15', 'draft', '2026-11-07 10:00:00+00:00', NULL, 7, 7);
INSERT INTO "medical_record" ("medical_record_id", "chief_complaint", "symptoms", "temperature_c", "weight_kg", "treatment_notes", "followup_on", "status", "created_at", "finalized_at", "appointment_id", "treating_vet_id") VALUES (8, 'Follow-up visit', 'Stable appetite and activity; findings documented at the consultation', 38.50, 12.250, 'Examination completed; care plan discussed with the owner', '2027-11-15', 'finalized', '2026-11-08 10:00:00+00:00', '2026-11-08 12:00:00+00:00', 8, 8);
SELECT setval(pg_get_serial_sequence('"medical_record"', 'medical_record_id'), (SELECT MAX("medical_record_id") FROM "medical_record"));

-- weight_measurement: 8 row(s)
INSERT INTO "weight_measurement" ("weight_measurement_id", "measured_at", "weight_kg", "pet_id", "medical_record_id") VALUES (1, '2026-11-01 10:00:00+00:00', 4.250, 1, NULL);
INSERT INTO "weight_measurement" ("weight_measurement_id", "measured_at", "weight_kg", "pet_id", "medical_record_id") VALUES (2, '2026-11-02 10:00:00+00:00', 4.250, 2, 2);
INSERT INTO "weight_measurement" ("weight_measurement_id", "measured_at", "weight_kg", "pet_id", "medical_record_id") VALUES (3, '2026-11-03 10:00:00+00:00', 4.250, 3, 3);
INSERT INTO "weight_measurement" ("weight_measurement_id", "measured_at", "weight_kg", "pet_id", "medical_record_id") VALUES (4, '2026-11-04 10:00:00+00:00', 4.250, 4, 4);
INSERT INTO "weight_measurement" ("weight_measurement_id", "measured_at", "weight_kg", "pet_id", "medical_record_id") VALUES (5, '2026-11-05 10:00:00+00:00', 4.250, 5, 5);
INSERT INTO "weight_measurement" ("weight_measurement_id", "measured_at", "weight_kg", "pet_id", "medical_record_id") VALUES (6, '2026-11-06 10:00:00+00:00', 4.250, 6, 6);
INSERT INTO "weight_measurement" ("weight_measurement_id", "measured_at", "weight_kg", "pet_id", "medical_record_id") VALUES (7, '2026-11-07 10:00:00+00:00', 4.250, 7, 7);
INSERT INTO "weight_measurement" ("weight_measurement_id", "measured_at", "weight_kg", "pet_id", "medical_record_id") VALUES (8, '2026-11-08 10:00:00+00:00', 4.250, 8, 8);
SELECT setval(pg_get_serial_sequence('"weight_measurement"', 'weight_measurement_id'), (SELECT MAX("weight_measurement_id") FROM "weight_measurement"));

-- medical_amendment: 8 row(s)
INSERT INTO "medical_amendment" ("medical_amendment_id", "section_name", "old_value", "new_value", "reason", "amended_at", "medical_record_id", "amended_by_staff_id") VALUES (1, 'Symptoms', NULL, 'Updated examination findings documented', 'Annual wellness consultation', '2026-11-01 10:00:00+00:00', 1, 1);
INSERT INTO "medical_amendment" ("medical_amendment_id", "section_name", "old_value", "new_value", "reason", "amended_at", "medical_record_id", "amended_by_staff_id") VALUES (2, 'Treatment', 'Previous assessment pending review', 'Updated examination findings documented', 'Routine follow-up', '2026-11-02 10:00:00+00:00', 2, 2);
INSERT INTO "medical_amendment" ("medical_amendment_id", "section_name", "old_value", "new_value", "reason", "amended_at", "medical_record_id", "amended_by_staff_id") VALUES (3, 'Clinical observations', 'Previous assessment pending review', 'Updated examination findings documented', 'Vaccination appointment', '2026-11-03 10:00:00+00:00', 3, 3);
INSERT INTO "medical_amendment" ("medical_amendment_id", "section_name", "old_value", "new_value", "reason", "amended_at", "medical_record_id", "amended_by_staff_id") VALUES (4, 'Diagnosis', 'Previous assessment pending review', 'Updated examination findings documented', 'Skin irritation review', '2026-11-04 10:00:00+00:00', 4, 4);
INSERT INTO "medical_amendment" ("medical_amendment_id", "section_name", "old_value", "new_value", "reason", "amended_at", "medical_record_id", "amended_by_staff_id") VALUES (5, 'Symptoms', 'Previous assessment pending review', 'Updated examination findings documented', 'Dental examination', '2026-11-05 10:00:00+00:00', 5, 5);
INSERT INTO "medical_amendment" ("medical_amendment_id", "section_name", "old_value", "new_value", "reason", "amended_at", "medical_record_id", "amended_by_staff_id") VALUES (6, 'Treatment', 'Previous assessment pending review', 'Updated examination findings documented', 'Diagnostic blood test', '2026-11-06 10:00:00+00:00', 6, 6);
INSERT INTO "medical_amendment" ("medical_amendment_id", "section_name", "old_value", "new_value", "reason", "amended_at", "medical_record_id", "amended_by_staff_id") VALUES (7, 'Clinical observations', 'Previous assessment pending review', 'Updated examination findings documented', 'Ear examination', '2026-11-07 10:00:00+00:00', 7, 7);
INSERT INTO "medical_amendment" ("medical_amendment_id", "section_name", "old_value", "new_value", "reason", "amended_at", "medical_record_id", "amended_by_staff_id") VALUES (8, 'Diagnosis', 'Previous assessment pending review', 'Updated examination findings documented', 'Postoperative check', '2026-11-08 10:00:00+00:00', 8, 8);
SELECT setval(pg_get_serial_sequence('"medical_amendment"', 'medical_amendment_id'), (SELECT MAX("medical_amendment_id") FROM "medical_amendment"));

-- clinical_follow_up: 8 row(s)
INSERT INTO "clinical_follow_up" ("clinical_follow_up_id", "recommended_on", "notes", "created_at", "medical_record_id") VALUES (1, NULL, 'Care instructions and relevant follow-up for visit 1', '2026-11-01 10:00:00+00:00', 1);
INSERT INTO "clinical_follow_up" ("clinical_follow_up_id", "recommended_on", "notes", "created_at", "medical_record_id") VALUES (2, '2026-01-01', 'Care instructions and relevant follow-up for visit 2', '2026-11-02 10:00:00+00:00', 2);
INSERT INTO "clinical_follow_up" ("clinical_follow_up_id", "recommended_on", "notes", "created_at", "medical_record_id") VALUES (3, '2026-01-01', 'Care instructions and relevant follow-up for visit 3', '2026-11-03 10:00:00+00:00', 3);
INSERT INTO "clinical_follow_up" ("clinical_follow_up_id", "recommended_on", "notes", "created_at", "medical_record_id") VALUES (4, '2026-01-01', 'Care instructions and relevant follow-up for visit 4', '2026-11-04 10:00:00+00:00', 4);
INSERT INTO "clinical_follow_up" ("clinical_follow_up_id", "recommended_on", "notes", "created_at", "medical_record_id") VALUES (5, '2026-01-01', 'Care instructions and relevant follow-up for visit 5', '2026-11-05 10:00:00+00:00', 5);
INSERT INTO "clinical_follow_up" ("clinical_follow_up_id", "recommended_on", "notes", "created_at", "medical_record_id") VALUES (6, '2026-01-01', 'Care instructions and relevant follow-up for visit 6', '2026-11-06 10:00:00+00:00', 6);
INSERT INTO "clinical_follow_up" ("clinical_follow_up_id", "recommended_on", "notes", "created_at", "medical_record_id") VALUES (7, '2026-01-01', 'Care instructions and relevant follow-up for visit 7', '2026-11-07 10:00:00+00:00', 7);
INSERT INTO "clinical_follow_up" ("clinical_follow_up_id", "recommended_on", "notes", "created_at", "medical_record_id") VALUES (8, '2026-01-01', 'Care instructions and relevant follow-up for visit 8', '2026-11-08 10:00:00+00:00', 8);
SELECT setval(pg_get_serial_sequence('"clinical_follow_up"', 'clinical_follow_up_id'), (SELECT MAX("clinical_follow_up_id") FROM "clinical_follow_up"));

-- diagnosis_code: 8 row(s)
INSERT INTO "diagnosis_code" ("diagnosis_code_id", "code", "description") VALUES (1, 'DX-201', 'Routine wellness examination');
INSERT INTO "diagnosis_code" ("diagnosis_code_id", "code", "description") VALUES (2, 'DX-202', 'Otitis externa');
INSERT INTO "diagnosis_code" ("diagnosis_code_id", "code", "description") VALUES (3, 'DX-203', 'Mild dermatitis');
INSERT INTO "diagnosis_code" ("diagnosis_code_id", "code", "description") VALUES (4, 'DX-204', 'Dental tartar');
INSERT INTO "diagnosis_code" ("diagnosis_code_id", "code", "description") VALUES (5, 'DX-205', 'Gastrointestinal upset');
INSERT INTO "diagnosis_code" ("diagnosis_code_id", "code", "description") VALUES (6, 'DX-206', 'Seasonal allergies');
INSERT INTO "diagnosis_code" ("diagnosis_code_id", "code", "description") VALUES (7, 'DX-207', 'Minor wound');
INSERT INTO "diagnosis_code" ("diagnosis_code_id", "code", "description") VALUES (8, 'DX-208', 'Routine vaccination');
SELECT setval(pg_get_serial_sequence('"diagnosis_code"', 'diagnosis_code_id'), (SELECT MAX("diagnosis_code_id") FROM "diagnosis_code"));

-- record_diagnosis: 8 row(s)
INSERT INTO "record_diagnosis" ("record_diagnosis_id", "is_primary", "notes", "medical_record_id", "diagnosis_code_id") VALUES (1, TRUE, NULL, 1, 1);
INSERT INTO "record_diagnosis" ("record_diagnosis_id", "is_primary", "notes", "medical_record_id", "diagnosis_code_id") VALUES (2, TRUE, 'Care instructions and relevant follow-up for visit 2', 2, 2);
INSERT INTO "record_diagnosis" ("record_diagnosis_id", "is_primary", "notes", "medical_record_id", "diagnosis_code_id") VALUES (3, TRUE, 'Care instructions and relevant follow-up for visit 3', 3, 3);
INSERT INTO "record_diagnosis" ("record_diagnosis_id", "is_primary", "notes", "medical_record_id", "diagnosis_code_id") VALUES (4, TRUE, 'Care instructions and relevant follow-up for visit 4', 4, 4);
INSERT INTO "record_diagnosis" ("record_diagnosis_id", "is_primary", "notes", "medical_record_id", "diagnosis_code_id") VALUES (5, TRUE, 'Care instructions and relevant follow-up for visit 5', 5, 5);
INSERT INTO "record_diagnosis" ("record_diagnosis_id", "is_primary", "notes", "medical_record_id", "diagnosis_code_id") VALUES (6, TRUE, 'Care instructions and relevant follow-up for visit 6', 6, 6);
INSERT INTO "record_diagnosis" ("record_diagnosis_id", "is_primary", "notes", "medical_record_id", "diagnosis_code_id") VALUES (7, TRUE, 'Care instructions and relevant follow-up for visit 7', 7, 7);
INSERT INTO "record_diagnosis" ("record_diagnosis_id", "is_primary", "notes", "medical_record_id", "diagnosis_code_id") VALUES (8, TRUE, 'Care instructions and relevant follow-up for visit 8', 8, 8);
SELECT setval(pg_get_serial_sequence('"record_diagnosis"', 'record_diagnosis_id'), (SELECT MAX("record_diagnosis_id") FROM "record_diagnosis"));

-- procedure_catalog: 8 row(s)
INSERT INTO "procedure_catalog" ("procedure_catalog_id", "name", "category", "standard_price", "active") VALUES (1, 'General consultation', 'consultation', 11.0000, TRUE);
INSERT INTO "procedure_catalog" ("procedure_catalog_id", "name", "category", "standard_price", "active") VALUES (2, 'Vaccination appointment', 'vaccination', 12.0000, TRUE);
INSERT INTO "procedure_catalog" ("procedure_catalog_id", "name", "category", "standard_price", "active") VALUES (3, 'Dental cleaning', 'treatment', 13.0000, TRUE);
INSERT INTO "procedure_catalog" ("procedure_catalog_id", "name", "category", "standard_price", "active") VALUES (4, 'Blood collection', 'treatment', 14.0000, TRUE);
INSERT INTO "procedure_catalog" ("procedure_catalog_id", "name", "category", "standard_price", "active") VALUES (5, 'Wound care', 'treatment', 15.0000, TRUE);
INSERT INTO "procedure_catalog" ("procedure_catalog_id", "name", "category", "standard_price", "active") VALUES (6, 'Radiography', 'treatment', 16.0000, TRUE);
INSERT INTO "procedure_catalog" ("procedure_catalog_id", "name", "category", "standard_price", "active") VALUES (7, 'Nail trimming', 'treatment', 17.0000, TRUE);
INSERT INTO "procedure_catalog" ("procedure_catalog_id", "name", "category", "standard_price", "active") VALUES (8, 'Follow-up examination', 'treatment', 18.0000, TRUE);
SELECT setval(pg_get_serial_sequence('"procedure_catalog"', 'procedure_catalog_id'), (SELECT MAX("procedure_catalog_id") FROM "procedure_catalog"));

-- performed_procedure: 8 row(s)
INSERT INTO "performed_procedure" ("performed_procedure_id", "performed_at", "qty", "unit_price", "notes", "medical_record_id", "procedure_catalog_id") VALUES (1, '2026-11-01 10:00:00+00:00', 5.000, 11.0000, NULL, 1, 1);
INSERT INTO "performed_procedure" ("performed_procedure_id", "performed_at", "qty", "unit_price", "notes", "medical_record_id", "procedure_catalog_id") VALUES (2, '2026-11-02 10:00:00+00:00', 5.000, 12.0000, 'Care instructions and relevant follow-up for visit 2', 2, 2);
INSERT INTO "performed_procedure" ("performed_procedure_id", "performed_at", "qty", "unit_price", "notes", "medical_record_id", "procedure_catalog_id") VALUES (3, '2026-11-03 10:00:00+00:00', 5.000, 13.0000, 'Care instructions and relevant follow-up for visit 3', 3, 3);
INSERT INTO "performed_procedure" ("performed_procedure_id", "performed_at", "qty", "unit_price", "notes", "medical_record_id", "procedure_catalog_id") VALUES (4, '2026-11-04 10:00:00+00:00', 5.000, 14.0000, 'Care instructions and relevant follow-up for visit 4', 4, 4);
INSERT INTO "performed_procedure" ("performed_procedure_id", "performed_at", "qty", "unit_price", "notes", "medical_record_id", "procedure_catalog_id") VALUES (5, '2026-11-05 10:00:00+00:00', 5.000, 15.0000, 'Care instructions and relevant follow-up for visit 5', 5, 5);
INSERT INTO "performed_procedure" ("performed_procedure_id", "performed_at", "qty", "unit_price", "notes", "medical_record_id", "procedure_catalog_id") VALUES (6, '2026-11-06 10:00:00+00:00', 5.000, 16.0000, 'Care instructions and relevant follow-up for visit 6', 6, 6);
INSERT INTO "performed_procedure" ("performed_procedure_id", "performed_at", "qty", "unit_price", "notes", "medical_record_id", "procedure_catalog_id") VALUES (7, '2026-11-07 10:00:00+00:00', 5.000, 17.0000, 'Care instructions and relevant follow-up for visit 7', 7, 7);
INSERT INTO "performed_procedure" ("performed_procedure_id", "performed_at", "qty", "unit_price", "notes", "medical_record_id", "procedure_catalog_id") VALUES (8, '2026-11-08 10:00:00+00:00', 5.000, 18.0000, 'Care instructions and relevant follow-up for visit 8', 8, 8);
SELECT setval(pg_get_serial_sequence('"performed_procedure"', 'performed_procedure_id'), (SELECT MAX("performed_procedure_id") FROM "performed_procedure"));

-- procedure_assistant: 8 row(s)
INSERT INTO "procedure_assistant" ("procedure_assistant_id", "assistant_role", "performed_procedure_id", "staff_id") VALUES (1, 'nurse', 1, 1);
INSERT INTO "procedure_assistant" ("procedure_assistant_id", "assistant_role", "performed_procedure_id", "staff_id") VALUES (2, 'veterinarian', 2, 2);
INSERT INTO "procedure_assistant" ("procedure_assistant_id", "assistant_role", "performed_procedure_id", "staff_id") VALUES (3, 'nurse', 3, 3);
INSERT INTO "procedure_assistant" ("procedure_assistant_id", "assistant_role", "performed_procedure_id", "staff_id") VALUES (4, 'veterinarian', 4, 4);
INSERT INTO "procedure_assistant" ("procedure_assistant_id", "assistant_role", "performed_procedure_id", "staff_id") VALUES (5, 'nurse', 5, 5);
INSERT INTO "procedure_assistant" ("procedure_assistant_id", "assistant_role", "performed_procedure_id", "staff_id") VALUES (6, 'veterinarian', 6, 6);
INSERT INTO "procedure_assistant" ("procedure_assistant_id", "assistant_role", "performed_procedure_id", "staff_id") VALUES (7, 'nurse', 7, 7);
INSERT INTO "procedure_assistant" ("procedure_assistant_id", "assistant_role", "performed_procedure_id", "staff_id") VALUES (8, 'veterinarian', 8, 8);
SELECT setval(pg_get_serial_sequence('"procedure_assistant"', 'procedure_assistant_id'), (SELECT MAX("procedure_assistant_id") FROM "procedure_assistant"));

-- prescription: 8 row(s)
INSERT INTO "prescription" ("prescription_id", "prescribed_at", "notes", "medical_record_id", "prescriber_vet_id") VALUES (1, '2026-11-01 10:00:00+00:00', NULL, 1, 1);
INSERT INTO "prescription" ("prescription_id", "prescribed_at", "notes", "medical_record_id", "prescriber_vet_id") VALUES (2, '2026-11-02 10:00:00+00:00', 'Care instructions and relevant follow-up for visit 2', 2, 2);
INSERT INTO "prescription" ("prescription_id", "prescribed_at", "notes", "medical_record_id", "prescriber_vet_id") VALUES (3, '2026-11-03 10:00:00+00:00', 'Care instructions and relevant follow-up for visit 3', 3, 3);
INSERT INTO "prescription" ("prescription_id", "prescribed_at", "notes", "medical_record_id", "prescriber_vet_id") VALUES (4, '2026-11-04 10:00:00+00:00', 'Care instructions and relevant follow-up for visit 4', 4, 4);
INSERT INTO "prescription" ("prescription_id", "prescribed_at", "notes", "medical_record_id", "prescriber_vet_id") VALUES (5, '2026-11-05 10:00:00+00:00', 'Care instructions and relevant follow-up for visit 5', 5, 5);
INSERT INTO "prescription" ("prescription_id", "prescribed_at", "notes", "medical_record_id", "prescriber_vet_id") VALUES (6, '2026-11-06 10:00:00+00:00', 'Care instructions and relevant follow-up for visit 6', 6, 6);
INSERT INTO "prescription" ("prescription_id", "prescribed_at", "notes", "medical_record_id", "prescriber_vet_id") VALUES (7, '2026-11-07 10:00:00+00:00', 'Care instructions and relevant follow-up for visit 7', 7, 7);
INSERT INTO "prescription" ("prescription_id", "prescribed_at", "notes", "medical_record_id", "prescriber_vet_id") VALUES (8, '2026-11-08 10:00:00+00:00', 'Care instructions and relevant follow-up for visit 8', 8, 8);
SELECT setval(pg_get_serial_sequence('"prescription"', 'prescription_id'), (SELECT MAX("prescription_id") FROM "prescription"));

-- lab_test_type: 8 row(s)
INSERT INTO "lab_test_type" ("lab_test_type_id", "name", "description") VALUES (1, 'Complete blood count', NULL);
INSERT INTO "lab_test_type" ("lab_test_type_id", "name", "description") VALUES (2, 'Urinalysis', 'Routine lab test type service details for clinic record 2');
INSERT INTO "lab_test_type" ("lab_test_type_id", "name", "description") VALUES (3, 'Basic chemistry', 'Routine lab test type service details for clinic record 3');
INSERT INTO "lab_test_type" ("lab_test_type_id", "name", "description") VALUES (4, 'Thyroid screen', 'Routine lab test type service details for clinic record 4');
INSERT INTO "lab_test_type" ("lab_test_type_id", "name", "description") VALUES (5, 'Liver panel', 'Routine lab test type service details for clinic record 5');
INSERT INTO "lab_test_type" ("lab_test_type_id", "name", "description") VALUES (6, 'Renal panel', 'Routine lab test type service details for clinic record 6');
INSERT INTO "lab_test_type" ("lab_test_type_id", "name", "description") VALUES (7, 'Fecal exam', 'Routine lab test type service details for clinic record 7');
INSERT INTO "lab_test_type" ("lab_test_type_id", "name", "description") VALUES (8, 'Electrolytes', 'Routine lab test type service details for clinic record 8');
SELECT setval(pg_get_serial_sequence('"lab_test_type"', 'lab_test_type_id'), (SELECT MAX("lab_test_type_id") FROM "lab_test_type"));

-- lab_parameter: 8 row(s)
INSERT INTO "lab_parameter" ("lab_parameter_id", "name", "value_kind", "default_unit") VALUES (1, 'White blood cells', 'numeric', NULL);
INSERT INTO "lab_parameter" ("lab_parameter_id", "name", "value_kind", "default_unit") VALUES (2, 'Red blood cells', 'text', 'Default Unit for clinic record 2');
INSERT INTO "lab_parameter" ("lab_parameter_id", "name", "value_kind", "default_unit") VALUES (3, 'Glucose', 'numeric', 'Default Unit for clinic record 3');
INSERT INTO "lab_parameter" ("lab_parameter_id", "name", "value_kind", "default_unit") VALUES (4, 'Creatinine', 'text', 'Default Unit for clinic record 4');
INSERT INTO "lab_parameter" ("lab_parameter_id", "name", "value_kind", "default_unit") VALUES (5, 'Alanine aminotransferase', 'numeric', 'Default Unit for clinic record 5');
INSERT INTO "lab_parameter" ("lab_parameter_id", "name", "value_kind", "default_unit") VALUES (6, 'Specific gravity', 'text', 'Default Unit for clinic record 6');
INSERT INTO "lab_parameter" ("lab_parameter_id", "name", "value_kind", "default_unit") VALUES (7, 'Total protein', 'numeric', 'Default Unit for clinic record 7');
INSERT INTO "lab_parameter" ("lab_parameter_id", "name", "value_kind", "default_unit") VALUES (8, 'Thyroxine', 'text', 'Default Unit for clinic record 8');
SELECT setval(pg_get_serial_sequence('"lab_parameter"', 'lab_parameter_id'), (SELECT MAX("lab_parameter_id") FROM "lab_parameter"));

-- lab_test_parameter: 8 row(s)
INSERT INTO "lab_test_parameter" ("lab_test_parameter_id", "reference_low", "reference_high", "reference_text", "unit", "display_order", "lab_test_type_id", "lab_parameter_id") VALUES (1, NULL, NULL, NULL, NULL, 1, 1, 1);
INSERT INTO "lab_test_parameter" ("lab_test_parameter_id", "reference_low", "reference_high", "reference_text", "unit", "display_order", "lab_test_type_id", "lab_parameter_id") VALUES (2, 1.00, 10.00, 'Reference Text for clinic record 2', 'mg/dL', 2, 2, 2);
INSERT INTO "lab_test_parameter" ("lab_test_parameter_id", "reference_low", "reference_high", "reference_text", "unit", "display_order", "lab_test_type_id", "lab_parameter_id") VALUES (3, 1.00, 10.00, 'Reference Text for clinic record 3', 'mg/dL', 3, 3, 3);
INSERT INTO "lab_test_parameter" ("lab_test_parameter_id", "reference_low", "reference_high", "reference_text", "unit", "display_order", "lab_test_type_id", "lab_parameter_id") VALUES (4, 1.00, 10.00, 'Reference Text for clinic record 4', 'mg/dL', 4, 4, 4);
INSERT INTO "lab_test_parameter" ("lab_test_parameter_id", "reference_low", "reference_high", "reference_text", "unit", "display_order", "lab_test_type_id", "lab_parameter_id") VALUES (5, 1.00, 10.00, 'Reference Text for clinic record 5', 'mg/dL', 5, 5, 5);
INSERT INTO "lab_test_parameter" ("lab_test_parameter_id", "reference_low", "reference_high", "reference_text", "unit", "display_order", "lab_test_type_id", "lab_parameter_id") VALUES (6, 1.00, 10.00, 'Reference Text for clinic record 6', 'mg/dL', 6, 6, 6);
INSERT INTO "lab_test_parameter" ("lab_test_parameter_id", "reference_low", "reference_high", "reference_text", "unit", "display_order", "lab_test_type_id", "lab_parameter_id") VALUES (7, 1.00, 10.00, 'Reference Text for clinic record 7', 'mg/dL', 7, 7, 7);
INSERT INTO "lab_test_parameter" ("lab_test_parameter_id", "reference_low", "reference_high", "reference_text", "unit", "display_order", "lab_test_type_id", "lab_parameter_id") VALUES (8, 1.00, 10.00, 'Reference Text for clinic record 8', 'mg/dL', 8, 8, 8);
SELECT setval(pg_get_serial_sequence('"lab_test_parameter"', 'lab_test_parameter_id'), (SELECT MAX("lab_test_parameter_id") FROM "lab_test_parameter"));

-- lab_order: 8 row(s)
INSERT INTO "lab_order" ("lab_order_id", "ordered_at", "status", "external_reference", "medical_record_id", "lab_test_type_id", "ordered_by_vet_id") VALUES (1, '2026-11-01 10:00:00+00:00', 'ordered', NULL, 1, 1, 1);
INSERT INTO "lab_order" ("lab_order_id", "ordered_at", "status", "external_reference", "medical_record_id", "lab_test_type_id", "ordered_by_vet_id") VALUES (2, '2026-11-02 10:00:00+00:00', 'sample_collected', 'External Reference for clinic record 2', 2, 2, 2);
INSERT INTO "lab_order" ("lab_order_id", "ordered_at", "status", "external_reference", "medical_record_id", "lab_test_type_id", "ordered_by_vet_id") VALUES (3, '2026-11-03 10:00:00+00:00', 'result_ready', 'External Reference for clinic record 3', 3, 3, 3);
INSERT INTO "lab_order" ("lab_order_id", "ordered_at", "status", "external_reference", "medical_record_id", "lab_test_type_id", "ordered_by_vet_id") VALUES (4, '2026-11-04 10:00:00+00:00', 'ordered', 'External Reference for clinic record 4', 4, 4, 4);
INSERT INTO "lab_order" ("lab_order_id", "ordered_at", "status", "external_reference", "medical_record_id", "lab_test_type_id", "ordered_by_vet_id") VALUES (5, '2026-11-05 10:00:00+00:00', 'sample_collected', 'External Reference for clinic record 5', 5, 5, 5);
INSERT INTO "lab_order" ("lab_order_id", "ordered_at", "status", "external_reference", "medical_record_id", "lab_test_type_id", "ordered_by_vet_id") VALUES (6, '2026-11-06 10:00:00+00:00', 'result_ready', 'External Reference for clinic record 6', 6, 6, 6);
INSERT INTO "lab_order" ("lab_order_id", "ordered_at", "status", "external_reference", "medical_record_id", "lab_test_type_id", "ordered_by_vet_id") VALUES (7, '2026-11-07 10:00:00+00:00', 'ordered', 'External Reference for clinic record 7', 7, 7, 7);
INSERT INTO "lab_order" ("lab_order_id", "ordered_at", "status", "external_reference", "medical_record_id", "lab_test_type_id", "ordered_by_vet_id") VALUES (8, '2026-11-08 10:00:00+00:00', 'sample_collected', 'External Reference for clinic record 8', 8, 8, 8);
SELECT setval(pg_get_serial_sequence('"lab_order"', 'lab_order_id'), (SELECT MAX("lab_order_id") FROM "lab_order"));

-- lab_result: 8 row(s)
INSERT INTO "lab_result" ("lab_result_id", "numeric_value", "text_value", "unit", "reference_low", "reference_high", "reference_text", "measured_at", "version_number", "status", "lab_order_id", "lab_test_parameter_id") VALUES (1, 5.00, NULL, NULL, NULL, NULL, NULL, '2026-11-01 10:00:00+00:00', 1, 'preliminary', 1, 1);
INSERT INTO "lab_result" ("lab_result_id", "numeric_value", "text_value", "unit", "reference_low", "reference_high", "reference_text", "measured_at", "version_number", "status", "lab_order_id", "lab_test_parameter_id") VALUES (2, NULL, 'negative', 'mg/dL', 1.00, 10.00, 'Reference Text for clinic record 2', '2026-11-02 10:00:00+00:00', 1, 'final', 2, 2);
INSERT INTO "lab_result" ("lab_result_id", "numeric_value", "text_value", "unit", "reference_low", "reference_high", "reference_text", "measured_at", "version_number", "status", "lab_order_id", "lab_test_parameter_id") VALUES (3, 5.00, NULL, 'mg/dL', 1.00, 10.00, 'Reference Text for clinic record 3', '2026-11-03 10:00:00+00:00', 1, 'corrected', 3, 3);
INSERT INTO "lab_result" ("lab_result_id", "numeric_value", "text_value", "unit", "reference_low", "reference_high", "reference_text", "measured_at", "version_number", "status", "lab_order_id", "lab_test_parameter_id") VALUES (4, NULL, 'not detected', 'mg/dL', 1.00, 10.00, 'Reference Text for clinic record 4', '2026-11-04 10:00:00+00:00', 1, 'preliminary', 4, 4);
INSERT INTO "lab_result" ("lab_result_id", "numeric_value", "text_value", "unit", "reference_low", "reference_high", "reference_text", "measured_at", "version_number", "status", "lab_order_id", "lab_test_parameter_id") VALUES (5, 5.00, NULL, 'mg/dL', 1.00, 10.00, 'Reference Text for clinic record 5', '2026-11-05 10:00:00+00:00', 1, 'final', 5, 5);
INSERT INTO "lab_result" ("lab_result_id", "numeric_value", "text_value", "unit", "reference_low", "reference_high", "reference_text", "measured_at", "version_number", "status", "lab_order_id", "lab_test_parameter_id") VALUES (6, NULL, 'negative', 'mg/dL', 1.00, 10.00, 'Reference Text for clinic record 6', '2026-11-06 10:00:00+00:00', 1, 'corrected', 6, 6);
INSERT INTO "lab_result" ("lab_result_id", "numeric_value", "text_value", "unit", "reference_low", "reference_high", "reference_text", "measured_at", "version_number", "status", "lab_order_id", "lab_test_parameter_id") VALUES (7, 5.00, NULL, 'mg/dL', 1.00, 10.00, 'Reference Text for clinic record 7', '2026-11-07 10:00:00+00:00', 1, 'preliminary', 7, 7);
INSERT INTO "lab_result" ("lab_result_id", "numeric_value", "text_value", "unit", "reference_low", "reference_high", "reference_text", "measured_at", "version_number", "status", "lab_order_id", "lab_test_parameter_id") VALUES (8, NULL, 'not detected', 'mg/dL', 1.00, 10.00, 'Reference Text for clinic record 8', '2026-11-08 10:00:00+00:00', 1, 'final', 8, 8);
SELECT setval(pg_get_serial_sequence('"lab_result"', 'lab_result_id'), (SELECT MAX("lab_result_id") FROM "lab_result"));

-- clinical_attachment: 8 row(s)
INSERT INTO "clinical_attachment" ("clinical_attachment_id", "file_path", "file_type", "file_size_bytes", "uploaded_at", "medical_record_id", "lab_order_id", "uploaded_by_staff_id") VALUES (1, '/srv/pawcare/attachments/radiology_0001.pdf', 'application/pdf', 26000, '2026-11-01 10:00:00+00:00', 1, NULL, 1);
INSERT INTO "clinical_attachment" ("clinical_attachment_id", "file_path", "file_type", "file_size_bytes", "uploaded_at", "medical_record_id", "lab_order_id", "uploaded_by_staff_id") VALUES (2, '/srv/pawcare/attachments/radiology_0002.pdf', 'application/pdf', 27000, '2026-11-02 10:00:00+00:00', 2, 2, 2);
INSERT INTO "clinical_attachment" ("clinical_attachment_id", "file_path", "file_type", "file_size_bytes", "uploaded_at", "medical_record_id", "lab_order_id", "uploaded_by_staff_id") VALUES (3, '/srv/pawcare/attachments/radiology_0003.pdf', 'application/pdf', 28000, '2026-11-03 10:00:00+00:00', 3, 3, 3);
INSERT INTO "clinical_attachment" ("clinical_attachment_id", "file_path", "file_type", "file_size_bytes", "uploaded_at", "medical_record_id", "lab_order_id", "uploaded_by_staff_id") VALUES (4, '/srv/pawcare/attachments/radiology_0004.pdf', 'application/pdf', 29000, '2026-11-04 10:00:00+00:00', 4, 4, 4);
INSERT INTO "clinical_attachment" ("clinical_attachment_id", "file_path", "file_type", "file_size_bytes", "uploaded_at", "medical_record_id", "lab_order_id", "uploaded_by_staff_id") VALUES (5, '/srv/pawcare/attachments/radiology_0005.pdf', 'application/pdf', 30000, '2026-11-05 10:00:00+00:00', 5, 5, 5);
INSERT INTO "clinical_attachment" ("clinical_attachment_id", "file_path", "file_type", "file_size_bytes", "uploaded_at", "medical_record_id", "lab_order_id", "uploaded_by_staff_id") VALUES (6, '/srv/pawcare/attachments/radiology_0006.pdf', 'application/pdf', 31000, '2026-11-06 10:00:00+00:00', 6, 6, 6);
INSERT INTO "clinical_attachment" ("clinical_attachment_id", "file_path", "file_type", "file_size_bytes", "uploaded_at", "medical_record_id", "lab_order_id", "uploaded_by_staff_id") VALUES (7, '/srv/pawcare/attachments/radiology_0007.pdf', 'application/pdf', 32000, '2026-11-07 10:00:00+00:00', 7, 7, 7);
INSERT INTO "clinical_attachment" ("clinical_attachment_id", "file_path", "file_type", "file_size_bytes", "uploaded_at", "medical_record_id", "lab_order_id", "uploaded_by_staff_id") VALUES (8, '/srv/pawcare/attachments/radiology_0008.pdf', 'application/pdf', 33000, '2026-11-08 10:00:00+00:00', 8, 8, 8);
SELECT setval(pg_get_serial_sequence('"clinical_attachment"', 'clinical_attachment_id'), (SELECT MAX("clinical_attachment_id") FROM "clinical_attachment"));

-- product: 8 row(s)
INSERT INTO "product" ("product_id", "sku", "name", "category", "unit", "manufacturer", "default_price", "active_ingredient", "prescription_only", "active") VALUES (1, 'MED-101', 'Amoxicillin tablets', 'medicine', 'piece', NULL, 11.0000, NULL, TRUE, TRUE);
INSERT INTO "product" ("product_id", "sku", "name", "category", "unit", "manufacturer", "default_price", "active_ingredient", "prescription_only", "active") VALUES (2, 'MED-102', 'Meloxicam oral liquid', 'medicine', 'piece', 'HappyPaws', 12.0000, 'Antigen formulation', FALSE, TRUE);
INSERT INTO "product" ("product_id", "sku", "name", "category", "unit", "manufacturer", "default_price", "active_ingredient", "prescription_only", "active") VALUES (3, 'VAC-103', 'Rabies vaccine', 'vaccine', 'piece', 'VitaCare', 13.0000, 'Cephalexin', TRUE, TRUE);
INSERT INTO "product" ("product_id", "sku", "name", "category", "unit", "manufacturer", "default_price", "active_ingredient", "prescription_only", "active") VALUES (4, 'FOOD-104', 'Digestive care kibble', 'food', 'piece', 'Northfield Pharma', 14.0000, 'Amoxicillin', FALSE, TRUE);
INSERT INTO "product" ("product_id", "sku", "name", "category", "unit", "manufacturer", "default_price", "active_ingredient", "prescription_only", "active") VALUES (5, 'TOY-105', 'Rope tug toy', 'toy', 'piece', 'VetHealth Labs', 15.0000, 'Meloxicam', TRUE, TRUE);
INSERT INTO "product" ("product_id", "sku", "name", "category", "unit", "manufacturer", "default_price", "active_ingredient", "prescription_only", "active") VALUES (6, 'ACC-106', 'Adjustable harness', 'accessory', 'piece', 'HappyPaws', 16.0000, 'Antigen formulation', FALSE, TRUE);
INSERT INTO "product" ("product_id", "sku", "name", "category", "unit", "manufacturer", "default_price", "active_ingredient", "prescription_only", "active") VALUES (7, 'SUP-107', 'Sterile dressings', 'supply', 'piece', 'VitaCare', 17.0000, 'Cephalexin', TRUE, TRUE);
INSERT INTO "product" ("product_id", "sku", "name", "category", "unit", "manufacturer", "default_price", "active_ingredient", "prescription_only", "active") VALUES (8, 'MED-108', 'Cephalexin capsules', 'medicine', 'piece', 'Northfield Pharma', 18.0000, 'Amoxicillin', FALSE, TRUE);
SELECT setval(pg_get_serial_sequence('"product"', 'product_id'), (SELECT MAX("product_id") FROM "product"));

-- prescription_line: 8 row(s)
INSERT INTO "prescription_line" ("prescription_line_id", "dose_amount", "dose_unit", "frequency", "duration_days", "prescribed_qty", "quantity_unit", "instructions", "prescription_id", "product_id") VALUES (1, 11.000, 'mg', 'Twice daily', 7, 5.000, 'tablets', NULL, 1, 1);
INSERT INTO "prescription_line" ("prescription_line_id", "dose_amount", "dose_unit", "frequency", "duration_days", "prescribed_qty", "quantity_unit", "instructions", "prescription_id", "product_id") VALUES (2, 12.000, 'mg', 'Every 12 hours', 7, 5.000, 'tablets', 'Give with food following veterinary guidance', 2, 2);
INSERT INTO "prescription_line" ("prescription_line_id", "dose_amount", "dose_unit", "frequency", "duration_days", "prescribed_qty", "quantity_unit", "instructions", "prescription_id", "product_id") VALUES (3, 13.000, 'mg', 'As directed', 7, 5.000, 'tablets', 'Give with food following veterinary guidance', 3, 8);
INSERT INTO "prescription_line" ("prescription_line_id", "dose_amount", "dose_unit", "frequency", "duration_days", "prescribed_qty", "quantity_unit", "instructions", "prescription_id", "product_id") VALUES (4, 14.000, 'mg', 'Once daily', 7, 5.000, 'tablets', 'Give with food following veterinary guidance', 4, 1);
INSERT INTO "prescription_line" ("prescription_line_id", "dose_amount", "dose_unit", "frequency", "duration_days", "prescribed_qty", "quantity_unit", "instructions", "prescription_id", "product_id") VALUES (5, 15.000, 'mg', 'Twice daily', 7, 5.000, 'tablets', 'Give with food following veterinary guidance', 5, 2);
INSERT INTO "prescription_line" ("prescription_line_id", "dose_amount", "dose_unit", "frequency", "duration_days", "prescribed_qty", "quantity_unit", "instructions", "prescription_id", "product_id") VALUES (6, 16.000, 'mg', 'Every 12 hours', 7, 5.000, 'tablets', 'Give with food following veterinary guidance', 6, 8);
INSERT INTO "prescription_line" ("prescription_line_id", "dose_amount", "dose_unit", "frequency", "duration_days", "prescribed_qty", "quantity_unit", "instructions", "prescription_id", "product_id") VALUES (7, 17.000, 'mg', 'As directed', 7, 5.000, 'tablets', 'Give with food following veterinary guidance', 7, 1);
INSERT INTO "prescription_line" ("prescription_line_id", "dose_amount", "dose_unit", "frequency", "duration_days", "prescribed_qty", "quantity_unit", "instructions", "prescription_id", "product_id") VALUES (8, 18.000, 'mg', 'Once daily', 7, 5.000, 'tablets', 'Give with food following veterinary guidance', 8, 2);
SELECT setval(pg_get_serial_sequence('"prescription_line"', 'prescription_line_id'), (SELECT MAX("prescription_line_id") FROM "prescription_line"));

-- supplier: 8 row(s)
INSERT INTO "supplier" ("supplier_id", "name", "contact_person", "phone", "email", "address") VALUES (1, 'MedSupply Distribution', NULL, NULL, NULL, NULL);
INSERT INTO "supplier" ("supplier_id", "name", "contact_person", "phone", "email", "address") VALUES (2, 'PetPro Distribution', 'Owen Okafor', '+12025551202', 'supplier2@pawcare.example.org', '114 Willow Avenue, Brookfield');
INSERT INTO "supplier" ("supplier_id", "name", "contact_person", "phone", "email", "address") VALUES (3, 'VitalVet Distribution', 'Lena Wilson', '+12025551203', 'supplier3@pawcare.example.org', '121 Willow Avenue, Brookfield');
INSERT INTO "supplier" ("supplier_id", "name", "contact_person", "phone", "email", "address") VALUES (4, 'CareFirst Distribution', 'Mateo Kim', '+12025551204', 'supplier4@pawcare.example.org', '128 Willow Avenue, Brookfield');
INSERT INTO "supplier" ("supplier_id", "name", "contact_person", "phone", "email", "address") VALUES (5, 'Westbrook Distribution', 'Clara Gomez', '+12025551205', 'supplier5@pawcare.example.org', '135 Willow Avenue, Brookfield');
INSERT INTO "supplier" ("supplier_id", "name", "contact_person", "phone", "email", "address") VALUES (6, 'Greenfield Distribution', 'Ethan Patel', '+12025551206', 'supplier6@pawcare.example.org', '142 Willow Avenue, Brookfield');
INSERT INTO "supplier" ("supplier_id", "name", "contact_person", "phone", "email", "address") VALUES (7, 'BlueLake Distribution', 'Amira Fischer', '+12025551207', 'supplier7@pawcare.example.org', '149 Willow Avenue, Brookfield');
INSERT INTO "supplier" ("supplier_id", "name", "contact_person", "phone", "email", "address") VALUES (8, 'Sunrise Distribution', 'Noah Walker', '+12025551208', 'supplier8@pawcare.example.org', '156 Willow Avenue, Brookfield');
SELECT setval(pg_get_serial_sequence('"supplier"', 'supplier_id'), (SELECT MAX("supplier_id") FROM "supplier"));

-- supplier_product: 8 row(s)
INSERT INTO "supplier_product" ("supplier_product_id", "supplier_code", "supplier_id", "product_id") VALUES (1, NULL, 1, 1);
INSERT INTO "supplier_product" ("supplier_product_id", "supplier_code", "supplier_id", "product_id") VALUES (2, 'VENDOR-25002', 2, 2);
INSERT INTO "supplier_product" ("supplier_product_id", "supplier_code", "supplier_id", "product_id") VALUES (3, 'VENDOR-25003', 3, 3);
INSERT INTO "supplier_product" ("supplier_product_id", "supplier_code", "supplier_id", "product_id") VALUES (4, 'VENDOR-25004', 4, 4);
INSERT INTO "supplier_product" ("supplier_product_id", "supplier_code", "supplier_id", "product_id") VALUES (5, 'VENDOR-25005', 5, 5);
INSERT INTO "supplier_product" ("supplier_product_id", "supplier_code", "supplier_id", "product_id") VALUES (6, 'VENDOR-25006', 6, 6);
INSERT INTO "supplier_product" ("supplier_product_id", "supplier_code", "supplier_id", "product_id") VALUES (7, 'VENDOR-25007', 7, 7);
INSERT INTO "supplier_product" ("supplier_product_id", "supplier_code", "supplier_id", "product_id") VALUES (8, 'VENDOR-25008', 8, 8);
SELECT setval(pg_get_serial_sequence('"supplier_product"', 'supplier_product_id'), (SELECT MAX("supplier_product_id") FROM "supplier_product"));

-- inventory_batch: 8 row(s)
INSERT INTO "inventory_batch" ("inventory_batch_id", "batch_number", "expiry_on", "purchase_on", "purchase_price", "product_id", "supplier_id") VALUES (1, 'BATCH-2026-0001', '2028-09-15', '2026-08-01', 11.0000, 1, NULL);
INSERT INTO "inventory_batch" ("inventory_batch_id", "batch_number", "expiry_on", "purchase_on", "purchase_price", "product_id", "supplier_id") VALUES (2, 'BATCH-2026-0002', '2028-09-15', '2026-08-01', 12.0000, 2, 2);
INSERT INTO "inventory_batch" ("inventory_batch_id", "batch_number", "expiry_on", "purchase_on", "purchase_price", "product_id", "supplier_id") VALUES (3, 'BATCH-2026-0003', '2028-09-15', '2026-08-01', 13.0000, 3, 3);
INSERT INTO "inventory_batch" ("inventory_batch_id", "batch_number", "expiry_on", "purchase_on", "purchase_price", "product_id", "supplier_id") VALUES (4, NULL, NULL, '2026-08-01', 14.0000, 4, 4);
INSERT INTO "inventory_batch" ("inventory_batch_id", "batch_number", "expiry_on", "purchase_on", "purchase_price", "product_id", "supplier_id") VALUES (5, 'BATCH-2026-0005', NULL, '2026-08-01', 15.0000, 5, 5);
INSERT INTO "inventory_batch" ("inventory_batch_id", "batch_number", "expiry_on", "purchase_on", "purchase_price", "product_id", "supplier_id") VALUES (6, 'BATCH-2026-0006', NULL, '2026-08-01', 16.0000, 6, 6);
INSERT INTO "inventory_batch" ("inventory_batch_id", "batch_number", "expiry_on", "purchase_on", "purchase_price", "product_id", "supplier_id") VALUES (7, 'BATCH-2026-0007', NULL, '2026-08-01', 17.0000, 7, 7);
INSERT INTO "inventory_batch" ("inventory_batch_id", "batch_number", "expiry_on", "purchase_on", "purchase_price", "product_id", "supplier_id") VALUES (8, 'BATCH-2026-0008', '2028-09-15', '2026-08-01', 18.0000, 8, 8);
SELECT setval(pg_get_serial_sequence('"inventory_batch"', 'inventory_batch_id'), (SELECT MAX("inventory_batch_id") FROM "inventory_batch"));

-- vaccination: 8 row(s)
INSERT INTO "vaccination" ("vaccination_id", "administered_on", "next_due_on", "performed_procedure_id", "vaccine_product_id", "batch_id") VALUES (1, '2026-11-15', '2027-11-15', 1, 3, 3);
INSERT INTO "vaccination" ("vaccination_id", "administered_on", "next_due_on", "performed_procedure_id", "vaccine_product_id", "batch_id") VALUES (2, '2026-11-15', '2027-11-15', 2, 3, 3);
INSERT INTO "vaccination" ("vaccination_id", "administered_on", "next_due_on", "performed_procedure_id", "vaccine_product_id", "batch_id") VALUES (3, '2026-11-15', '2027-11-15', 3, 3, 3);
INSERT INTO "vaccination" ("vaccination_id", "administered_on", "next_due_on", "performed_procedure_id", "vaccine_product_id", "batch_id") VALUES (4, '2026-11-15', '2027-11-15', 4, 3, 3);
INSERT INTO "vaccination" ("vaccination_id", "administered_on", "next_due_on", "performed_procedure_id", "vaccine_product_id", "batch_id") VALUES (5, '2026-11-15', '2027-11-15', 5, 3, 3);
INSERT INTO "vaccination" ("vaccination_id", "administered_on", "next_due_on", "performed_procedure_id", "vaccine_product_id", "batch_id") VALUES (6, '2026-11-15', '2027-11-15', 6, 3, 3);
INSERT INTO "vaccination" ("vaccination_id", "administered_on", "next_due_on", "performed_procedure_id", "vaccine_product_id", "batch_id") VALUES (7, '2026-11-15', '2027-11-15', 7, 3, 3);
INSERT INTO "vaccination" ("vaccination_id", "administered_on", "next_due_on", "performed_procedure_id", "vaccine_product_id", "batch_id") VALUES (8, '2026-11-15', '2027-11-15', 8, 3, 3);
SELECT setval(pg_get_serial_sequence('"vaccination"', 'vaccination_id'), (SELECT MAX("vaccination_id") FROM "vaccination"));

-- branch_batch_stock: 8 row(s)
INSERT INTO "branch_batch_stock" ("branch_batch_stock_id", "available_qty", "quarantined_qty", "branch_id", "inventory_batch_id") VALUES (1, 5.000, 11.000, 1, 1);
INSERT INTO "branch_batch_stock" ("branch_batch_stock_id", "available_qty", "quarantined_qty", "branch_id", "inventory_batch_id") VALUES (2, 5.000, 12.000, 2, 2);
INSERT INTO "branch_batch_stock" ("branch_batch_stock_id", "available_qty", "quarantined_qty", "branch_id", "inventory_batch_id") VALUES (3, 5.000, 13.000, 3, 3);
INSERT INTO "branch_batch_stock" ("branch_batch_stock_id", "available_qty", "quarantined_qty", "branch_id", "inventory_batch_id") VALUES (4, 5.000, 14.000, 4, 4);
INSERT INTO "branch_batch_stock" ("branch_batch_stock_id", "available_qty", "quarantined_qty", "branch_id", "inventory_batch_id") VALUES (5, 5.000, 15.000, 5, 5);
INSERT INTO "branch_batch_stock" ("branch_batch_stock_id", "available_qty", "quarantined_qty", "branch_id", "inventory_batch_id") VALUES (6, 5.000, 16.000, 6, 6);
INSERT INTO "branch_batch_stock" ("branch_batch_stock_id", "available_qty", "quarantined_qty", "branch_id", "inventory_batch_id") VALUES (7, 5.000, 17.000, 7, 7);
INSERT INTO "branch_batch_stock" ("branch_batch_stock_id", "available_qty", "quarantined_qty", "branch_id", "inventory_batch_id") VALUES (8, 5.000, 18.000, 8, 8);
SELECT setval(pg_get_serial_sequence('"branch_batch_stock"', 'branch_batch_stock_id'), (SELECT MAX("branch_batch_stock_id") FROM "branch_batch_stock"));

-- branch_item_setting: 8 row(s)
INSERT INTO "branch_item_setting" ("branch_item_setting_id", "reorder_qty", "branch_id", "product_id") VALUES (1, 5.000, 1, 1);
INSERT INTO "branch_item_setting" ("branch_item_setting_id", "reorder_qty", "branch_id", "product_id") VALUES (2, 5.000, 2, 2);
INSERT INTO "branch_item_setting" ("branch_item_setting_id", "reorder_qty", "branch_id", "product_id") VALUES (3, 5.000, 3, 3);
INSERT INTO "branch_item_setting" ("branch_item_setting_id", "reorder_qty", "branch_id", "product_id") VALUES (4, 5.000, 4, 4);
INSERT INTO "branch_item_setting" ("branch_item_setting_id", "reorder_qty", "branch_id", "product_id") VALUES (5, 5.000, 5, 5);
INSERT INTO "branch_item_setting" ("branch_item_setting_id", "reorder_qty", "branch_id", "product_id") VALUES (6, 5.000, 6, 6);
INSERT INTO "branch_item_setting" ("branch_item_setting_id", "reorder_qty", "branch_id", "product_id") VALUES (7, 5.000, 7, 7);
INSERT INTO "branch_item_setting" ("branch_item_setting_id", "reorder_qty", "branch_id", "product_id") VALUES (8, 5.000, 8, 8);
SELECT setval(pg_get_serial_sequence('"branch_item_setting"', 'branch_item_setting_id'), (SELECT MAX("branch_item_setting_id") FROM "branch_item_setting"));

-- stock_transfer: 8 row(s)
INSERT INTO "stock_transfer" ("stock_transfer_id", "requested_at", "completed_at", "status", "reason", "source_branch_id", "dest_branch_id", "created_by_staff_id") VALUES (1, '2026-11-01 10:00:00+00:00', NULL, 'requested', NULL, 1, 2, 1);
INSERT INTO "stock_transfer" ("stock_transfer_id", "requested_at", "completed_at", "status", "reason", "source_branch_id", "dest_branch_id", "created_by_staff_id") VALUES (2, '2026-11-02 10:00:00+00:00', '2026-11-02 10:00:00+00:00', 'completed', 'Routine follow-up', 2, 3, 2);
INSERT INTO "stock_transfer" ("stock_transfer_id", "requested_at", "completed_at", "status", "reason", "source_branch_id", "dest_branch_id", "created_by_staff_id") VALUES (3, '2026-11-03 10:00:00+00:00', '2026-11-03 10:00:00+00:00', 'cancelled', 'Vaccination appointment', 3, 4, 3);
INSERT INTO "stock_transfer" ("stock_transfer_id", "requested_at", "completed_at", "status", "reason", "source_branch_id", "dest_branch_id", "created_by_staff_id") VALUES (4, '2026-11-04 10:00:00+00:00', '2026-11-04 10:00:00+00:00', 'requested', 'Skin irritation review', 4, 5, 4);
INSERT INTO "stock_transfer" ("stock_transfer_id", "requested_at", "completed_at", "status", "reason", "source_branch_id", "dest_branch_id", "created_by_staff_id") VALUES (5, '2026-11-05 10:00:00+00:00', '2026-11-05 10:00:00+00:00', 'completed', 'Dental examination', 5, 6, 5);
INSERT INTO "stock_transfer" ("stock_transfer_id", "requested_at", "completed_at", "status", "reason", "source_branch_id", "dest_branch_id", "created_by_staff_id") VALUES (6, '2026-11-06 10:00:00+00:00', '2026-11-06 10:00:00+00:00', 'cancelled', 'Diagnostic blood test', 6, 7, 6);
INSERT INTO "stock_transfer" ("stock_transfer_id", "requested_at", "completed_at", "status", "reason", "source_branch_id", "dest_branch_id", "created_by_staff_id") VALUES (7, '2026-11-07 10:00:00+00:00', '2026-11-07 10:00:00+00:00', 'requested', 'Ear examination', 7, 8, 7);
INSERT INTO "stock_transfer" ("stock_transfer_id", "requested_at", "completed_at", "status", "reason", "source_branch_id", "dest_branch_id", "created_by_staff_id") VALUES (8, '2026-11-08 10:00:00+00:00', '2026-11-08 10:00:00+00:00', 'completed', 'Postoperative check', 8, 1, 8);
SELECT setval(pg_get_serial_sequence('"stock_transfer"', 'stock_transfer_id'), (SELECT MAX("stock_transfer_id") FROM "stock_transfer"));

-- product_price_history: 8 row(s)
INSERT INTO "product_price_history" ("product_price_history_id", "price", "effective_from", "effective_to", "product_id") VALUES (1, 11.00, '2026-01-01', NULL, 1);
INSERT INTO "product_price_history" ("product_price_history_id", "price", "effective_from", "effective_to", "product_id") VALUES (2, 12.00, '2026-01-01', '2027-11-15', 2);
INSERT INTO "product_price_history" ("product_price_history_id", "price", "effective_from", "effective_to", "product_id") VALUES (3, 13.00, '2026-01-01', '2027-11-15', 3);
INSERT INTO "product_price_history" ("product_price_history_id", "price", "effective_from", "effective_to", "product_id") VALUES (4, 14.00, '2026-01-01', '2027-11-15', 4);
INSERT INTO "product_price_history" ("product_price_history_id", "price", "effective_from", "effective_to", "product_id") VALUES (5, 15.00, '2026-01-01', '2027-11-15', 5);
INSERT INTO "product_price_history" ("product_price_history_id", "price", "effective_from", "effective_to", "product_id") VALUES (6, 16.00, '2026-01-01', '2027-11-15', 6);
INSERT INTO "product_price_history" ("product_price_history_id", "price", "effective_from", "effective_to", "product_id") VALUES (7, 17.00, '2026-01-01', '2027-11-15', 7);
INSERT INTO "product_price_history" ("product_price_history_id", "price", "effective_from", "effective_to", "product_id") VALUES (8, 18.00, '2026-01-01', '2027-11-15', 8);
SELECT setval(pg_get_serial_sequence('"product_price_history"', 'product_price_history_id'), (SELECT MAX("product_price_history_id") FROM "product_price_history"));

-- procedure_price_history: 8 row(s)
INSERT INTO "procedure_price_history" ("procedure_price_history_id", "price", "effective_from", "effective_to", "procedure_catalog_id") VALUES (1, 11.00, '2026-01-01', NULL, 1);
INSERT INTO "procedure_price_history" ("procedure_price_history_id", "price", "effective_from", "effective_to", "procedure_catalog_id") VALUES (2, 12.00, '2026-01-01', '2027-11-15', 2);
INSERT INTO "procedure_price_history" ("procedure_price_history_id", "price", "effective_from", "effective_to", "procedure_catalog_id") VALUES (3, 13.00, '2026-01-01', '2027-11-15', 3);
INSERT INTO "procedure_price_history" ("procedure_price_history_id", "price", "effective_from", "effective_to", "procedure_catalog_id") VALUES (4, 14.00, '2026-01-01', '2027-11-15', 4);
INSERT INTO "procedure_price_history" ("procedure_price_history_id", "price", "effective_from", "effective_to", "procedure_catalog_id") VALUES (5, 15.00, '2026-01-01', '2027-11-15', 5);
INSERT INTO "procedure_price_history" ("procedure_price_history_id", "price", "effective_from", "effective_to", "procedure_catalog_id") VALUES (6, 16.00, '2026-01-01', '2027-11-15', 6);
INSERT INTO "procedure_price_history" ("procedure_price_history_id", "price", "effective_from", "effective_to", "procedure_catalog_id") VALUES (7, 17.00, '2026-01-01', '2027-11-15', 7);
INSERT INTO "procedure_price_history" ("procedure_price_history_id", "price", "effective_from", "effective_to", "procedure_catalog_id") VALUES (8, 18.00, '2026-01-01', '2027-11-15', 8);
SELECT setval(pg_get_serial_sequence('"procedure_price_history"', 'procedure_price_history_id'), (SELECT MAX("procedure_price_history_id") FROM "procedure_price_history"));

-- invoice: 8 row(s)
INSERT INTO "invoice" ("invoice_id", "invoice_number", "invoice_year", "sequence_no", "issued_at", "created_at", "status", "billing_responsibility", "discount_type", "discount_value", "tax_total", "invoice_total", "applied_loyalty_tier", "branch_id", "appointment_id", "billed_owner_id", "replaces_invoice_id") VALUES (1, 'BR01-2026-00001', 2026, 1, '2026-11-01 11:00:00+00:00', '2026-11-01 10:00:00+00:00', 'cancelled', 'owner', 'none', 0.00, 1.50, 31.50, 'none', 1, 1, 1, NULL);
INSERT INTO "invoice" ("invoice_id", "invoice_number", "invoice_year", "sequence_no", "issued_at", "created_at", "status", "billing_responsibility", "discount_type", "discount_value", "tax_total", "invoice_total", "applied_loyalty_tier", "branch_id", "appointment_id", "billed_owner_id", "replaces_invoice_id") VALUES (2, 'BR02-2026-00002', 2026, 2, '2026-11-02 11:00:00+00:00', '2026-11-02 10:00:00+00:00', 'issued', 'owner', 'fixed', 2.00, 1.40, 29.40, 'silver', 2, 2, 2, 1);
INSERT INTO "invoice" ("invoice_id", "invoice_number", "invoice_year", "sequence_no", "issued_at", "created_at", "status", "billing_responsibility", "discount_type", "discount_value", "tax_total", "invoice_total", "applied_loyalty_tier", "branch_id", "appointment_id", "billed_owner_id", "replaces_invoice_id") VALUES (3, 'BR03-2026-00003', 2026, 3, '2026-11-03 11:00:00+00:00', '2026-11-03 10:00:00+00:00', 'partially_paid', 'owner', 'percentage', 5.00, 1.43, 29.93, 'gold', 3, 3, 3, NULL);
INSERT INTO "invoice" ("invoice_id", "invoice_number", "invoice_year", "sequence_no", "issued_at", "created_at", "status", "billing_responsibility", "discount_type", "discount_value", "tax_total", "invoice_total", "applied_loyalty_tier", "branch_id", "appointment_id", "billed_owner_id", "replaces_invoice_id") VALUES (4, 'BR04-2026-00004', 2026, 4, '2026-11-04 11:00:00+00:00', '2026-11-04 10:00:00+00:00', 'paid', 'owner', 'none', 0.00, 1.50, 31.50, 'none', 4, 4, 4, NULL);
INSERT INTO "invoice" ("invoice_id", "invoice_number", "invoice_year", "sequence_no", "issued_at", "created_at", "status", "billing_responsibility", "discount_type", "discount_value", "tax_total", "invoice_total", "applied_loyalty_tier", "branch_id", "appointment_id", "billed_owner_id", "replaces_invoice_id") VALUES (5, 'BR05-2026-00005', 2026, 5, NULL, '2026-11-05 10:00:00+00:00', 'draft', 'anonymous', 'none', 0.00, 1.50, 31.50, 'silver', 5, NULL, NULL, NULL);
INSERT INTO "invoice" ("invoice_id", "invoice_number", "invoice_year", "sequence_no", "issued_at", "created_at", "status", "billing_responsibility", "discount_type", "discount_value", "tax_total", "invoice_total", "applied_loyalty_tier", "branch_id", "appointment_id", "billed_owner_id", "replaces_invoice_id") VALUES (6, 'BR06-2026-00006', 2026, 6, '2026-11-06 11:00:00+00:00', '2026-11-06 10:00:00+00:00', 'issued', 'clinic_funded', 'none', 0.00, 1.50, 31.50, 'gold', 6, 6, NULL, NULL);
INSERT INTO "invoice" ("invoice_id", "invoice_number", "invoice_year", "sequence_no", "issued_at", "created_at", "status", "billing_responsibility", "discount_type", "discount_value", "tax_total", "invoice_total", "applied_loyalty_tier", "branch_id", "appointment_id", "billed_owner_id", "replaces_invoice_id") VALUES (7, 'BR07-2026-00007', 2026, 7, '2026-11-07 11:00:00+00:00', '2026-11-07 10:00:00+00:00', 'issued', 'uncollectible', 'none', 0.00, 1.50, 31.50, 'none', 7, 7, NULL, NULL);
INSERT INTO "invoice" ("invoice_id", "invoice_number", "invoice_year", "sequence_no", "issued_at", "created_at", "status", "billing_responsibility", "discount_type", "discount_value", "tax_total", "invoice_total", "applied_loyalty_tier", "branch_id", "appointment_id", "billed_owner_id", "replaces_invoice_id") VALUES (8, 'BR08-2026-00008', 2026, 8, '2026-11-08 11:00:00+00:00', '2026-11-08 10:00:00+00:00', 'partially_paid', 'owner', 'none', 0.00, 1.50, 31.50, 'silver', 8, 8, 4, NULL);
SELECT setval(pg_get_serial_sequence('"invoice"', 'invoice_id'), (SELECT MAX("invoice_id") FROM "invoice"));

-- invoice_line: 8 row(s)
INSERT INTO "invoice_line" ("invoice_line_id", "line_type", "description", "qty", "unit_price", "line_discount", "invoice_discount_allocated", "tax_rate", "tax_amount", "line_total", "invoice_id", "procedure_catalog_id", "product_id") VALUES (1, 'procedure', 'Consultation fee', 1.000, 30.0000, 0.00, 0.00, 5.00, 1.50, 31.50, 1, 1, NULL);
INSERT INTO "invoice_line" ("invoice_line_id", "line_type", "description", "qty", "unit_price", "line_discount", "invoice_discount_allocated", "tax_rate", "tax_amount", "line_total", "invoice_id", "procedure_catalog_id", "product_id") VALUES (2, 'medicine', 'Antibiotic medicine', 1.000, 30.0000, 0.00, 2.00, 5.00, 1.40, 29.40, 2, NULL, 1);
INSERT INTO "invoice_line" ("invoice_line_id", "line_type", "description", "qty", "unit_price", "line_discount", "invoice_discount_allocated", "tax_rate", "tax_amount", "line_total", "invoice_id", "procedure_catalog_id", "product_id") VALUES (3, 'product', 'Vaccination service', 1.000, 30.0000, 0.00, 1.50, 5.00, 1.43, 29.93, 3, NULL, 3);
INSERT INTO "invoice_line" ("invoice_line_id", "line_type", "description", "qty", "unit_price", "line_discount", "invoice_discount_allocated", "tax_rate", "tax_amount", "line_total", "invoice_id", "procedure_catalog_id", "product_id") VALUES (4, 'other', 'Retail item', 1.000, 30.0000, 0.00, 0.00, 5.00, 1.50, 31.50, 4, NULL, NULL);
INSERT INTO "invoice_line" ("invoice_line_id", "line_type", "description", "qty", "unit_price", "line_discount", "invoice_discount_allocated", "tax_rate", "tax_amount", "line_total", "invoice_id", "procedure_catalog_id", "product_id") VALUES (5, 'procedure', 'Dental care', 1.000, 30.0000, 0.00, 0.00, 5.00, 1.50, 31.50, 5, 5, NULL);
INSERT INTO "invoice_line" ("invoice_line_id", "line_type", "description", "qty", "unit_price", "line_discount", "invoice_discount_allocated", "tax_rate", "tax_amount", "line_total", "invoice_id", "procedure_catalog_id", "product_id") VALUES (6, 'medicine', 'Clinical supplies', 1.000, 30.0000, 0.00, 0.00, 5.00, 1.50, 31.50, 6, NULL, 1);
INSERT INTO "invoice_line" ("invoice_line_id", "line_type", "description", "qty", "unit_price", "line_discount", "invoice_discount_allocated", "tax_rate", "tax_amount", "line_total", "invoice_id", "procedure_catalog_id", "product_id") VALUES (7, 'product', 'Lab service', 1.000, 30.0000, 0.00, 0.00, 5.00, 1.50, 31.50, 7, NULL, 7);
INSERT INTO "invoice_line" ("invoice_line_id", "line_type", "description", "qty", "unit_price", "line_discount", "invoice_discount_allocated", "tax_rate", "tax_amount", "line_total", "invoice_id", "procedure_catalog_id", "product_id") VALUES (8, 'other', 'Follow-up service', 1.000, 30.0000, 0.00, 0.00, 5.00, 1.50, 31.50, 8, NULL, NULL);
SELECT setval(pg_get_serial_sequence('"invoice_line"', 'invoice_line_id'), (SELECT MAX("invoice_line_id") FROM "invoice_line"));

-- stock_movement: 8 row(s)
INSERT INTO "stock_movement" ("stock_movement_id", "movement_type", "qty_delta", "occurred_at", "reason", "branch_id", "inventory_batch_id", "handled_by_staff_id", "stock_transfer_id", "performed_procedure_id", "invoice_line_id") VALUES (1, 'received', 5.000, '2026-11-01 10:00:00+00:00', NULL, 1, 1, 1, NULL, NULL, NULL);
INSERT INTO "stock_movement" ("stock_movement_id", "movement_type", "qty_delta", "occurred_at", "reason", "branch_id", "inventory_batch_id", "handled_by_staff_id", "stock_transfer_id", "performed_procedure_id", "invoice_line_id") VALUES (2, 'sold', -1.000, '2026-11-02 10:00:00+00:00', 'Routine follow-up', 2, 2, 2, 2, 2, 2);
INSERT INTO "stock_movement" ("stock_movement_id", "movement_type", "qty_delta", "occurred_at", "reason", "branch_id", "inventory_batch_id", "handled_by_staff_id", "stock_transfer_id", "performed_procedure_id", "invoice_line_id") VALUES (3, 'clinical_use', 5.000, '2026-11-03 10:00:00+00:00', 'Vaccination appointment', 3, 3, 3, 3, 3, 3);
INSERT INTO "stock_movement" ("stock_movement_id", "movement_type", "qty_delta", "occurred_at", "reason", "branch_id", "inventory_batch_id", "handled_by_staff_id", "stock_transfer_id", "performed_procedure_id", "invoice_line_id") VALUES (4, 'transfer_out', -1.000, '2026-11-04 10:00:00+00:00', 'Skin irritation review', 4, 4, 4, 4, 4, 4);
INSERT INTO "stock_movement" ("stock_movement_id", "movement_type", "qty_delta", "occurred_at", "reason", "branch_id", "inventory_batch_id", "handled_by_staff_id", "stock_transfer_id", "performed_procedure_id", "invoice_line_id") VALUES (5, 'transfer_in', 5.000, '2026-11-05 10:00:00+00:00', 'Dental examination', 5, 5, 5, 5, 5, 5);
INSERT INTO "stock_movement" ("stock_movement_id", "movement_type", "qty_delta", "occurred_at", "reason", "branch_id", "inventory_batch_id", "handled_by_staff_id", "stock_transfer_id", "performed_procedure_id", "invoice_line_id") VALUES (6, 'expiry_disposal', -1.000, '2026-11-06 10:00:00+00:00', 'Diagnostic blood test', 6, 6, 6, 6, 6, 6);
INSERT INTO "stock_movement" ("stock_movement_id", "movement_type", "qty_delta", "occurred_at", "reason", "branch_id", "inventory_batch_id", "handled_by_staff_id", "stock_transfer_id", "performed_procedure_id", "invoice_line_id") VALUES (7, 'return', 5.000, '2026-11-07 10:00:00+00:00', 'Ear examination', 7, 7, 7, 7, 7, 7);
INSERT INTO "stock_movement" ("stock_movement_id", "movement_type", "qty_delta", "occurred_at", "reason", "branch_id", "inventory_batch_id", "handled_by_staff_id", "stock_transfer_id", "performed_procedure_id", "invoice_line_id") VALUES (8, 'adjustment', -1.000, '2026-11-08 10:00:00+00:00', 'Postoperative check', 8, 8, 8, 8, 8, 8);
SELECT setval(pg_get_serial_sequence('"stock_movement"', 'stock_movement_id'), (SELECT MAX("stock_movement_id") FROM "stock_movement"));

-- inventory_return: 8 row(s)
INSERT INTO "inventory_return" ("inventory_return_id", "returned_at", "condition", "disposition", "reason", "stock_movement_id") VALUES (1, '2026-11-01 10:00:00+00:00', 'sealed', 'quarantine', 'Annual wellness consultation', 1);
INSERT INTO "inventory_return" ("inventory_return_id", "returned_at", "condition", "disposition", "reason", "stock_movement_id") VALUES (2, '2026-11-02 10:00:00+00:00', 'damaged', 'release', 'Routine follow-up', 2);
INSERT INTO "inventory_return" ("inventory_return_id", "returned_at", "condition", "disposition", "reason", "stock_movement_id") VALUES (3, '2026-11-03 10:00:00+00:00', 'expired', 'discard', 'Vaccination appointment', 3);
INSERT INTO "inventory_return" ("inventory_return_id", "returned_at", "condition", "disposition", "reason", "stock_movement_id") VALUES (4, '2026-11-04 10:00:00+00:00', 'unknown', 'quarantine', 'Skin irritation review', 4);
INSERT INTO "inventory_return" ("inventory_return_id", "returned_at", "condition", "disposition", "reason", "stock_movement_id") VALUES (5, '2026-11-05 10:00:00+00:00', 'sealed', 'release', 'Dental examination', 5);
INSERT INTO "inventory_return" ("inventory_return_id", "returned_at", "condition", "disposition", "reason", "stock_movement_id") VALUES (6, '2026-11-06 10:00:00+00:00', 'damaged', 'discard', 'Diagnostic blood test', 6);
INSERT INTO "inventory_return" ("inventory_return_id", "returned_at", "condition", "disposition", "reason", "stock_movement_id") VALUES (7, '2026-11-07 10:00:00+00:00', 'expired', 'quarantine', 'Ear examination', 7);
INSERT INTO "inventory_return" ("inventory_return_id", "returned_at", "condition", "disposition", "reason", "stock_movement_id") VALUES (8, '2026-11-08 10:00:00+00:00', 'unknown', 'release', 'Postoperative check', 8);
SELECT setval(pg_get_serial_sequence('"inventory_return"', 'inventory_return_id'), (SELECT MAX("inventory_return_id") FROM "inventory_return"));

-- payment: 8 row(s)
INSERT INTO "payment" ("payment_id", "paid_at", "amount", "method", "reference_number", "invoice_id", "received_by_staff_id") VALUES (1, '2026-11-20 10:00:00+00:00', 7.00, 'cash', NULL, 3, 1);
INSERT INTO "payment" ("payment_id", "paid_at", "amount", "method", "reference_number", "invoice_id", "received_by_staff_id") VALUES (2, '2026-11-20 10:00:00+00:00', 7.00, 'card', 'REF-2026002', 3, 2);
INSERT INTO "payment" ("payment_id", "paid_at", "amount", "method", "reference_number", "invoice_id", "received_by_staff_id") VALUES (3, '2026-11-20 10:00:00+00:00', 7.00, 'bank_transfer', 'REF-2026003', 3, 3);
INSERT INTO "payment" ("payment_id", "paid_at", "amount", "method", "reference_number", "invoice_id", "received_by_staff_id") VALUES (4, '2026-11-20 10:00:00+00:00', 7.00, 'online', 'REF-2026004', 3, 4);
INSERT INTO "payment" ("payment_id", "paid_at", "amount", "method", "reference_number", "invoice_id", "received_by_staff_id") VALUES (5, '2026-11-20 10:00:00+00:00', 8.88, 'cash', 'REF-2026005', 4, 5);
INSERT INTO "payment" ("payment_id", "paid_at", "amount", "method", "reference_number", "invoice_id", "received_by_staff_id") VALUES (6, '2026-11-20 10:00:00+00:00', 8.88, 'card', 'REF-2026006', 4, 6);
INSERT INTO "payment" ("payment_id", "paid_at", "amount", "method", "reference_number", "invoice_id", "received_by_staff_id") VALUES (7, '2026-11-20 10:00:00+00:00', 8.88, 'bank_transfer', 'REF-2026007', 4, 7);
INSERT INTO "payment" ("payment_id", "paid_at", "amount", "method", "reference_number", "invoice_id", "received_by_staff_id") VALUES (8, '2026-11-20 10:00:00+00:00', 8.86, 'online', 'REF-2026008', 4, 8);
SELECT setval(pg_get_serial_sequence('"payment"', 'payment_id'), (SELECT MAX("payment_id") FROM "payment"));

-- payment_allocation: 8 row(s)
INSERT INTO "payment_allocation" ("payment_allocation_id", "amount", "allocated_at", "payment_id", "invoice_id") VALUES (1, 6.00, '2026-11-01 10:00:00+00:00', 1, 3);
INSERT INTO "payment_allocation" ("payment_allocation_id", "amount", "allocated_at", "payment_id", "invoice_id") VALUES (2, 6.00, '2026-11-02 10:00:00+00:00', 2, 3);
INSERT INTO "payment_allocation" ("payment_allocation_id", "amount", "allocated_at", "payment_id", "invoice_id") VALUES (3, 6.00, '2026-11-03 10:00:00+00:00', 3, 3);
INSERT INTO "payment_allocation" ("payment_allocation_id", "amount", "allocated_at", "payment_id", "invoice_id") VALUES (4, 6.00, '2026-11-04 10:00:00+00:00', 4, 3);
INSERT INTO "payment_allocation" ("payment_allocation_id", "amount", "allocated_at", "payment_id", "invoice_id") VALUES (5, 7.88, '2026-11-05 10:00:00+00:00', 5, 4);
INSERT INTO "payment_allocation" ("payment_allocation_id", "amount", "allocated_at", "payment_id", "invoice_id") VALUES (6, 7.88, '2026-11-06 10:00:00+00:00', 6, 4);
INSERT INTO "payment_allocation" ("payment_allocation_id", "amount", "allocated_at", "payment_id", "invoice_id") VALUES (7, 7.88, '2026-11-07 10:00:00+00:00', 7, 4);
INSERT INTO "payment_allocation" ("payment_allocation_id", "amount", "allocated_at", "payment_id", "invoice_id") VALUES (8, 7.86, '2026-11-08 10:00:00+00:00', 8, 4);
SELECT setval(pg_get_serial_sequence('"payment_allocation"', 'payment_allocation_id'), (SELECT MAX("payment_allocation_id") FROM "payment_allocation"));

-- financial_adjustment: 8 row(s)
INSERT INTO "financial_adjustment" ("financial_adjustment_id", "adjustment_type", "amount", "effective_at", "reason", "invoice_id", "authorized_by_staff_id") VALUES (1, 'credit', 11.00, '2026-11-01 10:00:00+00:00', 'Annual wellness consultation', 1, 1);
INSERT INTO "financial_adjustment" ("financial_adjustment_id", "adjustment_type", "amount", "effective_at", "reason", "invoice_id", "authorized_by_staff_id") VALUES (2, 'cancellation_reversal', 12.00, '2026-11-02 10:00:00+00:00', 'Routine follow-up', 2, 2);
INSERT INTO "financial_adjustment" ("financial_adjustment_id", "adjustment_type", "amount", "effective_at", "reason", "invoice_id", "authorized_by_staff_id") VALUES (3, 'other', 13.00, '2026-11-03 10:00:00+00:00', 'Vaccination appointment', 3, 3);
INSERT INTO "financial_adjustment" ("financial_adjustment_id", "adjustment_type", "amount", "effective_at", "reason", "invoice_id", "authorized_by_staff_id") VALUES (4, 'credit', 14.00, '2026-11-04 10:00:00+00:00', 'Skin irritation review', 4, 4);
INSERT INTO "financial_adjustment" ("financial_adjustment_id", "adjustment_type", "amount", "effective_at", "reason", "invoice_id", "authorized_by_staff_id") VALUES (5, 'cancellation_reversal', 15.00, '2026-11-05 10:00:00+00:00', 'Dental examination', 5, 5);
INSERT INTO "financial_adjustment" ("financial_adjustment_id", "adjustment_type", "amount", "effective_at", "reason", "invoice_id", "authorized_by_staff_id") VALUES (6, 'other', 16.00, '2026-11-06 10:00:00+00:00', 'Diagnostic blood test', 6, 6);
INSERT INTO "financial_adjustment" ("financial_adjustment_id", "adjustment_type", "amount", "effective_at", "reason", "invoice_id", "authorized_by_staff_id") VALUES (7, 'credit', 17.00, '2026-11-07 10:00:00+00:00', 'Ear examination', 7, 7);
INSERT INTO "financial_adjustment" ("financial_adjustment_id", "adjustment_type", "amount", "effective_at", "reason", "invoice_id", "authorized_by_staff_id") VALUES (8, 'cancellation_reversal', 18.00, '2026-11-08 10:00:00+00:00', 'Postoperative check', 8, 8);
SELECT setval(pg_get_serial_sequence('"financial_adjustment"', 'financial_adjustment_id'), (SELECT MAX("financial_adjustment_id") FROM "financial_adjustment"));

-- refund: 8 row(s)
INSERT INTO "refund" ("refund_id", "refunded_at", "amount", "reason", "payment_id", "authorized_by_staff_id") VALUES (1, '2026-11-21 10:00:00+00:00', 0.50, 'Annual wellness consultation', 1, 1);
INSERT INTO "refund" ("refund_id", "refunded_at", "amount", "reason", "payment_id", "authorized_by_staff_id") VALUES (2, '2026-11-21 10:00:00+00:00', 0.50, 'Routine follow-up', 2, 2);
INSERT INTO "refund" ("refund_id", "refunded_at", "amount", "reason", "payment_id", "authorized_by_staff_id") VALUES (3, '2026-11-21 10:00:00+00:00', 0.50, 'Vaccination appointment', 3, 3);
INSERT INTO "refund" ("refund_id", "refunded_at", "amount", "reason", "payment_id", "authorized_by_staff_id") VALUES (4, '2026-11-21 10:00:00+00:00', 0.50, 'Skin irritation review', 4, 4);
INSERT INTO "refund" ("refund_id", "refunded_at", "amount", "reason", "payment_id", "authorized_by_staff_id") VALUES (5, '2026-11-21 10:00:00+00:00', 0.50, 'Dental examination', 5, 5);
INSERT INTO "refund" ("refund_id", "refunded_at", "amount", "reason", "payment_id", "authorized_by_staff_id") VALUES (6, '2026-11-21 10:00:00+00:00', 0.50, 'Diagnostic blood test', 6, 6);
INSERT INTO "refund" ("refund_id", "refunded_at", "amount", "reason", "payment_id", "authorized_by_staff_id") VALUES (7, '2026-11-21 10:00:00+00:00', 0.50, 'Ear examination', 7, 7);
INSERT INTO "refund" ("refund_id", "refunded_at", "amount", "reason", "payment_id", "authorized_by_staff_id") VALUES (8, '2026-11-21 10:00:00+00:00', 0.50, 'Postoperative check', 8, 8);
SELECT setval(pg_get_serial_sequence('"refund"', 'refund_id'), (SELECT MAX("refund_id") FROM "refund"));

-- customer_credit: 8 row(s)
INSERT INTO "customer_credit" ("customer_credit_id", "amount_available", "created_at", "owner_id", "payment_id") VALUES (1, 0.00, '2026-11-01 10:00:00+00:00', 3, 1);
INSERT INTO "customer_credit" ("customer_credit_id", "amount_available", "created_at", "owner_id", "payment_id") VALUES (2, 0.00, '2026-11-02 10:00:00+00:00', 3, 2);
INSERT INTO "customer_credit" ("customer_credit_id", "amount_available", "created_at", "owner_id", "payment_id") VALUES (3, 0.00, '2026-11-03 10:00:00+00:00', 3, 3);
INSERT INTO "customer_credit" ("customer_credit_id", "amount_available", "created_at", "owner_id", "payment_id") VALUES (4, 0.00, '2026-11-04 10:00:00+00:00', 3, 4);
INSERT INTO "customer_credit" ("customer_credit_id", "amount_available", "created_at", "owner_id", "payment_id") VALUES (5, 0.00, '2026-11-05 10:00:00+00:00', 4, 5);
INSERT INTO "customer_credit" ("customer_credit_id", "amount_available", "created_at", "owner_id", "payment_id") VALUES (6, 0.00, '2026-11-06 10:00:00+00:00', 4, 6);
INSERT INTO "customer_credit" ("customer_credit_id", "amount_available", "created_at", "owner_id", "payment_id") VALUES (7, 0.00, '2026-11-07 10:00:00+00:00', 4, 7);
INSERT INTO "customer_credit" ("customer_credit_id", "amount_available", "created_at", "owner_id", "payment_id") VALUES (8, 0.00, '2026-11-08 10:00:00+00:00', 4, 8);
SELECT setval(pg_get_serial_sequence('"customer_credit"', 'customer_credit_id'), (SELECT MAX("customer_credit_id") FROM "customer_credit"));

-- credit_transfer: 8 row(s)
INSERT INTO "credit_transfer" ("credit_transfer_id", "amount", "transferred_at", "customer_credit_id", "invoice_id", "authorized_by_staff_id") VALUES (1, 0.50, '2026-11-22 10:00:00+00:00', 1, 3, 1);
INSERT INTO "credit_transfer" ("credit_transfer_id", "amount", "transferred_at", "customer_credit_id", "invoice_id", "authorized_by_staff_id") VALUES (2, 0.50, '2026-11-22 10:00:00+00:00', 2, 3, 2);
INSERT INTO "credit_transfer" ("credit_transfer_id", "amount", "transferred_at", "customer_credit_id", "invoice_id", "authorized_by_staff_id") VALUES (3, 0.50, '2026-11-22 10:00:00+00:00', 3, 3, 3);
INSERT INTO "credit_transfer" ("credit_transfer_id", "amount", "transferred_at", "customer_credit_id", "invoice_id", "authorized_by_staff_id") VALUES (4, 0.50, '2026-11-22 10:00:00+00:00', 4, 3, 4);
INSERT INTO "credit_transfer" ("credit_transfer_id", "amount", "transferred_at", "customer_credit_id", "invoice_id", "authorized_by_staff_id") VALUES (5, 0.50, '2026-11-22 10:00:00+00:00', 5, 8, 5);
INSERT INTO "credit_transfer" ("credit_transfer_id", "amount", "transferred_at", "customer_credit_id", "invoice_id", "authorized_by_staff_id") VALUES (6, 0.50, '2026-11-22 10:00:00+00:00', 6, 8, 6);
INSERT INTO "credit_transfer" ("credit_transfer_id", "amount", "transferred_at", "customer_credit_id", "invoice_id", "authorized_by_staff_id") VALUES (7, 0.50, '2026-11-22 10:00:00+00:00', 7, 8, 7);
INSERT INTO "credit_transfer" ("credit_transfer_id", "amount", "transferred_at", "customer_credit_id", "invoice_id", "authorized_by_staff_id") VALUES (8, 0.50, '2026-11-22 10:00:00+00:00', 8, 8, 8);
SELECT setval(pg_get_serial_sequence('"credit_transfer"', 'credit_transfer_id'), (SELECT MAX("credit_transfer_id") FROM "credit_transfer"));

-- loyalty_tier_rule: 8 row(s)
INSERT INTO "loyalty_tier_rule" ("loyalty_tier_rule_id", "tier", "min_spend", "discount_percent", "effective_from", "effective_to") VALUES (1, 'silver', 100.00, 5.00, '2021-01-01', NULL);
INSERT INTO "loyalty_tier_rule" ("loyalty_tier_rule_id", "tier", "min_spend", "discount_percent", "effective_from", "effective_to") VALUES (2, 'gold', 500.00, 10.00, '2022-01-01', '2027-11-15');
INSERT INTO "loyalty_tier_rule" ("loyalty_tier_rule_id", "tier", "min_spend", "discount_percent", "effective_from", "effective_to") VALUES (3, 'silver', 100.00, 5.00, '2023-01-01', '2027-11-15');
INSERT INTO "loyalty_tier_rule" ("loyalty_tier_rule_id", "tier", "min_spend", "discount_percent", "effective_from", "effective_to") VALUES (4, 'gold', 500.00, 10.00, '2024-01-01', '2027-11-15');
INSERT INTO "loyalty_tier_rule" ("loyalty_tier_rule_id", "tier", "min_spend", "discount_percent", "effective_from", "effective_to") VALUES (5, 'silver', 100.00, 5.00, '2025-01-01', '2027-11-15');
INSERT INTO "loyalty_tier_rule" ("loyalty_tier_rule_id", "tier", "min_spend", "discount_percent", "effective_from", "effective_to") VALUES (6, 'gold', 500.00, 10.00, '2026-01-01', '2027-11-15');
INSERT INTO "loyalty_tier_rule" ("loyalty_tier_rule_id", "tier", "min_spend", "discount_percent", "effective_from", "effective_to") VALUES (7, 'silver', 100.00, 5.00, '2027-01-01', '2027-11-15');
INSERT INTO "loyalty_tier_rule" ("loyalty_tier_rule_id", "tier", "min_spend", "discount_percent", "effective_from", "effective_to") VALUES (8, 'gold', 500.00, 10.00, '2028-01-01', '2027-11-15');
SELECT setval(pg_get_serial_sequence('"loyalty_tier_rule"', 'loyalty_tier_rule_id'), (SELECT MAX("loyalty_tier_rule_id") FROM "loyalty_tier_rule"));

-- reminder: 8 row(s)
INSERT INTO "reminder" ("reminder_id", "reminder_type", "scheduled_at", "channel", "status", "sent_at", "idempotency_key", "owner_id", "pet_id", "appointment_id", "vaccination_id") VALUES (1, 'vaccination', '2026-11-01 10:00:00+00:00', 'sms', 'pending', NULL, 'notify-2026-0001', 1, 1, NULL, 1);
INSERT INTO "reminder" ("reminder_id", "reminder_type", "scheduled_at", "channel", "status", "sent_at", "idempotency_key", "owner_id", "pet_id", "appointment_id", "vaccination_id") VALUES (2, 'appointment', '2026-11-02 10:00:00+00:00', 'email', 'sent', '2026-11-02 10:00:00+00:00', 'notify-2026-0002', 2, NULL, 2, NULL);
INSERT INTO "reminder" ("reminder_id", "reminder_type", "scheduled_at", "channel", "status", "sent_at", "idempotency_key", "owner_id", "pet_id", "appointment_id", "vaccination_id") VALUES (3, 'vaccination', '2026-11-03 10:00:00+00:00', 'phone', 'failed', '2026-11-03 10:00:00+00:00', 'notify-2026-0003', 3, 3, NULL, 3);
INSERT INTO "reminder" ("reminder_id", "reminder_type", "scheduled_at", "channel", "status", "sent_at", "idempotency_key", "owner_id", "pet_id", "appointment_id", "vaccination_id") VALUES (4, 'appointment', '2026-11-04 10:00:00+00:00', 'sms', 'cancelled', '2026-11-04 10:00:00+00:00', 'notify-2026-0004', 4, 4, 4, NULL);
INSERT INTO "reminder" ("reminder_id", "reminder_type", "scheduled_at", "channel", "status", "sent_at", "idempotency_key", "owner_id", "pet_id", "appointment_id", "vaccination_id") VALUES (5, 'vaccination', '2026-11-05 10:00:00+00:00', 'email', 'manual_follow_up', '2026-11-05 10:00:00+00:00', 'notify-2026-0005', 5, 5, NULL, 5);
INSERT INTO "reminder" ("reminder_id", "reminder_type", "scheduled_at", "channel", "status", "sent_at", "idempotency_key", "owner_id", "pet_id", "appointment_id", "vaccination_id") VALUES (6, 'appointment', '2026-11-06 10:00:00+00:00', 'phone', 'completed', '2026-11-06 10:00:00+00:00', 'notify-2026-0006', 6, 6, 6, NULL);
INSERT INTO "reminder" ("reminder_id", "reminder_type", "scheduled_at", "channel", "status", "sent_at", "idempotency_key", "owner_id", "pet_id", "appointment_id", "vaccination_id") VALUES (7, 'vaccination', '2026-11-07 10:00:00+00:00', 'sms', 'delivery_unknown', '2026-11-07 10:00:00+00:00', 'notify-2026-0007', 7, 7, NULL, 7);
INSERT INTO "reminder" ("reminder_id", "reminder_type", "scheduled_at", "channel", "status", "sent_at", "idempotency_key", "owner_id", "pet_id", "appointment_id", "vaccination_id") VALUES (8, 'appointment', '2026-11-08 10:00:00+00:00', 'email', 'needs_review', '2026-11-08 10:00:00+00:00', 'notify-2026-0008', 8, 8, 8, NULL);
SELECT setval(pg_get_serial_sequence('"reminder"', 'reminder_id'), (SELECT MAX("reminder_id") FROM "reminder"));

-- reminder_attempt: 8 row(s)
INSERT INTO "reminder_attempt" ("reminder_attempt_id", "attempt_no", "attempted_at", "channel", "outcome", "external_reference", "failure_reason", "reminder_id", "staff_caller_id") VALUES (1, 1, '2026-11-01 10:00:00+00:00', 'sms', 'sent', NULL, NULL, 1, NULL);
INSERT INTO "reminder_attempt" ("reminder_attempt_id", "attempt_no", "attempted_at", "channel", "outcome", "external_reference", "failure_reason", "reminder_id", "staff_caller_id") VALUES (2, 2, '2026-11-02 10:00:00+00:00', 'email', 'failed', 'External Reference for clinic record 2', 'Failure Reason for clinic record 2', 2, 2);
INSERT INTO "reminder_attempt" ("reminder_attempt_id", "attempt_no", "attempted_at", "channel", "outcome", "external_reference", "failure_reason", "reminder_id", "staff_caller_id") VALUES (3, 3, '2026-11-03 10:00:00+00:00', 'phone', 'unknown', 'External Reference for clinic record 3', 'Failure Reason for clinic record 3', 3, 3);
INSERT INTO "reminder_attempt" ("reminder_attempt_id", "attempt_no", "attempted_at", "channel", "outcome", "external_reference", "failure_reason", "reminder_id", "staff_caller_id") VALUES (4, 4, '2026-11-04 10:00:00+00:00', 'sms', 'reached', 'External Reference for clinic record 4', 'Failure Reason for clinic record 4', 4, 4);
INSERT INTO "reminder_attempt" ("reminder_attempt_id", "attempt_no", "attempted_at", "channel", "outcome", "external_reference", "failure_reason", "reminder_id", "staff_caller_id") VALUES (5, 5, '2026-11-05 10:00:00+00:00', 'email', 'no_answer', 'External Reference for clinic record 5', 'Failure Reason for clinic record 5', 5, 5);
INSERT INTO "reminder_attempt" ("reminder_attempt_id", "attempt_no", "attempted_at", "channel", "outcome", "external_reference", "failure_reason", "reminder_id", "staff_caller_id") VALUES (6, 6, '2026-11-06 10:00:00+00:00', 'phone', 'unavailable', 'External Reference for clinic record 6', 'Failure Reason for clinic record 6', 6, 6);
INSERT INTO "reminder_attempt" ("reminder_attempt_id", "attempt_no", "attempted_at", "channel", "outcome", "external_reference", "failure_reason", "reminder_id", "staff_caller_id") VALUES (7, 7, '2026-11-07 10:00:00+00:00', 'sms', 'sent', 'External Reference for clinic record 7', 'Failure Reason for clinic record 7', 7, 7);
INSERT INTO "reminder_attempt" ("reminder_attempt_id", "attempt_no", "attempted_at", "channel", "outcome", "external_reference", "failure_reason", "reminder_id", "staff_caller_id") VALUES (8, 8, '2026-11-08 10:00:00+00:00', 'email', 'failed', 'External Reference for clinic record 8', 'Failure Reason for clinic record 8', 8, 8);
SELECT setval(pg_get_serial_sequence('"reminder_attempt"', 'reminder_attempt_id'), (SELECT MAX("reminder_attempt_id") FROM "reminder_attempt"));

-- audit_event: 8 row(s)
INSERT INTO "audit_event" ("audit_event_id", "target_table", "target_id", "action", "occurred_at", "before_snapshot", "after_snapshot", "actor_account_id") VALUES (1, 'invoice', '1', 'view', '2026-11-01 10:00:00+00:00', NULL, NULL, NULL);
INSERT INTO "audit_event" ("audit_event_id", "target_table", "target_id", "action", "occurred_at", "before_snapshot", "after_snapshot", "actor_account_id") VALUES (2, 'appointment', '2', 'update', '2026-11-02 10:00:00+00:00', '{"status": "confirmed", "record_id": 2}', '{"status": "confirmed", "record_id": 2}', 2);
INSERT INTO "audit_event" ("audit_event_id", "target_table", "target_id", "action", "occurred_at", "before_snapshot", "after_snapshot", "actor_account_id") VALUES (3, 'stock_movement', '3', 'correct', '2026-11-03 10:00:00+00:00', '{"status": "confirmed", "record_id": 3}', '{"status": "confirmed", "record_id": 3}', 3);
INSERT INTO "audit_event" ("audit_event_id", "target_table", "target_id", "action", "occurred_at", "before_snapshot", "after_snapshot", "actor_account_id") VALUES (4, 'medical_record', '4', 'create', '2026-11-04 10:00:00+00:00', '{"status": "confirmed", "record_id": 4}', '{"status": "confirmed", "record_id": 4}', 4);
INSERT INTO "audit_event" ("audit_event_id", "target_table", "target_id", "action", "occurred_at", "before_snapshot", "after_snapshot", "actor_account_id") VALUES (5, 'invoice', '5', 'view', '2026-11-05 10:00:00+00:00', '{"status": "confirmed", "record_id": 5}', '{"status": "confirmed", "record_id": 5}', 5);
INSERT INTO "audit_event" ("audit_event_id", "target_table", "target_id", "action", "occurred_at", "before_snapshot", "after_snapshot", "actor_account_id") VALUES (6, 'appointment', '6', 'update', '2026-11-06 10:00:00+00:00', '{"status": "confirmed", "record_id": 6}', '{"status": "confirmed", "record_id": 6}', 6);
INSERT INTO "audit_event" ("audit_event_id", "target_table", "target_id", "action", "occurred_at", "before_snapshot", "after_snapshot", "actor_account_id") VALUES (7, 'stock_movement', '7', 'correct', '2026-11-07 10:00:00+00:00', '{"status": "confirmed", "record_id": 7}', '{"status": "confirmed", "record_id": 7}', 7);
INSERT INTO "audit_event" ("audit_event_id", "target_table", "target_id", "action", "occurred_at", "before_snapshot", "after_snapshot", "actor_account_id") VALUES (8, 'medical_record', '8', 'create', '2026-11-08 10:00:00+00:00', '{"status": "confirmed", "record_id": 8}', '{"status": "confirmed", "record_id": 8}', 8);
SELECT setval(pg_get_serial_sequence('"audit_event"', 'audit_event_id'), (SELECT MAX("audit_event_id") FROM "audit_event"));

-- security_event: 8 row(s)
INSERT INTO "security_event" ("security_event_id", "target_table", "target_id", "action", "occurred_at", "outcome", "reason", "actor_account_id") VALUES (1, NULL, NULL, 'view', '2026-11-01 10:00:00+00:00', 'allowed', NULL, NULL);
INSERT INTO "security_event" ("security_event_id", "target_table", "target_id", "action", "occurred_at", "outcome", "reason", "actor_account_id") VALUES (2, 'appointment', '2', 'update', '2026-11-02 10:00:00+00:00', 'denied', 'Routine follow-up', 2);
INSERT INTO "security_event" ("security_event_id", "target_table", "target_id", "action", "occurred_at", "outcome", "reason", "actor_account_id") VALUES (3, 'stock_movement', '3', 'correct', '2026-11-03 10:00:00+00:00', 'allowed', 'Vaccination appointment', 3);
INSERT INTO "security_event" ("security_event_id", "target_table", "target_id", "action", "occurred_at", "outcome", "reason", "actor_account_id") VALUES (4, 'medical_record', '4', 'create', '2026-11-04 10:00:00+00:00', 'denied', 'Skin irritation review', 4);
INSERT INTO "security_event" ("security_event_id", "target_table", "target_id", "action", "occurred_at", "outcome", "reason", "actor_account_id") VALUES (5, 'invoice', '5', 'view', '2026-11-05 10:00:00+00:00', 'allowed', 'Dental examination', 5);
INSERT INTO "security_event" ("security_event_id", "target_table", "target_id", "action", "occurred_at", "outcome", "reason", "actor_account_id") VALUES (6, 'appointment', '6', 'update', '2026-11-06 10:00:00+00:00', 'denied', 'Diagnostic blood test', 6);
INSERT INTO "security_event" ("security_event_id", "target_table", "target_id", "action", "occurred_at", "outcome", "reason", "actor_account_id") VALUES (7, 'stock_movement', '7', 'correct', '2026-11-07 10:00:00+00:00', 'allowed', 'Ear examination', 7);
INSERT INTO "security_event" ("security_event_id", "target_table", "target_id", "action", "occurred_at", "outcome", "reason", "actor_account_id") VALUES (8, 'medical_record', '8', 'create', '2026-11-08 10:00:00+00:00', 'denied', 'Postoperative check', 8);
SELECT setval(pg_get_serial_sequence('"security_event"', 'security_event_id'), (SELECT MAX("security_event_id") FROM "security_event"));

-- legacy_import: 8 row(s)
INSERT INTO "legacy_import" ("legacy_import_id", "source_system", "original_record_id", "record_type", "validation_status", "missing_fields", "imported_at") VALUES (1, 'Paper register', 'LEGACY-000001', 'Record Type for clinic record 1', 'complete', NULL, '2026-11-01 10:00:00+00:00');
INSERT INTO "legacy_import" ("legacy_import_id", "source_system", "original_record_id", "record_type", "validation_status", "missing_fields", "imported_at") VALUES (2, 'Legacy billing', 'LEGACY-000002', 'Record Type for clinic record 2', 'incomplete', 'Historical paper record lacked exact original appointment time', '2026-11-02 10:00:00+00:00');
INSERT INTO "legacy_import" ("legacy_import_id", "source_system", "original_record_id", "record_type", "validation_status", "missing_fields", "imported_at") VALUES (3, 'Previous clinic register', 'LEGACY-000003', 'Record Type for clinic record 3', 'needs_review', 'Historical paper record lacked exact original appointment time', '2026-11-03 10:00:00+00:00');
INSERT INTO "legacy_import" ("legacy_import_id", "source_system", "original_record_id", "record_type", "validation_status", "missing_fields", "imported_at") VALUES (4, 'Spreadsheet archive', 'LEGACY-000004', 'Record Type for clinic record 4', 'rejected', 'Historical paper record lacked exact original appointment time', '2026-11-04 10:00:00+00:00');
INSERT INTO "legacy_import" ("legacy_import_id", "source_system", "original_record_id", "record_type", "validation_status", "missing_fields", "imported_at") VALUES (5, 'Paper register', 'LEGACY-000005', 'Record Type for clinic record 5', 'complete', 'Historical paper record lacked exact original appointment time', '2026-11-05 10:00:00+00:00');
INSERT INTO "legacy_import" ("legacy_import_id", "source_system", "original_record_id", "record_type", "validation_status", "missing_fields", "imported_at") VALUES (6, 'Legacy billing', 'LEGACY-000006', 'Record Type for clinic record 6', 'incomplete', 'Historical paper record lacked exact original appointment time', '2026-11-06 10:00:00+00:00');
INSERT INTO "legacy_import" ("legacy_import_id", "source_system", "original_record_id", "record_type", "validation_status", "missing_fields", "imported_at") VALUES (7, 'Previous clinic register', 'LEGACY-000007', 'Record Type for clinic record 7', 'needs_review', 'Historical paper record lacked exact original appointment time', '2026-11-07 10:00:00+00:00');
INSERT INTO "legacy_import" ("legacy_import_id", "source_system", "original_record_id", "record_type", "validation_status", "missing_fields", "imported_at") VALUES (8, 'Spreadsheet archive', 'LEGACY-000008', 'Record Type for clinic record 8', 'rejected', 'Historical paper record lacked exact original appointment time', '2026-11-08 10:00:00+00:00');
SELECT setval(pg_get_serial_sequence('"legacy_import"', 'legacy_import_id'), (SELECT MAX("legacy_import_id") FROM "legacy_import"));

COMMIT;
