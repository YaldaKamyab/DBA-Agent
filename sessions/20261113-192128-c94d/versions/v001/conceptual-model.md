# Conceptual Model - Small Library Management System

Target DBMS: **SQLite** (the conceptual model is DBMS-independent). This document is generated from the canonical design (`design.json`).

## Entities

### Book (`book`, strong entity)

A catalog entry for one specific book edition identified by its ISBN.

**Key attributes:** isbn (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `isbn` | string | yes | yes | ISBN identifying the specific book edition. |
| `title` | string | yes | no | Title of the book edition. |
| `publisher` | string | no | no | Publisher, when available. |
| `publication_year` | integer | no | no | Year of publication, when available. |
| `edition` | string | yes | no | Edition information for the ISBN-specific book edition. |
| `language` | string | no | no | Language of the book, when available. |
| `description` | text | no | no | Optional catalog description. |

### Author (`author`, strong entity)

A person or other named author associated with one or more books.

**Key attributes:** author_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `author_id` | uuid | yes | yes | Stable identifier for the author. |
| `author_name` | string | yes | no | Recorded name of the author. |

### Category (`category`, strong entity)

A catalog category that may classify multiple books.

**Key attributes:** category_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `category_id` | uuid | yes | yes | Stable identifier for the category. |
| `category_name` | string | yes | no | Name of the category. |

### Physical Copy (`physical_copy`, strong entity)

An individual physical copy of a specific book edition held by the library.

**Key attributes:** copy_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `copy_id` | string | yes | yes | Unique physical-copy identity or barcode. |
| `condition` | enum | yes | no | Current physical condition and collection status of the copy. Allowed values: good, damaged, under_repair, lost, withdrawn. |
| `shelf_location` | string | yes | no | Current shelf location of the physical copy. |
| `availability_status` | enum | yes | no | Derived borrowing availability of the physical copy. Derived: Available only when the copy condition is good and the copy has no active Borrowing Record; otherwise unavailable. Allowed values: available, unavailable. |

### Member (`member`, strong entity)

A library member who may borrow physical copies and whose historical borrowing records are retained.

**Key attributes:** member_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `member_id` | uuid | yes | yes | Automatically generated permanent non-identifying member identifier. |
| `member_name` | string | no | no | Member name, absent or replaced after anonymization according to retention policy. |
| `email` | string | no | yes | Optional member email address, unique when present for non-anonymized members. |
| `phone_number` | string | no | no | Optional member phone number. |
| `account_status` | enum | yes | no | Whether the member account is active or closed/inactive. Allowed values: active, inactive. |
| `account_closed_date` | date | no | no | Date on which the member account was made inactive. |
| `anonymized_at` | datetime | no | no | Timestamp at which member personal information was anonymized. |

### Borrowing Record (`borrowing_record`, strong entity)

A retained record of one loaned physical copy to one member.

**Key attributes:** borrowing_record_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `borrowing_record_id` | uuid | yes | yes | Unique identifier for the borrowing record. |
| `borrowing_date` | date | yes | no | Date on which the physical copy was borrowed. |
| `due_date` | date | yes | no | Stored due date, calculated from the loan policy when created unless exceptionally adjusted. |
| `return_date` | date | no | no | Actual date the physical copy was returned. |
| `status` | enum | yes | no | Current borrowing-record status. Allowed values: active, returned, lost, voided. |
| `overdue_status` | boolean | yes | no | Derived overdue status that cannot be manually assigned. Derived: True when status is active and the current date is later than due_date; otherwise false. |
| `days_overdue` | integer | yes | no | Derived number of days overdue for reporting. Derived: For an overdue active borrowing record, the number of calendar days between the current date and due_date; otherwise zero or not applicable. |
| `voided_at` | datetime | no | no | Timestamp at which the borrowing record was voided. |
| `voided_by_username` | string | no | no | Windows account username of the Librarian who voided the record. |
| `void_reason` | text | no | no | Required reason when a borrowing record is voided. |

### Damage Incident (`damage_incident`, strong entity)

A recorded damage incident or required damage note for a physical copy.

**Key attributes:** damage_incident_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `damage_incident_id` | uuid | yes | yes | Unique identifier for the damage incident. |
| `damage_description` | text | yes | no | Description of the damage. |
| `discovery_date` | date | yes | no | Date on which the damage was discovered. |
| `librarian_username` | string | yes | no | Windows account username of the Librarian recording or confirming the damage. |

### Copy Recovery (`copy_recovery`, strong entity)

A record that a previously lost physical copy was found and inspected.

**Key attributes:** copy_recovery_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `copy_recovery_id` | uuid | yes | yes | Unique identifier for the recovery record. |
| `recovery_date` | date | yes | no | Date on which the lost copy was found. |
| `condition_after_inspection` | enum | yes | no | Condition determined after Librarian inspection of the recovered copy. Allowed values: good, damaged, under_repair. |

### Audit Entry (`audit_entry`, strong entity)

An immutable append-only audit-trail entry for a relevant record operation or sensitive action.

**Key attributes:** audit_entry_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `audit_entry_id` | uuid | yes | yes | Unique identifier for the audit entry. |
| `affected_entity_type` | string | yes | no | Type of record affected by the audited operation. |
| `affected_record_id` | string | yes | no | Identifier of the affected record. |
| `operation_type` | enum | yes | no | Type of audited operation. Allowed values: create, edit, correction, loan, return, status_change, condition_change, deactivation, anonymization, void. |
| `changed_fields` | json | no | no | Fields changed by the operation. |
| `previous_values` | json | no | no | Previous values where applicable. |
| `new_values` | json | no | no | New values where applicable. |
| `occurred_at` | datetime | yes | no | Timestamp of the audited operation. |
| `reason` | text | no | no | Reason for a correction, voiding, anonymization, or other sensitive action. |
| `actor_username` | string | yes | no | Current Windows account username of the actor. |
| `actor_role` | enum | yes | no | Role of the actor, which is Librarian in the initial system. Allowed values: Librarian. |

### Library Policy (`library_policy`, strong entity)

Configurable library policy values used for loans and member-data retention.

**Key attributes:** policy_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `policy_id` | uuid | yes | yes | Identifier for the library policy configuration. |
| `loan_period_days` | integer | yes | no | Standard number of calendar days in a loan period. |
| `maximum_active_loans` | integer | yes | no | Maximum number of active physical-copy loans allowed for one member. |
| `anonymization_retention_years` | integer | yes | no | Number of years after account closure before inactive-member personal information should normally be anonymized. |

## Relationships and Cardinalities

Cardinality reads across: the entry for an entity says how many of **that** entity relate to one instance of the other entity. Minimum 0 means optional participation, 1 means mandatory.

### has copy (`book_physical_copy`): Book - Physical Copy

A book edition may have multiple physical copies, and every physical copy represents exactly one book edition.

- **Type:** one-to-many
- **Book** as *book_edition*: exactly one (min 1, max 1)
- **Physical Copy** as *physical_copy*: zero or more (min 0, max N)
- Each Book is associated with zero or more Physical Copy (as physical_copy).
- Each Physical Copy is associated with exactly one Book (as book_edition).

### is authored by (`book_author`): Book - Author

A book may be associated with multiple authors, and an author may be associated with multiple books.

- **Type:** many-to-many
- **Book** as *book*: zero or more (min 0, max N)
- **Author** as *author*: zero or more (min 0, max N)
- Each Book is associated with zero or more Author (as author).
- Each Author is associated with zero or more Book (as book).

### is classified as (`book_category`): Book - Category

A book may have multiple categories, and a category may classify multiple books.

- **Type:** many-to-many
- **Book** as *book*: zero or more (min 0, max N)
- **Category** as *category*: zero or more (min 0, max N)
- Each Book is associated with zero or more Category (as category).
- Each Category is associated with zero or more Book (as book).

### has borrowing record (`member_borrowing_record`): Member - Borrowing Record

Each Borrowing Record belongs to exactly one Member, while a Member may have multiple historical Borrowing Records.

- **Type:** one-to-many
- **Member** as *borrower*: exactly one (min 1, max 1)
- **Borrowing Record** as *member_borrowing_record*: zero or more (min 0, max N)
- Each Member is associated with zero or more Borrowing Record (as member_borrowing_record).
- Each Borrowing Record is associated with exactly one Member (as borrower).

### is loaned through (`physical_copy_borrowing_record`): Physical Copy - Borrowing Record

Each Borrowing Record concerns exactly one Physical Copy, and a Physical Copy may appear in multiple historical Borrowing Records.

- **Type:** one-to-many
- **Physical Copy** as *loaned_copy*: exactly one (min 1, max 1)
- **Borrowing Record** as *copy_borrowing_record*: zero or more (min 0, max N)
- Each Physical Copy is associated with zero or more Borrowing Record (as copy_borrowing_record).
- Each Borrowing Record is associated with exactly one Physical Copy (as loaned_copy).

### has damage incident (`physical_copy_damage_incident`): Physical Copy - Damage Incident

Each Damage Incident concerns exactly one Physical Copy, and a Physical Copy may have multiple damage incidents over time.

- **Type:** one-to-many
- **Physical Copy** as *damaged_copy*: exactly one (min 1, max 1)
- **Damage Incident** as *damage_incident*: zero or more (min 0, max N)
- Each Physical Copy is associated with zero or more Damage Incident (as damage_incident).
- Each Damage Incident is associated with exactly one Physical Copy (as damaged_copy).

### may have reported damage (`borrowing_record_damage_incident`): Borrowing Record - Damage Incident

A Damage Incident may be reported in the context of one Borrowing Record, including while that loan remains active.

- **Type:** one-to-many
- **Borrowing Record** as *related_loan*: zero or one (min 0, max 1)
- **Damage Incident** as *loan_damage_incident*: zero or more (min 0, max N)
- Each Borrowing Record is associated with zero or more Damage Incident (as loan_damage_incident).
- Each Damage Incident is associated with zero or one Borrowing Record (as related_loan).

### is recovered through (`physical_copy_copy_recovery`): Physical Copy - Copy Recovery

Each Copy Recovery concerns exactly one previously lost Physical Copy, and a Physical Copy may have recovery history.

- **Type:** one-to-many
- **Physical Copy** as *recovered_copy*: exactly one (min 1, max 1)
- **Copy Recovery** as *recovery_event*: zero or more (min 0, max N)
- Each Physical Copy is associated with zero or more Copy Recovery (as recovery_event).
- Each Copy Recovery is associated with exactly one Physical Copy (as recovered_copy).

## ER Diagram

Crow's-foot notation. Many-to-many relationships are drawn directly; their junction tables belong to the logical schema. Dashed lines are non-identifying relationships, solid lines identifying ones. `PK` marks the primary identifier, `UK` an alternative identifier.

```mermaid
erDiagram
    book {
        string isbn PK
        string title
        string publisher "optional"
        integer publication_year "optional"
        string edition
        string language "optional"
        text description "optional"
    }
    author {
        uuid author_id PK
        string author_name
    }
    category {
        uuid category_id PK
        string category_name
    }
    physical_copy {
        string copy_id PK
        enum condition
        string shelf_location
        enum availability_status "derived"
    }
    member {
        uuid member_id PK
        string member_name "optional"
        string email "optional"
        string phone_number "optional"
        enum account_status
        date account_closed_date "optional"
        datetime anonymized_at "optional"
    }
    borrowing_record {
        uuid borrowing_record_id PK
        date borrowing_date
        date due_date
        date return_date "optional"
        enum status
        boolean overdue_status "derived"
        integer days_overdue "derived"
        datetime voided_at "optional"
        string voided_by_username "optional"
        text void_reason "optional"
    }
    damage_incident {
        uuid damage_incident_id PK
        text damage_description
        date discovery_date
        string librarian_username
    }
    copy_recovery {
        uuid copy_recovery_id PK
        date recovery_date
        enum condition_after_inspection
    }
    audit_entry {
        uuid audit_entry_id PK
        string affected_entity_type
        string affected_record_id
        enum operation_type
        json changed_fields "optional"
        json previous_values "optional"
        json new_values "optional"
        datetime occurred_at
        text reason "optional"
        string actor_username
        enum actor_role
    }
    library_policy {
        uuid policy_id PK
        integer loan_period_days
        integer maximum_active_loans
        integer anonymization_retention_years
    }
    book ||..o{ physical_copy : "has copy (book_edition / physical_copy)"
    book }o..o{ author : "is authored by (book / author)"
    book }o..o{ category : "is classified as (book / category)"
    member ||..o{ borrowing_record : "has borrowing record (borrower / member_borrowing_record)"
    physical_copy ||..o{ borrowing_record : "is loaned through (loaned_copy / copy_borrowing_record)"
    physical_copy ||..o{ damage_incident : "has damage incident (damaged_copy / damage_incident)"
    borrowing_record |o..o{ damage_incident : "may have reported damage (related_loan / loan_damage_incident)"
    physical_copy ||..o{ copy_recovery : "is recovered through (recovered_copy / recovery_event)"
```

## Business Rules

- **isbn_identifies_edition** (stated by the client): ISBN uniquely identifies a specific Book edition; different editions of the same title may have different ISBNs.
- **book_information_availability** (stated by the client): ISBN and title are required. Author and category information must be recorded whenever available. Publisher, publication year, language, and description may be absent when unavailable.
- **copy_identity_and_condition** (stated by the client): Each Physical Copy must have a unique copy ID or barcode, a condition, and a shelf location. Multiple Physical Copies of the same Book ISBN are allowed.
- **member_identity_and_email_uniqueness** (stated by the client): Each Member has a unique automatically generated Member ID. Email is optional, but an email address must be unique when present in accordance with the eventual anonymization policy.
- **validate_new_catalog_and_member_identifiers** (stated by the client): ISBN, Physical Copy identity, Member ID, and applicable Member email uniqueness constraints must be validated when new Books, Physical Copies, or Members are added.
- **one_borrowing_record_per_loaned_copy** (stated by the client): Every Physical Copy borrowed by a Member requires a separate Borrowing Record, including when multiple copies are borrowed at the same time. A separate borrowing transaction grouping entity is not required.
- **one_active_loan_per_copy** (stated by the client): A Physical Copy may appear in multiple historical Borrowing Records but must not have more than one active Borrowing Record at the same time.
- **availability_is_derived** (stated by the client): Physical Copy availability must be derived from copy condition and active Borrowing Records and must not be stored as a separately editable value.
- **copy_loan_eligibility** (stated by the client): A Physical Copy in good condition is available only when it has no active Borrowing Record. Copies that are damaged, under_repair, lost, or withdrawn are unavailable for new loans. The Librarian may create an active Borrowing Record only for an available Physical Copy.
- **repair_recovery_and_withdrawal_rules** (stated by the client): A repaired copy must be inspected by the Librarian and changed to good before becoming available. A lost copy may be restored only after being found, inspected, and confirmed usable. A recovered copy confirmed good may become available only when it has no active loan; one found damaged must become damaged or under_repair and remain unavailable. A withdrawn copy is permanently removed from the collection and must never be available.
- **damage_incident_and_note_required** (stated by the client): A damage note is required whenever a Physical Copy is marked damaged or under_repair. It must include damage description, discovery date, and Librarian identity. Damage may be reported during an active loan without making the copy available; formal condition update occurs when confirmed by the Librarian, normally upon return or inspection.
- **atomic_loan_return_lost_and_damaged_return** (stated by the client): Loan and return processing must each be atomic: the Borrowing Record must be successfully created before a copy becomes unavailable, and successfully updated before a copy becomes available; failures roll back the entire operation. Marking a loan and copy lost, and processing a damaged return by returning the loan and setting the copy to damaged or under_repair, must also occur atomically.
- **loan_policy_and_due_date** (stated by the client): The standard loan period is 14 calendar days from borrowing date. Due date must be automatically calculated and stored when a Borrowing Record is created. The loan period is configurable by the Librarian, and the Librarian may adjust a due date for an approved exceptional extension.
- **overdue_is_derived** (stated by the client): A Borrowing Record is overdue only when the current date is later than due date and the book has not been returned. Overdue status is automatically derived and cannot be manually assigned.
- **active_loan_limit** (stated by the client): A Member may have multiple active Borrowing Records but may borrow at most three Physical Copies at a time. Each active Physical Copy loan counts once. The limit is configurable by the Librarian; returned, lost, and voided records do not count; borrowing beyond the configured limit is prevented.
- **borrowing_date_validation** (stated by the client): Borrowing date cannot be in the future. Due date must be on or after borrowing date. Return date cannot be earlier than borrowing date. Active and lost Borrowing Records require a null return date, while returned records require a non-null return date on or after borrowing date. These rules are validated on creation and update.
- **voided_borrowing_record_rules** (stated by the client): A voided Borrowing Record represents a transaction created entirely by mistake and is distinct from returned or lost loans. It retains member, copy, original borrowing date, original due date, any return date, and audit history. It requires a Librarian reason, voiding timestamp, and Librarian identity; it is never permanently deleted.
- **void_exclusion_and_copy_release** (stated by the client): Voided Borrowing Records are excluded from active loans, current-loan lists, overdue reports, copy-availability calculations, Member active-loan limits, and normal borrowing-activity totals, but remain historically accessible and separately reportable. Voiding releases a copy for borrowing only when it is otherwise good and has no other active Borrowing Record.
- **correction_and_status_history** (stated by the client): A genuine Borrowing Record must not be voided merely to correct an error. Corrections must preserve original audit history, changed fields, old and new values, correction timestamp, Librarian identity, and reason. Legitimate status changes are distinct from corrections. Normal loan, return, and lost status changes preserve transaction history.
- **previously_lost_book_return** (stated by the client): If a Member returns a previously lost book, its Borrowing Record may be changed to returned with the actual return date while retaining prior lost status and history in the audit trail. Independently finding a lost Physical Copy must not automatically change the original lost Borrowing Record to returned.
- **inactive_member_rules** (stated by the client): When a Member leaves, the account must be marked inactive rather than deleted. Inactive Members cannot borrow additional books. Historical Borrowing Records remain intact when an account is closed or anonymized.
- **member_anonymization_policy** (stated by the client): Inactive Member personal information should by default be anonymized two years after account closure when there are no active loans, outstanding obligations, or legitimate legal or auditing requirements to retain identifiable information. The retention period is configurable by the Librarian. Name, email, and phone must be anonymized or deleted when no longer necessary, while Member ID remains permanently as a non-identifying reference.
- **anonymization_audit_and_history_integrity** (stated by the client): Anonymization must be approved or performed only by the Librarian and recorded in the append-only audit trail with Member ID, timestamp, Librarian identity, and reason. It must not delete Borrowing Records, break historical relationships, compromise integrity, or prevent statistical reporting.
- **append_only_audit_trail** (stated by the client): Audit entries are append-only and cannot be permanently edited or deleted through the application. The audit trail records creation and editing of Books, Physical Copies, and Members; borrowing and return transactions; loan status changes; copy condition changes and damage notes; Member deactivation and anonymization; corrections; and voiding.
- **librarian_access_and_privacy** (stated by the client): The initial system has one authorized role, Librarian, authenticated through the Windows user account and file-system permissions rather than application login. Only the Librarian may view or export Member names, email addresses, and contact details; correct Borrowing Records; perform or approve anonymization; and access reports containing Member personal information.
- **file_and_backup_protection** (stated by the client): The database file and backups must be protected against unauthorized access because they contain Member personal information. Concurrent editing of a shared database file from multiple devices is not supported unless the system is upgraded.
- **single_librarian_access_scope** (stated by the client): Initially, the database is accessed and edited only by the single Librarian on one primary computer. Simultaneous multi-user access, concurrent multi-device editing, and automated external imports are not required. Future multiple-user or remote access requires proper authentication and role-based permissions.
- **required_operational_reports** (stated by the client): The system provides searchable Book and copy availability access; quick access to Borrowing Records and due/return dates; Member current and historical borrowing views; overdue-loans, current-loans, available-copies, Member-history, voided-transactions, and borrowing-activity reports. Reports support sorting, filtering, CSV export, and Excel export; simple tables and searchable lists are sufficient and complex charts are not required.
- **report_content_rules** (stated by the client): Overdue report includes title, copy ID, Member name, email, due date, and calculated days overdue. Current-loans report includes title, copy ID, Member name, borrowing date, and due date. Available-copies report includes title, ISBN, category, copy ID, and shelf location. Member-history report includes titles, borrowing dates, due dates, return dates, and statuses. Optional contact details appear only when available.
- **borrowing_activity_reporting** (stated by the client): Borrowing-activity reporting provides summary counts of loans created, returned, marked lost, and voided during a selected period, plus detailed Borrowing Record rows containing record ID, title, copy ID, Member ID, Member name where available, borrowing date, due date, return date, and current status. The Librarian chooses a date range and filtering by borrowing date, return or status-change date, or both; borrowing date is the default. Voided transactions are separately shown and excluded from normal totals.
- **retention_and_growth_expectations** (stated by the client): Historical Borrowing Records are retained for reporting and auditing without automatic deletion. Retention is configurable by library policy, and older records may be eligible for archiving or anonymization where necessary. Initial total volume is expected to be fewer than 500 records, with planning estimates of about 20 new Book titles, 30 Physical Copies, 10 to 20 Members, and 100 to 150 Borrowing Records per year; these are not hard limits, and reasonable future growth must be supported without redesign.
- **preferred_database_platform** (stated by the client): SQLite is the preferred database platform.
- **catalog_search_and_available_copy_count** (stated by the client): Book catalog search must support filtering by title, ISBN, authors, and categories. Each search result must show the number of currently available Physical Copies for the Book edition.

## Assumptions

- **A1:** A single Library Policy configuration is maintained for the library and contains the currently applicable loan period, active-loan limit, and anonymization retention period. _Rationale: The requirements state that these values are configurable by the Librarian but do not define policy versioning or multiple policy scopes._ (related to: library_policy, borrowing_record, member)
- **A2:** Author and Category use generated stable identifiers because no natural unique author or category code was specified. _Rationale: Names alone may not uniquely identify authors or categories._ (related to: author, category)
- **A3:** Damage incidents and copy recoveries are retained as independent historical records because the requirements require records or information for damage and recovery history. _Rationale: This preserves multiple incidents and recovery events without using multi-valued attributes._ (related to: damage_incident, copy_recovery, physical_copy)
- **A1_b:** One current Library Policy row is maintained by the Librarian; policy version history is not modeled. _Rationale: The conceptual model specifies configurable values but no policy effective dates or versioning._
- **A2_b:** All conceptual UUID identifiers are generated by the trusted application and stored as canonical TEXT values. _Rationale: SQLite has no native UUID type._
- **A3_b:** Dates use YYYY-MM-DD TEXT and timestamps use UTC ISO-8601 TEXT in YYYY-MM-DDTHH:MM:SSZ form. _Rationale: Consistent lexicographic ordering supports SQLite comparison and date-range reporting._
- **A4:** Anonymization sets member_name, email, and phone_number to NULL, permitting a former email address to be reused. _Rationale: This resolves the open anonymization questions while preserving permanent member IDs and nullable-email uniqueness._
- **A5:** The partial unique index uq_borrowing_records_active_copy is created with WHERE status = 'active'. _Rationale: The JSON index shape has no predicate property, but the SQLite implementation requires this predicate._
- **A6:** The application enables and verifies PRAGMA foreign_keys = ON for every database connection. _Rationale: SQLite foreign keys are otherwise not enforced._
- **A7:** Catalog search calculates an available-copy count per Book ISBN at query time by counting Physical Copies in good condition that have no Borrowing Record with status active. _Rationale: Availability is already defined as a derived value and must not be stored as an editable column._ (related to: book, physical_copy, borrowing_record)

## Remaining Ambiguities

- **Q1:** When an inactive Member is anonymized, must member name, email, and phone number be set to null, replaced with generated non-identifying values, or replaced with a shared label such as "Anonymized Member"? _Impact: Determines the permitted values of anonymized Member attributes and how anonymized Members are displayed in history._
- **Q2:** May a former Member email address be reused by a new Member after the former Member has been anonymized, while retaining uniqueness for non-anonymized Member email addresses? _Impact: Determines the lifecycle of email uniqueness and the treatment of former email values after anonymization._
- **Q3:** Beyond retaining immutable Member IDs, how should anonymized Members appear in historical reports? _Impact: Determines report display behavior for historical loans and whether a non-identifying display label is required._
- Unresolved from the interview: When an inactive member is anonymized, must name, email, and phone be set to NULL, replaced by a non-identifying generated value, or replaced by a shared label such as "Anonymized Member"? In particular, may the former email address be reused by a newly registered member after anonymization, while preserving the requirement that non-anonymized member emails are unique?
- Unresolved from the interview: The exact anonymized replacement values for an inactive Member's name, email address, and phone number are unspecified, including whether these values must be NULL, generated non-identifying values, or shared labels.
- Unresolved from the interview: It is unresolved whether a former Member email address may be reused by a newly registered Member after the former Member has been anonymized while preserving uniqueness for non-anonymized Member email addresses.
- Unresolved from the interview: It is unresolved how anonymized Members should be displayed in historical reports beyond retaining their immutable Member IDs.
