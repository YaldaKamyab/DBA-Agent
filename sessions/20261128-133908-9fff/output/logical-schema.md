# Logical Schema - PawCare Clinic Network

Target DBMS: **PostgreSQL**. Data types, constraints and indexes below are the ones `schema.sql` will use. This document is generated from the canonical design (`design.json`).

## Tables

### `branch`

Implements entity `branch`. Physical PawCare clinic; status controls whether appointments can be scheduled.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `branch_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `name` | `VARCHAR(255)` | NOT NULL | - | UNIQUE | Name |
| `address` | `TEXT` | NOT NULL | - | - | Address |
| `phone` | `VARCHAR(255)` | NOT NULL | - | - | Phone |
| `timezone` | `VARCHAR(255)` | NOT NULL | - | - | Timezone |
| `status` | `VARCHAR(40)` | NOT NULL | - | - | Status |

**Primary key:** `pk_branch` (`branch_id`)

**Foreign keys**

_None._

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_branch_name` | `name` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_branch_status` | `status IN ('setup', 'active', 'inactive')` | Only valid status values |

**Indexes**

_None._

### `branch_hours`

Implements entity `branch_hours`. Effective-dated weekday opening intervals (allowing split and overnight shifts).

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `branch_hours_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `weekday` | `BIGINT` | NOT NULL | - | - | Weekday |
| `opens_at` | `TIME` | NOT NULL | - | - | Opens at |
| `closes_at` | `TIME` | NOT NULL | - | - | Closes at |
| `closes_next_day` | `BOOLEAN` | NOT NULL | - | - | Closes next day |
| `effective_from` | `DATE` | NOT NULL | - | - | Effective from |
| `effective_to` | `DATE` | NULL | - | - | Effective to |
| `branch_id` | `BIGINT` | NOT NULL | - | FK | Branch id |

**Primary key:** `pk_branch_hours` (`branch_hours_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_branch_hours_branch_id` | `branch_id` | `branch` (`branch_id`) | RESTRICT | NO ACTION | branch_hours_branch_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_branch_hours_weekday` | `weekday BETWEEN 0 AND 6` | weekday BETWEEN 0 AND 6 |
| `ck_branch_hours_dates` | `effective_to IS NULL OR effective_to >= effective_from` | effective_to IS NULL OR effective_to >= effective_from |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_branch_hours_branch_id` | `branch_id` | no | Lookup, joins and reporting |

### `branch_closure`

Implements entity `branch_closure`. Holiday or special closure affecting an individual branch.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `branch_closure_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `start_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Start at |
| `end_at` | `TIMESTAMPTZ` | NOT NULL | - | - | End at |
| `reason` | `TEXT` | NOT NULL | - | - | Reason |
| `branch_id` | `BIGINT` | NOT NULL | - | FK | Branch id |

**Primary key:** `pk_branch_closure` (`branch_closure_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_branch_closure_branch_id` | `branch_id` | `branch` (`branch_id`) | RESTRICT | NO ACTION | branch_closure_branch_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_branch_closure_date_range` | `end_at > start_at` | end_at > start_at |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_branch_closure_branch_id` | `branch_id` | no | Lookup, joins and reporting |

### `staff`

Implements entity `staff`. Employed person retained historically including confidential salary and employment dates.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `staff_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `full_name` | `VARCHAR(255)` | NOT NULL | - | - | Full name |
| `national_id` | `VARCHAR(255)` | NOT NULL | - | UNIQUE | National id |
| `phone` | `VARCHAR(255)` | NOT NULL | - | - | Phone |
| `email` | `VARCHAR(255)` | NULL | - | - | Email |
| `hire_date` | `DATE` | NOT NULL | - | - | Hire date |
| `employment_end` | `DATE` | NULL | - | - | Employment end |
| `salary` | `NUMERIC(18,2)` | NOT NULL | - | - | Salary |
| `primary_role` | `VARCHAR(40)` | NOT NULL | - | - | Primary role |
| `active` | `BOOLEAN` | NOT NULL | - | - | Active |

**Primary key:** `pk_staff` (`staff_id`)

**Foreign keys**

_None._

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_staff_national_id` | `national_id` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_staff_primary_role` | `primary_role IN ('veterinarian', 'nurse', 'receptionist', 'manager')` | Only valid primary_role values |
| `ck_staff_salary` | `salary >= 0` | salary >= 0 |
| `ck_staff_employment` | `employment_end IS NULL OR employment_end >= hire_date` | employment_end IS NULL OR employment_end >= hire_date |

**Indexes**

_None._

### `staff_role`

Implements entity `staff_role`. Effective-dated additional professional or operational role grant.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `staff_role_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `role_name` | `VARCHAR(40)` | NOT NULL | - | - | Role name |
| `valid_from` | `DATE` | NOT NULL | - | - | Valid from |
| `valid_to` | `DATE` | NULL | - | - | Valid to |
| `staff_id` | `BIGINT` | NOT NULL | - | FK | Staff id |

**Primary key:** `pk_staff_role` (`staff_role_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_staff_role_staff_id` | `staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | staff_role_staff_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_staff_role_role_name` | `role_name IN ('veterinarian', 'nurse', 'receptionist', 'manager', 'network_admin')` | Only valid role_name values |
| `ck_staff_role_dates` | `valid_to IS NULL OR valid_to >= valid_from` | valid_to IS NULL OR valid_to >= valid_from |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_staff_role_staff_id` | `staff_id` | no | Lookup, joins and reporting |

### `staff_branch_assignment`

Implements entity `staff_branch_assignment`. Branch assignment history for a staff member.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `staff_branch_assignment_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `start_date` | `DATE` | NOT NULL | - | - | Start date |
| `end_date` | `DATE` | NULL | - | - | End date |
| `staff_id` | `BIGINT` | NOT NULL | - | FK | Staff id |
| `branch_id` | `BIGINT` | NOT NULL | - | FK | Branch id |

**Primary key:** `pk_staff_branch_assignment` (`staff_branch_assignment_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_staff_branch_assignment_staff_id` | `staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | staff_branch_assignment_staff_id_ref |
| `fk_staff_branch_assignment_branch_id` | `branch_id` | `branch` (`branch_id`) | RESTRICT | NO ACTION | staff_branch_assignment_branch_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_staff_branch_assignment_staff_id_branch_id_start_date` | `staff_id`, `branch_id`, `start_date` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_staff_branch_assignment_dates` | `end_date IS NULL OR end_date >= start_date` | end_date IS NULL OR end_date >= start_date |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_staff_branch_assignment_staff_id` | `staff_id` | no | Lookup, joins and reporting |
| `ix_staff_branch_assignment_branch_id` | `branch_id` | no | Lookup, joins and reporting |

### `veterinarian`

Implements entity `veterinarian`. Veterinarian credentials, experience and licensing.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `veterinarian_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `license_number` | `VARCHAR(255)` | NOT NULL | - | UNIQUE | License number |
| `years_experience` | `INTEGER` | NOT NULL | - | - | Years experience |
| `staff_id` | `BIGINT` | NOT NULL | - | FK, UNIQUE | Staff id |

**Primary key:** `pk_veterinarian` (`veterinarian_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_veterinarian_staff_id` | `staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | veterinarian_staff_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_veterinarian_staff_id` | `staff_id` |
| `uq_veterinarian_license_number` | `license_number` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_veterinarian_experience` | `years_experience >= 0` | years_experience >= 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_veterinarian_staff_id` | `staff_id` | no | Lookup, joins and reporting |

### `specialty`

Implements entity `specialty`. Shared veterinary specialization catalog.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `specialty_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `name` | `VARCHAR(255)` | NOT NULL | - | UNIQUE | Name |
| `description` | `TEXT` | NULL | - | - | Description |

**Primary key:** `pk_specialty` (`specialty_id`)

**Foreign keys**

_None._

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_specialty_name` | `name` |

**Check constraints**

_None._

**Indexes**

_None._

### `vet_specialty`

Implements entity `vet_specialty`. Associative membership of veterinarian and specialty.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `vet_specialty_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `assigned_on` | `DATE` | NOT NULL | - | - | Assigned on |
| `veterinarian_id` | `BIGINT` | NOT NULL | - | FK | Veterinarian id |
| `specialty_id` | `BIGINT` | NOT NULL | - | FK | Specialty id |

**Primary key:** `pk_vet_specialty` (`vet_specialty_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_vet_specialty_veterinarian_id` | `veterinarian_id` | `veterinarian` (`veterinarian_id`) | RESTRICT | NO ACTION | vet_specialty_veterinarian_id_ref |
| `fk_vet_specialty_specialty_id` | `specialty_id` | `specialty` (`specialty_id`) | RESTRICT | NO ACTION | vet_specialty_specialty_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_vet_specialty_veterinarian_id_specialty_id` | `veterinarian_id`, `specialty_id` |

**Check constraints**

_None._

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_vet_specialty_veterinarian_id` | `veterinarian_id` | no | Lookup, joins and reporting |
| `ix_vet_specialty_specialty_id` | `specialty_id` | no | Lookup, joins and reporting |

### `vet_schedule`

Implements entity `vet_schedule`. Effective-dated veterinarian work slot per branch and weekday.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `vet_schedule_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `weekday` | `BIGINT` | NOT NULL | - | - | Weekday |
| `start_time` | `TIME` | NOT NULL | - | - | Start time |
| `end_time` | `TIME` | NOT NULL | - | - | End time |
| `ends_next_day` | `BOOLEAN` | NOT NULL | - | - | Ends next day |
| `effective_from` | `DATE` | NOT NULL | - | - | Effective from |
| `effective_to` | `DATE` | NULL | - | - | Effective to |
| `veterinarian_id` | `BIGINT` | NOT NULL | - | FK | Veterinarian id |
| `branch_id` | `BIGINT` | NOT NULL | - | FK | Branch id |

**Primary key:** `pk_vet_schedule` (`vet_schedule_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_vet_schedule_veterinarian_id` | `veterinarian_id` | `veterinarian` (`veterinarian_id`) | RESTRICT | NO ACTION | vet_schedule_veterinarian_id_ref |
| `fk_vet_schedule_branch_id` | `branch_id` | `branch` (`branch_id`) | RESTRICT | NO ACTION | vet_schedule_branch_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_vet_schedule_weekday` | `weekday BETWEEN 0 AND 6` | weekday BETWEEN 0 AND 6 |
| `ck_vet_schedule_dates` | `effective_to IS NULL OR effective_to >= effective_from` | effective_to IS NULL OR effective_to >= effective_from |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_vet_schedule_veterinarian_id` | `veterinarian_id` | no | Lookup, joins and reporting |
| `ix_vet_schedule_branch_id` | `branch_id` | no | Lookup, joins and reporting |
| `ix_vet_schedule_veterinarian_id_branch_id_weekday` | `veterinarian_id`, `branch_id`, `weekday` | no | Lookup, joins and reporting |

### `branch_management`

Implements entity `branch_management`. Historical permanent or interim assignment of one branch manager.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `branch_management_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `starts_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Starts at |
| `ends_at` | `TIMESTAMPTZ` | NULL | - | - | Ends at |
| `interim` | `BOOLEAN` | NOT NULL | - | - | Interim |
| `branch_id` | `BIGINT` | NOT NULL | - | FK | Branch id |
| `manager_staff_id` | `BIGINT` | NOT NULL | - | FK | Manager staff id |

**Primary key:** `pk_branch_management` (`branch_management_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_branch_management_branch_id` | `branch_id` | `branch` (`branch_id`) | RESTRICT | NO ACTION | branch_management_branch_id_ref |
| `fk_branch_management_manager_staff_id` | `manager_staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | branch_management_manager_staff_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_branch_management_dates` | `ends_at IS NULL OR ends_at > starts_at` | ends_at IS NULL OR ends_at > starts_at |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_branch_management_branch_id` | `branch_id` | no | Lookup, joins and reporting |
| `ix_branch_management_manager_staff_id` | `manager_staff_id` | no | Lookup, joins and reporting |

### `app_account`

Implements entity `app_account`. Staff authentication account metadata; credentials verified by the application.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `app_account_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `username` | `VARCHAR(255)` | NOT NULL | - | UNIQUE | Username |
| `credential_hash` | `VARCHAR(255)` | NULL | - | - | Credential hash |
| `last_login` | `TIMESTAMPTZ` | NULL | - | - | Last login |
| `status` | `VARCHAR(40)` | NOT NULL | - | - | Status |
| `staff_id` | `BIGINT` | NOT NULL | - | FK, UNIQUE | Staff id |

**Primary key:** `pk_app_account` (`app_account_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_app_account_staff_id` | `staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | app_account_staff_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_app_account_staff_id` | `staff_id` |
| `uq_app_account_username` | `username` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_app_account_status` | `status IN ('active', 'disabled', 'locked')` | Only valid status values |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_app_account_staff_id` | `staff_id` | no | Lookup, joins and reporting |

### `role_permission`

Implements entity `role_permission`. Declared role-to-permission matrix with scoping and access classification.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `role_permission_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `role_name` | `VARCHAR(255)` | NOT NULL | - | - | Role name |
| `permission_code` | `VARCHAR(255)` | NOT NULL | - | - | Permission code |
| `access_scope` | `VARCHAR(40)` | NOT NULL | - | - | Access scope |

**Primary key:** `pk_role_permission` (`role_permission_id`)

**Foreign keys**

_None._

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_role_permission_access_scope` | `access_scope IN ('own', 'branch', 'network', 'patient')` | Only valid access_scope values |

**Indexes**

_None._

### `clinical_access_grant`

Implements entity `clinical_access_grant`. Time-limited cross-branch access for a legitimate treatment relationship.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `clinical_access_grant_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `starts_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Starts at |
| `ends_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Ends at |
| `reason` | `TEXT` | NOT NULL | - | - | Reason |
| `status` | `VARCHAR(40)` | NOT NULL | - | - | Status |
| `app_account_id` | `BIGINT` | NOT NULL | - | FK | App account id |
| `pet_id` | `BIGINT` | NOT NULL | - | FK | Pet id |
| `appointment_id` | `BIGINT` | NULL | - | FK | Appointment id |

**Primary key:** `pk_clinical_access_grant` (`clinical_access_grant_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_clinical_access_grant_app_account_id` | `app_account_id` | `app_account` (`app_account_id`) | RESTRICT | NO ACTION | clinical_access_grant_app_account_id_ref |
| `fk_clinical_access_grant_pet_id` | `pet_id` | `pet` (`pet_id`) | RESTRICT | NO ACTION | clinical_access_grant_pet_id_ref |
| `fk_clinical_access_grant_appointment_id` | `appointment_id` | `appointment` (`appointment_id`) | RESTRICT | NO ACTION | clinical_access_grant_appointment_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_clinical_access_grant_status` | `status IN ('active', 'revoked', 'expired')` | Only valid status values |
| `ck_clinical_access_grant_dates` | `ends_at > starts_at` | ends_at > starts_at |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_clinical_access_grant_app_account_id` | `app_account_id` | no | Lookup, joins and reporting |
| `ix_clinical_access_grant_pet_id` | `pet_id` | no | Lookup, joins and reporting |
| `ix_clinical_access_grant_appointment_id` | `appointment_id` | no | Lookup, joins and reporting |

### `owner`

Implements entity `owner`. Owner profile with unique government identifier and contact preferences.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `owner_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `full_name` | `VARCHAR(255)` | NOT NULL | - | - | Full name |
| `national_id` | `VARCHAR(255)` | NOT NULL | - | UNIQUE | National id |
| `email` | `VARCHAR(255)` | NULL | - | - | Email |
| `preferred_contact` | `VARCHAR(40)` | NOT NULL | - | - | Preferred contact |
| `registered_on` | `DATE` | NOT NULL | - | - | Registered on |
| `loyalty_tier` | `VARCHAR(40)` | NOT NULL | - | - | Loyalty tier |
| `active` | `BOOLEAN` | NOT NULL | - | - | Active |

**Primary key:** `pk_owner` (`owner_id`)

**Foreign keys**

_None._

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_owner_national_id` | `national_id` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_owner_preferred_contact` | `preferred_contact IN ('sms', 'email', 'phone')` | Only valid preferred_contact values |
| `ck_owner_loyalty_tier` | `loyalty_tier IN ('none', 'silver', 'gold')` | Only valid loyalty_tier values |

**Indexes**

_None._

### `owner_phone`

Implements entity `owner_phone`. Owner may have several phone numbers, exactly one active primary normally.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `owner_phone_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `phone_number` | `VARCHAR(255)` | NOT NULL | - | - | Phone number |
| `is_primary` | `BOOLEAN` | NOT NULL | - | - | Is primary |
| `active` | `BOOLEAN` | NOT NULL | - | - | Active |
| `owner_id` | `BIGINT` | NOT NULL | - | FK | Owner id |

**Primary key:** `pk_owner_phone` (`owner_phone_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_owner_phone_owner_id` | `owner_id` | `owner` (`owner_id`) | RESTRICT | NO ACTION | owner_phone_owner_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_owner_phone_owner_id_phone_number` | `owner_id`, `phone_number` |

**Check constraints**

_None._

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_owner_phone_owner_id` | `owner_id` | no | Lookup, joins and reporting |

### `owner_address`

Implements entity `owner_address`. Owner address history, supporting multiple addresses and one primary.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `owner_address_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `address` | `TEXT` | NOT NULL | - | - | Address |
| `is_primary` | `BOOLEAN` | NOT NULL | - | - | Is primary |
| `starts_on` | `DATE` | NOT NULL | - | - | Starts on |
| `ends_on` | `DATE` | NULL | - | - | Ends on |
| `owner_id` | `BIGINT` | NOT NULL | - | FK | Owner id |

**Primary key:** `pk_owner_address` (`owner_address_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_owner_address_owner_id` | `owner_id` | `owner` (`owner_id`) | RESTRICT | NO ACTION | owner_address_owner_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_owner_address_dates` | `ends_on IS NULL OR ends_on >= starts_on` | ends_on IS NULL OR ends_on >= starts_on |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_owner_address_owner_id` | `owner_id` | no | Lookup, joins and reporting |

### `owner_contact_permission`

Implements entity `owner_contact_permission`. Authorization and restrictions for owner communication channels.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `owner_contact_permission_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `channel` | `VARCHAR(40)` | NOT NULL | - | - | Channel |
| `allowed` | `BOOLEAN` | NOT NULL | - | - | Allowed |
| `effective_on` | `DATE` | NOT NULL | - | - | Effective on |
| `owner_id` | `BIGINT` | NOT NULL | - | FK | Owner id |

**Primary key:** `pk_owner_contact_permission` (`owner_contact_permission_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_owner_contact_permission_owner_id` | `owner_id` | `owner` (`owner_id`) | RESTRICT | NO ACTION | owner_contact_permission_owner_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_owner_contact_permission_channel` | `channel IN ('sms', 'email', 'phone')` | Only valid channel values |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_owner_contact_permission_owner_id` | `owner_id` | no | Lookup, joins and reporting |

### `species`

Implements entity `species`. Animal species catalog.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `species_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `name` | `VARCHAR(255)` | NOT NULL | - | UNIQUE | Name |

**Primary key:** `pk_species` (`species_id`)

**Foreign keys**

_None._

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_species_name` | `name` |

**Check constraints**

_None._

**Indexes**

_None._

### `breed`

Implements entity `breed`. Breed catalog associated with one species.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `breed_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `name` | `VARCHAR(255)` | NOT NULL | - | - | Name |
| `species_id` | `BIGINT` | NOT NULL | - | FK | Species id |

**Primary key:** `pk_breed` (`breed_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_breed_species_id` | `species_id` | `species` (`species_id`) | RESTRICT | NO ACTION | breed_species_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_breed_species_id_name` | `species_id`, `name` |

**Check constraints**

_None._

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_breed_species_id` | `species_id` | no | Lookup, joins and reporting |

### `pet`

Implements entity `pet`. Individual animal with persistent identity and medical history.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `pet_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `name` | `VARCHAR(255)` | NOT NULL | - | - | Name |
| `sex` | `VARCHAR(40)` | NOT NULL | - | - | Sex |
| `birth_date` | `DATE` | NULL | - | - | Birth date |
| `birth_approximate` | `BOOLEAN` | NOT NULL | - | - | Birth approximate |
| `color` | `VARCHAR(255)` | NULL | - | - | Color |
| `neutered` | `BOOLEAN` | NULL | - | - | Neutered |
| `microchip` | `VARCHAR(255)` | NULL | - | UNIQUE | Microchip |
| `deceased_on` | `DATE` | NULL | - | - | Deceased on |
| `allergy_status` | `VARCHAR(40)` | NOT NULL | - | - | Allergy status |
| `ownership_status` | `VARCHAR(40)` | NOT NULL | - | - | Ownership status |
| `active` | `BOOLEAN` | NOT NULL | - | - | Active |
| `species_id` | `BIGINT` | NOT NULL | - | FK | Species id |
| `breed_id` | `BIGINT` | NULL | - | FK | Breed id |

**Primary key:** `pk_pet` (`pet_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_pet_species_id` | `species_id` | `species` (`species_id`) | RESTRICT | NO ACTION | pet_species_id_ref |
| `fk_pet_breed_id` | `breed_id` | `breed` (`breed_id`) | RESTRICT | NO ACTION | pet_breed_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_pet_microchip` | `microchip` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_pet_sex` | `sex IN ('male', 'female', 'unknown')` | Only valid sex values |
| `ck_pet_allergy_status` | `allergy_status IN ('unknown', 'none', 'known')` | Only valid allergy_status values |
| `ck_pet_ownership_status` | `ownership_status IN ('owned', 'awaiting_owner', 'unidentified')` | Only valid ownership_status values |
| `ck_pet_dates` | `deceased_on IS NULL OR birth_date IS NULL OR deceased_on >= birth_date` | deceased_on IS NULL OR birth_date IS NULL OR deceased_on >= birth_date |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_pet_species_id` | `species_id` | no | Lookup, joins and reporting |
| `ix_pet_breed_id` | `breed_id` | no | Lookup, joins and reporting |

### `pet_ownership`

Implements entity `pet_ownership`. Effective-dated many-owner-many-pet history, primary payer designated.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `pet_ownership_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `starts_on` | `DATE` | NOT NULL | - | - | Starts on |
| `ends_on` | `DATE` | NULL | - | - | Ends on |
| `is_primary` | `BOOLEAN` | NOT NULL | - | - | Is primary |
| `pet_id` | `BIGINT` | NOT NULL | - | FK | Pet id |
| `owner_id` | `BIGINT` | NOT NULL | - | FK | Owner id |

**Primary key:** `pk_pet_ownership` (`pet_ownership_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_pet_ownership_pet_id` | `pet_id` | `pet` (`pet_id`) | RESTRICT | NO ACTION | pet_ownership_pet_id_ref |
| `fk_pet_ownership_owner_id` | `owner_id` | `owner` (`owner_id`) | RESTRICT | NO ACTION | pet_ownership_owner_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_pet_ownership_pet_id_owner_id_starts_on` | `pet_id`, `owner_id`, `starts_on` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_pet_ownership_dates` | `ends_on IS NULL OR ends_on >= starts_on` | ends_on IS NULL OR ends_on >= starts_on |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_pet_ownership_pet_id` | `pet_id` | no | Lookup, joins and reporting |
| `ix_pet_ownership_owner_id` | `owner_id` | no | Lookup, joins and reporting |
| `ix_pet_ownership_pet_id_ends_on` | `pet_id`, `ends_on` | no | Lookup, joins and reporting |

### `pet_allergy`

Implements entity `pet_allergy`. Known allergen and severity for a pet; absence is not necessarily no allergies.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `pet_allergy_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `allergen` | `TEXT` | NOT NULL | - | - | Allergen |
| `severity` | `VARCHAR(40)` | NOT NULL | - | - | Severity |
| `notes` | `TEXT` | NULL | - | - | Notes |
| `first_noted_on` | `DATE` | NULL | - | - | First noted on |
| `pet_id` | `BIGINT` | NOT NULL | - | FK | Pet id |

**Primary key:** `pk_pet_allergy` (`pet_allergy_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_pet_allergy_pet_id` | `pet_id` | `pet` (`pet_id`) | RESTRICT | NO ACTION | pet_allergy_pet_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_pet_allergy_severity` | `severity IN ('mild', 'moderate', 'severe', 'unknown')` | Only valid severity values |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_pet_allergy_pet_id` | `pet_id` | no | Lookup, joins and reporting |

### `weight_measurement`

Implements entity `weight_measurement`. Weight measurements taken during veterinary visits.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `weight_measurement_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `measured_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Measured at |
| `weight_kg` | `NUMERIC(18,3)` | NOT NULL | - | - | Weight kg |
| `pet_id` | `BIGINT` | NOT NULL | - | FK | Pet id |
| `medical_record_id` | `BIGINT` | NULL | - | FK | Medical record id |

**Primary key:** `pk_weight_measurement` (`weight_measurement_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_weight_measurement_pet_id` | `pet_id` | `pet` (`pet_id`) | RESTRICT | NO ACTION | weight_measurement_pet_id_ref |
| `fk_weight_measurement_medical_record_id` | `medical_record_id` | `medical_record` (`medical_record_id`) | RESTRICT | NO ACTION | weight_measurement_medical_record_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_weight_measurement_weight` | `weight_kg >= 0` | weight_kg >= 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_weight_measurement_pet_id` | `pet_id` | no | Lookup, joins and reporting |
| `ix_weight_measurement_medical_record_id` | `medical_record_id` | no | Lookup, joins and reporting |

### `appointment`

Implements entity `appointment`. Clinical encounter booking; captures booked and effective/actual veterinarians separately.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `appointment_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `starts_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Starts at |
| `duration_minutes` | `BIGINT` | NOT NULL | - | - | Duration minutes |
| `reason` | `TEXT` | NOT NULL | - | - | Reason |
| `status` | `VARCHAR(40)` | NOT NULL | - | - | Status |
| `is_emergency` | `BOOLEAN` | NOT NULL | - | - | Is emergency |
| `created_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Created at |
| `booked_source` | `VARCHAR(40)` | NOT NULL | - | - | Booked source |
| `cancel_reason` | `TEXT` | NULL | - | - | Cancel reason |
| `cancel_initiator` | `VARCHAR(40)` | NULL | - | - | Cancel initiator |
| `pet_id` | `BIGINT` | NOT NULL | - | FK | Pet id |
| `booking_owner_id` | `BIGINT` | NULL | - | FK | Booking owner id |
| `branch_id` | `BIGINT` | NOT NULL | - | FK | Branch id |
| `booked_vet_id` | `BIGINT` | NOT NULL | - | FK | Booked vet id |
| `effective_vet_id` | `BIGINT` | NOT NULL | - | FK | Effective vet id |
| `actual_vet_id` | `BIGINT` | NULL | - | FK | Actual vet id |

**Primary key:** `pk_appointment` (`appointment_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_appointment_pet_id` | `pet_id` | `pet` (`pet_id`) | RESTRICT | NO ACTION | appointment_pet_id_ref |
| `fk_appointment_booking_owner_id` | `booking_owner_id` | `owner` (`owner_id`) | RESTRICT | NO ACTION | appointment_booking_owner_id_ref |
| `fk_appointment_branch_id` | `branch_id` | `branch` (`branch_id`) | RESTRICT | NO ACTION | appointment_branch_id_ref |
| `fk_appointment_booked_vet_id` | `booked_vet_id` | `veterinarian` (`veterinarian_id`) | RESTRICT | NO ACTION | appointment_booked_vet_id_ref |
| `fk_appointment_effective_vet_id` | `effective_vet_id` | `veterinarian` (`veterinarian_id`) | RESTRICT | NO ACTION | appointment_effective_vet_id_ref |
| `fk_appointment_actual_vet_id` | `actual_vet_id` | `veterinarian` (`veterinarian_id`) | RESTRICT | NO ACTION | appointment_actual_vet_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_appointment_status` | `status IN ('scheduled', 'confirmed', 'completed', 'cancelled', 'no_show')` | Only valid status values |
| `ck_appointment_booked_source` | `booked_source IN ('receptionist', 'owner', 'walk_in')` | Only valid booked_source values |
| `ck_appointment_cancel_initiator` | `cancel_initiator IN ('owner', 'clinic')` | Only valid cancel_initiator values |
| `ck_appointment_duration` | `duration_minutes IN (15,30,60)` | duration_minutes IN (15,30,60) |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_appointment_pet_id` | `pet_id` | no | Lookup, joins and reporting |
| `ix_appointment_booking_owner_id` | `booking_owner_id` | no | Lookup, joins and reporting |
| `ix_appointment_branch_id` | `branch_id` | no | Lookup, joins and reporting |
| `ix_appointment_booked_vet_id` | `booked_vet_id` | no | Lookup, joins and reporting |
| `ix_appointment_effective_vet_id` | `effective_vet_id` | no | Lookup, joins and reporting |
| `ix_appointment_actual_vet_id` | `actual_vet_id` | no | Lookup, joins and reporting |
| `ix_appointment_effective_vet_id_starts_at` | `effective_vet_id`, `starts_at` | no | Lookup, joins and reporting |
| `ix_appointment_pet_id_starts_at` | `pet_id`, `starts_at` | no | Lookup, joins and reporting |
| `ix_appointment_branch_id_starts_at` | `branch_id`, `starts_at` | no | Lookup, joins and reporting |

### `appointment_change`

Implements entity `appointment_change`. Append-only timeline of reschedules, cancellations and reassignment.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `appointment_change_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `change_type` | `VARCHAR(40)` | NOT NULL | - | - | Change type |
| `changed_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Changed at |
| `reason` | `TEXT` | NOT NULL | - | - | Reason |
| `old_values` | `JSONB` | NULL | - | - | Old values |
| `new_values` | `JSONB` | NULL | - | - | New values |
| `appointment_id` | `BIGINT` | NOT NULL | - | FK | Appointment id |
| `changed_by_staff_id` | `BIGINT` | NULL | - | FK | Changed by staff id |

**Primary key:** `pk_appointment_change` (`appointment_change_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_appointment_change_appointment_id` | `appointment_id` | `appointment` (`appointment_id`) | RESTRICT | NO ACTION | appointment_change_appointment_id_ref |
| `fk_appointment_change_changed_by_staff_id` | `changed_by_staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | appointment_change_changed_by_staff_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_appointment_change_change_type` | `change_type IN ('create', 'reschedule', 'cancel', 'reassign', 'status')` | Only valid change_type values |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_appointment_change_appointment_id` | `appointment_id` | no | Lookup, joins and reporting |
| `ix_appointment_change_changed_by_staff_id` | `changed_by_staff_id` | no | Lookup, joins and reporting |

### `scheduling_exception`

Implements entity `scheduling_exception`. Manager-approved non-overlap-bypassing emergency schedule exception.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `scheduling_exception_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `reason` | `TEXT` | NOT NULL | - | - | Reason |
| `authorized_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Authorized at |
| `exception_type` | `VARCHAR(40)` | NOT NULL | - | - | Exception type |
| `appointment_id` | `BIGINT` | NOT NULL | - | FK, UNIQUE | Appointment id |
| `authorized_by_staff_id` | `BIGINT` | NOT NULL | - | FK | Authorized by staff id |

**Primary key:** `pk_scheduling_exception` (`scheduling_exception_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_scheduling_exception_appointment_id` | `appointment_id` | `appointment` (`appointment_id`) | RESTRICT | NO ACTION | scheduling_exception_appointment_id_ref |
| `fk_scheduling_exception_authorized_by_staff_id` | `authorized_by_staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | scheduling_exception_authorized_by_staff_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_scheduling_exception_appointment_id` | `appointment_id` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_scheduling_exception_exception_type` | `exception_type IN ('hours', 'holiday', 'shift')` | Only valid exception_type values |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_scheduling_exception_appointment_id` | `appointment_id` | no | Lookup, joins and reporting |
| `ix_scheduling_exception_authorized_by_staff_id` | `authorized_by_staff_id` | no | Lookup, joins and reporting |

### `medical_record`

Implements entity `medical_record`. One record per completed clinical appointment, signed and amended without deletion.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `medical_record_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `chief_complaint` | `TEXT` | NOT NULL | - | - | Chief complaint |
| `symptoms` | `TEXT` | NULL | - | - | Symptoms |
| `temperature_c` | `NUMERIC(18,2)` | NULL | - | - | Temperature c |
| `weight_kg` | `NUMERIC(18,3)` | NULL | - | - | Weight kg |
| `treatment_notes` | `TEXT` | NULL | - | - | Treatment notes |
| `followup_on` | `DATE` | NULL | - | - | Followup on |
| `status` | `VARCHAR(40)` | NOT NULL | - | - | Status |
| `created_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Created at |
| `finalized_at` | `TIMESTAMPTZ` | NULL | - | - | Finalized at |
| `appointment_id` | `BIGINT` | NOT NULL | - | FK, UNIQUE | Appointment id |
| `treating_vet_id` | `BIGINT` | NOT NULL | - | FK | Treating vet id |

**Primary key:** `pk_medical_record` (`medical_record_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_medical_record_appointment_id` | `appointment_id` | `appointment` (`appointment_id`) | RESTRICT | NO ACTION | medical_record_appointment_id_ref |
| `fk_medical_record_treating_vet_id` | `treating_vet_id` | `veterinarian` (`veterinarian_id`) | RESTRICT | NO ACTION | medical_record_treating_vet_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_medical_record_appointment_id` | `appointment_id` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_medical_record_status` | `status IN ('draft', 'finalized')` | Only valid status values |
| `ck_medical_record_temperature` | `temperature_c IS NULL OR temperature_c > 0` | temperature_c IS NULL OR temperature_c > 0 |
| `ck_medical_record_weight` | `weight_kg IS NULL OR weight_kg >= 0` | weight_kg IS NULL OR weight_kg >= 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_medical_record_appointment_id` | `appointment_id` | no | Lookup, joins and reporting |
| `ix_medical_record_treating_vet_id` | `treating_vet_id` | no | Lookup, joins and reporting |

### `medical_amendment`

Implements entity `medical_amendment`. Signed record correction/addendum appended after finalization.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `medical_amendment_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `section_name` | `VARCHAR(255)` | NOT NULL | - | - | Section name |
| `old_value` | `TEXT` | NULL | - | - | Old value |
| `new_value` | `TEXT` | NOT NULL | - | - | New value |
| `reason` | `TEXT` | NOT NULL | - | - | Reason |
| `amended_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Amended at |
| `medical_record_id` | `BIGINT` | NOT NULL | - | FK | Medical record id |
| `amended_by_staff_id` | `BIGINT` | NOT NULL | - | FK | Amended by staff id |

**Primary key:** `pk_medical_amendment` (`medical_amendment_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_medical_amendment_medical_record_id` | `medical_record_id` | `medical_record` (`medical_record_id`) | RESTRICT | NO ACTION | medical_amendment_medical_record_id_ref |
| `fk_medical_amendment_amended_by_staff_id` | `amended_by_staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | medical_amendment_amended_by_staff_id_ref |

**Unique constraints**

_None._

**Check constraints**

_None._

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_medical_amendment_medical_record_id` | `medical_record_id` | no | Lookup, joins and reporting |
| `ix_medical_amendment_amended_by_staff_id` | `amended_by_staff_id` | no | Lookup, joins and reporting |

### `clinical_follow_up`

Implements entity `clinical_follow_up`. Follow-up notes added to a visit after the main record.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `clinical_follow_up_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `recommended_on` | `DATE` | NULL | - | - | Recommended on |
| `notes` | `TEXT` | NOT NULL | - | - | Notes |
| `created_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Created at |
| `medical_record_id` | `BIGINT` | NOT NULL | - | FK | Medical record id |

**Primary key:** `pk_clinical_follow_up` (`clinical_follow_up_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_clinical_follow_up_medical_record_id` | `medical_record_id` | `medical_record` (`medical_record_id`) | RESTRICT | NO ACTION | clinical_follow_up_medical_record_id_ref |

**Unique constraints**

_None._

**Check constraints**

_None._

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_clinical_follow_up_medical_record_id` | `medical_record_id` | no | Lookup, joins and reporting |

### `diagnosis_code`

Implements entity `diagnosis_code`. Standardized diagnosis code with description.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `diagnosis_code_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `code` | `VARCHAR(255)` | NOT NULL | - | UNIQUE | Code |
| `description` | `TEXT` | NOT NULL | - | - | Description |

**Primary key:** `pk_diagnosis_code` (`diagnosis_code_id`)

**Foreign keys**

_None._

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_diagnosis_code_code` | `code` |

**Check constraints**

_None._

**Indexes**

_None._

### `record_diagnosis`

Implements entity `record_diagnosis`. Associative medical record diagnosis with optional clinical note.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `record_diagnosis_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `is_primary` | `BOOLEAN` | NOT NULL | - | - | Is primary |
| `notes` | `TEXT` | NULL | - | - | Notes |
| `medical_record_id` | `BIGINT` | NOT NULL | - | FK | Medical record id |
| `diagnosis_code_id` | `BIGINT` | NOT NULL | - | FK | Diagnosis code id |

**Primary key:** `pk_record_diagnosis` (`record_diagnosis_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_record_diagnosis_medical_record_id` | `medical_record_id` | `medical_record` (`medical_record_id`) | RESTRICT | NO ACTION | record_diagnosis_medical_record_id_ref |
| `fk_record_diagnosis_diagnosis_code_id` | `diagnosis_code_id` | `diagnosis_code` (`diagnosis_code_id`) | RESTRICT | NO ACTION | record_diagnosis_diagnosis_code_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_record_diagnosis_medical_record_id_diagnosis_code_id` | `medical_record_id`, `diagnosis_code_id` |

**Check constraints**

_None._

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_record_diagnosis_medical_record_id` | `medical_record_id` | no | Lookup, joins and reporting |
| `ix_record_diagnosis_diagnosis_code_id` | `diagnosis_code_id` | no | Lookup, joins and reporting |

### `procedure_catalog`

Implements entity `procedure_catalog`. Clinical procedures with category and changeable standard price.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `procedure_catalog_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `name` | `VARCHAR(255)` | NOT NULL | - | UNIQUE | Name |
| `category` | `VARCHAR(255)` | NOT NULL | - | - | Category |
| `standard_price` | `NUMERIC(18,4)` | NOT NULL | - | - | Standard price |
| `active` | `BOOLEAN` | NOT NULL | - | - | Active |

**Primary key:** `pk_procedure_catalog` (`procedure_catalog_id`)

**Foreign keys**

_None._

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_procedure_catalog_name` | `name` |

**Check constraints**

_None._

**Indexes**

_None._

### `performed_procedure`

Implements entity `performed_procedure`. Procedure actually performed for a visit, with historical price snapshot.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `performed_procedure_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `performed_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Performed at |
| `qty` | `NUMERIC(18,3)` | NOT NULL | - | - | Qty |
| `unit_price` | `NUMERIC(18,4)` | NOT NULL | - | - | Unit price |
| `notes` | `TEXT` | NULL | - | - | Notes |
| `medical_record_id` | `BIGINT` | NOT NULL | - | FK | Medical record id |
| `procedure_catalog_id` | `BIGINT` | NOT NULL | - | FK | Procedure catalog id |

**Primary key:** `pk_performed_procedure` (`performed_procedure_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_performed_procedure_medical_record_id` | `medical_record_id` | `medical_record` (`medical_record_id`) | RESTRICT | NO ACTION | performed_procedure_medical_record_id_ref |
| `fk_performed_procedure_procedure_catalog_id` | `procedure_catalog_id` | `procedure_catalog` (`procedure_catalog_id`) | RESTRICT | NO ACTION | performed_procedure_procedure_catalog_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_performed_procedure_qty` | `qty > 0` | qty > 0 |
| `ck_performed_procedure_unit_price` | `unit_price >= 0` | unit_price >= 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_performed_procedure_medical_record_id` | `medical_record_id` | no | Lookup, joins and reporting |
| `ix_performed_procedure_procedure_catalog_id` | `procedure_catalog_id` | no | Lookup, joins and reporting |

### `procedure_assistant`

Implements entity `procedure_assistant`. Actual nurse or veterinarian assisting a performed procedure.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `procedure_assistant_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `assistant_role` | `VARCHAR(40)` | NOT NULL | - | - | Assistant role |
| `performed_procedure_id` | `BIGINT` | NOT NULL | - | FK | Performed procedure id |
| `staff_id` | `BIGINT` | NOT NULL | - | FK | Staff id |

**Primary key:** `pk_procedure_assistant` (`procedure_assistant_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_procedure_assistant_performed_procedure_id` | `performed_procedure_id` | `performed_procedure` (`performed_procedure_id`) | RESTRICT | NO ACTION | procedure_assistant_performed_procedure_id_ref |
| `fk_procedure_assistant_staff_id` | `staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | procedure_assistant_staff_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_procedure_assistant_performed_procedure_id_staff_id` | `performed_procedure_id`, `staff_id` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_procedure_assistant_assistant_role` | `assistant_role IN ('nurse', 'veterinarian')` | Only valid assistant_role values |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_procedure_assistant_performed_procedure_id` | `performed_procedure_id` | no | Lookup, joins and reporting |
| `ix_procedure_assistant_staff_id` | `staff_id` | no | Lookup, joins and reporting |

### `vaccination`

Implements entity `vaccination`. Vaccination-specific procedure, vaccine batch and next scheduled dose.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `vaccination_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `administered_on` | `DATE` | NOT NULL | - | - | Administered on |
| `next_due_on` | `DATE` | NOT NULL | - | - | Next due on |
| `performed_procedure_id` | `BIGINT` | NOT NULL | - | FK, UNIQUE | Performed procedure id |
| `vaccine_product_id` | `BIGINT` | NOT NULL | - | FK | Vaccine product id |
| `batch_id` | `BIGINT` | NOT NULL | - | FK | Batch id |

**Primary key:** `pk_vaccination` (`vaccination_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_vaccination_performed_procedure_id` | `performed_procedure_id` | `performed_procedure` (`performed_procedure_id`) | RESTRICT | NO ACTION | vaccination_performed_procedure_id_ref |
| `fk_vaccination_vaccine_product_id` | `vaccine_product_id` | `product` (`product_id`) | RESTRICT | NO ACTION | vaccination_vaccine_product_id_ref |
| `fk_vaccination_batch_id` | `batch_id` | `inventory_batch` (`inventory_batch_id`) | RESTRICT | NO ACTION | vaccination_batch_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_vaccination_performed_procedure_id` | `performed_procedure_id` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_vaccination_due_date` | `next_due_on >= administered_on` | next_due_on >= administered_on |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_vaccination_performed_procedure_id` | `performed_procedure_id` | no | Lookup, joins and reporting |
| `ix_vaccination_vaccine_product_id` | `vaccine_product_id` | no | Lookup, joins and reporting |
| `ix_vaccination_batch_id` | `batch_id` | no | Lookup, joins and reporting |

### `prescription`

Implements entity `prescription`. Prescription issued by actual treating veterinarian for medical record.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `prescription_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `prescribed_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Prescribed at |
| `notes` | `TEXT` | NULL | - | - | Notes |
| `medical_record_id` | `BIGINT` | NOT NULL | - | FK, UNIQUE | Medical record id |
| `prescriber_vet_id` | `BIGINT` | NOT NULL | - | FK | Prescriber vet id |

**Primary key:** `pk_prescription` (`prescription_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_prescription_medical_record_id` | `medical_record_id` | `medical_record` (`medical_record_id`) | RESTRICT | NO ACTION | prescription_medical_record_id_ref |
| `fk_prescription_prescriber_vet_id` | `prescriber_vet_id` | `veterinarian` (`veterinarian_id`) | RESTRICT | NO ACTION | prescription_prescriber_vet_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_prescription_medical_record_id` | `medical_record_id` |

**Check constraints**

_None._

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_prescription_medical_record_id` | `medical_record_id` | no | Lookup, joins and reporting |
| `ix_prescription_prescriber_vet_id` | `prescriber_vet_id` | no | Lookup, joins and reporting |

### `prescription_line`

Implements entity `prescription_line`. Medicine dosage, frequency, duration and prescribed unit quantity.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `prescription_line_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `dose_amount` | `NUMERIC(18,3)` | NOT NULL | - | - | Dose amount |
| `dose_unit` | `VARCHAR(255)` | NOT NULL | - | - | Dose unit |
| `frequency` | `VARCHAR(255)` | NOT NULL | - | - | Frequency |
| `duration_days` | `BIGINT` | NOT NULL | - | - | Duration days |
| `prescribed_qty` | `NUMERIC(18,3)` | NOT NULL | - | - | Prescribed qty |
| `quantity_unit` | `VARCHAR(255)` | NOT NULL | - | - | Quantity unit |
| `instructions` | `TEXT` | NULL | - | - | Instructions |
| `prescription_id` | `BIGINT` | NOT NULL | - | FK | Prescription id |
| `product_id` | `BIGINT` | NOT NULL | - | FK | Product id |

**Primary key:** `pk_prescription_line` (`prescription_line_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_prescription_line_prescription_id` | `prescription_id` | `prescription` (`prescription_id`) | RESTRICT | NO ACTION | prescription_line_prescription_id_ref |
| `fk_prescription_line_product_id` | `product_id` | `product` (`product_id`) | RESTRICT | NO ACTION | prescription_line_product_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_prescription_line_days` | `duration_days > 0` | duration_days > 0 |
| `ck_prescription_line_dose` | `dose_amount > 0` | dose_amount > 0 |
| `ck_prescription_line_qty` | `prescribed_qty > 0` | prescribed_qty > 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_prescription_line_prescription_id` | `prescription_id` | no | Lookup, joins and reporting |
| `ix_prescription_line_product_id` | `product_id` | no | Lookup, joins and reporting |

### `lab_test_type`

Implements entity `lab_test_type`. Lab test catalog such as blood count and urinalysis.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `lab_test_type_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `name` | `VARCHAR(255)` | NOT NULL | - | UNIQUE | Name |
| `description` | `TEXT` | NULL | - | - | Description |

**Primary key:** `pk_lab_test_type` (`lab_test_type_id`)

**Foreign keys**

_None._

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_lab_test_type_name` | `name` |

**Check constraints**

_None._

**Indexes**

_None._

### `lab_parameter`

Implements entity `lab_parameter`. Single measurable clinical laboratory parameter.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `lab_parameter_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `name` | `VARCHAR(255)` | NOT NULL | - | UNIQUE | Name |
| `value_kind` | `VARCHAR(40)` | NOT NULL | - | - | Value kind |
| `default_unit` | `VARCHAR(255)` | NULL | - | - | Default unit |

**Primary key:** `pk_lab_parameter` (`lab_parameter_id`)

**Foreign keys**

_None._

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_lab_parameter_name` | `name` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_lab_parameter_value_kind` | `value_kind IN ('numeric', 'text')` | Only valid value_kind values |

**Indexes**

_None._

### `lab_test_parameter`

Implements entity `lab_test_parameter`. Defines which parameters belong to a test, with units and normative ranges.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `lab_test_parameter_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `reference_low` | `NUMERIC(18,2)` | NULL | - | - | Reference low |
| `reference_high` | `NUMERIC(18,2)` | NULL | - | - | Reference high |
| `reference_text` | `TEXT` | NULL | - | - | Reference text |
| `unit` | `VARCHAR(255)` | NULL | - | - | Unit |
| `display_order` | `BIGINT` | NOT NULL | - | - | Display order |
| `lab_test_type_id` | `BIGINT` | NOT NULL | - | FK | Lab test type id |
| `lab_parameter_id` | `BIGINT` | NOT NULL | - | FK | Lab parameter id |

**Primary key:** `pk_lab_test_parameter` (`lab_test_parameter_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_lab_test_parameter_lab_test_type_id` | `lab_test_type_id` | `lab_test_type` (`lab_test_type_id`) | RESTRICT | NO ACTION | lab_test_parameter_lab_test_type_id_ref |
| `fk_lab_test_parameter_lab_parameter_id` | `lab_parameter_id` | `lab_parameter` (`lab_parameter_id`) | RESTRICT | NO ACTION | lab_test_parameter_lab_parameter_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_lab_test_parameter_lab_test_type_id_lab_parameter_id` | `lab_test_type_id`, `lab_parameter_id` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_lab_test_parameter_order` | `display_order >= 1` | display_order >= 1 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_lab_test_parameter_lab_test_type_id` | `lab_test_type_id` | no | Lookup, joins and reporting |
| `ix_lab_test_parameter_lab_parameter_id` | `lab_parameter_id` | no | Lookup, joins and reporting |

### `lab_order`

Implements entity `lab_order`. Laboratory test request and its progressive processing status.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `lab_order_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `ordered_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Ordered at |
| `status` | `VARCHAR(40)` | NOT NULL | - | - | Status |
| `external_reference` | `VARCHAR(255)` | NULL | - | - | External reference |
| `medical_record_id` | `BIGINT` | NOT NULL | - | FK | Medical record id |
| `lab_test_type_id` | `BIGINT` | NOT NULL | - | FK | Lab test type id |
| `ordered_by_vet_id` | `BIGINT` | NOT NULL | - | FK | Ordered by vet id |

**Primary key:** `pk_lab_order` (`lab_order_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_lab_order_medical_record_id` | `medical_record_id` | `medical_record` (`medical_record_id`) | RESTRICT | NO ACTION | lab_order_medical_record_id_ref |
| `fk_lab_order_lab_test_type_id` | `lab_test_type_id` | `lab_test_type` (`lab_test_type_id`) | RESTRICT | NO ACTION | lab_order_lab_test_type_id_ref |
| `fk_lab_order_ordered_by_vet_id` | `ordered_by_vet_id` | `veterinarian` (`veterinarian_id`) | RESTRICT | NO ACTION | lab_order_ordered_by_vet_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_lab_order_status` | `status IN ('ordered', 'sample_collected', 'result_ready')` | Only valid status values |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_lab_order_medical_record_id` | `medical_record_id` | no | Lookup, joins and reporting |
| `ix_lab_order_lab_test_type_id` | `lab_test_type_id` | no | Lookup, joins and reporting |
| `ix_lab_order_ordered_by_vet_id` | `ordered_by_vet_id` | no | Lookup, joins and reporting |
| `ix_lab_order_medical_record_id_status` | `medical_record_id`, `status` | no | Lookup, joins and reporting |

### `lab_result`

Implements entity `lab_result`. Versioned numeric or textual lab measurement linked to order and parameter.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `lab_result_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `numeric_value` | `NUMERIC(18,2)` | NULL | - | - | Numeric value |
| `text_value` | `TEXT` | NULL | - | - | Text value |
| `unit` | `VARCHAR(255)` | NULL | - | - | Unit |
| `reference_low` | `NUMERIC(18,2)` | NULL | - | - | Reference low |
| `reference_high` | `NUMERIC(18,2)` | NULL | - | - | Reference high |
| `reference_text` | `TEXT` | NULL | - | - | Reference text |
| `measured_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Measured at |
| `version_number` | `BIGINT` | NOT NULL | - | - | Version number |
| `status` | `VARCHAR(40)` | NOT NULL | - | - | Status |
| `lab_order_id` | `BIGINT` | NOT NULL | - | FK | Lab order id |
| `lab_test_parameter_id` | `BIGINT` | NOT NULL | - | FK | Lab test parameter id |

**Primary key:** `pk_lab_result` (`lab_result_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_lab_result_lab_order_id` | `lab_order_id` | `lab_order` (`lab_order_id`) | RESTRICT | NO ACTION | lab_result_lab_order_id_ref |
| `fk_lab_result_lab_test_parameter_id` | `lab_test_parameter_id` | `lab_test_parameter` (`lab_test_parameter_id`) | RESTRICT | NO ACTION | lab_result_lab_test_parameter_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_lab_result_lab_order_id_lab_test_parameter_id_version_number` | `lab_order_id`, `lab_test_parameter_id`, `version_number` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_lab_result_status` | `status IN ('preliminary', 'final', 'corrected')` | Only valid status values |
| `ck_lab_result_version` | `version_number >= 1` | version_number >= 1 |
| `ck_lab_result_one_value` | `(numeric_value IS NOT NULL AND text_value IS NULL) OR (numeric_value IS NULL AND text_value IS NOT NULL)` | (numeric_value IS NOT NULL AND text_value IS NULL) OR (numeric_value IS NULL AND text_value IS NOT NULL) |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_lab_result_lab_order_id` | `lab_order_id` | no | Lookup, joins and reporting |
| `ix_lab_result_lab_test_parameter_id` | `lab_test_parameter_id` | no | Lookup, joins and reporting |

### `clinical_attachment`

Implements entity `clinical_attachment`. On-disk clinical scan, X-ray, or report: database stores metadata only.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `clinical_attachment_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `file_path` | `TEXT` | NOT NULL | - | - | File path |
| `file_type` | `VARCHAR(255)` | NOT NULL | - | - | File type |
| `file_size_bytes` | `BIGINT` | NOT NULL | - | - | File size bytes |
| `uploaded_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Uploaded at |
| `medical_record_id` | `BIGINT` | NOT NULL | - | FK | Medical record id |
| `lab_order_id` | `BIGINT` | NULL | - | FK | Lab order id |
| `uploaded_by_staff_id` | `BIGINT` | NOT NULL | - | FK | Uploaded by staff id |

**Primary key:** `pk_clinical_attachment` (`clinical_attachment_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_clinical_attachment_medical_record_id` | `medical_record_id` | `medical_record` (`medical_record_id`) | RESTRICT | NO ACTION | clinical_attachment_medical_record_id_ref |
| `fk_clinical_attachment_lab_order_id` | `lab_order_id` | `lab_order` (`lab_order_id`) | RESTRICT | NO ACTION | clinical_attachment_lab_order_id_ref |
| `fk_clinical_attachment_uploaded_by_staff_id` | `uploaded_by_staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | clinical_attachment_uploaded_by_staff_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_clinical_attachment_size` | `file_size_bytes >= 0` | file_size_bytes >= 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_clinical_attachment_medical_record_id` | `medical_record_id` | no | Lookup, joins and reporting |
| `ix_clinical_attachment_lab_order_id` | `lab_order_id` | no | Lookup, joins and reporting |
| `ix_clinical_attachment_uploaded_by_staff_id` | `uploaded_by_staff_id` | no | Lookup, joins and reporting |

### `product`

Implements entity `product`. Unified medicines, vaccines and retail products identified by SKU.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `product_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `sku` | `VARCHAR(255)` | NOT NULL | - | UNIQUE | Sku |
| `name` | `VARCHAR(255)` | NOT NULL | - | - | Name |
| `category` | `VARCHAR(40)` | NOT NULL | - | - | Category |
| `unit` | `VARCHAR(255)` | NOT NULL | - | - | Unit |
| `manufacturer` | `VARCHAR(255)` | NULL | - | - | Manufacturer |
| `default_price` | `NUMERIC(18,4)` | NOT NULL | - | - | Default price |
| `active_ingredient` | `VARCHAR(255)` | NULL | - | - | Active ingredient |
| `prescription_only` | `BOOLEAN` | NOT NULL | - | - | Prescription only |
| `active` | `BOOLEAN` | NOT NULL | - | - | Active |

**Primary key:** `pk_product` (`product_id`)

**Foreign keys**

_None._

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_product_sku` | `sku` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_product_category` | `category IN ('medicine', 'vaccine', 'food', 'toy', 'accessory', 'supply')` | Only valid category values |
| `ck_product_price` | `default_price >= 0` | default_price >= 0 |

**Indexes**

_None._

### `supplier`

Implements entity `supplier`. Supplier master contact details.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `supplier_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `name` | `VARCHAR(255)` | NOT NULL | - | UNIQUE | Name |
| `contact_person` | `VARCHAR(255)` | NULL | - | - | Contact person |
| `phone` | `VARCHAR(255)` | NULL | - | - | Phone |
| `email` | `VARCHAR(255)` | NULL | - | - | Email |
| `address` | `TEXT` | NULL | - | - | Address |

**Primary key:** `pk_supplier` (`supplier_id`)

**Foreign keys**

_None._

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_supplier_name` | `name` |

**Check constraints**

_None._

**Indexes**

_None._

### `supplier_product`

Implements entity `supplier_product`. Supplier-to-product catalog availability.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `supplier_product_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `supplier_code` | `VARCHAR(255)` | NULL | - | - | Supplier code |
| `supplier_id` | `BIGINT` | NOT NULL | - | FK | Supplier id |
| `product_id` | `BIGINT` | NOT NULL | - | FK | Product id |

**Primary key:** `pk_supplier_product` (`supplier_product_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_supplier_product_supplier_id` | `supplier_id` | `supplier` (`supplier_id`) | RESTRICT | NO ACTION | supplier_product_supplier_id_ref |
| `fk_supplier_product_product_id` | `product_id` | `product` (`product_id`) | RESTRICT | NO ACTION | supplier_product_product_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_supplier_product_supplier_id_product_id` | `supplier_id`, `product_id` |

**Check constraints**

_None._

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_supplier_product_supplier_id` | `supplier_id` | no | Lookup, joins and reporting |
| `ix_supplier_product_product_id` | `product_id` | no | Lookup, joins and reporting |

### `inventory_batch`

Implements entity `inventory_batch`. Traceable product procurement/manufacturer batch; expiry optional for nonperishables.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `inventory_batch_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `batch_number` | `VARCHAR(255)` | NULL | - | - | Batch number |
| `expiry_on` | `DATE` | NULL | - | - | Expiry on |
| `purchase_on` | `DATE` | NOT NULL | - | - | Purchase on |
| `purchase_price` | `NUMERIC(18,4)` | NOT NULL | - | - | Purchase price |
| `product_id` | `BIGINT` | NOT NULL | - | FK | Product id |
| `supplier_id` | `BIGINT` | NULL | - | FK | Supplier id |

**Primary key:** `pk_inventory_batch` (`inventory_batch_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_inventory_batch_product_id` | `product_id` | `product` (`product_id`) | RESTRICT | NO ACTION | inventory_batch_product_id_ref |
| `fk_inventory_batch_supplier_id` | `supplier_id` | `supplier` (`supplier_id`) | RESTRICT | NO ACTION | inventory_batch_supplier_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_inventory_batch_product_id_batch_number_purchase_on` | `product_id`, `batch_number`, `purchase_on` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_inventory_batch_price` | `purchase_price >= 0` | purchase_price >= 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_inventory_batch_product_id` | `product_id` | no | Lookup, joins and reporting |
| `ix_inventory_batch_supplier_id` | `supplier_id` | no | Lookup, joins and reporting |
| `ix_inventory_batch_product_id_expiry_on` | `product_id`, `expiry_on` | no | Lookup, joins and reporting |

### `branch_batch_stock`

Implements entity `branch_batch_stock`. Per-branch batch quantities split between available and quarantine.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `branch_batch_stock_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `available_qty` | `NUMERIC(18,3)` | NOT NULL | - | - | Available qty |
| `quarantined_qty` | `NUMERIC(18,3)` | NOT NULL | - | - | Quarantined qty |
| `branch_id` | `BIGINT` | NOT NULL | - | FK | Branch id |
| `inventory_batch_id` | `BIGINT` | NOT NULL | - | FK | Inventory batch id |

**Primary key:** `pk_branch_batch_stock` (`branch_batch_stock_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_branch_batch_stock_branch_id` | `branch_id` | `branch` (`branch_id`) | RESTRICT | NO ACTION | branch_batch_stock_branch_id_ref |
| `fk_branch_batch_stock_inventory_batch_id` | `inventory_batch_id` | `inventory_batch` (`inventory_batch_id`) | RESTRICT | NO ACTION | branch_batch_stock_inventory_batch_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_branch_batch_stock_branch_id_inventory_batch_id` | `branch_id`, `inventory_batch_id` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_branch_batch_stock_stock` | `available_qty >= 0 AND quarantined_qty >= 0` | available_qty >= 0 AND quarantined_qty >= 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_branch_batch_stock_branch_id` | `branch_id` | no | Lookup, joins and reporting |
| `ix_branch_batch_stock_inventory_batch_id` | `inventory_batch_id` | no | Lookup, joins and reporting |

### `branch_item_setting`

Implements entity `branch_item_setting`. Branch-specific stock reorder threshold.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `branch_item_setting_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `reorder_qty` | `NUMERIC(18,3)` | NOT NULL | - | - | Reorder qty |
| `branch_id` | `BIGINT` | NOT NULL | - | FK | Branch id |
| `product_id` | `BIGINT` | NOT NULL | - | FK | Product id |

**Primary key:** `pk_branch_item_setting` (`branch_item_setting_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_branch_item_setting_branch_id` | `branch_id` | `branch` (`branch_id`) | RESTRICT | NO ACTION | branch_item_setting_branch_id_ref |
| `fk_branch_item_setting_product_id` | `product_id` | `product` (`product_id`) | RESTRICT | NO ACTION | branch_item_setting_product_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_branch_item_setting_branch_id_product_id` | `branch_id`, `product_id` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_branch_item_setting_reorder` | `reorder_qty >= 0` | reorder_qty >= 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_branch_item_setting_branch_id` | `branch_id` | no | Lookup, joins and reporting |
| `ix_branch_item_setting_product_id` | `product_id` | no | Lookup, joins and reporting |

### `stock_transfer`

Implements entity `stock_transfer`. Header for one auditable inter-branch inventory transfer.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `stock_transfer_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `requested_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Requested at |
| `completed_at` | `TIMESTAMPTZ` | NULL | - | - | Completed at |
| `status` | `VARCHAR(40)` | NOT NULL | - | - | Status |
| `reason` | `TEXT` | NULL | - | - | Reason |
| `source_branch_id` | `BIGINT` | NOT NULL | - | FK | Source branch id |
| `dest_branch_id` | `BIGINT` | NOT NULL | - | FK | Dest branch id |
| `created_by_staff_id` | `BIGINT` | NOT NULL | - | FK | Created by staff id |

**Primary key:** `pk_stock_transfer` (`stock_transfer_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_stock_transfer_source_branch_id` | `source_branch_id` | `branch` (`branch_id`) | RESTRICT | NO ACTION | stock_transfer_source_branch_id_ref |
| `fk_stock_transfer_dest_branch_id` | `dest_branch_id` | `branch` (`branch_id`) | RESTRICT | NO ACTION | stock_transfer_dest_branch_id_ref |
| `fk_stock_transfer_created_by_staff_id` | `created_by_staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | stock_transfer_created_by_staff_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_stock_transfer_status` | `status IN ('requested', 'completed', 'cancelled')` | Only valid status values |
| `ck_stock_transfer_distinct_branches` | `source_branch_id <> dest_branch_id` | source_branch_id <> dest_branch_id |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_stock_transfer_source_branch_id` | `source_branch_id` | no | Lookup, joins and reporting |
| `ix_stock_transfer_dest_branch_id` | `dest_branch_id` | no | Lookup, joins and reporting |
| `ix_stock_transfer_created_by_staff_id` | `created_by_staff_id` | no | Lookup, joins and reporting |

### `stock_movement`

Implements entity `stock_movement`. Append-only batch-linked inventory ledger, optionally tied to sale/procedure/transfer.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `stock_movement_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `movement_type` | `VARCHAR(40)` | NOT NULL | - | - | Movement type |
| `qty_delta` | `NUMERIC(18,3)` | NOT NULL | - | - | Qty delta |
| `occurred_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Occurred at |
| `reason` | `TEXT` | NULL | - | - | Reason |
| `branch_id` | `BIGINT` | NOT NULL | - | FK | Branch id |
| `inventory_batch_id` | `BIGINT` | NOT NULL | - | FK | Inventory batch id |
| `handled_by_staff_id` | `BIGINT` | NOT NULL | - | FK | Handled by staff id |
| `stock_transfer_id` | `BIGINT` | NULL | - | FK | Stock transfer id |
| `performed_procedure_id` | `BIGINT` | NULL | - | FK | Performed procedure id |
| `invoice_line_id` | `BIGINT` | NULL | - | FK | Invoice line id |

**Primary key:** `pk_stock_movement` (`stock_movement_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_stock_movement_branch_id` | `branch_id` | `branch` (`branch_id`) | RESTRICT | NO ACTION | stock_movement_branch_id_ref |
| `fk_stock_movement_inventory_batch_id` | `inventory_batch_id` | `inventory_batch` (`inventory_batch_id`) | RESTRICT | NO ACTION | stock_movement_inventory_batch_id_ref |
| `fk_stock_movement_handled_by_staff_id` | `handled_by_staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | stock_movement_handled_by_staff_id_ref |
| `fk_stock_movement_stock_transfer_id` | `stock_transfer_id` | `stock_transfer` (`stock_transfer_id`) | RESTRICT | NO ACTION | stock_movement_stock_transfer_id_ref |
| `fk_stock_movement_performed_procedure_id` | `performed_procedure_id` | `performed_procedure` (`performed_procedure_id`) | RESTRICT | NO ACTION | stock_movement_performed_procedure_id_ref |
| `fk_stock_movement_invoice_line_id` | `invoice_line_id` | `invoice_line` (`invoice_line_id`) | RESTRICT | NO ACTION | stock_movement_invoice_line_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_stock_movement_movement_type` | `movement_type IN ('received', 'sold', 'clinical_use', 'transfer_out', 'transfer_in', 'expiry_disposal', 'return', 'adjustment', 'quarantine', 'release')` | Only valid movement_type values |
| `ck_stock_movement_qty_delta` | `qty_delta <> 0` | qty_delta <> 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_stock_movement_branch_id` | `branch_id` | no | Lookup, joins and reporting |
| `ix_stock_movement_inventory_batch_id` | `inventory_batch_id` | no | Lookup, joins and reporting |
| `ix_stock_movement_handled_by_staff_id` | `handled_by_staff_id` | no | Lookup, joins and reporting |
| `ix_stock_movement_stock_transfer_id` | `stock_transfer_id` | no | Lookup, joins and reporting |
| `ix_stock_movement_performed_procedure_id` | `performed_procedure_id` | no | Lookup, joins and reporting |
| `ix_stock_movement_invoice_line_id` | `invoice_line_id` | no | Lookup, joins and reporting |
| `ix_stock_movement_branch_id_inventory_batch_id_occurred_at` | `branch_id`, `inventory_batch_id`, `occurred_at` | no | Lookup, joins and reporting |

### `inventory_return`

Implements entity `inventory_return`. Return quarantine and disposition, linked to original sale when known.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `inventory_return_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `returned_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Returned at |
| `condition` | `VARCHAR(40)` | NOT NULL | - | - | Condition |
| `disposition` | `VARCHAR(40)` | NOT NULL | - | - | Disposition |
| `reason` | `TEXT` | NOT NULL | - | - | Reason |
| `stock_movement_id` | `BIGINT` | NOT NULL | - | FK, UNIQUE | Stock movement id |

**Primary key:** `pk_inventory_return` (`inventory_return_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_inventory_return_stock_movement_id` | `stock_movement_id` | `stock_movement` (`stock_movement_id`) | RESTRICT | NO ACTION | inventory_return_stock_movement_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_inventory_return_stock_movement_id` | `stock_movement_id` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_inventory_return_condition` | `condition IN ('sealed', 'damaged', 'expired', 'unknown')` | Only valid condition values |
| `ck_inventory_return_disposition` | `disposition IN ('quarantine', 'release', 'discard')` | Only valid disposition values |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_inventory_return_stock_movement_id` | `stock_movement_id` | no | Lookup, joins and reporting |

### `product_price_history`

Implements entity `product_price_history`. Historical effective-dated price of a product.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `product_price_history_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `price` | `NUMERIC(18,2)` | NOT NULL | - | - | Price |
| `effective_from` | `DATE` | NOT NULL | - | - | Effective from |
| `effective_to` | `DATE` | NULL | - | - | Effective to |
| `product_id` | `BIGINT` | NOT NULL | - | FK | Product id |

**Primary key:** `pk_product_price_history` (`product_price_history_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_product_price_history_product_id` | `product_id` | `product` (`product_id`) | RESTRICT | NO ACTION | product_price_history_product_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_product_price_history_product_id_effective_from` | `product_id`, `effective_from` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_product_price_history_price` | `price >= 0` | price >= 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_product_price_history_product_id` | `product_id` | no | Lookup, joins and reporting |

### `procedure_price_history`

Implements entity `procedure_price_history`. Historical effective-dated price of a procedure.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `procedure_price_history_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `price` | `NUMERIC(18,2)` | NOT NULL | - | - | Price |
| `effective_from` | `DATE` | NOT NULL | - | - | Effective from |
| `effective_to` | `DATE` | NULL | - | - | Effective to |
| `procedure_catalog_id` | `BIGINT` | NOT NULL | - | FK | Procedure catalog id |

**Primary key:** `pk_procedure_price_history` (`procedure_price_history_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_procedure_price_history_procedure_catalog_id` | `procedure_catalog_id` | `procedure_catalog` (`procedure_catalog_id`) | RESTRICT | NO ACTION | procedure_price_history_procedure_catalog_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_procedure_price_history_procedure_catalog_id_effective_from` | `procedure_catalog_id`, `effective_from` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_procedure_price_history_price` | `price >= 0` | price >= 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_procedure_price_history_procedure_catalog_id` | `procedure_catalog_id` | no | Lookup, joins and reporting |

### `invoice`

Implements entity `invoice`. Historical immutable issued invoice and payment status with original branch/year sequence.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `invoice_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `invoice_number` | `VARCHAR(255)` | NOT NULL | - | UNIQUE | Invoice number |
| `invoice_year` | `BIGINT` | NOT NULL | - | - | Invoice year |
| `sequence_no` | `BIGINT` | NOT NULL | - | - | Sequence no |
| `issued_at` | `TIMESTAMPTZ` | NULL | - | - | Issued at |
| `created_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Created at |
| `status` | `VARCHAR(40)` | NOT NULL | - | - | Status |
| `billing_responsibility` | `VARCHAR(40)` | NOT NULL | - | - | Billing responsibility |
| `discount_type` | `VARCHAR(40)` | NOT NULL | - | - | Discount type |
| `discount_value` | `NUMERIC(18,2)` | NOT NULL | - | - | Discount value |
| `tax_total` | `NUMERIC(18,2)` | NOT NULL | - | - | Tax total |
| `invoice_total` | `NUMERIC(18,2)` | NOT NULL | - | - | Invoice total |
| `applied_loyalty_tier` | `VARCHAR(40)` | NOT NULL | - | - | Applied loyalty tier |
| `branch_id` | `BIGINT` | NOT NULL | - | FK | Branch id |
| `appointment_id` | `BIGINT` | NULL | - | FK | Appointment id |
| `billed_owner_id` | `BIGINT` | NULL | - | FK | Billed owner id |
| `replaces_invoice_id` | `BIGINT` | NULL | - | FK | Replaces invoice id |

**Primary key:** `pk_invoice` (`invoice_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_invoice_branch_id` | `branch_id` | `branch` (`branch_id`) | RESTRICT | NO ACTION | invoice_branch_id_ref |
| `fk_invoice_appointment_id` | `appointment_id` | `appointment` (`appointment_id`) | RESTRICT | NO ACTION | invoice_appointment_id_ref |
| `fk_invoice_billed_owner_id` | `billed_owner_id` | `owner` (`owner_id`) | RESTRICT | NO ACTION | invoice_billed_owner_id_ref |
| `fk_invoice_replaces_invoice_id` | `replaces_invoice_id` | `invoice` (`invoice_id`) | RESTRICT | NO ACTION | invoice_replaces_invoice |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_invoice_branch_id_invoice_year_sequence_no` | `branch_id`, `invoice_year`, `sequence_no` |
| `uq_invoice_invoice_number` | `invoice_number` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_invoice_status` | `status IN ('draft', 'issued', 'partially_paid', 'paid', 'cancelled')` | Only valid status values |
| `ck_invoice_billing_responsibility` | `billing_responsibility IN ('owner', 'anonymous', 'clinic_funded', 'uncollectible')` | Only valid billing_responsibility values |
| `ck_invoice_discount_type` | `discount_type IN ('none', 'fixed', 'percentage')` | Only valid discount_type values |
| `ck_invoice_applied_loyalty_tier` | `applied_loyalty_tier IN ('none', 'silver', 'gold')` | Only valid applied_loyalty_tier values |
| `ck_invoice_money` | `invoice_total >= 0 AND tax_total >= 0 AND discount_value >= 0` | invoice_total >= 0 AND tax_total >= 0 AND discount_value >= 0 |
| `ck_invoice_sequence` | `sequence_no > 0` | sequence_no > 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_invoice_branch_id` | `branch_id` | no | Lookup, joins and reporting |
| `ix_invoice_appointment_id` | `appointment_id` | no | Lookup, joins and reporting |
| `ix_invoice_billed_owner_id` | `billed_owner_id` | no | Lookup, joins and reporting |
| `ix_invoice_replaces_invoice_id` | `replaces_invoice_id` | no | Lookup, joins and reporting |
| `ix_invoice_branch_id_issued_at` | `branch_id`, `issued_at` | no | Lookup, joins and reporting |
| `ix_invoice_billed_owner_id_issued_at` | `billed_owner_id`, `issued_at` | no | Lookup, joins and reporting |

### `invoice_line`

Implements entity `invoice_line`. Historical immutable invoice line with prices, quantities, discounts and tax snapshots.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `invoice_line_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `line_type` | `VARCHAR(40)` | NOT NULL | - | - | Line type |
| `description` | `TEXT` | NOT NULL | - | - | Description |
| `qty` | `NUMERIC(18,3)` | NOT NULL | - | - | Qty |
| `unit_price` | `NUMERIC(18,4)` | NOT NULL | - | - | Unit price |
| `line_discount` | `NUMERIC(18,2)` | NOT NULL | - | - | Line discount |
| `invoice_discount_allocated` | `NUMERIC(18,2)` | NOT NULL | - | - | Invoice discount allocated |
| `tax_rate` | `NUMERIC(18,2)` | NOT NULL | - | - | Tax rate |
| `tax_amount` | `NUMERIC(18,2)` | NOT NULL | - | - | Tax amount |
| `line_total` | `NUMERIC(18,2)` | NOT NULL | - | - | Line total |
| `invoice_id` | `BIGINT` | NOT NULL | - | FK | Invoice id |
| `procedure_catalog_id` | `BIGINT` | NULL | - | FK | Procedure catalog id |
| `product_id` | `BIGINT` | NULL | - | FK | Product id |

**Primary key:** `pk_invoice_line` (`invoice_line_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_invoice_line_invoice_id` | `invoice_id` | `invoice` (`invoice_id`) | RESTRICT | NO ACTION | invoice_line_invoice_id_ref |
| `fk_invoice_line_procedure_catalog_id` | `procedure_catalog_id` | `procedure_catalog` (`procedure_catalog_id`) | RESTRICT | NO ACTION | invoice_line_procedure_catalog_id_ref |
| `fk_invoice_line_product_id` | `product_id` | `product` (`product_id`) | RESTRICT | NO ACTION | invoice_line_product_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_invoice_line_line_type` | `line_type IN ('procedure', 'medicine', 'product', 'other')` | Only valid line_type values |
| `ck_invoice_line_money` | `qty > 0 AND unit_price >= 0 AND line_discount >= 0 AND invoice_discount_allocated >= 0 AND tax_amount >= 0 AND line_total >= 0` | qty > 0 AND unit_price >= 0 AND line_discount >= 0 AND invoice_discount_allocated >= 0 AND tax_amount >= 0 AND line_total >= 0 |
| `ck_invoice_line_tax_rate` | `tax_rate >= 0 AND tax_rate <= 100` | tax_rate >= 0 AND tax_rate <= 100 |
| `ck_invoice_line_one_catalog` | `(procedure_catalog_id IS NULL OR product_id IS NULL)` | (procedure_catalog_id IS NULL OR product_id IS NULL) |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_invoice_line_invoice_id` | `invoice_id` | no | Lookup, joins and reporting |
| `ix_invoice_line_procedure_catalog_id` | `procedure_catalog_id` | no | Lookup, joins and reporting |
| `ix_invoice_line_product_id` | `product_id` | no | Lookup, joins and reporting |

### `payment`

Implements entity `payment`. Original immutable customer payment, including partial installments.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `payment_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `paid_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Paid at |
| `amount` | `NUMERIC(18,2)` | NOT NULL | - | - | Amount |
| `method` | `VARCHAR(40)` | NOT NULL | - | - | Method |
| `reference_number` | `VARCHAR(255)` | NULL | - | - | Reference number |
| `invoice_id` | `BIGINT` | NOT NULL | - | FK | Invoice id |
| `received_by_staff_id` | `BIGINT` | NOT NULL | - | FK | Received by staff id |

**Primary key:** `pk_payment` (`payment_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_payment_invoice_id` | `invoice_id` | `invoice` (`invoice_id`) | RESTRICT | NO ACTION | payment_invoice_id_ref |
| `fk_payment_received_by_staff_id` | `received_by_staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | payment_received_by_staff_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_payment_method` | `method IN ('cash', 'card', 'bank_transfer', 'online')` | Only valid method values |
| `ck_payment_amount` | `amount > 0` | amount > 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_payment_invoice_id` | `invoice_id` | no | Lookup, joins and reporting |
| `ix_payment_received_by_staff_id` | `received_by_staff_id` | no | Lookup, joins and reporting |
| `ix_payment_invoice_id_paid_at` | `invoice_id`, `paid_at` | no | Lookup, joins and reporting |

### `payment_allocation`

Implements entity `payment_allocation`. Allocates original customer payments to invoices without double-counting.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `payment_allocation_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `amount` | `NUMERIC(18,2)` | NOT NULL | - | - | Amount |
| `allocated_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Allocated at |
| `payment_id` | `BIGINT` | NOT NULL | - | FK | Payment id |
| `invoice_id` | `BIGINT` | NOT NULL | - | FK | Invoice id |

**Primary key:** `pk_payment_allocation` (`payment_allocation_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_payment_allocation_payment_id` | `payment_id` | `payment` (`payment_id`) | RESTRICT | NO ACTION | payment_allocation_payment_id_ref |
| `fk_payment_allocation_invoice_id` | `invoice_id` | `invoice` (`invoice_id`) | RESTRICT | NO ACTION | payment_allocation_invoice_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_payment_allocation_amount` | `amount > 0` | amount > 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_payment_allocation_payment_id` | `payment_id` | no | Lookup, joins and reporting |
| `ix_payment_allocation_invoice_id` | `invoice_id` | no | Lookup, joins and reporting |

### `financial_adjustment`

Implements entity `financial_adjustment`. Append-only invoice credit, cancellation reversal or correction with effective date.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `financial_adjustment_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `adjustment_type` | `VARCHAR(40)` | NOT NULL | - | - | Adjustment type |
| `amount` | `NUMERIC(18,2)` | NOT NULL | - | - | Amount |
| `effective_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Effective at |
| `reason` | `TEXT` | NOT NULL | - | - | Reason |
| `invoice_id` | `BIGINT` | NOT NULL | - | FK | Invoice id |
| `authorized_by_staff_id` | `BIGINT` | NOT NULL | - | FK | Authorized by staff id |

**Primary key:** `pk_financial_adjustment` (`financial_adjustment_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_financial_adjustment_invoice_id` | `invoice_id` | `invoice` (`invoice_id`) | RESTRICT | NO ACTION | financial_adjustment_invoice_id_ref |
| `fk_financial_adjustment_authorized_by_staff_id` | `authorized_by_staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | financial_adjustment_authorized_by_staff_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_financial_adjustment_adjustment_type` | `adjustment_type IN ('credit', 'cancellation_reversal', 'other')` | Only valid adjustment_type values |
| `ck_financial_adjustment_amount` | `amount > 0` | amount > 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_financial_adjustment_invoice_id` | `invoice_id` | no | Lookup, joins and reporting |
| `ix_financial_adjustment_authorized_by_staff_id` | `authorized_by_staff_id` | no | Lookup, joins and reporting |

### `refund`

Implements entity `refund`. Refund of original payment, tied to invoice and authorized staff.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `refund_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `refunded_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Refunded at |
| `amount` | `NUMERIC(18,2)` | NOT NULL | - | - | Amount |
| `reason` | `TEXT` | NOT NULL | - | - | Reason |
| `payment_id` | `BIGINT` | NOT NULL | - | FK | Payment id |
| `authorized_by_staff_id` | `BIGINT` | NOT NULL | - | FK | Authorized by staff id |

**Primary key:** `pk_refund` (`refund_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_refund_payment_id` | `payment_id` | `payment` (`payment_id`) | RESTRICT | NO ACTION | refund_payment_id_ref |
| `fk_refund_authorized_by_staff_id` | `authorized_by_staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | refund_authorized_by_staff_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_refund_amount` | `amount > 0` | amount > 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_refund_payment_id` | `payment_id` | no | Lookup, joins and reporting |
| `ix_refund_authorized_by_staff_id` | `authorized_by_staff_id` | no | Lookup, joins and reporting |

### `customer_credit`

Implements entity `customer_credit`. Unallocated owner credit from payments, cancellations or refunds.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `customer_credit_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `amount_available` | `NUMERIC(18,2)` | NOT NULL | - | - | Amount available |
| `created_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Created at |
| `owner_id` | `BIGINT` | NOT NULL | - | FK | Owner id |
| `payment_id` | `BIGINT` | NOT NULL | - | FK | Payment id |

**Primary key:** `pk_customer_credit` (`customer_credit_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_customer_credit_owner_id` | `owner_id` | `owner` (`owner_id`) | RESTRICT | NO ACTION | customer_credit_owner_id_ref |
| `fk_customer_credit_payment_id` | `payment_id` | `payment` (`payment_id`) | RESTRICT | NO ACTION | customer_credit_payment_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_customer_credit_balance` | `amount_available >= 0` | amount_available >= 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_customer_credit_owner_id` | `owner_id` | no | Lookup, joins and reporting |
| `ix_customer_credit_payment_id` | `payment_id` | no | Lookup, joins and reporting |

### `credit_transfer`

Implements entity `credit_transfer`. Atomic movement of unapplied customer credit to a different invoice.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `credit_transfer_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `amount` | `NUMERIC(18,2)` | NOT NULL | - | - | Amount |
| `transferred_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Transferred at |
| `customer_credit_id` | `BIGINT` | NOT NULL | - | FK | Customer credit id |
| `invoice_id` | `BIGINT` | NOT NULL | - | FK | Invoice id |
| `authorized_by_staff_id` | `BIGINT` | NOT NULL | - | FK | Authorized by staff id |

**Primary key:** `pk_credit_transfer` (`credit_transfer_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_credit_transfer_customer_credit_id` | `customer_credit_id` | `customer_credit` (`customer_credit_id`) | RESTRICT | NO ACTION | credit_transfer_customer_credit_id_ref |
| `fk_credit_transfer_invoice_id` | `invoice_id` | `invoice` (`invoice_id`) | RESTRICT | NO ACTION | credit_transfer_invoice_id_ref |
| `fk_credit_transfer_authorized_by_staff_id` | `authorized_by_staff_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | credit_transfer_authorized_by_staff_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_credit_transfer_amount` | `amount > 0` | amount > 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_credit_transfer_customer_credit_id` | `customer_credit_id` | no | Lookup, joins and reporting |
| `ix_credit_transfer_invoice_id` | `invoice_id` | no | Lookup, joins and reporting |
| `ix_credit_transfer_authorized_by_staff_id` | `authorized_by_staff_id` | no | Lookup, joins and reporting |

### `loyalty_tier_rule`

Implements entity `loyalty_tier_rule`. Effective-dated, configurable thresholds and discounts for loyalty tiers.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `loyalty_tier_rule_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `tier` | `VARCHAR(40)` | NOT NULL | - | - | Tier |
| `min_spend` | `NUMERIC(18,2)` | NOT NULL | - | - | Min spend |
| `discount_percent` | `NUMERIC(18,2)` | NOT NULL | - | - | Discount percent |
| `effective_from` | `DATE` | NOT NULL | - | - | Effective from |
| `effective_to` | `DATE` | NULL | - | - | Effective to |

**Primary key:** `pk_loyalty_tier_rule` (`loyalty_tier_rule_id`)

**Foreign keys**

_None._

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_loyalty_tier_rule_tier_effective_from` | `tier`, `effective_from` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_loyalty_tier_rule_tier` | `tier IN ('silver', 'gold')` | Only valid tier values |
| `ck_loyalty_tier_rule_values` | `min_spend >= 0 AND discount_percent BETWEEN 0 AND 100` | min_spend >= 0 AND discount_percent BETWEEN 0 AND 100 |

**Indexes**

_None._

### `reminder`

Implements entity `reminder`. Scheduled appointment/vaccination reminder and delivery state.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `reminder_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `reminder_type` | `VARCHAR(40)` | NOT NULL | - | - | Reminder type |
| `scheduled_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Scheduled at |
| `channel` | `VARCHAR(40)` | NOT NULL | - | - | Channel |
| `status` | `VARCHAR(40)` | NOT NULL | - | - | Status |
| `sent_at` | `TIMESTAMPTZ` | NULL | - | - | Sent at |
| `idempotency_key` | `VARCHAR(255)` | NOT NULL | - | UNIQUE | Idempotency key |
| `owner_id` | `BIGINT` | NOT NULL | - | FK | Owner id |
| `pet_id` | `BIGINT` | NULL | - | FK | Pet id |
| `appointment_id` | `BIGINT` | NULL | - | FK | Appointment id |
| `vaccination_id` | `BIGINT` | NULL | - | FK | Vaccination id |

**Primary key:** `pk_reminder` (`reminder_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_reminder_owner_id` | `owner_id` | `owner` (`owner_id`) | RESTRICT | NO ACTION | reminder_owner_id_ref |
| `fk_reminder_pet_id` | `pet_id` | `pet` (`pet_id`) | RESTRICT | NO ACTION | reminder_pet_id_ref |
| `fk_reminder_appointment_id` | `appointment_id` | `appointment` (`appointment_id`) | RESTRICT | NO ACTION | reminder_appointment_id_ref |
| `fk_reminder_vaccination_id` | `vaccination_id` | `vaccination` (`vaccination_id`) | RESTRICT | NO ACTION | reminder_vaccination_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_reminder_idempotency_key` | `idempotency_key` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_reminder_reminder_type` | `reminder_type IN ('vaccination', 'appointment')` | Only valid reminder_type values |
| `ck_reminder_channel` | `channel IN ('sms', 'email', 'phone')` | Only valid channel values |
| `ck_reminder_status` | `status IN ('pending', 'sent', 'failed', 'cancelled', 'manual_follow_up', 'completed', 'delivery_unknown', 'needs_review')` | Only valid status values |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_reminder_owner_id` | `owner_id` | no | Lookup, joins and reporting |
| `ix_reminder_pet_id` | `pet_id` | no | Lookup, joins and reporting |
| `ix_reminder_appointment_id` | `appointment_id` | no | Lookup, joins and reporting |
| `ix_reminder_vaccination_id` | `vaccination_id` | no | Lookup, joins and reporting |
| `ix_reminder_status_scheduled_at` | `status`, `scheduled_at` | no | Lookup, joins and reporting |

### `reminder_attempt`

Implements entity `reminder_attempt`. Auditable attempt, manual call and uncertain delivery resolution.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `reminder_attempt_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `attempt_no` | `BIGINT` | NOT NULL | - | - | Attempt no |
| `attempted_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Attempted at |
| `channel` | `VARCHAR(40)` | NOT NULL | - | - | Channel |
| `outcome` | `VARCHAR(40)` | NOT NULL | - | - | Outcome |
| `external_reference` | `VARCHAR(255)` | NULL | - | - | External reference |
| `failure_reason` | `TEXT` | NULL | - | - | Failure reason |
| `reminder_id` | `BIGINT` | NOT NULL | - | FK | Reminder id |
| `staff_caller_id` | `BIGINT` | NULL | - | FK | Staff caller id |

**Primary key:** `pk_reminder_attempt` (`reminder_attempt_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_reminder_attempt_reminder_id` | `reminder_id` | `reminder` (`reminder_id`) | RESTRICT | NO ACTION | reminder_attempt_reminder_id_ref |
| `fk_reminder_attempt_staff_caller_id` | `staff_caller_id` | `staff` (`staff_id`) | RESTRICT | NO ACTION | reminder_attempt_staff_caller_id_ref |

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_reminder_attempt_reminder_id_attempt_no` | `reminder_id`, `attempt_no` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_reminder_attempt_channel` | `channel IN ('sms', 'email', 'phone')` | Only valid channel values |
| `ck_reminder_attempt_outcome` | `outcome IN ('sent', 'failed', 'unknown', 'reached', 'no_answer', 'unavailable')` | Only valid outcome values |
| `ck_reminder_attempt_attempt` | `attempt_no > 0` | attempt_no > 0 |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_reminder_attempt_reminder_id` | `reminder_id` | no | Lookup, joins and reporting |
| `ix_reminder_attempt_staff_caller_id` | `staff_caller_id` | no | Lookup, joins and reporting |

### `audit_event`

Implements entity `audit_event`. Append-only audit event for clinical and financial modifications.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `audit_event_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `target_table` | `VARCHAR(255)` | NOT NULL | - | - | Target table |
| `target_id` | `VARCHAR(255)` | NOT NULL | - | - | Target id |
| `action` | `VARCHAR(255)` | NOT NULL | - | - | Action |
| `occurred_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Occurred at |
| `before_snapshot` | `JSONB` | NULL | - | - | Before snapshot |
| `after_snapshot` | `JSONB` | NULL | - | - | After snapshot |
| `actor_account_id` | `BIGINT` | NULL | - | FK | Actor account id |

**Primary key:** `pk_audit_event` (`audit_event_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_audit_event_actor_account_id` | `actor_account_id` | `app_account` (`app_account_id`) | RESTRICT | NO ACTION | audit_event_actor_account_id_ref |

**Unique constraints**

_None._

**Check constraints**

_None._

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_audit_event_actor_account_id` | `actor_account_id` | no | Lookup, joins and reporting |

### `security_event`

Implements entity `security_event`. Attempted unauthorized access logged in an independent protected audit channel.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `security_event_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `target_table` | `VARCHAR(255)` | NULL | - | - | Target table |
| `target_id` | `VARCHAR(255)` | NULL | - | - | Target id |
| `action` | `VARCHAR(255)` | NOT NULL | - | - | Action |
| `occurred_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Occurred at |
| `outcome` | `VARCHAR(40)` | NOT NULL | - | - | Outcome |
| `reason` | `TEXT` | NULL | - | - | Reason |
| `actor_account_id` | `BIGINT` | NULL | - | FK | Actor account id |

**Primary key:** `pk_security_event` (`security_event_id`)

**Foreign keys**

| Name | Columns | References | ON DELETE | ON UPDATE | Relationship |
|---|---|---|---|---|---|
| `fk_security_event_actor_account_id` | `actor_account_id` | `app_account` (`app_account_id`) | RESTRICT | NO ACTION | security_event_actor_account_id_ref |

**Unique constraints**

_None._

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_security_event_outcome` | `outcome IN ('allowed', 'denied')` | Only valid outcome values |

**Indexes**

| Name | Columns | Unique | Purpose |
|---|---|---|---|
| `ix_security_event_actor_account_id` | `actor_account_id` | no | Lookup, joins and reporting |

### `legacy_import`

Implements entity `legacy_import`. Staging/reconciliation metadata for incomplete paper and spreadsheet migration.

**Columns**

| Column | Data type | Nullable | Default | Key | Description |
|---|---|---|---|---|---|
| `legacy_import_id` | `BIGINT` | NOT NULL | IDENTITY | PK | Primary identifier |
| `source_system` | `VARCHAR(255)` | NOT NULL | - | - | Source system |
| `original_record_id` | `VARCHAR(255)` | NOT NULL | - | - | Original record id |
| `record_type` | `VARCHAR(255)` | NOT NULL | - | - | Record type |
| `validation_status` | `VARCHAR(40)` | NOT NULL | - | - | Validation status |
| `missing_fields` | `TEXT` | NULL | - | - | Missing fields |
| `imported_at` | `TIMESTAMPTZ` | NOT NULL | - | - | Imported at |

**Primary key:** `pk_legacy_import` (`legacy_import_id`)

**Foreign keys**

_None._

**Unique constraints**

| Name | Columns |
|---|---|
| `uq_legacy_import_source_system_original_record_id_record_type` | `source_system`, `original_record_id`, `record_type` |

**Check constraints**

| Name | Expression | Description |
|---|---|---|
| `ck_legacy_import_validation_status` | `validation_status IN ('complete', 'incomplete', 'needs_review', 'rejected')` | Only valid validation_status values |

**Indexes**

_None._

## Relationship Implementation

How each relationship of the conceptual model is stored. Many-to-many relationships become junction tables.

| Relationship | Type | Implemented by |
|---|---|---|
| `branch_hours_branch_id_ref` | one-to-many | foreign key `fk_branch_hours_branch_id` on table `branch_hours` (columns branch_id) |
| `branch_closure_branch_id_ref` | one-to-many | foreign key `fk_branch_closure_branch_id` on table `branch_closure` (columns branch_id) |
| `staff_role_staff_id_ref` | one-to-many | foreign key `fk_staff_role_staff_id` on table `staff_role` (columns staff_id) |
| `staff_branch_assignment_staff_id_ref` | one-to-many | foreign key `fk_staff_branch_assignment_staff_id` on table `staff_branch_assignment` (columns staff_id) |
| `staff_branch_assignment_branch_id_ref` | one-to-many | foreign key `fk_staff_branch_assignment_branch_id` on table `staff_branch_assignment` (columns branch_id) |
| `veterinarian_staff_id_ref` | one-to-one | foreign key `fk_veterinarian_staff_id` on table `veterinarian` (columns staff_id) |
| `vet_specialty_veterinarian_id_ref` | one-to-many | foreign key `fk_vet_specialty_veterinarian_id` on table `vet_specialty` (columns veterinarian_id) |
| `vet_specialty_specialty_id_ref` | one-to-many | foreign key `fk_vet_specialty_specialty_id` on table `vet_specialty` (columns specialty_id) |
| `vet_schedule_veterinarian_id_ref` | one-to-many | foreign key `fk_vet_schedule_veterinarian_id` on table `vet_schedule` (columns veterinarian_id) |
| `vet_schedule_branch_id_ref` | one-to-many | foreign key `fk_vet_schedule_branch_id` on table `vet_schedule` (columns branch_id) |
| `branch_management_branch_id_ref` | one-to-many | foreign key `fk_branch_management_branch_id` on table `branch_management` (columns branch_id) |
| `branch_management_manager_staff_id_ref` | one-to-many | foreign key `fk_branch_management_manager_staff_id` on table `branch_management` (columns manager_staff_id) |
| `app_account_staff_id_ref` | one-to-one | foreign key `fk_app_account_staff_id` on table `app_account` (columns staff_id) |
| `clinical_access_grant_app_account_id_ref` | one-to-many | foreign key `fk_clinical_access_grant_app_account_id` on table `clinical_access_grant` (columns app_account_id) |
| `clinical_access_grant_pet_id_ref` | one-to-many | foreign key `fk_clinical_access_grant_pet_id` on table `clinical_access_grant` (columns pet_id) |
| `owner_phone_owner_id_ref` | one-to-many | foreign key `fk_owner_phone_owner_id` on table `owner_phone` (columns owner_id) |
| `owner_address_owner_id_ref` | one-to-many | foreign key `fk_owner_address_owner_id` on table `owner_address` (columns owner_id) |
| `owner_contact_permission_owner_id_ref` | one-to-many | foreign key `fk_owner_contact_permission_owner_id` on table `owner_contact_permission` (columns owner_id) |
| `breed_species_id_ref` | one-to-many | foreign key `fk_breed_species_id` on table `breed` (columns species_id) |
| `pet_species_id_ref` | one-to-many | foreign key `fk_pet_species_id` on table `pet` (columns species_id) |
| `pet_breed_id_ref` | one-to-many | foreign key `fk_pet_breed_id` on table `pet` (columns breed_id) |
| `pet_ownership_pet_id_ref` | one-to-many | foreign key `fk_pet_ownership_pet_id` on table `pet_ownership` (columns pet_id) |
| `pet_ownership_owner_id_ref` | one-to-many | foreign key `fk_pet_ownership_owner_id` on table `pet_ownership` (columns owner_id) |
| `pet_allergy_pet_id_ref` | one-to-many | foreign key `fk_pet_allergy_pet_id` on table `pet_allergy` (columns pet_id) |
| `weight_measurement_pet_id_ref` | one-to-many | foreign key `fk_weight_measurement_pet_id` on table `weight_measurement` (columns pet_id) |
| `appointment_pet_id_ref` | one-to-many | foreign key `fk_appointment_pet_id` on table `appointment` (columns pet_id) |
| `appointment_booking_owner_id_ref` | one-to-many | foreign key `fk_appointment_booking_owner_id` on table `appointment` (columns booking_owner_id) |
| `appointment_branch_id_ref` | one-to-many | foreign key `fk_appointment_branch_id` on table `appointment` (columns branch_id) |
| `appointment_booked_vet_id_ref` | one-to-many | foreign key `fk_appointment_booked_vet_id` on table `appointment` (columns booked_vet_id) |
| `appointment_effective_vet_id_ref` | one-to-many | foreign key `fk_appointment_effective_vet_id` on table `appointment` (columns effective_vet_id) |
| `appointment_actual_vet_id_ref` | one-to-many | foreign key `fk_appointment_actual_vet_id` on table `appointment` (columns actual_vet_id) |
| `appointment_change_appointment_id_ref` | one-to-many | foreign key `fk_appointment_change_appointment_id` on table `appointment_change` (columns appointment_id) |
| `appointment_change_changed_by_staff_id_ref` | one-to-many | foreign key `fk_appointment_change_changed_by_staff_id` on table `appointment_change` (columns changed_by_staff_id) |
| `scheduling_exception_appointment_id_ref` | one-to-one | foreign key `fk_scheduling_exception_appointment_id` on table `scheduling_exception` (columns appointment_id) |
| `scheduling_exception_authorized_by_staff_id_ref` | one-to-many | foreign key `fk_scheduling_exception_authorized_by_staff_id` on table `scheduling_exception` (columns authorized_by_staff_id) |
| `medical_record_appointment_id_ref` | one-to-one | foreign key `fk_medical_record_appointment_id` on table `medical_record` (columns appointment_id) |
| `medical_record_treating_vet_id_ref` | one-to-many | foreign key `fk_medical_record_treating_vet_id` on table `medical_record` (columns treating_vet_id) |
| `medical_amendment_medical_record_id_ref` | one-to-many | foreign key `fk_medical_amendment_medical_record_id` on table `medical_amendment` (columns medical_record_id) |
| `medical_amendment_amended_by_staff_id_ref` | one-to-many | foreign key `fk_medical_amendment_amended_by_staff_id` on table `medical_amendment` (columns amended_by_staff_id) |
| `clinical_follow_up_medical_record_id_ref` | one-to-many | foreign key `fk_clinical_follow_up_medical_record_id` on table `clinical_follow_up` (columns medical_record_id) |
| `record_diagnosis_medical_record_id_ref` | one-to-many | foreign key `fk_record_diagnosis_medical_record_id` on table `record_diagnosis` (columns medical_record_id) |
| `record_diagnosis_diagnosis_code_id_ref` | one-to-many | foreign key `fk_record_diagnosis_diagnosis_code_id` on table `record_diagnosis` (columns diagnosis_code_id) |
| `performed_procedure_medical_record_id_ref` | one-to-many | foreign key `fk_performed_procedure_medical_record_id` on table `performed_procedure` (columns medical_record_id) |
| `performed_procedure_procedure_catalog_id_ref` | one-to-many | foreign key `fk_performed_procedure_procedure_catalog_id` on table `performed_procedure` (columns procedure_catalog_id) |
| `procedure_assistant_performed_procedure_id_ref` | one-to-many | foreign key `fk_procedure_assistant_performed_procedure_id` on table `procedure_assistant` (columns performed_procedure_id) |
| `procedure_assistant_staff_id_ref` | one-to-many | foreign key `fk_procedure_assistant_staff_id` on table `procedure_assistant` (columns staff_id) |
| `vaccination_performed_procedure_id_ref` | one-to-one | foreign key `fk_vaccination_performed_procedure_id` on table `vaccination` (columns performed_procedure_id) |
| `prescription_medical_record_id_ref` | one-to-one | foreign key `fk_prescription_medical_record_id` on table `prescription` (columns medical_record_id) |
| `prescription_prescriber_vet_id_ref` | one-to-many | foreign key `fk_prescription_prescriber_vet_id` on table `prescription` (columns prescriber_vet_id) |
| `prescription_line_prescription_id_ref` | one-to-many | foreign key `fk_prescription_line_prescription_id` on table `prescription_line` (columns prescription_id) |
| `prescription_line_product_id_ref` | one-to-many | foreign key `fk_prescription_line_product_id` on table `prescription_line` (columns product_id) |
| `lab_test_parameter_lab_test_type_id_ref` | one-to-many | foreign key `fk_lab_test_parameter_lab_test_type_id` on table `lab_test_parameter` (columns lab_test_type_id) |
| `lab_test_parameter_lab_parameter_id_ref` | one-to-many | foreign key `fk_lab_test_parameter_lab_parameter_id` on table `lab_test_parameter` (columns lab_parameter_id) |
| `lab_order_medical_record_id_ref` | one-to-many | foreign key `fk_lab_order_medical_record_id` on table `lab_order` (columns medical_record_id) |
| `lab_order_lab_test_type_id_ref` | one-to-many | foreign key `fk_lab_order_lab_test_type_id` on table `lab_order` (columns lab_test_type_id) |
| `lab_order_ordered_by_vet_id_ref` | one-to-many | foreign key `fk_lab_order_ordered_by_vet_id` on table `lab_order` (columns ordered_by_vet_id) |
| `lab_result_lab_order_id_ref` | one-to-many | foreign key `fk_lab_result_lab_order_id` on table `lab_result` (columns lab_order_id) |
| `lab_result_lab_test_parameter_id_ref` | one-to-many | foreign key `fk_lab_result_lab_test_parameter_id` on table `lab_result` (columns lab_test_parameter_id) |
| `clinical_attachment_medical_record_id_ref` | one-to-many | foreign key `fk_clinical_attachment_medical_record_id` on table `clinical_attachment` (columns medical_record_id) |
| `clinical_attachment_lab_order_id_ref` | one-to-many | foreign key `fk_clinical_attachment_lab_order_id` on table `clinical_attachment` (columns lab_order_id) |
| `clinical_attachment_uploaded_by_staff_id_ref` | one-to-many | foreign key `fk_clinical_attachment_uploaded_by_staff_id` on table `clinical_attachment` (columns uploaded_by_staff_id) |
| `supplier_product_supplier_id_ref` | one-to-many | foreign key `fk_supplier_product_supplier_id` on table `supplier_product` (columns supplier_id) |
| `supplier_product_product_id_ref` | one-to-many | foreign key `fk_supplier_product_product_id` on table `supplier_product` (columns product_id) |
| `inventory_batch_product_id_ref` | one-to-many | foreign key `fk_inventory_batch_product_id` on table `inventory_batch` (columns product_id) |
| `inventory_batch_supplier_id_ref` | one-to-many | foreign key `fk_inventory_batch_supplier_id` on table `inventory_batch` (columns supplier_id) |
| `branch_batch_stock_branch_id_ref` | one-to-many | foreign key `fk_branch_batch_stock_branch_id` on table `branch_batch_stock` (columns branch_id) |
| `branch_batch_stock_inventory_batch_id_ref` | one-to-many | foreign key `fk_branch_batch_stock_inventory_batch_id` on table `branch_batch_stock` (columns inventory_batch_id) |
| `branch_item_setting_branch_id_ref` | one-to-many | foreign key `fk_branch_item_setting_branch_id` on table `branch_item_setting` (columns branch_id) |
| `branch_item_setting_product_id_ref` | one-to-many | foreign key `fk_branch_item_setting_product_id` on table `branch_item_setting` (columns product_id) |
| `stock_transfer_source_branch_id_ref` | one-to-many | foreign key `fk_stock_transfer_source_branch_id` on table `stock_transfer` (columns source_branch_id) |
| `stock_transfer_dest_branch_id_ref` | one-to-many | foreign key `fk_stock_transfer_dest_branch_id` on table `stock_transfer` (columns dest_branch_id) |
| `stock_transfer_created_by_staff_id_ref` | one-to-many | foreign key `fk_stock_transfer_created_by_staff_id` on table `stock_transfer` (columns created_by_staff_id) |
| `stock_movement_branch_id_ref` | one-to-many | foreign key `fk_stock_movement_branch_id` on table `stock_movement` (columns branch_id) |
| `stock_movement_inventory_batch_id_ref` | one-to-many | foreign key `fk_stock_movement_inventory_batch_id` on table `stock_movement` (columns inventory_batch_id) |
| `stock_movement_handled_by_staff_id_ref` | one-to-many | foreign key `fk_stock_movement_handled_by_staff_id` on table `stock_movement` (columns handled_by_staff_id) |
| `stock_movement_stock_transfer_id_ref` | one-to-many | foreign key `fk_stock_movement_stock_transfer_id` on table `stock_movement` (columns stock_transfer_id) |
| `stock_movement_performed_procedure_id_ref` | one-to-many | foreign key `fk_stock_movement_performed_procedure_id` on table `stock_movement` (columns performed_procedure_id) |
| `inventory_return_stock_movement_id_ref` | one-to-one | foreign key `fk_inventory_return_stock_movement_id` on table `inventory_return` (columns stock_movement_id) |
| `product_price_history_product_id_ref` | one-to-many | foreign key `fk_product_price_history_product_id` on table `product_price_history` (columns product_id) |
| `procedure_price_history_procedure_catalog_id_ref` | one-to-many | foreign key `fk_procedure_price_history_procedure_catalog_id` on table `procedure_price_history` (columns procedure_catalog_id) |
| `vaccination_vaccine_product_id_ref` | one-to-many | foreign key `fk_vaccination_vaccine_product_id` on table `vaccination` (columns vaccine_product_id) |
| `vaccination_batch_id_ref` | one-to-many | foreign key `fk_vaccination_batch_id` on table `vaccination` (columns batch_id) |
| `invoice_branch_id_ref` | one-to-many | foreign key `fk_invoice_branch_id` on table `invoice` (columns branch_id) |
| `invoice_appointment_id_ref` | one-to-many | foreign key `fk_invoice_appointment_id` on table `invoice` (columns appointment_id) |
| `invoice_billed_owner_id_ref` | one-to-many | foreign key `fk_invoice_billed_owner_id` on table `invoice` (columns billed_owner_id) |
| `invoice_replaces_invoice` | one-to-many | foreign key `fk_invoice_replaces_invoice_id` on table `invoice` (columns replaces_invoice_id) |
| `invoice_line_invoice_id_ref` | one-to-many | foreign key `fk_invoice_line_invoice_id` on table `invoice_line` (columns invoice_id) |
| `invoice_line_procedure_catalog_id_ref` | one-to-many | foreign key `fk_invoice_line_procedure_catalog_id` on table `invoice_line` (columns procedure_catalog_id) |
| `invoice_line_product_id_ref` | one-to-many | foreign key `fk_invoice_line_product_id` on table `invoice_line` (columns product_id) |
| `stock_movement_invoice_line_id_ref` | one-to-many | foreign key `fk_stock_movement_invoice_line_id` on table `stock_movement` (columns invoice_line_id) |
| `payment_invoice_id_ref` | one-to-many | foreign key `fk_payment_invoice_id` on table `payment` (columns invoice_id) |
| `payment_received_by_staff_id_ref` | one-to-many | foreign key `fk_payment_received_by_staff_id` on table `payment` (columns received_by_staff_id) |
| `payment_allocation_payment_id_ref` | one-to-many | foreign key `fk_payment_allocation_payment_id` on table `payment_allocation` (columns payment_id) |
| `payment_allocation_invoice_id_ref` | one-to-many | foreign key `fk_payment_allocation_invoice_id` on table `payment_allocation` (columns invoice_id) |
| `financial_adjustment_invoice_id_ref` | one-to-many | foreign key `fk_financial_adjustment_invoice_id` on table `financial_adjustment` (columns invoice_id) |
| `financial_adjustment_authorized_by_staff_id_ref` | one-to-many | foreign key `fk_financial_adjustment_authorized_by_staff_id` on table `financial_adjustment` (columns authorized_by_staff_id) |
| `refund_payment_id_ref` | one-to-many | foreign key `fk_refund_payment_id` on table `refund` (columns payment_id) |
| `refund_authorized_by_staff_id_ref` | one-to-many | foreign key `fk_refund_authorized_by_staff_id` on table `refund` (columns authorized_by_staff_id) |
| `customer_credit_owner_id_ref` | one-to-many | foreign key `fk_customer_credit_owner_id` on table `customer_credit` (columns owner_id) |
| `customer_credit_payment_id_ref` | one-to-many | foreign key `fk_customer_credit_payment_id` on table `customer_credit` (columns payment_id) |
| `credit_transfer_customer_credit_id_ref` | one-to-many | foreign key `fk_credit_transfer_customer_credit_id` on table `credit_transfer` (columns customer_credit_id) |
| `credit_transfer_invoice_id_ref` | one-to-many | foreign key `fk_credit_transfer_invoice_id` on table `credit_transfer` (columns invoice_id) |
| `credit_transfer_authorized_by_staff_id_ref` | one-to-many | foreign key `fk_credit_transfer_authorized_by_staff_id` on table `credit_transfer` (columns authorized_by_staff_id) |
| `reminder_owner_id_ref` | one-to-many | foreign key `fk_reminder_owner_id` on table `reminder` (columns owner_id) |
| `reminder_pet_id_ref` | one-to-many | foreign key `fk_reminder_pet_id` on table `reminder` (columns pet_id) |
| `reminder_appointment_id_ref` | one-to-many | foreign key `fk_reminder_appointment_id` on table `reminder` (columns appointment_id) |
| `reminder_vaccination_id_ref` | one-to-many | foreign key `fk_reminder_vaccination_id` on table `reminder` (columns vaccination_id) |
| `reminder_attempt_reminder_id_ref` | one-to-many | foreign key `fk_reminder_attempt_reminder_id` on table `reminder_attempt` (columns reminder_id) |
| `reminder_attempt_staff_caller_id_ref` | one-to-many | foreign key `fk_reminder_attempt_staff_caller_id` on table `reminder_attempt` (columns staff_caller_id) |
| `audit_event_actor_account_id_ref` | one-to-many | foreign key `fk_audit_event_actor_account_id` on table `audit_event` (columns actor_account_id) |
| `security_event_actor_account_id_ref` | one-to-many | foreign key `fk_security_event_actor_account_id` on table `security_event` (columns actor_account_id) |
| `weight_measurement_medical_record_id_ref` | one-to-many | foreign key `fk_weight_measurement_medical_record_id` on table `weight_measurement` (columns medical_record_id) |
| `clinical_access_grant_appointment_id_ref` | one-to-many | foreign key `fk_clinical_access_grant_appointment_id` on table `clinical_access_grant` (columns appointment_id) |

## Business Rule Enforcement

| Rule | Mechanism | Implemented by | Note | Description |
|---|---|---|---|---|
| `staff_unique` | schema | uq_staff_national_id | - | National IDs of staff members are unique. |
| `vet_license` | schema | uq_veterinarian_license_number | - | Veterinarian license number is globally unique. |
| `owner_id_unique` | schema | uq_owner_national_id | - | Owner government ID is globally unique. |
| `microchip_unique` | schema | uq_pet_microchip | - | Known pet microchips are globally unique; NULL indicates unknown. |
| `sku_unique` | schema | uq_product_sku | - | Product SKUs are globally unique. |
| `appt_duration` | schema | ck_appointment_duration | - | Appointments last exactly 15, 30 or 60 minutes. |
| `medical_one` | schema | uq_medical_record_appointment_id | - | At most one medical record belongs to one appointment. |
| `prescription_one` | schema | uq_prescription_medical_record_id | - | At most one prescription exists for a medical record. |
| `batch_stock_nonnegative` | schema | ck_branch_batch_stock_stock | - | Available and quarantined stock quantities cannot be negative. |
| `valid_payment` | schema | ck_payment_amount | - | Payment amounts must be positive. |
| `reminder_unique` | schema | uq_reminder_idempotency_key | - | Reminder idempotency keys must be unique. |
| `per_branch_invoice_sequence` | schema | uq_invoice_branch_id_invoice_year_sequence_no | - | Invoice branch/year sequence is unique. |
| `no_neg_amounts` | schema | ck_invoice_money | - | Invoice total, tax and discount values must not be negative. |
| `unique_lab_version` | schema | uq_lab_result_lab_order_id_lab_test_parameter_id_version_number | - | Each parameter observation version per order is unique. |
| `primary_ownership` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Exactly one active primary owner per owned pet, allow documented ownerless emergency pets. |
| `primary_phone` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Every owner with phone numbers has exactly one active primary phone. |
| `primary_address` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Owners may keep multiple addresses with one active primary. |
| `breed_species` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Pet breed must belong to the selected species. |
| `employment_assignment` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Staff are assigned to at least one branch while employed and may have additional roles. |
| `branch_manager` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Every operational branch has exactly one assigned active manager, preserving handover history. |
| `vet_schedule_no_overlap` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Effective-dated veterinarian schedules cannot overlap across branches for the same vet. |
| `booked_owner_valid` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Non-emergency booking owners have a valid ownership interval for that pet. |
| `booking_window` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Appointments must fit active vet shifts, branch hours and closures unless an audited emergency exception exists. |
| `nonoverlap_vet` | trigger | - | Use PostgreSQL btree_gist GiST exclusion constraint on effective_vet_id and half-open tstzrange(start,end), for active/completed statuses; add concurrently safe validation. | Scheduled, confirmed and completed appointments cannot overlap for the effective veterinarian across branches. |
| `nonoverlap_pet` | trigger | - | Use PostgreSQL btree_gist GiST exclusion constraint on pet_id and half-open tstzrange(start,end) for active/completed statuses. | Scheduled, confirmed and completed appointments cannot overlap for the same pet. |
| `booked_actual_vet` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Assignment changes atomically switch reservation while preserving original booked vet. |
| `status_transitions` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Appointment statuses follow valid transitions and completed status cannot be reopened. |
| `record_completion` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | A completed appointment has exactly one medical record, created transactionally. |
| `clinical_authorship` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | The actual treating vet signs the medical record; historical amendments are append-only. |
| `lab_parameter_matches_order` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Every lab result parameter must belong to its order test type. |
| `vaccination_batch` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Vaccination product must equal the stock batch product and not be expired at administration. |
| `prescription_medicine` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Prescription lines reference medicine products, preserving prescribed vs dispensed totals. |
| `fefo` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Stock use/sales allocate eligible batches in earliest expiry order and exclude expired or quarantined stock. |
| `inventory_atomic` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | All stock mutations must be serialized per branch/batch to avoid negative balances and duplicate consumption. |
| `transfer_atomic` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Transfers produce paired source/destination entries in one transaction preserving batch identity. |
| `returns_quarantine` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Unsafe returns are quarantined until approved disposition, not automatically resalable. |
| `price_effective` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Catalog price history has non-overlapping effective intervals for each item/procedure. |
| `invoice_current_one` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | At most one non-cancelled invoice exists per appointment; replacements preserve cancelled history. |
| `invoice_issued_immutable` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Issued invoice lines, amounts and prices cannot be directly modified; corrections create credit/reversal and replacement. |
| `invoice_line_math` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Apply ordered discounts, allocate remainders deterministically and compute tax with two-decimal rounding. |
| `no_overpayment` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Atomic payments/credits/refunds/transfers cannot exceed collected or outstanding invoice balances. |
| `invoice_credit_nondup` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Cancellations reverse only remaining uncredited billed revenue, not earlier credit adjustments twice. |
| `loyalty_rolling` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Loyalty tiers use rolling 12-month net invoice spending excluding tax, without counting reversals twice. |
| `reminder_target` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Appointment/vaccine reminders target current authorized owner and avoid duplicates. |
| `reminder_retry` | application | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Unknown provider outcomes require idempotent retry or manual review, never blind duplicate sending. |
| `sensitive_rls` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Staff branch and clinical access policies restrict cross-branch data, salary and sensitive owner information. |
| `append_only_audit` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | All medical and financial changes are auditable with actor and timestamps; security rejects logged outside rolled-back transaction. |
| `medical_retention` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Medical records are retained 10 years or longer, no physical deletion. |
| `migration_legacy` | application | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Incomplete legacy records remain staged, flagged and unmodified until reconciled. |
| `anonymous_emergency` | trigger | - | Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement. | Authorized emergency encounters may proceed without an owner and may be clinic-funded. |

## Relational Schema Diagram

One box per table. `PK` primary key, `FK` foreign key, `UK` single-column unique key. Solid lines: the foreign key is part of the child's primary key; dashed lines: it is not. A circle on the parent side means the foreign key is nullable.

```mermaid
erDiagram
    branch {
        BIGINT branch_id PK "identity"
        VARCHAR(255) name UK
        TEXT address
        VARCHAR(255) phone
        VARCHAR(255) timezone
        VARCHAR(40) status
    }
    branch_hours {
        BIGINT branch_hours_id PK "identity"
        BIGINT weekday
        TIME opens_at
        TIME closes_at
        BOOLEAN closes_next_day
        DATE effective_from
        DATE effective_to "nullable"
        BIGINT branch_id FK
    }
    branch_closure {
        BIGINT branch_closure_id PK "identity"
        TIMESTAMPTZ start_at
        TIMESTAMPTZ end_at
        TEXT reason
        BIGINT branch_id FK
    }
    staff {
        BIGINT staff_id PK "identity"
        VARCHAR(255) full_name
        VARCHAR(255) national_id UK
        VARCHAR(255) phone
        VARCHAR(255) email "nullable"
        DATE hire_date
        DATE employment_end "nullable"
        NUMERIC(18_2) salary
        VARCHAR(40) primary_role
        BOOLEAN active
    }
    staff_role {
        BIGINT staff_role_id PK "identity"
        VARCHAR(40) role_name
        DATE valid_from
        DATE valid_to "nullable"
        BIGINT staff_id FK
    }
    staff_branch_assignment {
        BIGINT staff_branch_assignment_id PK "identity"
        DATE start_date
        DATE end_date "nullable"
        BIGINT staff_id FK
        BIGINT branch_id FK
    }
    veterinarian {
        BIGINT veterinarian_id PK "identity"
        VARCHAR(255) license_number UK
        INTEGER years_experience
        BIGINT staff_id FK, UK
    }
    specialty {
        BIGINT specialty_id PK "identity"
        VARCHAR(255) name UK
        TEXT description "nullable"
    }
    vet_specialty {
        BIGINT vet_specialty_id PK "identity"
        DATE assigned_on
        BIGINT veterinarian_id FK
        BIGINT specialty_id FK
    }
    vet_schedule {
        BIGINT vet_schedule_id PK "identity"
        BIGINT weekday
        TIME start_time
        TIME end_time
        BOOLEAN ends_next_day
        DATE effective_from
        DATE effective_to "nullable"
        BIGINT veterinarian_id FK
        BIGINT branch_id FK
    }
    branch_management {
        BIGINT branch_management_id PK "identity"
        TIMESTAMPTZ starts_at
        TIMESTAMPTZ ends_at "nullable"
        BOOLEAN interim
        BIGINT branch_id FK
        BIGINT manager_staff_id FK
    }
    app_account {
        BIGINT app_account_id PK "identity"
        VARCHAR(255) username UK
        VARCHAR(255) credential_hash "nullable"
        TIMESTAMPTZ last_login "nullable"
        VARCHAR(40) status
        BIGINT staff_id FK, UK
    }
    role_permission {
        BIGINT role_permission_id PK "identity"
        VARCHAR(255) role_name
        VARCHAR(255) permission_code
        VARCHAR(40) access_scope
    }
    clinical_access_grant {
        BIGINT clinical_access_grant_id PK "identity"
        TIMESTAMPTZ starts_at
        TIMESTAMPTZ ends_at
        TEXT reason
        VARCHAR(40) status
        BIGINT app_account_id FK
        BIGINT pet_id FK
        BIGINT appointment_id FK "nullable"
    }
    owner {
        BIGINT owner_id PK "identity"
        VARCHAR(255) full_name
        VARCHAR(255) national_id UK
        VARCHAR(255) email "nullable"
        VARCHAR(40) preferred_contact
        DATE registered_on
        VARCHAR(40) loyalty_tier
        BOOLEAN active
    }
    owner_phone {
        BIGINT owner_phone_id PK "identity"
        VARCHAR(255) phone_number
        BOOLEAN is_primary
        BOOLEAN active
        BIGINT owner_id FK
    }
    owner_address {
        BIGINT owner_address_id PK "identity"
        TEXT address
        BOOLEAN is_primary
        DATE starts_on
        DATE ends_on "nullable"
        BIGINT owner_id FK
    }
    owner_contact_permission {
        BIGINT owner_contact_permission_id PK "identity"
        VARCHAR(40) channel
        BOOLEAN allowed
        DATE effective_on
        BIGINT owner_id FK
    }
    species {
        BIGINT species_id PK "identity"
        VARCHAR(255) name UK
    }
    breed {
        BIGINT breed_id PK "identity"
        VARCHAR(255) name
        BIGINT species_id FK
    }
    pet {
        BIGINT pet_id PK "identity"
        VARCHAR(255) name
        VARCHAR(40) sex
        DATE birth_date "nullable"
        BOOLEAN birth_approximate
        VARCHAR(255) color "nullable"
        BOOLEAN neutered "nullable"
        VARCHAR(255) microchip UK "nullable"
        DATE deceased_on "nullable"
        VARCHAR(40) allergy_status
        VARCHAR(40) ownership_status
        BOOLEAN active
        BIGINT species_id FK
        BIGINT breed_id FK "nullable"
    }
    pet_ownership {
        BIGINT pet_ownership_id PK "identity"
        DATE starts_on
        DATE ends_on "nullable"
        BOOLEAN is_primary
        BIGINT pet_id FK
        BIGINT owner_id FK
    }
    pet_allergy {
        BIGINT pet_allergy_id PK "identity"
        TEXT allergen
        VARCHAR(40) severity
        TEXT notes "nullable"
        DATE first_noted_on "nullable"
        BIGINT pet_id FK
    }
    weight_measurement {
        BIGINT weight_measurement_id PK "identity"
        TIMESTAMPTZ measured_at
        NUMERIC(18_3) weight_kg
        BIGINT pet_id FK
        BIGINT medical_record_id FK "nullable"
    }
    appointment {
        BIGINT appointment_id PK "identity"
        TIMESTAMPTZ starts_at
        BIGINT duration_minutes
        TEXT reason
        VARCHAR(40) status
        BOOLEAN is_emergency
        TIMESTAMPTZ created_at
        VARCHAR(40) booked_source
        TEXT cancel_reason "nullable"
        VARCHAR(40) cancel_initiator "nullable"
        BIGINT pet_id FK
        BIGINT booking_owner_id FK "nullable"
        BIGINT branch_id FK
        BIGINT booked_vet_id FK
        BIGINT effective_vet_id FK
        BIGINT actual_vet_id FK "nullable"
    }
    appointment_change {
        BIGINT appointment_change_id PK "identity"
        VARCHAR(40) change_type
        TIMESTAMPTZ changed_at
        TEXT reason
        JSONB old_values "nullable"
        JSONB new_values "nullable"
        BIGINT appointment_id FK
        BIGINT changed_by_staff_id FK "nullable"
    }
    scheduling_exception {
        BIGINT scheduling_exception_id PK "identity"
        TEXT reason
        TIMESTAMPTZ authorized_at
        VARCHAR(40) exception_type
        BIGINT appointment_id FK, UK
        BIGINT authorized_by_staff_id FK
    }
    medical_record {
        BIGINT medical_record_id PK "identity"
        TEXT chief_complaint
        TEXT symptoms "nullable"
        NUMERIC(18_2) temperature_c "nullable"
        NUMERIC(18_3) weight_kg "nullable"
        TEXT treatment_notes "nullable"
        DATE followup_on "nullable"
        VARCHAR(40) status
        TIMESTAMPTZ created_at
        TIMESTAMPTZ finalized_at "nullable"
        BIGINT appointment_id FK, UK
        BIGINT treating_vet_id FK
    }
    medical_amendment {
        BIGINT medical_amendment_id PK "identity"
        VARCHAR(255) section_name
        TEXT old_value "nullable"
        TEXT new_value
        TEXT reason
        TIMESTAMPTZ amended_at
        BIGINT medical_record_id FK
        BIGINT amended_by_staff_id FK
    }
    clinical_follow_up {
        BIGINT clinical_follow_up_id PK "identity"
        DATE recommended_on "nullable"
        TEXT notes
        TIMESTAMPTZ created_at
        BIGINT medical_record_id FK
    }
    diagnosis_code {
        BIGINT diagnosis_code_id PK "identity"
        VARCHAR(255) code UK
        TEXT description
    }
    record_diagnosis {
        BIGINT record_diagnosis_id PK "identity"
        BOOLEAN is_primary
        TEXT notes "nullable"
        BIGINT medical_record_id FK
        BIGINT diagnosis_code_id FK
    }
    procedure_catalog {
        BIGINT procedure_catalog_id PK "identity"
        VARCHAR(255) name UK
        VARCHAR(255) category
        NUMERIC(18_4) standard_price
        BOOLEAN active
    }
    performed_procedure {
        BIGINT performed_procedure_id PK "identity"
        TIMESTAMPTZ performed_at
        NUMERIC(18_3) qty
        NUMERIC(18_4) unit_price
        TEXT notes "nullable"
        BIGINT medical_record_id FK
        BIGINT procedure_catalog_id FK
    }
    procedure_assistant {
        BIGINT procedure_assistant_id PK "identity"
        VARCHAR(40) assistant_role
        BIGINT performed_procedure_id FK
        BIGINT staff_id FK
    }
    vaccination {
        BIGINT vaccination_id PK "identity"
        DATE administered_on
        DATE next_due_on
        BIGINT performed_procedure_id FK, UK
        BIGINT vaccine_product_id FK
        BIGINT batch_id FK
    }
    prescription {
        BIGINT prescription_id PK "identity"
        TIMESTAMPTZ prescribed_at
        TEXT notes "nullable"
        BIGINT medical_record_id FK, UK
        BIGINT prescriber_vet_id FK
    }
    prescription_line {
        BIGINT prescription_line_id PK "identity"
        NUMERIC(18_3) dose_amount
        VARCHAR(255) dose_unit
        VARCHAR(255) frequency
        BIGINT duration_days
        NUMERIC(18_3) prescribed_qty
        VARCHAR(255) quantity_unit
        TEXT instructions "nullable"
        BIGINT prescription_id FK
        BIGINT product_id FK
    }
    lab_test_type {
        BIGINT lab_test_type_id PK "identity"
        VARCHAR(255) name UK
        TEXT description "nullable"
    }
    lab_parameter {
        BIGINT lab_parameter_id PK "identity"
        VARCHAR(255) name UK
        VARCHAR(40) value_kind
        VARCHAR(255) default_unit "nullable"
    }
    lab_test_parameter {
        BIGINT lab_test_parameter_id PK "identity"
        NUMERIC(18_2) reference_low "nullable"
        NUMERIC(18_2) reference_high "nullable"
        TEXT reference_text "nullable"
        VARCHAR(255) unit "nullable"
        BIGINT display_order
        BIGINT lab_test_type_id FK
        BIGINT lab_parameter_id FK
    }
    lab_order {
        BIGINT lab_order_id PK "identity"
        TIMESTAMPTZ ordered_at
        VARCHAR(40) status
        VARCHAR(255) external_reference "nullable"
        BIGINT medical_record_id FK
        BIGINT lab_test_type_id FK
        BIGINT ordered_by_vet_id FK
    }
    lab_result {
        BIGINT lab_result_id PK "identity"
        NUMERIC(18_2) numeric_value "nullable"
        TEXT text_value "nullable"
        VARCHAR(255) unit "nullable"
        NUMERIC(18_2) reference_low "nullable"
        NUMERIC(18_2) reference_high "nullable"
        TEXT reference_text "nullable"
        TIMESTAMPTZ measured_at
        BIGINT version_number
        VARCHAR(40) status
        BIGINT lab_order_id FK
        BIGINT lab_test_parameter_id FK
    }
    clinical_attachment {
        BIGINT clinical_attachment_id PK "identity"
        TEXT file_path
        VARCHAR(255) file_type
        BIGINT file_size_bytes
        TIMESTAMPTZ uploaded_at
        BIGINT medical_record_id FK
        BIGINT lab_order_id FK "nullable"
        BIGINT uploaded_by_staff_id FK
    }
    product {
        BIGINT product_id PK "identity"
        VARCHAR(255) sku UK
        VARCHAR(255) name
        VARCHAR(40) category
        VARCHAR(255) unit
        VARCHAR(255) manufacturer "nullable"
        NUMERIC(18_4) default_price
        VARCHAR(255) active_ingredient "nullable"
        BOOLEAN prescription_only
        BOOLEAN active
    }
    supplier {
        BIGINT supplier_id PK "identity"
        VARCHAR(255) name UK
        VARCHAR(255) contact_person "nullable"
        VARCHAR(255) phone "nullable"
        VARCHAR(255) email "nullable"
        TEXT address "nullable"
    }
    supplier_product {
        BIGINT supplier_product_id PK "identity"
        VARCHAR(255) supplier_code "nullable"
        BIGINT supplier_id FK
        BIGINT product_id FK
    }
    inventory_batch {
        BIGINT inventory_batch_id PK "identity"
        VARCHAR(255) batch_number "nullable"
        DATE expiry_on "nullable"
        DATE purchase_on
        NUMERIC(18_4) purchase_price
        BIGINT product_id FK
        BIGINT supplier_id FK "nullable"
    }
    branch_batch_stock {
        BIGINT branch_batch_stock_id PK "identity"
        NUMERIC(18_3) available_qty
        NUMERIC(18_3) quarantined_qty
        BIGINT branch_id FK
        BIGINT inventory_batch_id FK
    }
    branch_item_setting {
        BIGINT branch_item_setting_id PK "identity"
        NUMERIC(18_3) reorder_qty
        BIGINT branch_id FK
        BIGINT product_id FK
    }
    stock_transfer {
        BIGINT stock_transfer_id PK "identity"
        TIMESTAMPTZ requested_at
        TIMESTAMPTZ completed_at "nullable"
        VARCHAR(40) status
        TEXT reason "nullable"
        BIGINT source_branch_id FK
        BIGINT dest_branch_id FK
        BIGINT created_by_staff_id FK
    }
    stock_movement {
        BIGINT stock_movement_id PK "identity"
        VARCHAR(40) movement_type
        NUMERIC(18_3) qty_delta
        TIMESTAMPTZ occurred_at
        TEXT reason "nullable"
        BIGINT branch_id FK
        BIGINT inventory_batch_id FK
        BIGINT handled_by_staff_id FK
        BIGINT stock_transfer_id FK "nullable"
        BIGINT performed_procedure_id FK "nullable"
        BIGINT invoice_line_id FK "nullable"
    }
    inventory_return {
        BIGINT inventory_return_id PK "identity"
        TIMESTAMPTZ returned_at
        VARCHAR(40) condition
        VARCHAR(40) disposition
        TEXT reason
        BIGINT stock_movement_id FK, UK
    }
    product_price_history {
        BIGINT product_price_history_id PK "identity"
        NUMERIC(18_2) price
        DATE effective_from
        DATE effective_to "nullable"
        BIGINT product_id FK
    }
    procedure_price_history {
        BIGINT procedure_price_history_id PK "identity"
        NUMERIC(18_2) price
        DATE effective_from
        DATE effective_to "nullable"
        BIGINT procedure_catalog_id FK
    }
    invoice {
        BIGINT invoice_id PK "identity"
        VARCHAR(255) invoice_number UK
        BIGINT invoice_year
        BIGINT sequence_no
        TIMESTAMPTZ issued_at "nullable"
        TIMESTAMPTZ created_at
        VARCHAR(40) status
        VARCHAR(40) billing_responsibility
        VARCHAR(40) discount_type
        NUMERIC(18_2) discount_value
        NUMERIC(18_2) tax_total
        NUMERIC(18_2) invoice_total
        VARCHAR(40) applied_loyalty_tier
        BIGINT branch_id FK
        BIGINT appointment_id FK "nullable"
        BIGINT billed_owner_id FK "nullable"
        BIGINT replaces_invoice_id FK "nullable"
    }
    invoice_line {
        BIGINT invoice_line_id PK "identity"
        VARCHAR(40) line_type
        TEXT description
        NUMERIC(18_3) qty
        NUMERIC(18_4) unit_price
        NUMERIC(18_2) line_discount
        NUMERIC(18_2) invoice_discount_allocated
        NUMERIC(18_2) tax_rate
        NUMERIC(18_2) tax_amount
        NUMERIC(18_2) line_total
        BIGINT invoice_id FK
        BIGINT procedure_catalog_id FK "nullable"
        BIGINT product_id FK "nullable"
    }
    payment {
        BIGINT payment_id PK "identity"
        TIMESTAMPTZ paid_at
        NUMERIC(18_2) amount
        VARCHAR(40) method
        VARCHAR(255) reference_number "nullable"
        BIGINT invoice_id FK
        BIGINT received_by_staff_id FK
    }
    payment_allocation {
        BIGINT payment_allocation_id PK "identity"
        NUMERIC(18_2) amount
        TIMESTAMPTZ allocated_at
        BIGINT payment_id FK
        BIGINT invoice_id FK
    }
    financial_adjustment {
        BIGINT financial_adjustment_id PK "identity"
        VARCHAR(40) adjustment_type
        NUMERIC(18_2) amount
        TIMESTAMPTZ effective_at
        TEXT reason
        BIGINT invoice_id FK
        BIGINT authorized_by_staff_id FK
    }
    refund {
        BIGINT refund_id PK "identity"
        TIMESTAMPTZ refunded_at
        NUMERIC(18_2) amount
        TEXT reason
        BIGINT payment_id FK
        BIGINT authorized_by_staff_id FK
    }
    customer_credit {
        BIGINT customer_credit_id PK "identity"
        NUMERIC(18_2) amount_available
        TIMESTAMPTZ created_at
        BIGINT owner_id FK
        BIGINT payment_id FK
    }
    credit_transfer {
        BIGINT credit_transfer_id PK "identity"
        NUMERIC(18_2) amount
        TIMESTAMPTZ transferred_at
        BIGINT customer_credit_id FK
        BIGINT invoice_id FK
        BIGINT authorized_by_staff_id FK
    }
    loyalty_tier_rule {
        BIGINT loyalty_tier_rule_id PK "identity"
        VARCHAR(40) tier
        NUMERIC(18_2) min_spend
        NUMERIC(18_2) discount_percent
        DATE effective_from
        DATE effective_to "nullable"
    }
    reminder {
        BIGINT reminder_id PK "identity"
        VARCHAR(40) reminder_type
        TIMESTAMPTZ scheduled_at
        VARCHAR(40) channel
        VARCHAR(40) status
        TIMESTAMPTZ sent_at "nullable"
        VARCHAR(255) idempotency_key UK
        BIGINT owner_id FK
        BIGINT pet_id FK "nullable"
        BIGINT appointment_id FK "nullable"
        BIGINT vaccination_id FK "nullable"
    }
    reminder_attempt {
        BIGINT reminder_attempt_id PK "identity"
        BIGINT attempt_no
        TIMESTAMPTZ attempted_at
        VARCHAR(40) channel
        VARCHAR(40) outcome
        VARCHAR(255) external_reference "nullable"
        TEXT failure_reason "nullable"
        BIGINT reminder_id FK
        BIGINT staff_caller_id FK "nullable"
    }
    audit_event {
        BIGINT audit_event_id PK "identity"
        VARCHAR(255) target_table
        VARCHAR(255) target_id
        VARCHAR(255) action
        TIMESTAMPTZ occurred_at
        JSONB before_snapshot "nullable"
        JSONB after_snapshot "nullable"
        BIGINT actor_account_id FK "nullable"
    }
    security_event {
        BIGINT security_event_id PK "identity"
        VARCHAR(255) target_table "nullable"
        VARCHAR(255) target_id "nullable"
        VARCHAR(255) action
        TIMESTAMPTZ occurred_at
        VARCHAR(40) outcome
        TEXT reason "nullable"
        BIGINT actor_account_id FK "nullable"
    }
    legacy_import {
        BIGINT legacy_import_id PK "identity"
        VARCHAR(255) source_system
        VARCHAR(255) original_record_id
        VARCHAR(255) record_type
        VARCHAR(40) validation_status
        TEXT missing_fields "nullable"
        TIMESTAMPTZ imported_at
    }
    branch ||..o{ branch_hours : "fk_branch_hours_branch_id"
    branch ||..o{ branch_closure : "fk_branch_closure_branch_id"
    staff ||..o{ staff_role : "fk_staff_role_staff_id"
    staff ||..o{ staff_branch_assignment : "fk_staff_branch_assignment_staff_id"
    branch ||..o{ staff_branch_assignment : "fk_staff_branch_assignment_branch_id"
    staff ||..o| veterinarian : "fk_veterinarian_staff_id"
    veterinarian ||..o{ vet_specialty : "fk_vet_specialty_veterinarian_id"
    specialty ||..o{ vet_specialty : "fk_vet_specialty_specialty_id"
    veterinarian ||..o{ vet_schedule : "fk_vet_schedule_veterinarian_id"
    branch ||..o{ vet_schedule : "fk_vet_schedule_branch_id"
    branch ||..o{ branch_management : "fk_branch_management_branch_id"
    staff ||..o{ branch_management : "fk_branch_management_manager_staff_id"
    staff ||..o| app_account : "fk_app_account_staff_id"
    app_account ||..o{ clinical_access_grant : "fk_clinical_access_grant_app_account_id"
    pet ||..o{ clinical_access_grant : "fk_clinical_access_grant_pet_id"
    appointment |o..o{ clinical_access_grant : "fk_clinical_access_grant_appointment_id"
    owner ||..o{ owner_phone : "fk_owner_phone_owner_id"
    owner ||..o{ owner_address : "fk_owner_address_owner_id"
    owner ||..o{ owner_contact_permission : "fk_owner_contact_permission_owner_id"
    species ||..o{ breed : "fk_breed_species_id"
    species ||..o{ pet : "fk_pet_species_id"
    breed |o..o{ pet : "fk_pet_breed_id"
    pet ||..o{ pet_ownership : "fk_pet_ownership_pet_id"
    owner ||..o{ pet_ownership : "fk_pet_ownership_owner_id"
    pet ||..o{ pet_allergy : "fk_pet_allergy_pet_id"
    pet ||..o{ weight_measurement : "fk_weight_measurement_pet_id"
    medical_record |o..o{ weight_measurement : "fk_weight_measurement_medical_record_id"
    pet ||..o{ appointment : "fk_appointment_pet_id"
    owner |o..o{ appointment : "fk_appointment_booking_owner_id"
    branch ||..o{ appointment : "fk_appointment_branch_id"
    veterinarian ||..o{ appointment : "fk_appointment_booked_vet_id"
    veterinarian ||..o{ appointment : "fk_appointment_effective_vet_id"
    veterinarian |o..o{ appointment : "fk_appointment_actual_vet_id"
    appointment ||..o{ appointment_change : "fk_appointment_change_appointment_id"
    staff |o..o{ appointment_change : "fk_appointment_change_changed_by_staff_id"
    appointment ||..o| scheduling_exception : "fk_scheduling_exception_appointment_id"
    staff ||..o{ scheduling_exception : "fk_scheduling_exception_authorized_by_staff_id"
    appointment ||..o| medical_record : "fk_medical_record_appointment_id"
    veterinarian ||..o{ medical_record : "fk_medical_record_treating_vet_id"
    medical_record ||..o{ medical_amendment : "fk_medical_amendment_medical_record_id"
    staff ||..o{ medical_amendment : "fk_medical_amendment_amended_by_staff_id"
    medical_record ||..o{ clinical_follow_up : "fk_clinical_follow_up_medical_record_id"
    medical_record ||..o{ record_diagnosis : "fk_record_diagnosis_medical_record_id"
    diagnosis_code ||..o{ record_diagnosis : "fk_record_diagnosis_diagnosis_code_id"
    medical_record ||..o{ performed_procedure : "fk_performed_procedure_medical_record_id"
    procedure_catalog ||..o{ performed_procedure : "fk_performed_procedure_procedure_catalog_id"
    performed_procedure ||..o{ procedure_assistant : "fk_procedure_assistant_performed_procedure_id"
    staff ||..o{ procedure_assistant : "fk_procedure_assistant_staff_id"
    performed_procedure ||..o| vaccination : "fk_vaccination_performed_procedure_id"
    product ||..o{ vaccination : "fk_vaccination_vaccine_product_id"
    inventory_batch ||..o{ vaccination : "fk_vaccination_batch_id"
    medical_record ||..o| prescription : "fk_prescription_medical_record_id"
    veterinarian ||..o{ prescription : "fk_prescription_prescriber_vet_id"
    prescription ||..o{ prescription_line : "fk_prescription_line_prescription_id"
    product ||..o{ prescription_line : "fk_prescription_line_product_id"
    lab_test_type ||..o{ lab_test_parameter : "fk_lab_test_parameter_lab_test_type_id"
    lab_parameter ||..o{ lab_test_parameter : "fk_lab_test_parameter_lab_parameter_id"
    medical_record ||..o{ lab_order : "fk_lab_order_medical_record_id"
    lab_test_type ||..o{ lab_order : "fk_lab_order_lab_test_type_id"
    veterinarian ||..o{ lab_order : "fk_lab_order_ordered_by_vet_id"
    lab_order ||..o{ lab_result : "fk_lab_result_lab_order_id"
    lab_test_parameter ||..o{ lab_result : "fk_lab_result_lab_test_parameter_id"
    medical_record ||..o{ clinical_attachment : "fk_clinical_attachment_medical_record_id"
    lab_order |o..o{ clinical_attachment : "fk_clinical_attachment_lab_order_id"
    staff ||..o{ clinical_attachment : "fk_clinical_attachment_uploaded_by_staff_id"
    supplier ||..o{ supplier_product : "fk_supplier_product_supplier_id"
    product ||..o{ supplier_product : "fk_supplier_product_product_id"
    product ||..o{ inventory_batch : "fk_inventory_batch_product_id"
    supplier |o..o{ inventory_batch : "fk_inventory_batch_supplier_id"
    branch ||..o{ branch_batch_stock : "fk_branch_batch_stock_branch_id"
    inventory_batch ||..o{ branch_batch_stock : "fk_branch_batch_stock_inventory_batch_id"
    branch ||..o{ branch_item_setting : "fk_branch_item_setting_branch_id"
    product ||..o{ branch_item_setting : "fk_branch_item_setting_product_id"
    branch ||..o{ stock_transfer : "fk_stock_transfer_source_branch_id"
    branch ||..o{ stock_transfer : "fk_stock_transfer_dest_branch_id"
    staff ||..o{ stock_transfer : "fk_stock_transfer_created_by_staff_id"
    branch ||..o{ stock_movement : "fk_stock_movement_branch_id"
    inventory_batch ||..o{ stock_movement : "fk_stock_movement_inventory_batch_id"
    staff ||..o{ stock_movement : "fk_stock_movement_handled_by_staff_id"
    stock_transfer |o..o{ stock_movement : "fk_stock_movement_stock_transfer_id"
    performed_procedure |o..o{ stock_movement : "fk_stock_movement_performed_procedure_id"
    invoice_line |o..o{ stock_movement : "fk_stock_movement_invoice_line_id"
    stock_movement ||..o| inventory_return : "fk_inventory_return_stock_movement_id"
    product ||..o{ product_price_history : "fk_product_price_history_product_id"
    procedure_catalog ||..o{ procedure_price_history : "fk_procedure_price_history_procedure_catalog_id"
    branch ||..o{ invoice : "fk_invoice_branch_id"
    appointment |o..o{ invoice : "fk_invoice_appointment_id"
    owner |o..o{ invoice : "fk_invoice_billed_owner_id"
    invoice |o..o{ invoice : "fk_invoice_replaces_invoice_id"
    invoice ||..o{ invoice_line : "fk_invoice_line_invoice_id"
    procedure_catalog |o..o{ invoice_line : "fk_invoice_line_procedure_catalog_id"
    product |o..o{ invoice_line : "fk_invoice_line_product_id"
    invoice ||..o{ payment : "fk_payment_invoice_id"
    staff ||..o{ payment : "fk_payment_received_by_staff_id"
    payment ||..o{ payment_allocation : "fk_payment_allocation_payment_id"
    invoice ||..o{ payment_allocation : "fk_payment_allocation_invoice_id"
    invoice ||..o{ financial_adjustment : "fk_financial_adjustment_invoice_id"
    staff ||..o{ financial_adjustment : "fk_financial_adjustment_authorized_by_staff_id"
    payment ||..o{ refund : "fk_refund_payment_id"
    staff ||..o{ refund : "fk_refund_authorized_by_staff_id"
    owner ||..o{ customer_credit : "fk_customer_credit_owner_id"
    payment ||..o{ customer_credit : "fk_customer_credit_payment_id"
    customer_credit ||..o{ credit_transfer : "fk_credit_transfer_customer_credit_id"
    invoice ||..o{ credit_transfer : "fk_credit_transfer_invoice_id"
    staff ||..o{ credit_transfer : "fk_credit_transfer_authorized_by_staff_id"
    owner ||..o{ reminder : "fk_reminder_owner_id"
    pet |o..o{ reminder : "fk_reminder_pet_id"
    appointment |o..o{ reminder : "fk_reminder_appointment_id"
    vaccination |o..o{ reminder : "fk_reminder_vaccination_id"
    reminder ||..o{ reminder_attempt : "fk_reminder_attempt_reminder_id"
    staff |o..o{ reminder_attempt : "fk_reminder_attempt_staff_caller_id"
    app_account |o..o{ audit_event : "fk_audit_event_actor_account_id"
    app_account |o..o{ security_event : "fk_security_event_actor_account_id"
```
