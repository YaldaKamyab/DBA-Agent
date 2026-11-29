-- seed.sql - Small Library Management System (SQLite)
-- Generated deterministically by DBA Agent (Stage 6B) from validated sample records; do not edit by hand.
-- Approved design fingerprint (SHA-256): 6497f365a08d69553325cf56196275ebb4f04ca42e8044ed2079b9b9f36a7494
-- Run AFTER schema.sql, on the empty database it created. 104 row(s) in 12 table(s).
-- Parents are inserted before children, so all foreign keys hold while loading.

PRAGMA foreign_keys = ON;

BEGIN TRANSACTION;

-- books: 8 row(s)
INSERT INTO "books" ("isbn", "title", "publisher", "publication_year", "edition", "language", "description") VALUES ('978-0131103627', 'The C Programming Language', 'Prentice Hall', 1988, '2nd Edition', 'English', 'Classic programming guide by Kernighan and Ritchie.');
INSERT INTO "books" ("isbn", "title", "publisher", "publication_year", "edition", "language", "description") VALUES ('978-0201633610', 'Design Patterns', 'Addison-Wesley', 1994, '1st Edition', 'English', NULL);
INSERT INTO "books" ("isbn", "title", "publisher", "publication_year", "edition", "language", "description") VALUES ('978-0132350884', 'Clean Code', 'Prentice Hall', 2008, '1st Edition', NULL, 'A Handbook of Agile Software Craftsmanship.');
INSERT INTO "books" ("isbn", "title", "publisher", "publication_year", "edition", "language", "description") VALUES ('978-0262033848', 'Introduction to Algorithms', 'MIT Press', NULL, '3rd Edition', 'English', 'Comprehensive textbook on algorithm design.');
INSERT INTO "books" ("isbn", "title", "publisher", "publication_year", "edition", "language", "description") VALUES ('978-0596007126', 'Head First Design Patterns', NULL, 2004, '1st Edition', 'English', 'Brain-friendly guide to design patterns.');
INSERT INTO "books" ("isbn", "title", "publisher", "publication_year", "edition", "language", "description") VALUES ('978-0321573513', 'Algorithms', 'Addison-Wesley', 2011, '4th Edition', NULL, NULL);
INSERT INTO "books" ("isbn", "title", "publisher", "publication_year", "edition", "language", "description") VALUES ('978-1449331818', 'Learning Python', NULL, NULL, '5th Edition', 'English', 'Comprehensive introduction to Python.');
INSERT INTO "books" ("isbn", "title", "publisher", "publication_year", "edition", "language", "description") VALUES ('978-0134494166', 'Clean Architecture', 'Prentice Hall', 2017, '1st Edition', NULL, NULL);

-- authors: 8 row(s)
INSERT INTO "authors" ("author_id", "author_name") VALUES ('AUTH-001', 'Brian W. Kernighan');
INSERT INTO "authors" ("author_id", "author_name") VALUES ('AUTH-002', 'Dennis M. Ritchie');
INSERT INTO "authors" ("author_id", "author_name") VALUES ('AUTH-003', 'Erich Gamma');
INSERT INTO "authors" ("author_id", "author_name") VALUES ('AUTH-004', 'Richard Helm');
INSERT INTO "authors" ("author_id", "author_name") VALUES ('AUTH-005', 'Robert C. Martin');
INSERT INTO "authors" ("author_id", "author_name") VALUES ('AUTH-006', 'Thomas H. Cormen');
INSERT INTO "authors" ("author_id", "author_name") VALUES ('AUTH-007', 'Robert Sedgewick');
INSERT INTO "authors" ("author_id", "author_name") VALUES ('AUTH-008', 'Eric Freeman');

-- categories: 8 row(s)
INSERT INTO "categories" ("category_id", "category_name") VALUES ('CAT-001', 'Computer Science');
INSERT INTO "categories" ("category_id", "category_name") VALUES ('CAT-002', 'Software Engineering');
INSERT INTO "categories" ("category_id", "category_name") VALUES ('CAT-003', 'Programming Languages');
INSERT INTO "categories" ("category_id", "category_name") VALUES ('CAT-004', 'Algorithms & Data Structures');
INSERT INTO "categories" ("category_id", "category_name") VALUES ('CAT-005', 'Software Architecture');
INSERT INTO "categories" ("category_id", "category_name") VALUES ('CAT-006', 'Object-Oriented Design');
INSERT INTO "categories" ("category_id", "category_name") VALUES ('CAT-007', 'Web Development');
INSERT INTO "categories" ("category_id", "category_name") VALUES ('CAT-008', 'Database Systems');

-- physical_copies: 8 row(s)
INSERT INTO "physical_copies" ("copy_id", "condition", "shelf_location", "book_isbn") VALUES ('COPY-001', 'good', 'A1-01', '978-0131103627');
INSERT INTO "physical_copies" ("copy_id", "condition", "shelf_location", "book_isbn") VALUES ('COPY-002', 'good', 'A1-02', '978-0131103627');
INSERT INTO "physical_copies" ("copy_id", "condition", "shelf_location", "book_isbn") VALUES ('COPY-003', 'damaged', 'B2-05', '978-0201633610');
INSERT INTO "physical_copies" ("copy_id", "condition", "shelf_location", "book_isbn") VALUES ('COPY-004', 'under_repair', 'REPAIR-01', '978-0132350884');
INSERT INTO "physical_copies" ("copy_id", "condition", "shelf_location", "book_isbn") VALUES ('COPY-005', 'lost', 'C1-12', '978-0262033848');
INSERT INTO "physical_copies" ("copy_id", "condition", "shelf_location", "book_isbn") VALUES ('COPY-006', 'withdrawn', 'ARCHIVE-01', '978-0596007126');
INSERT INTO "physical_copies" ("copy_id", "condition", "shelf_location", "book_isbn") VALUES ('COPY-007', 'good', 'A2-03', '978-0321573513');
INSERT INTO "physical_copies" ("copy_id", "condition", "shelf_location", "book_isbn") VALUES ('COPY-008', 'good', 'D3-08', '978-1449331818');

-- members: 8 row(s)
INSERT INTO "members" ("member_id", "member_name", "email", "phone_number", "account_status", "account_closed_date", "anonymized_at") VALUES ('MEM-001', 'Alice Smith', 'alice.smith@example.com', '555-0101', 'active', NULL, NULL);
INSERT INTO "members" ("member_id", "member_name", "email", "phone_number", "account_status", "account_closed_date", "anonymized_at") VALUES ('MEM-002', 'Bob Jones', 'bob.jones@example.com', '555-0102', 'active', NULL, NULL);
INSERT INTO "members" ("member_id", "member_name", "email", "phone_number", "account_status", "account_closed_date", "anonymized_at") VALUES ('MEM-003', 'Charlie Brown', 'charlie.b@example.com', NULL, 'active', NULL, NULL);
INSERT INTO "members" ("member_id", "member_name", "email", "phone_number", "account_status", "account_closed_date", "anonymized_at") VALUES ('MEM-004', 'Diana Prince', NULL, '555-0104', 'active', NULL, NULL);
INSERT INTO "members" ("member_id", "member_name", "email", "phone_number", "account_status", "account_closed_date", "anonymized_at") VALUES ('MEM-005', 'Edward Elric', 'edward@example.com', '555-0105', 'inactive', '2023-11-15', NULL);
INSERT INTO "members" ("member_id", "member_name", "email", "phone_number", "account_status", "account_closed_date", "anonymized_at") VALUES ('MEM-006', NULL, NULL, NULL, 'inactive', '2021-05-10', '2023-05-11 10:00:00');
INSERT INTO "members" ("member_id", "member_name", "email", "phone_number", "account_status", "account_closed_date", "anonymized_at") VALUES ('MEM-007', 'Fiona Gallagher', 'fiona@example.com', '555-0107', 'active', NULL, NULL);
INSERT INTO "members" ("member_id", "member_name", "email", "phone_number", "account_status", "account_closed_date", "anonymized_at") VALUES ('MEM-008', 'George Clark', 'george.c@example.com', NULL, 'inactive', '2023-12-01', NULL);

-- borrowing_records: 8 row(s)
INSERT INTO "borrowing_records" ("borrowing_record_id", "borrowing_date", "due_date", "return_date", "status", "voided_at", "voided_by_username", "void_reason", "member_id", "copy_id") VALUES ('BR-001', '2024-01-10', '2024-01-24', NULL, 'active', NULL, NULL, NULL, 'MEM-001', 'COPY-001');
INSERT INTO "borrowing_records" ("borrowing_record_id", "borrowing_date", "due_date", "return_date", "status", "voided_at", "voided_by_username", "void_reason", "member_id", "copy_id") VALUES ('BR-002', '2024-01-05', '2024-01-19', '2024-01-18', 'returned', NULL, NULL, NULL, 'MEM-002', 'COPY-002');
INSERT INTO "borrowing_records" ("borrowing_record_id", "borrowing_date", "due_date", "return_date", "status", "voided_at", "voided_by_username", "void_reason", "member_id", "copy_id") VALUES ('BR-003', '2024-01-01', '2024-01-15', '2024-01-14', 'returned', NULL, NULL, NULL, 'MEM-003', 'COPY-003');
INSERT INTO "borrowing_records" ("borrowing_record_id", "borrowing_date", "due_date", "return_date", "status", "voided_at", "voided_by_username", "void_reason", "member_id", "copy_id") VALUES ('BR-004', '2023-12-20', '2024-01-03', '2024-01-04', 'returned', NULL, NULL, NULL, 'MEM-004', 'COPY-004');
INSERT INTO "borrowing_records" ("borrowing_record_id", "borrowing_date", "due_date", "return_date", "status", "voided_at", "voided_by_username", "void_reason", "member_id", "copy_id") VALUES ('BR-005', '2023-11-01', '2023-11-15', NULL, 'lost', NULL, NULL, NULL, 'MEM-005', 'COPY-005');
INSERT INTO "borrowing_records" ("borrowing_record_id", "borrowing_date", "due_date", "return_date", "status", "voided_at", "voided_by_username", "void_reason", "member_id", "copy_id") VALUES ('BR-006', '2024-01-12', '2024-01-26', NULL, 'voided', '2024-01-12 14:30:00', 'admin_lib', 'Issued to wrong member by mistake', 'MEM-007', 'COPY-006');
INSERT INTO "borrowing_records" ("borrowing_record_id", "borrowing_date", "due_date", "return_date", "status", "voided_at", "voided_by_username", "void_reason", "member_id", "copy_id") VALUES ('BR-007', '2024-01-08', '2024-01-22', NULL, 'active', NULL, NULL, NULL, 'MEM-001', 'COPY-007');
INSERT INTO "borrowing_records" ("borrowing_record_id", "borrowing_date", "due_date", "return_date", "status", "voided_at", "voided_by_username", "void_reason", "member_id", "copy_id") VALUES ('BR-008', '2023-10-01', '2023-10-15', '2023-10-12', 'returned', NULL, NULL, NULL, 'MEM-008', 'COPY-008');

-- damage_incidents: 8 row(s)
INSERT INTO "damage_incidents" ("damage_incident_id", "damage_description", "discovery_date", "librarian_username", "copy_id", "borrowing_record_id") VALUES ('DMG-001', 'Water damage on back cover and pages 100-150.', '2024-01-14', 'admin_lib', 'COPY-003', 'BR-003');
INSERT INTO "damage_incidents" ("damage_incident_id", "damage_description", "discovery_date", "librarian_username", "copy_id", "borrowing_record_id") VALUES ('DMG-002', 'Torn spine and loose binding.', '2024-01-04', 'admin_lib', 'COPY-004', 'BR-004');
INSERT INTO "damage_incidents" ("damage_incident_id", "damage_description", "discovery_date", "librarian_username", "copy_id", "borrowing_record_id") VALUES ('DMG-003', 'Crayon markings throughout chapter 2.', '2023-12-10', 'admin_lib', 'COPY-001', NULL);
INSERT INTO "damage_incidents" ("damage_incident_id", "damage_description", "discovery_date", "librarian_username", "copy_id", "borrowing_record_id") VALUES ('DMG-004', 'Missing pages 45 to 52.', '2023-11-20', 'admin_lib', 'COPY-006', NULL);
INSERT INTO "damage_incidents" ("damage_incident_id", "damage_description", "discovery_date", "librarian_username", "copy_id", "borrowing_record_id") VALUES ('DMG-005', 'Severe coffee stain on front cover.', '2023-10-12', 'admin_lib', 'COPY-008', 'BR-008');
INSERT INTO "damage_incidents" ("damage_incident_id", "damage_description", "discovery_date", "librarian_username", "copy_id", "borrowing_record_id") VALUES ('DMG-006', 'Dog-eared and chewed corner of softcover.', '2023-09-05', 'admin_lib', 'COPY-002', NULL);
INSERT INTO "damage_incidents" ("damage_incident_id", "damage_description", "discovery_date", "librarian_username", "copy_id", "borrowing_record_id") VALUES ('DMG-007', 'Cover detached completely.', '2023-08-15', 'admin_lib', 'COPY-004', NULL);
INSERT INTO "damage_incidents" ("damage_incident_id", "damage_description", "discovery_date", "librarian_username", "copy_id", "borrowing_record_id") VALUES ('DMG-008', 'Highlighted text in ink across multiple chapters.', '2023-07-22', 'admin_lib', 'COPY-007', NULL);

-- copy_recoveries: 8 row(s)
INSERT INTO "copy_recoveries" ("copy_recovery_id", "recovery_date", "condition_after_inspection", "copy_id") VALUES ('REC-001', '2023-06-01', 'good', 'COPY-001');
INSERT INTO "copy_recoveries" ("copy_recovery_id", "recovery_date", "condition_after_inspection", "copy_id") VALUES ('REC-002', '2023-07-15', 'damaged', 'COPY-003');
INSERT INTO "copy_recoveries" ("copy_recovery_id", "recovery_date", "condition_after_inspection", "copy_id") VALUES ('REC-003', '2023-08-20', 'under_repair', 'COPY-004');
INSERT INTO "copy_recoveries" ("copy_recovery_id", "recovery_date", "condition_after_inspection", "copy_id") VALUES ('REC-004', '2023-09-10', 'good', 'COPY-002');
INSERT INTO "copy_recoveries" ("copy_recovery_id", "recovery_date", "condition_after_inspection", "copy_id") VALUES ('REC-005', '2023-10-05', 'damaged', 'COPY-007');
INSERT INTO "copy_recoveries" ("copy_recovery_id", "recovery_date", "condition_after_inspection", "copy_id") VALUES ('REC-006', '2023-11-12', 'good', 'COPY-008');
INSERT INTO "copy_recoveries" ("copy_recovery_id", "recovery_date", "condition_after_inspection", "copy_id") VALUES ('REC-007', '2023-12-01', 'under_repair', 'COPY-005');
INSERT INTO "copy_recoveries" ("copy_recovery_id", "recovery_date", "condition_after_inspection", "copy_id") VALUES ('REC-008', '2024-01-02', 'good', 'COPY-006');

-- audit_entries: 10 row(s)
INSERT INTO "audit_entries" ("audit_entry_id", "affected_entity_type", "affected_record_id", "operation_type", "changed_fields", "previous_values", "new_values", "occurred_at", "reason", "actor_username", "actor_role") VALUES ('AUD-001', 'Book', '978-0131103627', 'create', 'isbn,title,edition', NULL, '{"isbn":"978-0131103627","title":"The C Programming Language"}', '2023-01-05 09:00:00', NULL, 'admin_lib', 'Librarian');
INSERT INTO "audit_entries" ("audit_entry_id", "affected_entity_type", "affected_record_id", "operation_type", "changed_fields", "previous_values", "new_values", "occurred_at", "reason", "actor_username", "actor_role") VALUES ('AUD-002', 'Book', '978-0201633610', 'edit', 'publisher', '{"publisher":null}', '{"publisher":"Addison-Wesley"}', '2023-01-10 11:15:00', NULL, 'admin_lib', 'Librarian');
INSERT INTO "audit_entries" ("audit_entry_id", "affected_entity_type", "affected_record_id", "operation_type", "changed_fields", "previous_values", "new_values", "occurred_at", "reason", "actor_username", "actor_role") VALUES ('AUD-003', 'BorrowingRecord', 'BR-001', 'loan', 'status', NULL, '{"status":"active"}', '2024-01-10 10:00:00', NULL, 'admin_lib', 'Librarian');
INSERT INTO "audit_entries" ("audit_entry_id", "affected_entity_type", "affected_record_id", "operation_type", "changed_fields", "previous_values", "new_values", "occurred_at", "reason", "actor_username", "actor_role") VALUES ('AUD-004', 'BorrowingRecord', 'BR-002', 'return', 'return_date,status', '{"status":"active"}', '{"status":"returned"}', '2024-01-18 16:20:00', NULL, 'admin_lib', 'Librarian');
INSERT INTO "audit_entries" ("audit_entry_id", "affected_entity_type", "affected_record_id", "operation_type", "changed_fields", "previous_values", "new_values", "occurred_at", "reason", "actor_username", "actor_role") VALUES ('AUD-005', 'BorrowingRecord', 'BR-005', 'status_change', 'status', '{"status":"active"}', '{"status":"lost"}', '2023-11-16 09:30:00', NULL, 'admin_lib', 'Librarian');
INSERT INTO "audit_entries" ("audit_entry_id", "affected_entity_type", "affected_record_id", "operation_type", "changed_fields", "previous_values", "new_values", "occurred_at", "reason", "actor_username", "actor_role") VALUES ('AUD-006', 'PhysicalCopy', 'COPY-003', 'condition_change', 'condition', '{"condition":"good"}', '{"condition":"damaged"}', '2024-01-14 14:00:00', NULL, 'admin_lib', 'Librarian');
INSERT INTO "audit_entries" ("audit_entry_id", "affected_entity_type", "affected_record_id", "operation_type", "changed_fields", "previous_values", "new_values", "occurred_at", "reason", "actor_username", "actor_role") VALUES ('AUD-007', 'Member', 'MEM-005', 'deactivation', 'account_status', '{"account_status":"active"}', '{"account_status":"inactive"}', '2023-11-15 17:00:00', NULL, 'admin_lib', 'Librarian');
INSERT INTO "audit_entries" ("audit_entry_id", "affected_entity_type", "affected_record_id", "operation_type", "changed_fields", "previous_values", "new_values", "occurred_at", "reason", "actor_username", "actor_role") VALUES ('AUD-008', 'Member', 'MEM-006', 'anonymization', 'member_name,email,phone_number', '{"member_name":"John Doe"}', NULL, '2023-05-11 10:00:00', 'Data retention policy compliance two years after closure', 'admin_lib', 'Librarian');
INSERT INTO "audit_entries" ("audit_entry_id", "affected_entity_type", "affected_record_id", "operation_type", "changed_fields", "previous_values", "new_values", "occurred_at", "reason", "actor_username", "actor_role") VALUES ('AUD-009', 'BorrowingRecord', 'BR-006', 'void', 'status', '{"status":"active"}', '{"status":"voided"}', '2024-01-12 14:30:00', 'Issued to wrong member by mistake', 'admin_lib', 'Librarian');
INSERT INTO "audit_entries" ("audit_entry_id", "affected_entity_type", "affected_record_id", "operation_type", "changed_fields", "previous_values", "new_values", "occurred_at", "reason", "actor_username", "actor_role") VALUES ('AUD-010', 'BorrowingRecord', 'BR-004', 'correction', 'due_date', '{"due_date":"2024-01-03"}', '{"due_date":"2024-01-05"}', '2024-01-02 11:00:00', 'Corrected system calculation error', 'admin_lib', 'Librarian');

-- library_policies: 8 row(s)
INSERT INTO "library_policies" ("policy_id", "loan_period_days", "maximum_active_loans", "anonymization_retention_years") VALUES ('POL-001', 14, 3, 2);
INSERT INTO "library_policies" ("policy_id", "loan_period_days", "maximum_active_loans", "anonymization_retention_years") VALUES ('POL-002', 21, 5, 3);
INSERT INTO "library_policies" ("policy_id", "loan_period_days", "maximum_active_loans", "anonymization_retention_years") VALUES ('POL-003', 7, 2, 1);
INSERT INTO "library_policies" ("policy_id", "loan_period_days", "maximum_active_loans", "anonymization_retention_years") VALUES ('POL-004', 30, 4, 2);
INSERT INTO "library_policies" ("policy_id", "loan_period_days", "maximum_active_loans", "anonymization_retention_years") VALUES ('POL-005', 14, 3, 5);
INSERT INTO "library_policies" ("policy_id", "loan_period_days", "maximum_active_loans", "anonymization_retention_years") VALUES ('POL-006', 28, 6, 2);
INSERT INTO "library_policies" ("policy_id", "loan_period_days", "maximum_active_loans", "anonymization_retention_years") VALUES ('POL-007', 10, 3, 2);
INSERT INTO "library_policies" ("policy_id", "loan_period_days", "maximum_active_loans", "anonymization_retention_years") VALUES ('POL-008', 14, 10, 0);

-- book_authors: 12 row(s)
INSERT INTO "book_authors" ("book_isbn", "author_id") VALUES ('978-0131103627', 'AUTH-001');
INSERT INTO "book_authors" ("book_isbn", "author_id") VALUES ('978-0131103627', 'AUTH-002');
INSERT INTO "book_authors" ("book_isbn", "author_id") VALUES ('978-0201633610', 'AUTH-003');
INSERT INTO "book_authors" ("book_isbn", "author_id") VALUES ('978-0201633610', 'AUTH-004');
INSERT INTO "book_authors" ("book_isbn", "author_id") VALUES ('978-0132350884', 'AUTH-005');
INSERT INTO "book_authors" ("book_isbn", "author_id") VALUES ('978-0262033848', 'AUTH-006');
INSERT INTO "book_authors" ("book_isbn", "author_id") VALUES ('978-0596007126', 'AUTH-008');
INSERT INTO "book_authors" ("book_isbn", "author_id") VALUES ('978-0596007126', 'AUTH-003');
INSERT INTO "book_authors" ("book_isbn", "author_id") VALUES ('978-0321573513', 'AUTH-007');
INSERT INTO "book_authors" ("book_isbn", "author_id") VALUES ('978-0321573513', 'AUTH-001');
INSERT INTO "book_authors" ("book_isbn", "author_id") VALUES ('978-1449331818', 'AUTH-007');
INSERT INTO "book_authors" ("book_isbn", "author_id") VALUES ('978-0134494166', 'AUTH-005');

-- book_categories: 10 row(s)
INSERT INTO "book_categories" ("book_isbn", "category_id") VALUES ('978-0131103627', 'CAT-001');
INSERT INTO "book_categories" ("book_isbn", "category_id") VALUES ('978-0131103627', 'CAT-003');
INSERT INTO "book_categories" ("book_isbn", "category_id") VALUES ('978-0201633610', 'CAT-002');
INSERT INTO "book_categories" ("book_isbn", "category_id") VALUES ('978-0201633610', 'CAT-006');
INSERT INTO "book_categories" ("book_isbn", "category_id") VALUES ('978-0132350884', 'CAT-002');
INSERT INTO "book_categories" ("book_isbn", "category_id") VALUES ('978-0262033848', 'CAT-004');
INSERT INTO "book_categories" ("book_isbn", "category_id") VALUES ('978-0596007126', 'CAT-006');
INSERT INTO "book_categories" ("book_isbn", "category_id") VALUES ('978-0321573513', 'CAT-004');
INSERT INTO "book_categories" ("book_isbn", "category_id") VALUES ('978-1449331818', 'CAT-003');
INSERT INTO "book_categories" ("book_isbn", "category_id") VALUES ('978-0134494166', 'CAT-005');

COMMIT;
