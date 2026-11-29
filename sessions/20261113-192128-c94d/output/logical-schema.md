# Logical Schema - Small Library Management System

Target DBMS: **SQLite**. Data types, constraints and indexes below are the ones `schema.sql` will use. This document is generated from the canonical design (`design.json`).

## Tables

### `books`

Implements entity `book`. Catalog entries for ISBN-specific book editions.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `isbn` | `TEXT` | NOT NULL | - | PK | ISBN primary identifier. |
| `title` | `TEXT` | NOT NULL | - | - | Book title. |
| `publisher` | `TEXT` | NULL | - | - | Publisher. |
| `publication_year` | `INTEGER` | NULL | - | - | Publication year. |
| `edition` | `TEXT` | NOT NULL | - | - | Edition information. |
| `language` | `TEXT` | NULL | - | - | Publication language. |
| `description` | `TEXT` | NULL | - | - | Catalog description. |

**Primary key:** `pk_books` (`isbn`)

**Foreign keys**

_None._

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_books_isbn_not_blank` | `length(trim(isbn)) > 0` | ISBN cannot be blank. |
| `ck_books_title_not_blank` | `length(trim(title)) > 0` | Title cannot be blank. |
| `ck_books_edition_not_blank` | `length(trim(edition)) > 0` | Edition cannot be blank. |
| `ck_books_publication_year` | `publication_year IS NULL OR publication_year BETWEEN 1000 AND 9999` | Publication year is a four-digit historical or current year value. |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_books_title` | `title` | no | Supports title search and catalog reports. |

### `authors`

Implements entity `author`. Named authors associated with catalog books.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `author_id` | `TEXT` | NOT NULL | - | PK | Application-generated stable UUID identifier. |
| `author_name` | `TEXT` | NOT NULL | - | - | Recorded author name. |

**Primary key:** `pk_authors` (`author_id`)

**Foreign keys**

_None._

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_authors_name_not_blank` | `length(trim(author_name)) > 0` | Author name cannot be blank. |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_authors_author_name` | `author_name` | no | Supports author lookup. |

### `categories`

Implements entity `category`. Catalog categories assigned to books.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `category_id` | `TEXT` | NOT NULL | - | PK | Application-generated stable UUID identifier. |
| `category_name` | `TEXT` | NOT NULL | - | - | Category name. |

**Primary key:** `pk_categories` (`category_id`)

**Foreign keys**

_None._

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_categories_name_not_blank` | `length(trim(category_name)) > 0` | Category name cannot be blank. |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_categories_category_name` | `category_name` | no | Supports category filtering and lookup. |

### `physical_copies`

Implements entity `physical_copy`. Individual physical holdings of book editions.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `copy_id` | `TEXT` | NOT NULL | - | PK | Unique barcode or physical-copy identifier. |
| `condition` | `TEXT` | NOT NULL | - | - | Current physical condition and collection status. |
| `shelf_location` | `TEXT` | NOT NULL | - | - | Current shelf location. |
| `book_isbn` | `TEXT` | NOT NULL | - | FK | ISBN of the represented book edition. |

**Primary key:** `pk_physical_copies` (`copy_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_physical_copies_books` | `book_isbn` | `books` (`isbn`) | RESTRICT | CASCADE | book_physical_copy |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_physical_copies_copy_id_not_blank` | `length(trim(copy_id)) > 0` | Copy identifier cannot be blank. |
| `ck_physical_copies_condition` | `condition IN ('good','damaged','under_repair','lost','withdrawn')` | Condition is a permitted physical-copy condition. |
| `ck_physical_copies_shelf_location_not_blank` | `length(trim(shelf_location)) > 0` | Shelf location cannot be blank. |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_physical_copies_book_isbn` | `book_isbn` | no | Supports book-to-copy lookup and available-copies reporting. |
| `ix_physical_copies_condition` | `condition` | no | Supports availability validation and collection-status reporting. |

### `members`

Implements entity `member`. Library members, including retained non-identifying IDs after anonymization.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `member_id` | `TEXT` | NOT NULL | - | PK | Application-generated permanent UUID identifier. |
| `member_name` | `TEXT` | NULL | - | - | Member name, null after anonymization. |
| `email` | `TEXT` | NULL | - | UNIQUE | Optional unique email address. |
| `phone_number` | `TEXT` | NULL | - | - | Optional telephone number. |
| `account_status` | `TEXT` | NOT NULL | DEFAULT 'active' | - | Active or inactive account status. |
| `account_closed_date` | `TEXT` | NULL | - | - | ISO-8601 account closure date. |
| `anonymized_at` | `TEXT` | NULL | - | - | ISO-8601 timestamp of anonymization. |

**Primary key:** `pk_members` (`member_id`)

**Foreign keys**

_None._

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_members_email` | `email` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_members_account_status` | `account_status IN ('active','inactive')` | Account status is active or inactive. |
| `ck_members_closure_state` | `(account_status = 'active' AND account_closed_date IS NULL) OR (account_status = 'inactive' AND account_closed_date IS NOT NULL)` | Inactive accounts require a closure date; active accounts do not have one. |
| `ck_members_anonymized_contact_data` | `anonymized_at IS NULL OR (member_name IS NULL AND email IS NULL AND phone_number IS NULL AND account_status = 'inactive')` | Anonymized members retain no direct contact data and are inactive. |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_members_account_status` | `account_status`, `account_closed_date` | no | Supports inactive-member retention processing. |

### `borrowing_records`

Implements entity `borrowing_record`. Retained loan records for individual physical copies.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `borrowing_record_id` | `TEXT` | NOT NULL | - | PK | Application-generated UUID loan identifier. |
| `borrowing_date` | `TEXT` | NOT NULL | - | - | ISO-8601 borrowing date. |
| `due_date` | `TEXT` | NOT NULL | - | - | Stored ISO-8601 due date. |
| `return_date` | `TEXT` | NULL | - | - | ISO-8601 actual return date. |
| `status` | `TEXT` | NOT NULL | DEFAULT 'active' | - | Current loan status. |
| `voided_at` | `TEXT` | NULL | - | - | ISO-8601 void timestamp. |
| `voided_by_username` | `TEXT` | NULL | - | - | Windows username of voiding Librarian. |
| `void_reason` | `TEXT` | NULL | - | - | Reason for voiding. |
| `member_id` | `TEXT` | NOT NULL | - | FK | Permanent borrower member identifier. |
| `copy_id` | `TEXT` | NOT NULL | - | FK, UNIQUE | Loaned physical-copy identifier. |

**Primary key:** `pk_borrowing_records` (`borrowing_record_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_borrowing_records_members` | `member_id` | `members` (`member_id`) | RESTRICT | CASCADE | member_borrowing_record |
| `fk_borrowing_records_physical_copies` | `copy_id` | `physical_copies` (`copy_id`) | RESTRICT | CASCADE | physical_copy_borrowing_record |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_borrowing_records_status` | `status IN ('active','returned','lost','voided')` | Status is a permitted borrowing status. |
| `ck_borrowing_records_due_date` | `due_date >= borrowing_date` | Due date cannot precede borrowing date. |
| `ck_borrowing_records_return_date` | `return_date IS NULL OR return_date >= borrowing_date` | Return date cannot precede borrowing date. |
| `ck_borrowing_records_return_status` | `(status = 'returned' AND return_date IS NOT NULL) OR (status IN ('active','lost') AND return_date IS NULL) OR status = 'voided'` | Returned records require a return date; active and lost records prohibit one; voided records retain any existing return date. |
| `ck_borrowing_records_void_metadata` | `(status = 'voided' AND voided_at IS NOT NULL AND length(trim(voided_by_username)) > 0 AND length(trim(void_reason)) > 0) OR (status <> 'voided' AND voided_at IS NULL AND voided_by_username IS NULL AND void_reason IS NULL)` | Only voided records contain complete void metadata. |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `uq_borrowing_records_active_copy` | `copy_id` | yes | Partial unique index WHERE status = 'active'; prevents more than one active loan per copy. |
| `ix_borrowing_records_member_status` | `member_id`, `status`, `borrowing_date` | no | Supports member current and historical loan views and active-loan validation. |
| `ix_borrowing_records_status_due_date` | `status`, `due_date` | no | Supports current-loan and overdue reports. |
| `ix_borrowing_records_borrowing_date` | `borrowing_date` | no | Supports default borrowing-activity date filtering. |
| `ix_borrowing_records_return_date` | `return_date` | no | Supports return-date activity filtering. |

### `damage_incidents`

Implements entity `damage_incident`. Historical recorded damage incidents and required damage notes.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `damage_incident_id` | `TEXT` | NOT NULL | - | PK | Application-generated UUID incident identifier. |
| `damage_description` | `TEXT` | NOT NULL | - | - | Damage description. |
| `discovery_date` | `TEXT` | NOT NULL | - | - | ISO-8601 discovery date. |
| `librarian_username` | `TEXT` | NOT NULL | - | - | Windows username of recording Librarian. |
| `copy_id` | `TEXT` | NOT NULL | - | FK | Damaged physical copy. |
| `borrowing_record_id` | `TEXT` | NULL | - | FK | Optional loan during which damage was reported. |

**Primary key:** `pk_damage_incidents` (`damage_incident_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_damage_incidents_physical_copies` | `copy_id` | `physical_copies` (`copy_id`) | RESTRICT | CASCADE | physical_copy_damage_incident |
| `fk_damage_incidents_borrowing_records` | `borrowing_record_id` | `borrowing_records` (`borrowing_record_id`) | SET NULL | CASCADE | borrowing_record_damage_incident |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_damage_incidents_description_not_blank` | `length(trim(damage_description)) > 0` | Damage description is required. |
| `ck_damage_incidents_librarian_not_blank` | `length(trim(librarian_username)) > 0` | Librarian identity is required. |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_damage_incidents_copy_date` | `copy_id`, `discovery_date` | no | Supports copy damage history and condition validation. |
| `ix_damage_incidents_borrowing_record` | `borrowing_record_id` | no | Supports loan-context damage history. |

### `copy_recoveries`

Implements entity `copy_recovery`. Historical records of previously lost copies found and inspected.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `copy_recovery_id` | `TEXT` | NOT NULL | - | PK | Application-generated UUID recovery identifier. |
| `recovery_date` | `TEXT` | NOT NULL | - | - | ISO-8601 recovery date. |
| `condition_after_inspection` | `TEXT` | NOT NULL | - | - | Inspected recovery condition. |
| `copy_id` | `TEXT` | NOT NULL | - | FK | Recovered physical copy. |

**Primary key:** `pk_copy_recoveries` (`copy_recovery_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_copy_recoveries_physical_copies` | `copy_id` | `physical_copies` (`copy_id`) | RESTRICT | CASCADE | physical_copy_copy_recovery |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_copy_recoveries_condition` | `condition_after_inspection IN ('good','damaged','under_repair')` | Recovery inspection result is permitted. |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_copy_recoveries_copy_date` | `copy_id`, `recovery_date` | no | Supports recovery-history review. |

### `audit_entries`

Implements entity `audit_entry`. Immutable append-only logical audit trail.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `audit_entry_id` | `TEXT` | NOT NULL | - | PK | Application-generated UUID audit identifier. |
| `affected_entity_type` | `TEXT` | NOT NULL | - | - | Affected entity type. |
| `affected_record_id` | `TEXT` | NOT NULL | - | - | Affected record identifier. |
| `operation_type` | `TEXT` | NOT NULL | - | - | Audited operation type. |
| `changed_fields` | `TEXT` | NULL | - | - | JSON text describing changed fields. |
| `previous_values` | `TEXT` | NULL | - | - | JSON text containing prior values. |
| `new_values` | `TEXT` | NULL | - | - | JSON text containing new values. |
| `occurred_at` | `TEXT` | NOT NULL | - | - | ISO-8601 operation timestamp. |
| `reason` | `TEXT` | NULL | - | - | Reason for sensitive action or correction. |
| `actor_username` | `TEXT` | NOT NULL | - | - | Windows account username. |
| `actor_role` | `TEXT` | NOT NULL | DEFAULT 'Librarian' | - | Actor role. |

**Primary key:** `pk_audit_entries` (`audit_entry_id`)

**Foreign keys**

_None._

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_audit_entries_operation_type` | `operation_type IN ('create','edit','correction','loan','return','status_change','condition_change','deactivation','anonymization','void')` | Operation type is permitted. |
| `ck_audit_entries_actor_role` | `actor_role = 'Librarian'` | The initial system supports only the Librarian role. |
| `ck_audit_entries_actor_not_blank` | `length(trim(actor_username)) > 0` | Actor username is required. |
| `ck_audit_entries_sensitive_reason` | `operation_type NOT IN ('correction','anonymization','void') OR (reason IS NOT NULL AND length(trim(reason)) > 0)` | Corrections, anonymization, and voiding require a reason. |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_audit_entries_entity_record_time` | `affected_entity_type`, `affected_record_id`, `occurred_at` | no | Supports record audit-history retrieval. |
| `ix_audit_entries_operation_time` | `operation_type`, `occurred_at` | no | Supports activity and status-change reporting. |

### `library_policies`

Implements entity `library_policy`. Current configurable library policy values.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `policy_id` | `TEXT` | NOT NULL | - | PK | Application-generated UUID policy identifier. |
| `loan_period_days` | `INTEGER` | NOT NULL | DEFAULT 14 | - | Standard calendar-day loan period. |
| `maximum_active_loans` | `INTEGER` | NOT NULL | DEFAULT 3 | - | Maximum concurrent active loans per member. |
| `anonymization_retention_years` | `INTEGER` | NOT NULL | DEFAULT 2 | - | Inactive-account retention period before normal anonymization. |

**Primary key:** `pk_library_policies` (`policy_id`)

**Foreign keys**

_None._

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_library_policies_loan_period` | `loan_period_days > 0` | Loan period must be positive. |
| `ck_library_policies_maximum_active_loans` | `maximum_active_loans > 0` | Active-loan limit must be positive. |
| `ck_library_policies_anonymization_retention` | `anonymization_retention_years >= 0` | Retention period cannot be negative. |

**Indexes**

_None._

### `book_authors`

Junction table for the many-to-many relationship `book_author`. Associates books with their authors.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `book_isbn` | `TEXT` | NOT NULL | - | PK, FK | Associated book ISBN. |
| `author_id` | `TEXT` | NOT NULL | - | PK, FK | Associated author identifier. |

**Primary key:** `pk_book_authors` (`book_isbn`, `author_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_book_authors_books` | `book_isbn` | `books` (`isbn`) | RESTRICT | CASCADE | book_author |
| `fk_book_authors_authors` | `author_id` | `authors` (`author_id`) | RESTRICT | CASCADE | book_author |

**Unique constraints**

_None._

**Check constraints**

_None._

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_book_authors_author_id` | `author_id` | no | Supports author-to-book lookup. |

### `book_categories`

Junction table for the many-to-many relationship `book_category`. Associates books with catalog categories.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `book_isbn` | `TEXT` | NOT NULL | - | PK, FK | Associated book ISBN. |
| `category_id` | `TEXT` | NOT NULL | - | PK, FK | Associated category identifier. |

**Primary key:** `pk_book_categories` (`book_isbn`, `category_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_book_categories_books` | `book_isbn` | `books` (`isbn`) | RESTRICT | CASCADE | book_category |
| `fk_book_categories_categories` | `category_id` | `categories` (`category_id`) | RESTRICT | CASCADE | book_category |

**Unique constraints**

_None._

**Check constraints**

_None._

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_book_categories_category_id` | `category_id` | no | Supports category-to-book lookup and available-copies reporting. |

## Relationship Implementation

How each relationship of the conceptual model is stored. Many-to-many relationships become junction tables.

| Relationship | Type | Implemented by |
|---|---|---|
| `book_physical_copy` | one-to-many | foreign key `fk_physical_copies_books` on table `physical_copies` (columns book_isbn) |
| `book_author` | many-to-many | junction table `book_authors` (foreign keys fk_book_authors_books, fk_book_authors_authors) |
| `book_category` | many-to-many | junction table `book_categories` (foreign keys fk_book_categories_books, fk_book_categories_categories) |
| `member_borrowing_record` | one-to-many | foreign key `fk_borrowing_records_members` on table `borrowing_records` (columns member_id) |
| `physical_copy_borrowing_record` | one-to-many | foreign key `fk_borrowing_records_physical_copies` on table `borrowing_records` (columns copy_id) |
| `physical_copy_damage_incident` | one-to-many | foreign key `fk_damage_incidents_physical_copies` on table `damage_incidents` (columns copy_id) |
| `borrowing_record_damage_incident` | one-to-many | foreign key `fk_damage_incidents_borrowing_records` on table `damage_incidents` (columns borrowing_record_id) |
| `physical_copy_copy_recovery` | one-to-many | foreign key `fk_copy_recoveries_physical_copies` on table `copy_recoveries` (columns copy_id) |

## Business Rule Enforcement

| Rule | Mechanism | Implemented by | Note | Description |
|---|---|---|---|---|
| `isbn_identifies_edition` | schema | pk_books, ck_books_isbn_not_blank | ISBN is the book primary key. | ISBN uniquely identifies a specific Book edition; different editions of the same title may have different ISBNs. |
| `book_information_availability` | application | books.title, book_authors, book_categories | Required book attributes are schema-enforced; recording author/category whenever information is available depends on external catalog information. | ISBN and title are required. Author and category information must be recorded whenever available. Publisher, publication year, language, and description may be absent when unavailable. |
| `copy_identity_and_condition` | schema | pk_physical_copies, ck_physical_copies_condition, ck_physical_copies_shelf_location_not_blank, fk_physical_copies_books | Copy identity, condition, shelf location, and edition relationship are enforced. | Each Physical Copy must have a unique copy ID or barcode, a condition, and a shelf location. Multiple Physical Copies of the same Book ISBN are allowed. |
| `member_identity_and_email_uniqueness` | schema | pk_members, uq_members_email | Optional non-null email values are unique; anonymization clears email. | Each Member has a unique automatically generated Member ID. Email is optional, but an email address must be unique when present in accordance with the eventual anonymization policy. |
| `validate_new_catalog_and_member_identifiers` | schema | pk_books, pk_physical_copies, pk_members, uq_members_email | Primary and unique constraints validate identifiers on insertion. | ISBN, Physical Copy identity, Member ID, and applicable Member email uniqueness constraints must be validated when new Books, Physical Copies, or Members are added. |
| `one_borrowing_record_per_loaned_copy` | schema | pk_borrowing_records, fk_borrowing_records_members, fk_borrowing_records_physical_copies | Each record references exactly one member and one copy. | Every Physical Copy borrowed by a Member requires a separate Borrowing Record, including when multiple copies are borrowed at the same time. A separate borrowing transaction grouping entity is not required. |
| `one_active_loan_per_copy` | schema | uq_borrowing_records_active_copy | A partial unique index on copy_id where status is active is generated. | A Physical Copy may appear in multiple historical Borrowing Records but must not have more than one active Borrowing Record at the same time. |
| `availability_is_derived` | application | physical_copies.condition, uq_borrowing_records_active_copy | Availability is calculated by queries/views from condition and absence of active loans; no availability column exists. | Physical Copy availability must be derived from copy condition and active Borrowing Records and must not be stored as a separately editable value. |
| `copy_loan_eligibility` | trigger | - | A cross-table insert/update trigger rejects active loans unless the copy is good and has no active loan. | A Physical Copy in good condition is available only when it has no active Borrowing Record. Copies that are damaged, under_repair, lost, or withdrawn are unavailable for new loans. The Librarian may create an active Borrowing Record only for an available Physical Copy. |
| `repair_recovery_and_withdrawal_rules` | trigger | - | Condition-transition triggers enforce recovery history, prohibit withdrawn-copy restoration, and require inspection workflow. | A repaired copy must be inspected by the Librarian and changed to good before becoming available. A lost copy may be restored only after being found, inspected, and confirmed usable. A recovered copy confirmed good may become available only when it has no active loan; one found damaged must become damaged or under_repair and remain unavailable. A withdrawn copy is permanently removed from the collection and must never be available. |
| `damage_incident_and_note_required` | trigger | - | Cross-table triggers require a matching damage incident when a copy becomes damaged or under_repair and preserve active-loan availability semantics. | A damage note is required whenever a Physical Copy is marked damaged or under_repair. It must include damage description, discovery date, and Librarian identity. Damage may be reported during an active loan without making the copy available; formal condition update occurs when confirmed by the Librarian, normally upon return or inspection. |
| `atomic_loan_return_lost_and_damaged_return` | application | - | The Librarian application performs these multi-statement workflows in BEGIN IMMEDIATE transactions and rolls back on failure. | Loan and return processing must each be atomic: the Borrowing Record must be successfully created before a copy becomes unavailable, and successfully updated before a copy becomes available; failures roll back the entire operation. Marking a loan and copy lost, and processing a damaged return by returning the loan and setting the copy to damaged or under_repair, must also occur atomically. |
| `loan_policy_and_due_date` | application | library_policies.loan_period_days, ck_library_policies_loan_period, ck_borrowing_records_due_date | Application reads current policy, calculates due date on creation, and audits approved extensions. | The standard loan period is 14 calendar days from borrowing date. Due date must be automatically calculated and stored when a Borrowing Record is created. The loan period is configurable by the Librarian, and the Librarian may adjust a due date for an approved exceptional extension. |
| `overdue_is_derived` | application | borrowing_records.status, borrowing_records.due_date | Reports/views calculate overdue as status='active' and date('now') > due_date; no stored overdue attribute exists. | A Borrowing Record is overdue only when the current date is later than due date and the book has not been returned. Overdue status is automatically derived and cannot be manually assigned. |
| `active_loan_limit` | trigger | - | Loan trigger counts active records for the member and compares against the single current library-policy value. | A Member may have multiple active Borrowing Records but may borrow at most three Physical Copies at a time. Each active Physical Copy loan counts once. The limit is configurable by the Librarian; returned, lost, and voided records do not count; borrowing beyond the configured limit is prevented. |
| `borrowing_date_validation` | trigger | ck_borrowing_records_due_date, ck_borrowing_records_return_date, ck_borrowing_records_return_status | Schema enforces row-local date/status rules; trigger rejects future borrowing dates. | Borrowing date cannot be in the future. Due date must be on or after borrowing date. Return date cannot be earlier than borrowing date. Active and lost Borrowing Records require a null return date, while returned records require a non-null return date on or after borrowing date. These rules are validated on creation and update. |
| `voided_borrowing_record_rules` | schema | ck_borrowing_records_void_metadata, ck_borrowing_records_return_status | Voided records require complete void metadata and retain all original loan fields. | A voided Borrowing Record represents a transaction created entirely by mistake and is distinct from returned or lost loans. It retains member, copy, original borrowing date, original due date, any return date, and audit history. It requires a Librarian reason, voiding timestamp, and Librarian identity; it is never permanently deleted. |
| `void_exclusion_and_copy_release` | application | uq_borrowing_records_active_copy, borrowing_records.status, physical_copies.condition | Queries exclude voided status; transactional void workflow recalculates derived availability. | Voided Borrowing Records are excluded from active loans, current-loan lists, overdue reports, copy-availability calculations, Member active-loan limits, and normal borrowing-activity totals, but remain historically accessible and separately reportable. Voiding releases a copy for borrowing only when it is otherwise good and has no other active Borrowing Record. |
| `correction_and_status_history` | trigger | - | Controlled update triggers require corresponding immutable correction or status-change audit entries with reason where required. | A genuine Borrowing Record must not be voided merely to correct an error. Corrections must preserve original audit history, changed fields, old and new values, correction timestamp, Librarian identity, and reason. Legitimate status changes are distinct from corrections. Normal loan, return, and lost status changes preserve transaction history. |
| `previously_lost_book_return` | trigger | - | Transition trigger permits lost-to-returned only with audit history; recovery inserts do not alter borrowing records. | If a Member returns a previously lost book, its Borrowing Record may be changed to returned with the actual return date while retaining prior lost status and history in the audit trail. Independently finding a lost Physical Copy must not automatically change the original lost Borrowing Record to returned. |
| `inactive_member_rules` | trigger | fk_borrowing_records_members | Loan trigger rejects active-loan creation for inactive members; restrictive FK preserves history. | When a Member leaves, the account must be marked inactive rather than deleted. Inactive Members cannot borrow additional books. Historical Borrowing Records remain intact when an account is closed or anonymized. |
| `member_anonymization_policy` | application | ck_members_anonymized_contact_data, library_policies.anonymization_retention_years | Retention eligibility requires time, active-loan, obligation, and legal-retention assessment; schema ensures anonymized contact data are cleared. | Inactive Member personal information should by default be anonymized two years after account closure when there are no active loans, outstanding obligations, or legitimate legal or auditing requirements to retain identifiable information. The retention period is configurable by the Librarian. Name, email, and phone must be anonymized or deleted when no longer necessary, while Member ID remains permanently as a non-identifying reference. |
| `anonymization_audit_and_history_integrity` | trigger | fk_borrowing_records_members | Anonymization trigger requires a corresponding audit action; restrictive foreign key preserves loan history. | Anonymization must be approved or performed only by the Librarian and recorded in the append-only audit trail with Member ID, timestamp, Librarian identity, and reason. It must not delete Borrowing Records, break historical relationships, compromise integrity, or prevent statistical reporting. |
| `append_only_audit_trail` | trigger | pk_audit_entries | BEFORE UPDATE and BEFORE DELETE triggers abort changes to audit entries; application and triggers insert audit rows. | Audit entries are append-only and cannot be permanently edited or deleted through the application. The audit trail records creation and editing of Books, Physical Copies, and Members; borrowing and return transactions; loan status changes; copy condition changes and damage notes; Member deactivation and anonymization; corrections; and voiding. |
| `librarian_access_and_privacy` | application | - | SQLite has no users or row-level security; Windows account controls and the Librarian application restrict personal-data display, export, corrections, and anonymization. | The initial system has one authorized role, Librarian, authenticated through the Windows user account and file-system permissions rather than application login. Only the Librarian may view or export Member names, email addresses, and contact details; correct Borrowing Records; perform or approve anonymization; and access reports containing Member personal information. |
| `file_and_backup_protection` | application | - | Windows NTFS permissions, device encryption, and protected backups are operational controls outside SQLite schema. | The database file and backups must be protected against unauthorized access because they contain Member personal information. Concurrent editing of a shared database file from multiple devices is not supported unless the system is upgraded. |
| `single_librarian_access_scope` | application | - | Deployment restricts file access to one Librarian workstation; SQLite single-writer behavior supports this scope. | Initially, the database is accessed and edited only by the single Librarian on one primary computer. Simultaneous multi-user access, concurrent multi-device editing, and automated external imports are not required. Future multiple-user or remote access requires proper authentication and role-based permissions. |
| `required_operational_reports` | application | ix_books_title, ix_physical_copies_book_isbn, ix_borrowing_records_member_status, ix_borrowing_records_status_due_date | Application views/queries provide searchable operational reports and export. | The system provides searchable Book and copy availability access; quick access to Borrowing Records and due/return dates; Member current and historical borrowing views; overdue-loans, current-loans, available-copies, Member-history, voided-transactions, and borrowing-activity reports. Reports support sorting, filtering, CSV export, and Excel export; simple tables and searchable lists are sufficient and complex charts are not required. |
| `report_content_rules` | application | books, book_categories, categories, physical_copies, members, borrowing_records | Report joins calculate required report columns and only display optional contact values when non-null. | Overdue report includes title, copy ID, Member name, email, due date, and calculated days overdue. Current-loans report includes title, copy ID, Member name, borrowing date, and due date. Available-copies report includes title, ISBN, category, copy ID, and shelf location. Member-history report includes titles, borrowing dates, due dates, return dates, and statuses. Optional contact details appear only when available. |
| `borrowing_activity_reporting` | application | ix_borrowing_records_borrowing_date, ix_borrowing_records_return_date, ix_audit_entries_operation_time | Application combines loan records and audit status-change timestamps for selectable activity filtering and separate void reporting. | Borrowing-activity reporting provides summary counts of loans created, returned, marked lost, and voided during a selected period, plus detailed Borrowing Record rows containing record ID, title, copy ID, Member ID, Member name where available, borrowing date, due date, return date, and current status. The Librarian chooses a date range and filtering by borrowing date, return or status-change date, or both; borrowing date is the default. Voided transactions are separately shown and excluded from normal totals. |
| `retention_and_growth_expectations` | application | library_policies.anonymization_retention_years, fk_borrowing_records_members, fk_borrowing_records_physical_copies | No automatic deletion is implemented; policy-driven archival/anonymization is an application process. | Historical Borrowing Records are retained for reporting and auditing without automatic deletion. Retention is configurable by library policy, and older records may be eligible for archiving or anonymization where necessary. Initial total volume is expected to be fewer than 500 records, with planning estimates of about 20 new Book titles, 30 Physical Copies, 10 to 20 Members, and 100 to 150 Borrowing Records per year; these are not hard limits, and reasonable future growth must be supported without redesign. |
| `preferred_database_platform` | schema | pk_books | The physical design uses SQLite-compatible affinities, checks, foreign keys, and partial indexes. | SQLite is the preferred database platform. |
| `catalog_search_and_available_copy_count` | application | ix_books_title, pk_books, ix_authors_author_name, ix_categories_category_name, ix_book_authors_author_id, ix_book_categories_category_id, ix_physical_copies_book_isbn, ix_physical_copies_condition, uq_borrowing_records_active_copy | The catalog search query joins Books to Authors and Categories through the existing junction tables and aggregates good-condition Physical Copies that have no active Borrowing Record. Results are grouped by Book ISBN so multiple matching associations do not duplicate a book result. | Book catalog search must support filtering by title, ISBN, authors, and categories. Each search result must show the number of currently available Physical Copies for the Book edition. |

## Relational Schema Diagram

One box per table. `PK` primary key, `FK` foreign key, `UK` single-column unique key. Solid lines: the foreign key is part of the child's primary key; dashed lines: it is not. A circle on the parent side means the foreign key is nullable.

```mermaid
erDiagram
    books {
        TEXT isbn PK
        TEXT title
        TEXT publisher "nullable"
        INTEGER publication_year "nullable"
        TEXT edition
        TEXT language "nullable"
        TEXT description "nullable"
    }
    authors {
        TEXT author_id PK
        TEXT author_name
    }
    categories {
        TEXT category_id PK
        TEXT category_name
    }
    physical_copies {
        TEXT copy_id PK
        TEXT condition
        TEXT shelf_location
        TEXT book_isbn FK
    }
    members {
        TEXT member_id PK
        TEXT member_name "nullable"
        TEXT email UK "nullable"
        TEXT phone_number "nullable"
        TEXT account_status
        TEXT account_closed_date "nullable"
        TEXT anonymized_at "nullable"
    }
    borrowing_records {
        TEXT borrowing_record_id PK
        TEXT borrowing_date
        TEXT due_date
        TEXT return_date "nullable"
        TEXT status
        TEXT voided_at "nullable"
        TEXT voided_by_username "nullable"
        TEXT void_reason "nullable"
        TEXT member_id FK
        TEXT copy_id FK, UK
    }
    damage_incidents {
        TEXT damage_incident_id PK
        TEXT damage_description
        TEXT discovery_date
        TEXT librarian_username
        TEXT copy_id FK
        TEXT borrowing_record_id FK "nullable"
    }
    copy_recoveries {
        TEXT copy_recovery_id PK
        TEXT recovery_date
        TEXT condition_after_inspection
        TEXT copy_id FK
    }
    audit_entries {
        TEXT audit_entry_id PK
        TEXT affected_entity_type
        TEXT affected_record_id
        TEXT operation_type
        TEXT changed_fields "nullable"
        TEXT previous_values "nullable"
        TEXT new_values "nullable"
        TEXT occurred_at
        TEXT reason "nullable"
        TEXT actor_username
        TEXT actor_role
    }
    library_policies {
        TEXT policy_id PK
        INTEGER loan_period_days
        INTEGER maximum_active_loans
        INTEGER anonymization_retention_years
    }
    book_authors {
        TEXT book_isbn PK, FK
        TEXT author_id PK, FK
    }
    book_categories {
        TEXT book_isbn PK, FK
        TEXT category_id PK, FK
    }
    books ||..o{ physical_copies : "fk_physical_copies_books"
    members ||..o{ borrowing_records : "fk_borrowing_records_members"
    physical_copies ||..o| borrowing_records : "fk_borrowing_records_physical_copies"
    physical_copies ||..o{ damage_incidents : "fk_damage_incidents_physical_copies"
    borrowing_records |o..o{ damage_incidents : "fk_damage_incidents_borrowing_records"
    physical_copies ||..o{ copy_recoveries : "fk_copy_recoveries_physical_copies"
    books ||--o{ book_authors : "fk_book_authors_books"
    authors ||--o{ book_authors : "fk_book_authors_authors"
    books ||--o{ book_categories : "fk_book_categories_books"
    categories ||--o{ book_categories : "fk_book_categories_categories"
```
