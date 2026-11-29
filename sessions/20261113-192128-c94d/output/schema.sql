-- schema.sql - Small Library Management System (SQLite)
-- Generated deterministically by DBA Agent (Stage 6A) from the approved design; do not edit by hand.
-- Approved design fingerprint (SHA-256): 6497f365a08d69553325cf56196275ebb4f04ca42e8044ed2079b9b9f36a7494
-- Target: an EMPTY SQLite database. Tables are created in foreign-key order.
-- NOTE: SQLite enforces foreign keys only when PRAGMA foreign_keys = ON is set on each connection.

PRAGMA foreign_keys = ON;

CREATE TABLE "books" (
    "isbn" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "publisher" TEXT,
    "publication_year" INTEGER,
    "edition" TEXT NOT NULL,
    "language" TEXT,
    "description" TEXT,
    CONSTRAINT "pk_books" PRIMARY KEY ("isbn"),
    CONSTRAINT "ck_books_isbn_not_blank" CHECK (length(trim(isbn)) > 0),
    CONSTRAINT "ck_books_title_not_blank" CHECK (length(trim(title)) > 0),
    CONSTRAINT "ck_books_edition_not_blank" CHECK (length(trim(edition)) > 0),
    CONSTRAINT "ck_books_publication_year" CHECK (publication_year IS NULL OR publication_year BETWEEN 1000 AND 9999)
);

CREATE TABLE "authors" (
    "author_id" TEXT NOT NULL,
    "author_name" TEXT NOT NULL,
    CONSTRAINT "pk_authors" PRIMARY KEY ("author_id"),
    CONSTRAINT "ck_authors_name_not_blank" CHECK (length(trim(author_name)) > 0)
);

CREATE TABLE "categories" (
    "category_id" TEXT NOT NULL,
    "category_name" TEXT NOT NULL,
    CONSTRAINT "pk_categories" PRIMARY KEY ("category_id"),
    CONSTRAINT "ck_categories_name_not_blank" CHECK (length(trim(category_name)) > 0)
);

CREATE TABLE "physical_copies" (
    "copy_id" TEXT NOT NULL,
    "condition" TEXT NOT NULL,
    "shelf_location" TEXT NOT NULL,
    "book_isbn" TEXT NOT NULL,
    CONSTRAINT "pk_physical_copies" PRIMARY KEY ("copy_id"),
    CONSTRAINT "ck_physical_copies_copy_id_not_blank" CHECK (length(trim(copy_id)) > 0),
    CONSTRAINT "ck_physical_copies_condition" CHECK (condition IN ('good','damaged','under_repair','lost','withdrawn')),
    CONSTRAINT "ck_physical_copies_shelf_location_not_blank" CHECK (length(trim(shelf_location)) > 0),
    CONSTRAINT "fk_physical_copies_books" FOREIGN KEY ("book_isbn") REFERENCES "books" ("isbn") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE "members" (
    "member_id" TEXT NOT NULL,
    "member_name" TEXT,
    "email" TEXT,
    "phone_number" TEXT,
    "account_status" TEXT NOT NULL DEFAULT 'active',
    "account_closed_date" TEXT,
    "anonymized_at" TEXT,
    CONSTRAINT "pk_members" PRIMARY KEY ("member_id"),
    CONSTRAINT "uq_members_email" UNIQUE ("email"),
    CONSTRAINT "ck_members_account_status" CHECK (account_status IN ('active','inactive')),
    CONSTRAINT "ck_members_closure_state" CHECK ((account_status = 'active' AND account_closed_date IS NULL) OR (account_status = 'inactive' AND account_closed_date IS NOT NULL)),
    CONSTRAINT "ck_members_anonymized_contact_data" CHECK (anonymized_at IS NULL OR (member_name IS NULL AND email IS NULL AND phone_number IS NULL AND account_status = 'inactive'))
);

CREATE TABLE "borrowing_records" (
    "borrowing_record_id" TEXT NOT NULL,
    "borrowing_date" TEXT NOT NULL,
    "due_date" TEXT NOT NULL,
    "return_date" TEXT,
    "status" TEXT NOT NULL DEFAULT 'active',
    "voided_at" TEXT,
    "voided_by_username" TEXT,
    "void_reason" TEXT,
    "member_id" TEXT NOT NULL,
    "copy_id" TEXT NOT NULL,
    CONSTRAINT "pk_borrowing_records" PRIMARY KEY ("borrowing_record_id"),
    CONSTRAINT "ck_borrowing_records_status" CHECK (status IN ('active','returned','lost','voided')),
    CONSTRAINT "ck_borrowing_records_due_date" CHECK (due_date >= borrowing_date),
    CONSTRAINT "ck_borrowing_records_return_date" CHECK (return_date IS NULL OR return_date >= borrowing_date),
    CONSTRAINT "ck_borrowing_records_return_status" CHECK ((status = 'returned' AND return_date IS NOT NULL) OR (status IN ('active','lost') AND return_date IS NULL) OR status = 'voided'),
    CONSTRAINT "ck_borrowing_records_void_metadata" CHECK ((status = 'voided' AND voided_at IS NOT NULL AND length(trim(voided_by_username)) > 0 AND length(trim(void_reason)) > 0) OR (status <> 'voided' AND voided_at IS NULL AND voided_by_username IS NULL AND void_reason IS NULL)),
    CONSTRAINT "fk_borrowing_records_members" FOREIGN KEY ("member_id") REFERENCES "members" ("member_id") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "fk_borrowing_records_physical_copies" FOREIGN KEY ("copy_id") REFERENCES "physical_copies" ("copy_id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE "damage_incidents" (
    "damage_incident_id" TEXT NOT NULL,
    "damage_description" TEXT NOT NULL,
    "discovery_date" TEXT NOT NULL,
    "librarian_username" TEXT NOT NULL,
    "copy_id" TEXT NOT NULL,
    "borrowing_record_id" TEXT,
    CONSTRAINT "pk_damage_incidents" PRIMARY KEY ("damage_incident_id"),
    CONSTRAINT "ck_damage_incidents_description_not_blank" CHECK (length(trim(damage_description)) > 0),
    CONSTRAINT "ck_damage_incidents_librarian_not_blank" CHECK (length(trim(librarian_username)) > 0),
    CONSTRAINT "fk_damage_incidents_physical_copies" FOREIGN KEY ("copy_id") REFERENCES "physical_copies" ("copy_id") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "fk_damage_incidents_borrowing_records" FOREIGN KEY ("borrowing_record_id") REFERENCES "borrowing_records" ("borrowing_record_id") ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE "copy_recoveries" (
    "copy_recovery_id" TEXT NOT NULL,
    "recovery_date" TEXT NOT NULL,
    "condition_after_inspection" TEXT NOT NULL,
    "copy_id" TEXT NOT NULL,
    CONSTRAINT "pk_copy_recoveries" PRIMARY KEY ("copy_recovery_id"),
    CONSTRAINT "ck_copy_recoveries_condition" CHECK (condition_after_inspection IN ('good','damaged','under_repair')),
    CONSTRAINT "fk_copy_recoveries_physical_copies" FOREIGN KEY ("copy_id") REFERENCES "physical_copies" ("copy_id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE "audit_entries" (
    "audit_entry_id" TEXT NOT NULL,
    "affected_entity_type" TEXT NOT NULL,
    "affected_record_id" TEXT NOT NULL,
    "operation_type" TEXT NOT NULL,
    "changed_fields" TEXT,
    "previous_values" TEXT,
    "new_values" TEXT,
    "occurred_at" TEXT NOT NULL,
    "reason" TEXT,
    "actor_username" TEXT NOT NULL,
    "actor_role" TEXT NOT NULL DEFAULT 'Librarian',
    CONSTRAINT "pk_audit_entries" PRIMARY KEY ("audit_entry_id"),
    CONSTRAINT "ck_audit_entries_operation_type" CHECK (operation_type IN ('create','edit','correction','loan','return','status_change','condition_change','deactivation','anonymization','void')),
    CONSTRAINT "ck_audit_entries_actor_role" CHECK (actor_role = 'Librarian'),
    CONSTRAINT "ck_audit_entries_actor_not_blank" CHECK (length(trim(actor_username)) > 0),
    CONSTRAINT "ck_audit_entries_sensitive_reason" CHECK (operation_type NOT IN ('correction','anonymization','void') OR (reason IS NOT NULL AND length(trim(reason)) > 0))
);

CREATE TABLE "library_policies" (
    "policy_id" TEXT NOT NULL,
    "loan_period_days" INTEGER NOT NULL DEFAULT 14,
    "maximum_active_loans" INTEGER NOT NULL DEFAULT 3,
    "anonymization_retention_years" INTEGER NOT NULL DEFAULT 2,
    CONSTRAINT "pk_library_policies" PRIMARY KEY ("policy_id"),
    CONSTRAINT "ck_library_policies_loan_period" CHECK (loan_period_days > 0),
    CONSTRAINT "ck_library_policies_maximum_active_loans" CHECK (maximum_active_loans > 0),
    CONSTRAINT "ck_library_policies_anonymization_retention" CHECK (anonymization_retention_years >= 0)
);

CREATE TABLE "book_authors" (
    "book_isbn" TEXT NOT NULL,
    "author_id" TEXT NOT NULL,
    CONSTRAINT "pk_book_authors" PRIMARY KEY ("book_isbn", "author_id"),
    CONSTRAINT "fk_book_authors_books" FOREIGN KEY ("book_isbn") REFERENCES "books" ("isbn") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "fk_book_authors_authors" FOREIGN KEY ("author_id") REFERENCES "authors" ("author_id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE "book_categories" (
    "book_isbn" TEXT NOT NULL,
    "category_id" TEXT NOT NULL,
    CONSTRAINT "pk_book_categories" PRIMARY KEY ("book_isbn", "category_id"),
    CONSTRAINT "fk_book_categories_books" FOREIGN KEY ("book_isbn") REFERENCES "books" ("isbn") ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT "fk_book_categories_categories" FOREIGN KEY ("category_id") REFERENCES "categories" ("category_id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE INDEX "ix_books_title" ON "books" ("title");

CREATE INDEX "ix_authors_author_name" ON "authors" ("author_name");

CREATE INDEX "ix_categories_category_name" ON "categories" ("category_name");

CREATE INDEX "ix_physical_copies_book_isbn" ON "physical_copies" ("book_isbn");

CREATE INDEX "ix_physical_copies_condition" ON "physical_copies" ("condition");

CREATE INDEX "ix_members_account_status" ON "members" ("account_status", "account_closed_date");

CREATE UNIQUE INDEX "uq_borrowing_records_active_copy" ON "borrowing_records" ("copy_id");

CREATE INDEX "ix_borrowing_records_member_status" ON "borrowing_records" ("member_id", "status", "borrowing_date");

CREATE INDEX "ix_borrowing_records_status_due_date" ON "borrowing_records" ("status", "due_date");

CREATE INDEX "ix_borrowing_records_borrowing_date" ON "borrowing_records" ("borrowing_date");

CREATE INDEX "ix_borrowing_records_return_date" ON "borrowing_records" ("return_date");

CREATE INDEX "ix_damage_incidents_copy_date" ON "damage_incidents" ("copy_id", "discovery_date");

CREATE INDEX "ix_damage_incidents_borrowing_record" ON "damage_incidents" ("borrowing_record_id");

CREATE INDEX "ix_copy_recoveries_copy_date" ON "copy_recoveries" ("copy_id", "recovery_date");

CREATE INDEX "ix_audit_entries_entity_record_time" ON "audit_entries" ("affected_entity_type", "affected_record_id", "occurred_at");

CREATE INDEX "ix_audit_entries_operation_time" ON "audit_entries" ("operation_type", "occurred_at");

CREATE INDEX "ix_book_authors_author_id" ON "book_authors" ("author_id");

CREATE INDEX "ix_book_categories_category_id" ON "book_categories" ("category_id");
