# Normalization Analysis - Small Library Management System

Functional dependencies (FDs) come from the design step; keys come from the declared PRIMARY KEY / UNIQUE constraints. For each table the attribute closure of every determinant was computed to find candidate keys and to test 2NF, 3NF and BCNF. See *Limitations* at the end.

## Summary

| Table | Candidate keys | Highest normal form | Status |
|---|---|---|---|
| `books` | (isbn) | BCNF | OK |
| `authors` | (author_id) | BCNF | OK |
| `categories` | (category_id) | BCNF | OK |
| `physical_copies` | (copy_id) | BCNF | OK |
| `members` | (member_id); (email) | BCNF | OK |
| `borrowing_records` | (borrowing_record_id); (copy_id) | BCNF | OK |
| `damage_incidents` | (damage_incident_id) | BCNF | OK |
| `copy_recoveries` | (copy_recovery_id) | BCNF | OK |
| `audit_entries` | (audit_entry_id) | BCNF | OK |
| `library_policies` | (policy_id) | BCNF | OK |
| `book_authors` | (book_isbn, author_id) | BCNF | OK |
| `book_categories` | (book_isbn, category_id) | BCNF | OK |

## Per-Table Analysis

### `books`

**Columns:** `isbn`, `title`, `publisher`, `publication_year`, `edition`, `language`, `description`

**Declared functional dependencies:**

- `isbn` -> `description`, `edition`, `language`, `publication_year`, `publisher`, `title`

**Candidate keys:** (isbn)
**Prime attributes:** `isbn`
**Non-prime attributes:** `title`, `publisher`, `publication_year`, `edition`, `language`, `description`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `authors`

**Columns:** `author_id`, `author_name`

**Declared functional dependencies:**

- `author_id` -> `author_name`

**Candidate keys:** (author_id)
**Prime attributes:** `author_id`
**Non-prime attributes:** `author_name`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `categories`

**Columns:** `category_id`, `category_name`

**Declared functional dependencies:**

- `category_id` -> `category_name`

**Candidate keys:** (category_id)
**Prime attributes:** `category_id`
**Non-prime attributes:** `category_name`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `physical_copies`

**Columns:** `copy_id`, `condition`, `shelf_location`, `book_isbn`

**Declared functional dependencies:**

- `copy_id` -> `book_isbn`, `condition`, `shelf_location`

**Candidate keys:** (copy_id)
**Prime attributes:** `copy_id`
**Non-prime attributes:** `condition`, `shelf_location`, `book_isbn`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `members`

**Columns:** `member_id`, `member_name`, `email`, `phone_number`, `account_status`, `account_closed_date`, `anonymized_at`

**Declared functional dependencies:**

- `member_id` -> `account_closed_date`, `account_status`, `anonymized_at`, `email`, `member_name`, `phone_number`
- `email` -> `member_id`

**Candidate keys:** (member_id); (email)
**Prime attributes:** `member_id`, `email`
**Non-prime attributes:** `member_name`, `phone_number`, `account_status`, `account_closed_date`, `anonymized_at`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

- Note: UNIQUE (email) contains nullable columns; SQL treats NULLs as distinct, so it is treated as a key only for non-NULL values.
**Conclusion:** highest normal form detected: **BCNF** (OK).

### `borrowing_records`

**Columns:** `borrowing_record_id`, `borrowing_date`, `due_date`, `return_date`, `status`, `voided_at`, `voided_by_username`, `void_reason`, `member_id`, `copy_id`

**Declared functional dependencies:**

- `borrowing_record_id` -> `borrowing_date`, `copy_id`, `due_date`, `member_id`, `return_date`, `status`, `void_reason`, `voided_at`, `voided_by_username`

**Candidate keys:** (borrowing_record_id); (copy_id)
**Prime attributes:** `borrowing_record_id`, `copy_id`
**Non-prime attributes:** `borrowing_date`, `due_date`, `return_date`, `status`, `voided_at`, `voided_by_username`, `void_reason`, `member_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `damage_incidents`

**Columns:** `damage_incident_id`, `damage_description`, `discovery_date`, `librarian_username`, `copy_id`, `borrowing_record_id`

**Declared functional dependencies:**

- `damage_incident_id` -> `borrowing_record_id`, `copy_id`, `damage_description`, `discovery_date`, `librarian_username`

**Candidate keys:** (damage_incident_id)
**Prime attributes:** `damage_incident_id`
**Non-prime attributes:** `damage_description`, `discovery_date`, `librarian_username`, `copy_id`, `borrowing_record_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `copy_recoveries`

**Columns:** `copy_recovery_id`, `recovery_date`, `condition_after_inspection`, `copy_id`

**Declared functional dependencies:**

- `copy_recovery_id` -> `condition_after_inspection`, `copy_id`, `recovery_date`

**Candidate keys:** (copy_recovery_id)
**Prime attributes:** `copy_recovery_id`
**Non-prime attributes:** `recovery_date`, `condition_after_inspection`, `copy_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `audit_entries`

**Columns:** `audit_entry_id`, `affected_entity_type`, `affected_record_id`, `operation_type`, `changed_fields`, `previous_values`, `new_values`, `occurred_at`, `reason`, `actor_username`, `actor_role`

**Declared functional dependencies:**

- `audit_entry_id` -> `actor_role`, `actor_username`, `affected_entity_type`, `affected_record_id`, `changed_fields`, `new_values`, `occurred_at`, `operation_type`, `previous_values`, `reason`

**Candidate keys:** (audit_entry_id)
**Prime attributes:** `audit_entry_id`
**Non-prime attributes:** `affected_entity_type`, `affected_record_id`, `operation_type`, `changed_fields`, `previous_values`, `new_values`, `occurred_at`, `reason`, `actor_username`, `actor_role`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `library_policies`

**Columns:** `policy_id`, `loan_period_days`, `maximum_active_loans`, `anonymization_retention_years`

**Declared functional dependencies:**

- `policy_id` -> `anonymization_retention_years`, `loan_period_days`, `maximum_active_loans`

**Candidate keys:** (policy_id)
**Prime attributes:** `policy_id`
**Non-prime attributes:** `loan_period_days`, `maximum_active_loans`, `anonymization_retention_years`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `book_authors`

**Columns:** `book_isbn`, `author_id`

**Declared functional dependencies:**

- _none_

**Candidate keys:** (book_isbn, author_id)
**Prime attributes:** `book_isbn`, `author_id`
**Non-prime attributes:** none

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `book_categories`

**Columns:** `book_isbn`, `category_id`

**Declared functional dependencies:**

- _none_

**Candidate keys:** (book_isbn, category_id)
**Prime attributes:** `book_isbn`, `category_id`
**Non-prime attributes:** none

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

## Deliberate Denormalizations

_None. The schema is not deliberately denormalized._

## Warnings

_None._

## Limitations

- The analysis is only as complete as the functional dependencies listed in `design.json`. A dependency that was not declared cannot be detected, so "no violation" means "no violation among the declared dependencies" and is not a proof that the schema is fully normalized.
- Keys are taken from the declared PRIMARY KEY / UNIQUE constraints and unique indexes. A key that exists in the business but is not declared is unknown to the analysis.
- First normal form (atomic values) cannot be verified from a schema; only column types that usually hold multiple values (JSON, ARRAY, XML ...) are flagged.
- Functional dependencies are assumptions about the data written by the design step; they should be reviewed by a person.
