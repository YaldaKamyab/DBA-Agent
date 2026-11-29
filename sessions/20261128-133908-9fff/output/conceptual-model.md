# Conceptual Model - PawCare Clinic Network

Target DBMS: **PostgreSQL** (the conceptual model is DBMS-independent). This document is generated from the canonical design (`design.json`).

## Entities

### Branch (`branch`, strong entity)

Physical PawCare clinic; status controls whether appointments can be scheduled.

**Key attributes:** branch_id (primary identifier); name (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `branch_id` | integer | yes | yes | Primary identifier |
| `name` | string | yes | yes | Name |
| `address` | text | yes | no | Address |
| `phone` | string | yes | no | Phone |
| `timezone` | string | yes | no | Timezone |
| `status` | enum | yes | no | Status Allowed values: setup, active, inactive. |

### Branch Hours (`branch_hours`, strong entity)

Effective-dated weekday opening intervals (allowing split and overnight shifts).

**Key attributes:** branch_hours_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `branch_hours_id` | integer | yes | yes | Primary identifier |
| `weekday` | integer | yes | no | Weekday |
| `opens_at` | time | yes | no | Opens at |
| `closes_at` | time | yes | no | Closes at |
| `closes_next_day` | boolean | yes | no | Closes next day |
| `effective_from` | date | yes | no | Effective from |
| `effective_to` | date | no | no | Effective to |
| `branch_id` | integer | yes | no | Branch id |

### Branch Closure (`branch_closure`, strong entity)

Holiday or special closure affecting an individual branch.

**Key attributes:** branch_closure_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `branch_closure_id` | integer | yes | yes | Primary identifier |
| `start_at` | datetime | yes | no | Start at |
| `end_at` | datetime | yes | no | End at |
| `reason` | text | yes | no | Reason |
| `branch_id` | integer | yes | no | Branch id |

### Staff (`staff`, strong entity)

Employed person retained historically including confidential salary and employment dates.

**Key attributes:** staff_id (primary identifier); national_id (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `staff_id` | integer | yes | yes | Primary identifier |
| `full_name` | string | yes | no | Full name |
| `national_id` | string | yes | yes | National id |
| `phone` | string | yes | no | Phone |
| `email` | string | no | no | Email |
| `hire_date` | date | yes | no | Hire date |
| `employment_end` | date | no | no | Employment end |
| `salary` | decimal | yes | no | Salary |
| `primary_role` | enum | yes | no | Primary role Allowed values: veterinarian, nurse, receptionist, manager. |
| `active` | boolean | yes | no | Active |

### Staff Role (`staff_role`, strong entity)

Effective-dated additional professional or operational role grant.

**Key attributes:** staff_role_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `staff_role_id` | integer | yes | yes | Primary identifier |
| `role_name` | enum | yes | no | Role name Allowed values: veterinarian, nurse, receptionist, manager, network_admin. |
| `valid_from` | date | yes | no | Valid from |
| `valid_to` | date | no | no | Valid to |
| `staff_id` | integer | yes | no | Staff id |

### Staff Branch Assignment (`staff_branch_assignment`, strong entity)

Branch assignment history for a staff member.

**Key attributes:** staff_branch_assignment_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `staff_branch_assignment_id` | integer | yes | yes | Primary identifier |
| `start_date` | date | yes | no | Start date |
| `end_date` | date | no | no | End date |
| `staff_id` | integer | yes | no | Staff id |
| `branch_id` | integer | yes | no | Branch id |

### Veterinarian (`veterinarian`, strong entity)

Veterinarian credentials, experience and licensing.

**Key attributes:** veterinarian_id (primary identifier); staff_id (alternative identifier); license_number (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `veterinarian_id` | integer | yes | yes | Primary identifier |
| `license_number` | string | yes | yes | License number |
| `years_experience` | integer | yes | no | Years experience |
| `staff_id` | integer | yes | yes | Staff id |

### Specialty (`specialty`, strong entity)

Shared veterinary specialization catalog.

**Key attributes:** specialty_id (primary identifier); name (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `specialty_id` | integer | yes | yes | Primary identifier |
| `name` | string | yes | yes | Name |
| `description` | text | no | no | Description |

### Vet Specialty (`vet_specialty`, strong entity)

Associative membership of veterinarian and specialty.

**Key attributes:** vet_specialty_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `vet_specialty_id` | integer | yes | yes | Primary identifier |
| `assigned_on` | date | yes | no | Assigned on |
| `veterinarian_id` | integer | yes | no | Veterinarian id |
| `specialty_id` | integer | yes | no | Specialty id |

### Vet Schedule (`vet_schedule`, strong entity)

Effective-dated veterinarian work slot per branch and weekday.

**Key attributes:** vet_schedule_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `vet_schedule_id` | integer | yes | yes | Primary identifier |
| `weekday` | integer | yes | no | Weekday |
| `start_time` | time | yes | no | Start time |
| `end_time` | time | yes | no | End time |
| `ends_next_day` | boolean | yes | no | Ends next day |
| `effective_from` | date | yes | no | Effective from |
| `effective_to` | date | no | no | Effective to |
| `veterinarian_id` | integer | yes | no | Veterinarian id |
| `branch_id` | integer | yes | no | Branch id |

### Branch Management (`branch_management`, strong entity)

Historical permanent or interim assignment of one branch manager.

**Key attributes:** branch_management_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `branch_management_id` | integer | yes | yes | Primary identifier |
| `starts_at` | datetime | yes | no | Starts at |
| `ends_at` | datetime | no | no | Ends at |
| `interim` | boolean | yes | no | Interim |
| `branch_id` | integer | yes | no | Branch id |
| `manager_staff_id` | integer | yes | no | Manager staff id |

### App Account (`app_account`, strong entity)

Staff authentication account metadata; credentials verified by the application.

**Key attributes:** app_account_id (primary identifier); staff_id (alternative identifier); username (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `app_account_id` | integer | yes | yes | Primary identifier |
| `username` | string | yes | yes | Username |
| `credential_hash` | string | no | no | Credential hash |
| `last_login` | datetime | no | no | Last login |
| `status` | enum | yes | no | Status Allowed values: active, disabled, locked. |
| `staff_id` | integer | yes | yes | Staff id |

### Role Permission (`role_permission`, strong entity)

Declared role-to-permission matrix with scoping and access classification.

**Key attributes:** role_permission_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `role_permission_id` | integer | yes | yes | Primary identifier |
| `role_name` | string | yes | no | Role name |
| `permission_code` | string | yes | no | Permission code |
| `access_scope` | enum | yes | no | Access scope Allowed values: own, branch, network, patient. |

### Clinical Access Grant (`clinical_access_grant`, strong entity)

Time-limited cross-branch access for a legitimate treatment relationship.

**Key attributes:** clinical_access_grant_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `clinical_access_grant_id` | integer | yes | yes | Primary identifier |
| `starts_at` | datetime | yes | no | Starts at |
| `ends_at` | datetime | yes | no | Ends at |
| `reason` | text | yes | no | Reason |
| `status` | enum | yes | no | Status Allowed values: active, revoked, expired. |
| `app_account_id` | integer | yes | no | App account id |
| `pet_id` | integer | yes | no | Pet id |
| `appointment_id` | integer | no | no | Appointment id |

### Owner (`owner`, strong entity)

Owner profile with unique government identifier and contact preferences.

**Key attributes:** owner_id (primary identifier); national_id (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `owner_id` | integer | yes | yes | Primary identifier |
| `full_name` | string | yes | no | Full name |
| `national_id` | string | yes | yes | National id |
| `email` | string | no | no | Email |
| `preferred_contact` | enum | yes | no | Preferred contact Allowed values: sms, email, phone. |
| `registered_on` | date | yes | no | Registered on |
| `loyalty_tier` | enum | yes | no | Loyalty tier Allowed values: none, silver, gold. |
| `active` | boolean | yes | no | Active |

### Owner Phone (`owner_phone`, strong entity)

Owner may have several phone numbers, exactly one active primary normally.

**Key attributes:** owner_phone_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `owner_phone_id` | integer | yes | yes | Primary identifier |
| `phone_number` | string | yes | no | Phone number |
| `is_primary` | boolean | yes | no | Is primary |
| `active` | boolean | yes | no | Active |
| `owner_id` | integer | yes | no | Owner id |

### Owner Address (`owner_address`, strong entity)

Owner address history, supporting multiple addresses and one primary.

**Key attributes:** owner_address_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `owner_address_id` | integer | yes | yes | Primary identifier |
| `address` | text | yes | no | Address |
| `is_primary` | boolean | yes | no | Is primary |
| `starts_on` | date | yes | no | Starts on |
| `ends_on` | date | no | no | Ends on |
| `owner_id` | integer | yes | no | Owner id |

### Owner Contact Permission (`owner_contact_permission`, strong entity)

Authorization and restrictions for owner communication channels.

**Key attributes:** owner_contact_permission_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `owner_contact_permission_id` | integer | yes | yes | Primary identifier |
| `channel` | enum | yes | no | Channel Allowed values: sms, email, phone. |
| `allowed` | boolean | yes | no | Allowed |
| `effective_on` | date | yes | no | Effective on |
| `owner_id` | integer | yes | no | Owner id |

### Species (`species`, strong entity)

Animal species catalog.

**Key attributes:** species_id (primary identifier); name (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `species_id` | integer | yes | yes | Primary identifier |
| `name` | string | yes | yes | Name |

### Breed (`breed`, strong entity)

Breed catalog associated with one species.

**Key attributes:** breed_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `breed_id` | integer | yes | yes | Primary identifier |
| `name` | string | yes | no | Name |
| `species_id` | integer | yes | no | Species id |

### Pet (`pet`, strong entity)

Individual animal with persistent identity and medical history.

**Key attributes:** pet_id (primary identifier); microchip (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `pet_id` | integer | yes | yes | Primary identifier |
| `name` | string | yes | no | Name |
| `sex` | enum | yes | no | Sex Allowed values: male, female, unknown. |
| `birth_date` | date | no | no | Birth date |
| `birth_approximate` | boolean | yes | no | Birth approximate |
| `color` | string | no | no | Color |
| `neutered` | boolean | no | no | Neutered |
| `microchip` | string | no | yes | Microchip |
| `deceased_on` | date | no | no | Deceased on |
| `allergy_status` | enum | yes | no | Allergy status Allowed values: unknown, none, known. |
| `ownership_status` | enum | yes | no | Ownership status Allowed values: owned, awaiting_owner, unidentified. |
| `active` | boolean | yes | no | Active |
| `species_id` | integer | yes | no | Species id |
| `breed_id` | integer | no | no | Breed id |

### Pet Ownership (`pet_ownership`, strong entity)

Effective-dated many-owner-many-pet history, primary payer designated.

**Key attributes:** pet_ownership_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `pet_ownership_id` | integer | yes | yes | Primary identifier |
| `starts_on` | date | yes | no | Starts on |
| `ends_on` | date | no | no | Ends on |
| `is_primary` | boolean | yes | no | Is primary |
| `pet_id` | integer | yes | no | Pet id |
| `owner_id` | integer | yes | no | Owner id |

### Pet Allergy (`pet_allergy`, strong entity)

Known allergen and severity for a pet; absence is not necessarily no allergies.

**Key attributes:** pet_allergy_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `pet_allergy_id` | integer | yes | yes | Primary identifier |
| `allergen` | text | yes | no | Allergen |
| `severity` | enum | yes | no | Severity Allowed values: mild, moderate, severe, unknown. |
| `notes` | text | no | no | Notes |
| `first_noted_on` | date | no | no | First noted on |
| `pet_id` | integer | yes | no | Pet id |

### Weight Measurement (`weight_measurement`, strong entity)

Weight measurements taken during veterinary visits.

**Key attributes:** weight_measurement_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `weight_measurement_id` | integer | yes | yes | Primary identifier |
| `measured_at` | datetime | yes | no | Measured at |
| `weight_kg` | decimal | yes | no | Weight kg |
| `pet_id` | integer | yes | no | Pet id |
| `medical_record_id` | integer | no | no | Medical record id |

### Appointment (`appointment`, strong entity)

Clinical encounter booking; captures booked and effective/actual veterinarians separately.

**Key attributes:** appointment_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `appointment_id` | integer | yes | yes | Primary identifier |
| `starts_at` | datetime | yes | no | Starts at |
| `duration_minutes` | integer | yes | no | Duration minutes |
| `reason` | text | yes | no | Reason |
| `status` | enum | yes | no | Status Allowed values: scheduled, confirmed, completed, cancelled, no_show. |
| `is_emergency` | boolean | yes | no | Is emergency |
| `created_at` | datetime | yes | no | Created at |
| `booked_source` | enum | yes | no | Booked source Allowed values: receptionist, owner, walk_in. |
| `cancel_reason` | text | no | no | Cancel reason |
| `cancel_initiator` | enum | no | no | Cancel initiator Allowed values: owner, clinic. |
| `pet_id` | integer | yes | no | Pet id |
| `booking_owner_id` | integer | no | no | Booking owner id |
| `branch_id` | integer | yes | no | Branch id |
| `booked_vet_id` | integer | yes | no | Booked vet id |
| `effective_vet_id` | integer | yes | no | Effective vet id |
| `actual_vet_id` | integer | no | no | Actual vet id |

### Appointment Change (`appointment_change`, strong entity)

Append-only timeline of reschedules, cancellations and reassignment.

**Key attributes:** appointment_change_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `appointment_change_id` | integer | yes | yes | Primary identifier |
| `change_type` | enum | yes | no | Change type Allowed values: create, reschedule, cancel, reassign, status. |
| `changed_at` | datetime | yes | no | Changed at |
| `reason` | text | yes | no | Reason |
| `old_values` | json | no | no | Old values |
| `new_values` | json | no | no | New values |
| `appointment_id` | integer | yes | no | Appointment id |
| `changed_by_staff_id` | integer | no | no | Changed by staff id |

### Scheduling Exception (`scheduling_exception`, strong entity)

Manager-approved non-overlap-bypassing emergency schedule exception.

**Key attributes:** scheduling_exception_id (primary identifier); appointment_id (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `scheduling_exception_id` | integer | yes | yes | Primary identifier |
| `reason` | text | yes | no | Reason |
| `authorized_at` | datetime | yes | no | Authorized at |
| `exception_type` | enum | yes | no | Exception type Allowed values: hours, holiday, shift. |
| `appointment_id` | integer | yes | yes | Appointment id |
| `authorized_by_staff_id` | integer | yes | no | Authorized by staff id |

### Medical Record (`medical_record`, strong entity)

One record per completed clinical appointment, signed and amended without deletion.

**Key attributes:** medical_record_id (primary identifier); appointment_id (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `medical_record_id` | integer | yes | yes | Primary identifier |
| `chief_complaint` | text | yes | no | Chief complaint |
| `symptoms` | text | no | no | Symptoms |
| `temperature_c` | decimal | no | no | Temperature c |
| `weight_kg` | decimal | no | no | Weight kg |
| `treatment_notes` | text | no | no | Treatment notes |
| `followup_on` | date | no | no | Followup on |
| `status` | enum | yes | no | Status Allowed values: draft, finalized. |
| `created_at` | datetime | yes | no | Created at |
| `finalized_at` | datetime | no | no | Finalized at |
| `appointment_id` | integer | yes | yes | Appointment id |
| `treating_vet_id` | integer | yes | no | Treating vet id |

### Medical Amendment (`medical_amendment`, strong entity)

Signed record correction/addendum appended after finalization.

**Key attributes:** medical_amendment_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `medical_amendment_id` | integer | yes | yes | Primary identifier |
| `section_name` | string | yes | no | Section name |
| `old_value` | text | no | no | Old value |
| `new_value` | text | yes | no | New value |
| `reason` | text | yes | no | Reason |
| `amended_at` | datetime | yes | no | Amended at |
| `medical_record_id` | integer | yes | no | Medical record id |
| `amended_by_staff_id` | integer | yes | no | Amended by staff id |

### Clinical Follow Up (`clinical_follow_up`, strong entity)

Follow-up notes added to a visit after the main record.

**Key attributes:** clinical_follow_up_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `clinical_follow_up_id` | integer | yes | yes | Primary identifier |
| `recommended_on` | date | no | no | Recommended on |
| `notes` | text | yes | no | Notes |
| `created_at` | datetime | yes | no | Created at |
| `medical_record_id` | integer | yes | no | Medical record id |

### Diagnosis Code (`diagnosis_code`, strong entity)

Standardized diagnosis code with description.

**Key attributes:** diagnosis_code_id (primary identifier); code (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `diagnosis_code_id` | integer | yes | yes | Primary identifier |
| `code` | string | yes | yes | Code |
| `description` | text | yes | no | Description |

### Record Diagnosis (`record_diagnosis`, strong entity)

Associative medical record diagnosis with optional clinical note.

**Key attributes:** record_diagnosis_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `record_diagnosis_id` | integer | yes | yes | Primary identifier |
| `is_primary` | boolean | yes | no | Is primary |
| `notes` | text | no | no | Notes |
| `medical_record_id` | integer | yes | no | Medical record id |
| `diagnosis_code_id` | integer | yes | no | Diagnosis code id |

### Procedure Catalog (`procedure_catalog`, strong entity)

Clinical procedures with category and changeable standard price.

**Key attributes:** procedure_catalog_id (primary identifier); name (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `procedure_catalog_id` | integer | yes | yes | Primary identifier |
| `name` | string | yes | yes | Name |
| `category` | string | yes | no | Category |
| `standard_price` | decimal | yes | no | Standard price |
| `active` | boolean | yes | no | Active |

### Performed Procedure (`performed_procedure`, strong entity)

Procedure actually performed for a visit, with historical price snapshot.

**Key attributes:** performed_procedure_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `performed_procedure_id` | integer | yes | yes | Primary identifier |
| `performed_at` | datetime | yes | no | Performed at |
| `qty` | decimal | yes | no | Qty |
| `unit_price` | decimal | yes | no | Unit price |
| `notes` | text | no | no | Notes |
| `medical_record_id` | integer | yes | no | Medical record id |
| `procedure_catalog_id` | integer | yes | no | Procedure catalog id |

### Procedure Assistant (`procedure_assistant`, strong entity)

Actual nurse or veterinarian assisting a performed procedure.

**Key attributes:** procedure_assistant_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `procedure_assistant_id` | integer | yes | yes | Primary identifier |
| `assistant_role` | enum | yes | no | Assistant role Allowed values: nurse, veterinarian. |
| `performed_procedure_id` | integer | yes | no | Performed procedure id |
| `staff_id` | integer | yes | no | Staff id |

### Vaccination (`vaccination`, strong entity)

Vaccination-specific procedure, vaccine batch and next scheduled dose.

**Key attributes:** vaccination_id (primary identifier); performed_procedure_id (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `vaccination_id` | integer | yes | yes | Primary identifier |
| `administered_on` | date | yes | no | Administered on |
| `next_due_on` | date | yes | no | Next due on |
| `performed_procedure_id` | integer | yes | yes | Performed procedure id |
| `vaccine_product_id` | integer | yes | no | Vaccine product id |
| `batch_id` | integer | yes | no | Batch id |

### Prescription (`prescription`, strong entity)

Prescription issued by actual treating veterinarian for medical record.

**Key attributes:** prescription_id (primary identifier); medical_record_id (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `prescription_id` | integer | yes | yes | Primary identifier |
| `prescribed_at` | datetime | yes | no | Prescribed at |
| `notes` | text | no | no | Notes |
| `medical_record_id` | integer | yes | yes | Medical record id |
| `prescriber_vet_id` | integer | yes | no | Prescriber vet id |

### Prescription Line (`prescription_line`, strong entity)

Medicine dosage, frequency, duration and prescribed unit quantity.

**Key attributes:** prescription_line_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `prescription_line_id` | integer | yes | yes | Primary identifier |
| `dose_amount` | decimal | yes | no | Dose amount |
| `dose_unit` | string | yes | no | Dose unit |
| `frequency` | string | yes | no | Frequency |
| `duration_days` | integer | yes | no | Duration days |
| `prescribed_qty` | decimal | yes | no | Prescribed qty |
| `quantity_unit` | string | yes | no | Quantity unit |
| `instructions` | text | no | no | Instructions |
| `prescription_id` | integer | yes | no | Prescription id |
| `product_id` | integer | yes | no | Product id |

### Lab Test Type (`lab_test_type`, strong entity)

Lab test catalog such as blood count and urinalysis.

**Key attributes:** lab_test_type_id (primary identifier); name (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `lab_test_type_id` | integer | yes | yes | Primary identifier |
| `name` | string | yes | yes | Name |
| `description` | text | no | no | Description |

### Lab Parameter (`lab_parameter`, strong entity)

Single measurable clinical laboratory parameter.

**Key attributes:** lab_parameter_id (primary identifier); name (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `lab_parameter_id` | integer | yes | yes | Primary identifier |
| `name` | string | yes | yes | Name |
| `value_kind` | enum | yes | no | Value kind Allowed values: numeric, text. |
| `default_unit` | string | no | no | Default unit |

### Lab Test Parameter (`lab_test_parameter`, strong entity)

Defines which parameters belong to a test, with units and normative ranges.

**Key attributes:** lab_test_parameter_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `lab_test_parameter_id` | integer | yes | yes | Primary identifier |
| `reference_low` | decimal | no | no | Reference low |
| `reference_high` | decimal | no | no | Reference high |
| `reference_text` | text | no | no | Reference text |
| `unit` | string | no | no | Unit |
| `display_order` | integer | yes | no | Display order |
| `lab_test_type_id` | integer | yes | no | Lab test type id |
| `lab_parameter_id` | integer | yes | no | Lab parameter id |

### Lab Order (`lab_order`, strong entity)

Laboratory test request and its progressive processing status.

**Key attributes:** lab_order_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `lab_order_id` | integer | yes | yes | Primary identifier |
| `ordered_at` | datetime | yes | no | Ordered at |
| `status` | enum | yes | no | Status Allowed values: ordered, sample_collected, result_ready. |
| `external_reference` | string | no | no | External reference |
| `medical_record_id` | integer | yes | no | Medical record id |
| `lab_test_type_id` | integer | yes | no | Lab test type id |
| `ordered_by_vet_id` | integer | yes | no | Ordered by vet id |

### Lab Result (`lab_result`, strong entity)

Versioned numeric or textual lab measurement linked to order and parameter.

**Key attributes:** lab_result_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `lab_result_id` | integer | yes | yes | Primary identifier |
| `numeric_value` | decimal | no | no | Numeric value |
| `text_value` | text | no | no | Text value |
| `unit` | string | no | no | Unit |
| `reference_low` | decimal | no | no | Reference low |
| `reference_high` | decimal | no | no | Reference high |
| `reference_text` | text | no | no | Reference text |
| `measured_at` | datetime | yes | no | Measured at |
| `version_number` | integer | yes | no | Version number |
| `status` | enum | yes | no | Status Allowed values: preliminary, final, corrected. |
| `lab_order_id` | integer | yes | no | Lab order id |
| `lab_test_parameter_id` | integer | yes | no | Lab test parameter id |

### Clinical Attachment (`clinical_attachment`, strong entity)

On-disk clinical scan, X-ray, or report: database stores metadata only.

**Key attributes:** clinical_attachment_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `clinical_attachment_id` | integer | yes | yes | Primary identifier |
| `file_path` | text | yes | no | File path |
| `file_type` | string | yes | no | File type |
| `file_size_bytes` | integer | yes | no | File size bytes |
| `uploaded_at` | datetime | yes | no | Uploaded at |
| `medical_record_id` | integer | yes | no | Medical record id |
| `lab_order_id` | integer | no | no | Lab order id |
| `uploaded_by_staff_id` | integer | yes | no | Uploaded by staff id |

### Product (`product`, strong entity)

Unified medicines, vaccines and retail products identified by SKU.

**Key attributes:** product_id (primary identifier); sku (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `product_id` | integer | yes | yes | Primary identifier |
| `sku` | string | yes | yes | Sku |
| `name` | string | yes | no | Name |
| `category` | enum | yes | no | Category Allowed values: medicine, vaccine, food, toy, accessory, supply. |
| `unit` | string | yes | no | Unit |
| `manufacturer` | string | no | no | Manufacturer |
| `default_price` | decimal | yes | no | Default price |
| `active_ingredient` | string | no | no | Active ingredient |
| `prescription_only` | boolean | yes | no | Prescription only |
| `active` | boolean | yes | no | Active |

### Supplier (`supplier`, strong entity)

Supplier master contact details.

**Key attributes:** supplier_id (primary identifier); name (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `supplier_id` | integer | yes | yes | Primary identifier |
| `name` | string | yes | yes | Name |
| `contact_person` | string | no | no | Contact person |
| `phone` | string | no | no | Phone |
| `email` | string | no | no | Email |
| `address` | text | no | no | Address |

### Supplier Product (`supplier_product`, strong entity)

Supplier-to-product catalog availability.

**Key attributes:** supplier_product_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `supplier_product_id` | integer | yes | yes | Primary identifier |
| `supplier_code` | string | no | no | Supplier code |
| `supplier_id` | integer | yes | no | Supplier id |
| `product_id` | integer | yes | no | Product id |

### Inventory Batch (`inventory_batch`, strong entity)

Traceable product procurement/manufacturer batch; expiry optional for nonperishables.

**Key attributes:** inventory_batch_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `inventory_batch_id` | integer | yes | yes | Primary identifier |
| `batch_number` | string | no | no | Batch number |
| `expiry_on` | date | no | no | Expiry on |
| `purchase_on` | date | yes | no | Purchase on |
| `purchase_price` | decimal | yes | no | Purchase price |
| `product_id` | integer | yes | no | Product id |
| `supplier_id` | integer | no | no | Supplier id |

### Branch Batch Stock (`branch_batch_stock`, strong entity)

Per-branch batch quantities split between available and quarantine.

**Key attributes:** branch_batch_stock_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `branch_batch_stock_id` | integer | yes | yes | Primary identifier |
| `available_qty` | decimal | yes | no | Available qty |
| `quarantined_qty` | decimal | yes | no | Quarantined qty |
| `branch_id` | integer | yes | no | Branch id |
| `inventory_batch_id` | integer | yes | no | Inventory batch id |

### Branch Item Setting (`branch_item_setting`, strong entity)

Branch-specific stock reorder threshold.

**Key attributes:** branch_item_setting_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `branch_item_setting_id` | integer | yes | yes | Primary identifier |
| `reorder_qty` | decimal | yes | no | Reorder qty |
| `branch_id` | integer | yes | no | Branch id |
| `product_id` | integer | yes | no | Product id |

### Stock Transfer (`stock_transfer`, strong entity)

Header for one auditable inter-branch inventory transfer.

**Key attributes:** stock_transfer_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `stock_transfer_id` | integer | yes | yes | Primary identifier |
| `requested_at` | datetime | yes | no | Requested at |
| `completed_at` | datetime | no | no | Completed at |
| `status` | enum | yes | no | Status Allowed values: requested, completed, cancelled. |
| `reason` | text | no | no | Reason |
| `source_branch_id` | integer | yes | no | Source branch id |
| `dest_branch_id` | integer | yes | no | Dest branch id |
| `created_by_staff_id` | integer | yes | no | Created by staff id |

### Stock Movement (`stock_movement`, strong entity)

Append-only batch-linked inventory ledger, optionally tied to sale/procedure/transfer.

**Key attributes:** stock_movement_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `stock_movement_id` | integer | yes | yes | Primary identifier |
| `movement_type` | enum | yes | no | Movement type Allowed values: received, sold, clinical_use, transfer_out, transfer_in, expiry_disposal, return, adjustment, quarantine, release. |
| `qty_delta` | decimal | yes | no | Qty delta |
| `occurred_at` | datetime | yes | no | Occurred at |
| `reason` | text | no | no | Reason |
| `branch_id` | integer | yes | no | Branch id |
| `inventory_batch_id` | integer | yes | no | Inventory batch id |
| `handled_by_staff_id` | integer | yes | no | Handled by staff id |
| `stock_transfer_id` | integer | no | no | Stock transfer id |
| `performed_procedure_id` | integer | no | no | Performed procedure id |
| `invoice_line_id` | integer | no | no | Invoice line id |

### Inventory Return (`inventory_return`, strong entity)

Return quarantine and disposition, linked to original sale when known.

**Key attributes:** inventory_return_id (primary identifier); stock_movement_id (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `inventory_return_id` | integer | yes | yes | Primary identifier |
| `returned_at` | datetime | yes | no | Returned at |
| `condition` | enum | yes | no | Condition Allowed values: sealed, damaged, expired, unknown. |
| `disposition` | enum | yes | no | Disposition Allowed values: quarantine, release, discard. |
| `reason` | text | yes | no | Reason |
| `stock_movement_id` | integer | yes | yes | Stock movement id |

### Product Price History (`product_price_history`, strong entity)

Historical effective-dated price of a product.

**Key attributes:** product_price_history_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `product_price_history_id` | integer | yes | yes | Primary identifier |
| `price` | decimal | yes | no | Price |
| `effective_from` | date | yes | no | Effective from |
| `effective_to` | date | no | no | Effective to |
| `product_id` | integer | yes | no | Product id |

### Procedure Price History (`procedure_price_history`, strong entity)

Historical effective-dated price of a procedure.

**Key attributes:** procedure_price_history_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `procedure_price_history_id` | integer | yes | yes | Primary identifier |
| `price` | decimal | yes | no | Price |
| `effective_from` | date | yes | no | Effective from |
| `effective_to` | date | no | no | Effective to |
| `procedure_catalog_id` | integer | yes | no | Procedure catalog id |

### Invoice (`invoice`, strong entity)

Historical immutable issued invoice and payment status with original branch/year sequence.

**Key attributes:** invoice_id (primary identifier); invoice_number (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `invoice_id` | integer | yes | yes | Primary identifier |
| `invoice_number` | string | yes | yes | Invoice number |
| `invoice_year` | integer | yes | no | Invoice year |
| `sequence_no` | integer | yes | no | Sequence no |
| `issued_at` | datetime | no | no | Issued at |
| `created_at` | datetime | yes | no | Created at |
| `status` | enum | yes | no | Status Allowed values: draft, issued, partially_paid, paid, cancelled. |
| `billing_responsibility` | enum | yes | no | Billing responsibility Allowed values: owner, anonymous, clinic_funded, uncollectible. |
| `discount_type` | enum | yes | no | Discount type Allowed values: none, fixed, percentage. |
| `discount_value` | decimal | yes | no | Discount value |
| `tax_total` | decimal | yes | no | Tax total |
| `invoice_total` | decimal | yes | no | Invoice total |
| `applied_loyalty_tier` | enum | yes | no | Applied loyalty tier Allowed values: none, silver, gold. |
| `branch_id` | integer | yes | no | Branch id |
| `appointment_id` | integer | no | no | Appointment id |
| `billed_owner_id` | integer | no | no | Billed owner id |
| `replaces_invoice_id` | integer | no | no | Replaces invoice id |

### Invoice Line (`invoice_line`, strong entity)

Historical immutable invoice line with prices, quantities, discounts and tax snapshots.

**Key attributes:** invoice_line_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `invoice_line_id` | integer | yes | yes | Primary identifier |
| `line_type` | enum | yes | no | Line type Allowed values: procedure, medicine, product, other. |
| `description` | text | yes | no | Description |
| `qty` | decimal | yes | no | Qty |
| `unit_price` | decimal | yes | no | Unit price |
| `line_discount` | decimal | yes | no | Line discount |
| `invoice_discount_allocated` | decimal | yes | no | Invoice discount allocated |
| `tax_rate` | decimal | yes | no | Tax rate |
| `tax_amount` | decimal | yes | no | Tax amount |
| `line_total` | decimal | yes | no | Line total |
| `invoice_id` | integer | yes | no | Invoice id |
| `procedure_catalog_id` | integer | no | no | Procedure catalog id |
| `product_id` | integer | no | no | Product id |

### Payment (`payment`, strong entity)

Original immutable customer payment, including partial installments.

**Key attributes:** payment_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `payment_id` | integer | yes | yes | Primary identifier |
| `paid_at` | datetime | yes | no | Paid at |
| `amount` | decimal | yes | no | Amount |
| `method` | enum | yes | no | Method Allowed values: cash, card, bank_transfer, online. |
| `reference_number` | string | no | no | Reference number |
| `invoice_id` | integer | yes | no | Invoice id |
| `received_by_staff_id` | integer | yes | no | Received by staff id |

### Payment Allocation (`payment_allocation`, strong entity)

Allocates original customer payments to invoices without double-counting.

**Key attributes:** payment_allocation_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `payment_allocation_id` | integer | yes | yes | Primary identifier |
| `amount` | decimal | yes | no | Amount |
| `allocated_at` | datetime | yes | no | Allocated at |
| `payment_id` | integer | yes | no | Payment id |
| `invoice_id` | integer | yes | no | Invoice id |

### Financial Adjustment (`financial_adjustment`, strong entity)

Append-only invoice credit, cancellation reversal or correction with effective date.

**Key attributes:** financial_adjustment_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `financial_adjustment_id` | integer | yes | yes | Primary identifier |
| `adjustment_type` | enum | yes | no | Adjustment type Allowed values: credit, cancellation_reversal, other. |
| `amount` | decimal | yes | no | Amount |
| `effective_at` | datetime | yes | no | Effective at |
| `reason` | text | yes | no | Reason |
| `invoice_id` | integer | yes | no | Invoice id |
| `authorized_by_staff_id` | integer | yes | no | Authorized by staff id |

### Refund (`refund`, strong entity)

Refund of original payment, tied to invoice and authorized staff.

**Key attributes:** refund_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `refund_id` | integer | yes | yes | Primary identifier |
| `refunded_at` | datetime | yes | no | Refunded at |
| `amount` | decimal | yes | no | Amount |
| `reason` | text | yes | no | Reason |
| `payment_id` | integer | yes | no | Payment id |
| `authorized_by_staff_id` | integer | yes | no | Authorized by staff id |

### Customer Credit (`customer_credit`, strong entity)

Unallocated owner credit from payments, cancellations or refunds.

**Key attributes:** customer_credit_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `customer_credit_id` | integer | yes | yes | Primary identifier |
| `amount_available` | decimal | yes | no | Amount available |
| `created_at` | datetime | yes | no | Created at |
| `owner_id` | integer | yes | no | Owner id |
| `payment_id` | integer | yes | no | Payment id |

### Credit Transfer (`credit_transfer`, strong entity)

Atomic movement of unapplied customer credit to a different invoice.

**Key attributes:** credit_transfer_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `credit_transfer_id` | integer | yes | yes | Primary identifier |
| `amount` | decimal | yes | no | Amount |
| `transferred_at` | datetime | yes | no | Transferred at |
| `customer_credit_id` | integer | yes | no | Customer credit id |
| `invoice_id` | integer | yes | no | Invoice id |
| `authorized_by_staff_id` | integer | yes | no | Authorized by staff id |

### Loyalty Tier Rule (`loyalty_tier_rule`, strong entity)

Effective-dated, configurable thresholds and discounts for loyalty tiers.

**Key attributes:** loyalty_tier_rule_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `loyalty_tier_rule_id` | integer | yes | yes | Primary identifier |
| `tier` | enum | yes | no | Tier Allowed values: silver, gold. |
| `min_spend` | decimal | yes | no | Min spend |
| `discount_percent` | decimal | yes | no | Discount percent |
| `effective_from` | date | yes | no | Effective from |
| `effective_to` | date | no | no | Effective to |

### Reminder (`reminder`, strong entity)

Scheduled appointment/vaccination reminder and delivery state.

**Key attributes:** reminder_id (primary identifier); idempotency_key (alternative identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `reminder_id` | integer | yes | yes | Primary identifier |
| `reminder_type` | enum | yes | no | Reminder type Allowed values: vaccination, appointment. |
| `scheduled_at` | datetime | yes | no | Scheduled at |
| `channel` | enum | yes | no | Channel Allowed values: sms, email, phone. |
| `status` | enum | yes | no | Status Allowed values: pending, sent, failed, cancelled, manual_follow_up, completed, delivery_unknown, needs_review. |
| `sent_at` | datetime | no | no | Sent at |
| `idempotency_key` | string | yes | yes | Idempotency key |
| `owner_id` | integer | yes | no | Owner id |
| `pet_id` | integer | no | no | Pet id |
| `appointment_id` | integer | no | no | Appointment id |
| `vaccination_id` | integer | no | no | Vaccination id |

### Reminder Attempt (`reminder_attempt`, strong entity)

Auditable attempt, manual call and uncertain delivery resolution.

**Key attributes:** reminder_attempt_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `reminder_attempt_id` | integer | yes | yes | Primary identifier |
| `attempt_no` | integer | yes | no | Attempt no |
| `attempted_at` | datetime | yes | no | Attempted at |
| `channel` | enum | yes | no | Channel Allowed values: sms, email, phone. |
| `outcome` | enum | yes | no | Outcome Allowed values: sent, failed, unknown, reached, no_answer, unavailable. |
| `external_reference` | string | no | no | External reference |
| `failure_reason` | text | no | no | Failure reason |
| `reminder_id` | integer | yes | no | Reminder id |
| `staff_caller_id` | integer | no | no | Staff caller id |

### Audit Event (`audit_event`, strong entity)

Append-only audit event for clinical and financial modifications.

**Key attributes:** audit_event_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `audit_event_id` | integer | yes | yes | Primary identifier |
| `target_table` | string | yes | no | Target table |
| `target_id` | string | yes | no | Target id |
| `action` | string | yes | no | Action |
| `occurred_at` | datetime | yes | no | Occurred at |
| `before_snapshot` | json | no | no | Before snapshot |
| `after_snapshot` | json | no | no | After snapshot |
| `actor_account_id` | integer | no | no | Actor account id |

### Security Event (`security_event`, strong entity)

Attempted unauthorized access logged in an independent protected audit channel.

**Key attributes:** security_event_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `security_event_id` | integer | yes | yes | Primary identifier |
| `target_table` | string | no | no | Target table |
| `target_id` | string | no | no | Target id |
| `action` | string | yes | no | Action |
| `occurred_at` | datetime | yes | no | Occurred at |
| `outcome` | enum | yes | no | Outcome Allowed values: allowed, denied. |
| `reason` | text | no | no | Reason |
| `actor_account_id` | integer | no | no | Actor account id |

### Legacy Import (`legacy_import`, strong entity)

Staging/reconciliation metadata for incomplete paper and spreadsheet migration.

**Key attributes:** legacy_import_id (primary identifier)

| Attribute | Type | Required | Unique | Description |
|---|---|---|---|---|
| `legacy_import_id` | integer | yes | yes | Primary identifier |
| `source_system` | string | yes | no | Source system |
| `original_record_id` | string | yes | no | Original record id |
| `record_type` | string | yes | no | Record type |
| `validation_status` | enum | yes | no | Validation status Allowed values: complete, incomplete, needs_review, rejected. |
| `missing_fields` | text | no | no | Missing fields |
| `imported_at` | datetime | yes | no | Imported at |

## Relationships and Cardinalities

Cardinality reads across: the entry for an entity says how many of **that** entity relate to one instance of the other entity. Minimum 0 means optional participation, 1 means mandatory.

### branch_hours references branch (`branch_hours_branch_id_ref`): Branch - Branch Hours

branch_hours.branch_id references branch

- **Type:** one-to-many
- **Branch** as *parent*: exactly one (min 1, max 1)
- **Branch Hours** as *child*: zero or more (min 0, max N)
- Each Branch is associated with zero or more Branch Hours (as child).
- Each Branch Hours is associated with exactly one Branch (as parent).

### branch_closure references branch (`branch_closure_branch_id_ref`): Branch - Branch Closure

branch_closure.branch_id references branch

- **Type:** one-to-many
- **Branch** as *parent*: exactly one (min 1, max 1)
- **Branch Closure** as *child*: zero or more (min 0, max N)
- Each Branch is associated with zero or more Branch Closure (as child).
- Each Branch Closure is associated with exactly one Branch (as parent).

### staff_role references staff (`staff_role_staff_id_ref`): Staff - Staff Role

staff_role.staff_id references staff

- **Type:** one-to-many
- **Staff** as *parent*: exactly one (min 1, max 1)
- **Staff Role** as *child*: zero or more (min 0, max N)
- Each Staff is associated with zero or more Staff Role (as child).
- Each Staff Role is associated with exactly one Staff (as parent).

### staff_branch_assignment references staff (`staff_branch_assignment_staff_id_ref`): Staff - Staff Branch Assignment

staff_branch_assignment.staff_id references staff

- **Type:** one-to-many
- **Staff** as *parent*: exactly one (min 1, max 1)
- **Staff Branch Assignment** as *child*: zero or more (min 0, max N)
- Each Staff is associated with zero or more Staff Branch Assignment (as child).
- Each Staff Branch Assignment is associated with exactly one Staff (as parent).

### staff_branch_assignment references branch (`staff_branch_assignment_branch_id_ref`): Branch - Staff Branch Assignment

staff_branch_assignment.branch_id references branch

- **Type:** one-to-many
- **Branch** as *parent*: exactly one (min 1, max 1)
- **Staff Branch Assignment** as *child*: zero or more (min 0, max N)
- Each Branch is associated with zero or more Staff Branch Assignment (as child).
- Each Staff Branch Assignment is associated with exactly one Branch (as parent).

### veterinarian references staff (`veterinarian_staff_id_ref`): Staff - Veterinarian

veterinarian.staff_id references staff

- **Type:** one-to-one
- **Staff** as *parent*: exactly one (min 1, max 1)
- **Veterinarian** as *child*: zero or one (min 0, max 1)
- Each Staff is associated with zero or one Veterinarian (as child).
- Each Veterinarian is associated with exactly one Staff (as parent).

### vet_specialty references veterinarian (`vet_specialty_veterinarian_id_ref`): Veterinarian - Vet Specialty

vet_specialty.veterinarian_id references veterinarian

- **Type:** one-to-many
- **Veterinarian** as *parent*: exactly one (min 1, max 1)
- **Vet Specialty** as *child*: zero or more (min 0, max N)
- Each Veterinarian is associated with zero or more Vet Specialty (as child).
- Each Vet Specialty is associated with exactly one Veterinarian (as parent).

### vet_specialty references specialty (`vet_specialty_specialty_id_ref`): Specialty - Vet Specialty

vet_specialty.specialty_id references specialty

- **Type:** one-to-many
- **Specialty** as *parent*: exactly one (min 1, max 1)
- **Vet Specialty** as *child*: zero or more (min 0, max N)
- Each Specialty is associated with zero or more Vet Specialty (as child).
- Each Vet Specialty is associated with exactly one Specialty (as parent).

### vet_schedule references veterinarian (`vet_schedule_veterinarian_id_ref`): Veterinarian - Vet Schedule

vet_schedule.veterinarian_id references veterinarian

- **Type:** one-to-many
- **Veterinarian** as *parent*: exactly one (min 1, max 1)
- **Vet Schedule** as *child*: zero or more (min 0, max N)
- Each Veterinarian is associated with zero or more Vet Schedule (as child).
- Each Vet Schedule is associated with exactly one Veterinarian (as parent).

### vet_schedule references branch (`vet_schedule_branch_id_ref`): Branch - Vet Schedule

vet_schedule.branch_id references branch

- **Type:** one-to-many
- **Branch** as *parent*: exactly one (min 1, max 1)
- **Vet Schedule** as *child*: zero or more (min 0, max N)
- Each Branch is associated with zero or more Vet Schedule (as child).
- Each Vet Schedule is associated with exactly one Branch (as parent).

### branch_management references branch (`branch_management_branch_id_ref`): Branch - Branch Management

branch_management.branch_id references branch

- **Type:** one-to-many
- **Branch** as *parent*: exactly one (min 1, max 1)
- **Branch Management** as *child*: zero or more (min 0, max N)
- Each Branch is associated with zero or more Branch Management (as child).
- Each Branch Management is associated with exactly one Branch (as parent).

### branch_management references staff (`branch_management_manager_staff_id_ref`): Staff - Branch Management

branch_management.manager_staff_id references staff

- **Type:** one-to-many
- **Staff** as *parent*: exactly one (min 1, max 1)
- **Branch Management** as *child*: zero or more (min 0, max N)
- Each Staff is associated with zero or more Branch Management (as child).
- Each Branch Management is associated with exactly one Staff (as parent).

### app_account references staff (`app_account_staff_id_ref`): Staff - App Account

app_account.staff_id references staff

- **Type:** one-to-one
- **Staff** as *parent*: exactly one (min 1, max 1)
- **App Account** as *child*: zero or one (min 0, max 1)
- Each Staff is associated with zero or one App Account (as child).
- Each App Account is associated with exactly one Staff (as parent).

### clinical_access_grant references app_account (`clinical_access_grant_app_account_id_ref`): App Account - Clinical Access Grant

clinical_access_grant.app_account_id references app_account

- **Type:** one-to-many
- **App Account** as *parent*: exactly one (min 1, max 1)
- **Clinical Access Grant** as *child*: zero or more (min 0, max N)
- Each App Account is associated with zero or more Clinical Access Grant (as child).
- Each Clinical Access Grant is associated with exactly one App Account (as parent).

### clinical_access_grant references pet (`clinical_access_grant_pet_id_ref`): Pet - Clinical Access Grant

clinical_access_grant.pet_id references pet

- **Type:** one-to-many
- **Pet** as *parent*: exactly one (min 1, max 1)
- **Clinical Access Grant** as *child*: zero or more (min 0, max N)
- Each Pet is associated with zero or more Clinical Access Grant (as child).
- Each Clinical Access Grant is associated with exactly one Pet (as parent).

### owner_phone references owner (`owner_phone_owner_id_ref`): Owner - Owner Phone

owner_phone.owner_id references owner

- **Type:** one-to-many
- **Owner** as *parent*: exactly one (min 1, max 1)
- **Owner Phone** as *child*: zero or more (min 0, max N)
- Each Owner is associated with zero or more Owner Phone (as child).
- Each Owner Phone is associated with exactly one Owner (as parent).

### owner_address references owner (`owner_address_owner_id_ref`): Owner - Owner Address

owner_address.owner_id references owner

- **Type:** one-to-many
- **Owner** as *parent*: exactly one (min 1, max 1)
- **Owner Address** as *child*: zero or more (min 0, max N)
- Each Owner is associated with zero or more Owner Address (as child).
- Each Owner Address is associated with exactly one Owner (as parent).

### owner_contact_permission references owner (`owner_contact_permission_owner_id_ref`): Owner - Owner Contact Permission

owner_contact_permission.owner_id references owner

- **Type:** one-to-many
- **Owner** as *parent*: exactly one (min 1, max 1)
- **Owner Contact Permission** as *child*: zero or more (min 0, max N)
- Each Owner is associated with zero or more Owner Contact Permission (as child).
- Each Owner Contact Permission is associated with exactly one Owner (as parent).

### breed references species (`breed_species_id_ref`): Species - Breed

breed.species_id references species

- **Type:** one-to-many
- **Species** as *parent*: exactly one (min 1, max 1)
- **Breed** as *child*: zero or more (min 0, max N)
- Each Species is associated with zero or more Breed (as child).
- Each Breed is associated with exactly one Species (as parent).

### pet references species (`pet_species_id_ref`): Species - Pet

pet.species_id references species

- **Type:** one-to-many
- **Species** as *parent*: exactly one (min 1, max 1)
- **Pet** as *child*: zero or more (min 0, max N)
- Each Species is associated with zero or more Pet (as child).
- Each Pet is associated with exactly one Species (as parent).

### pet references breed (`pet_breed_id_ref`): Breed - Pet

pet.breed_id references breed

- **Type:** one-to-many
- **Breed** as *parent*: zero or one (min 0, max 1)
- **Pet** as *child*: zero or more (min 0, max N)
- Each Breed is associated with zero or more Pet (as child).
- Each Pet is associated with zero or one Breed (as parent).

### pet_ownership references pet (`pet_ownership_pet_id_ref`): Pet - Pet Ownership

pet_ownership.pet_id references pet

- **Type:** one-to-many
- **Pet** as *parent*: exactly one (min 1, max 1)
- **Pet Ownership** as *child*: zero or more (min 0, max N)
- Each Pet is associated with zero or more Pet Ownership (as child).
- Each Pet Ownership is associated with exactly one Pet (as parent).

### pet_ownership references owner (`pet_ownership_owner_id_ref`): Owner - Pet Ownership

pet_ownership.owner_id references owner

- **Type:** one-to-many
- **Owner** as *parent*: exactly one (min 1, max 1)
- **Pet Ownership** as *child*: zero or more (min 0, max N)
- Each Owner is associated with zero or more Pet Ownership (as child).
- Each Pet Ownership is associated with exactly one Owner (as parent).

### pet_allergy references pet (`pet_allergy_pet_id_ref`): Pet - Pet Allergy

pet_allergy.pet_id references pet

- **Type:** one-to-many
- **Pet** as *parent*: exactly one (min 1, max 1)
- **Pet Allergy** as *child*: zero or more (min 0, max N)
- Each Pet is associated with zero or more Pet Allergy (as child).
- Each Pet Allergy is associated with exactly one Pet (as parent).

### weight_measurement references pet (`weight_measurement_pet_id_ref`): Pet - Weight Measurement

weight_measurement.pet_id references pet

- **Type:** one-to-many
- **Pet** as *parent*: exactly one (min 1, max 1)
- **Weight Measurement** as *child*: zero or more (min 0, max N)
- Each Pet is associated with zero or more Weight Measurement (as child).
- Each Weight Measurement is associated with exactly one Pet (as parent).

### appointment references pet (`appointment_pet_id_ref`): Pet - Appointment

appointment.pet_id references pet

- **Type:** one-to-many
- **Pet** as *parent*: exactly one (min 1, max 1)
- **Appointment** as *child*: zero or more (min 0, max N)
- Each Pet is associated with zero or more Appointment (as child).
- Each Appointment is associated with exactly one Pet (as parent).

### appointment references owner (`appointment_booking_owner_id_ref`): Owner - Appointment

appointment.booking_owner_id references owner

- **Type:** one-to-many
- **Owner** as *parent*: zero or one (min 0, max 1)
- **Appointment** as *child*: zero or more (min 0, max N)
- Each Owner is associated with zero or more Appointment (as child).
- Each Appointment is associated with zero or one Owner (as parent).

### appointment references branch (`appointment_branch_id_ref`): Branch - Appointment

appointment.branch_id references branch

- **Type:** one-to-many
- **Branch** as *parent*: exactly one (min 1, max 1)
- **Appointment** as *child*: zero or more (min 0, max N)
- Each Branch is associated with zero or more Appointment (as child).
- Each Appointment is associated with exactly one Branch (as parent).

### appointment references veterinarian (`appointment_booked_vet_id_ref`): Veterinarian - Appointment

appointment.booked_vet_id references veterinarian

- **Type:** one-to-many
- **Veterinarian** as *parent*: exactly one (min 1, max 1)
- **Appointment** as *child*: zero or more (min 0, max N)
- Each Veterinarian is associated with zero or more Appointment (as child).
- Each Appointment is associated with exactly one Veterinarian (as parent).

### appointment references veterinarian (`appointment_effective_vet_id_ref`): Veterinarian - Appointment

appointment.effective_vet_id references veterinarian

- **Type:** one-to-many
- **Veterinarian** as *parent*: exactly one (min 1, max 1)
- **Appointment** as *child*: zero or more (min 0, max N)
- Each Veterinarian is associated with zero or more Appointment (as child).
- Each Appointment is associated with exactly one Veterinarian (as parent).

### appointment references veterinarian (`appointment_actual_vet_id_ref`): Veterinarian - Appointment

appointment.actual_vet_id references veterinarian

- **Type:** one-to-many
- **Veterinarian** as *parent*: zero or one (min 0, max 1)
- **Appointment** as *child*: zero or more (min 0, max N)
- Each Veterinarian is associated with zero or more Appointment (as child).
- Each Appointment is associated with zero or one Veterinarian (as parent).

### appointment_change references appointment (`appointment_change_appointment_id_ref`): Appointment - Appointment Change

appointment_change.appointment_id references appointment

- **Type:** one-to-many
- **Appointment** as *parent*: exactly one (min 1, max 1)
- **Appointment Change** as *child*: zero or more (min 0, max N)
- Each Appointment is associated with zero or more Appointment Change (as child).
- Each Appointment Change is associated with exactly one Appointment (as parent).

### appointment_change references staff (`appointment_change_changed_by_staff_id_ref`): Staff - Appointment Change

appointment_change.changed_by_staff_id references staff

- **Type:** one-to-many
- **Staff** as *parent*: zero or one (min 0, max 1)
- **Appointment Change** as *child*: zero or more (min 0, max N)
- Each Staff is associated with zero or more Appointment Change (as child).
- Each Appointment Change is associated with zero or one Staff (as parent).

### scheduling_exception references appointment (`scheduling_exception_appointment_id_ref`): Appointment - Scheduling Exception

scheduling_exception.appointment_id references appointment

- **Type:** one-to-one
- **Appointment** as *parent*: exactly one (min 1, max 1)
- **Scheduling Exception** as *child*: zero or one (min 0, max 1)
- Each Appointment is associated with zero or one Scheduling Exception (as child).
- Each Scheduling Exception is associated with exactly one Appointment (as parent).

### scheduling_exception references staff (`scheduling_exception_authorized_by_staff_id_ref`): Staff - Scheduling Exception

scheduling_exception.authorized_by_staff_id references staff

- **Type:** one-to-many
- **Staff** as *parent*: exactly one (min 1, max 1)
- **Scheduling Exception** as *child*: zero or more (min 0, max N)
- Each Staff is associated with zero or more Scheduling Exception (as child).
- Each Scheduling Exception is associated with exactly one Staff (as parent).

### medical_record references appointment (`medical_record_appointment_id_ref`): Appointment - Medical Record

medical_record.appointment_id references appointment

- **Type:** one-to-one
- **Appointment** as *parent*: exactly one (min 1, max 1)
- **Medical Record** as *child*: zero or one (min 0, max 1)
- Each Appointment is associated with zero or one Medical Record (as child).
- Each Medical Record is associated with exactly one Appointment (as parent).

### medical_record references veterinarian (`medical_record_treating_vet_id_ref`): Veterinarian - Medical Record

medical_record.treating_vet_id references veterinarian

- **Type:** one-to-many
- **Veterinarian** as *parent*: exactly one (min 1, max 1)
- **Medical Record** as *child*: zero or more (min 0, max N)
- Each Veterinarian is associated with zero or more Medical Record (as child).
- Each Medical Record is associated with exactly one Veterinarian (as parent).

### medical_amendment references medical_record (`medical_amendment_medical_record_id_ref`): Medical Record - Medical Amendment

medical_amendment.medical_record_id references medical_record

- **Type:** one-to-many
- **Medical Record** as *parent*: exactly one (min 1, max 1)
- **Medical Amendment** as *child*: zero or more (min 0, max N)
- Each Medical Record is associated with zero or more Medical Amendment (as child).
- Each Medical Amendment is associated with exactly one Medical Record (as parent).

### medical_amendment references staff (`medical_amendment_amended_by_staff_id_ref`): Staff - Medical Amendment

medical_amendment.amended_by_staff_id references staff

- **Type:** one-to-many
- **Staff** as *parent*: exactly one (min 1, max 1)
- **Medical Amendment** as *child*: zero or more (min 0, max N)
- Each Staff is associated with zero or more Medical Amendment (as child).
- Each Medical Amendment is associated with exactly one Staff (as parent).

### clinical_follow_up references medical_record (`clinical_follow_up_medical_record_id_ref`): Medical Record - Clinical Follow Up

clinical_follow_up.medical_record_id references medical_record

- **Type:** one-to-many
- **Medical Record** as *parent*: exactly one (min 1, max 1)
- **Clinical Follow Up** as *child*: zero or more (min 0, max N)
- Each Medical Record is associated with zero or more Clinical Follow Up (as child).
- Each Clinical Follow Up is associated with exactly one Medical Record (as parent).

### record_diagnosis references medical_record (`record_diagnosis_medical_record_id_ref`): Medical Record - Record Diagnosis

record_diagnosis.medical_record_id references medical_record

- **Type:** one-to-many
- **Medical Record** as *parent*: exactly one (min 1, max 1)
- **Record Diagnosis** as *child*: zero or more (min 0, max N)
- Each Medical Record is associated with zero or more Record Diagnosis (as child).
- Each Record Diagnosis is associated with exactly one Medical Record (as parent).

### record_diagnosis references diagnosis_code (`record_diagnosis_diagnosis_code_id_ref`): Diagnosis Code - Record Diagnosis

record_diagnosis.diagnosis_code_id references diagnosis_code

- **Type:** one-to-many
- **Diagnosis Code** as *parent*: exactly one (min 1, max 1)
- **Record Diagnosis** as *child*: zero or more (min 0, max N)
- Each Diagnosis Code is associated with zero or more Record Diagnosis (as child).
- Each Record Diagnosis is associated with exactly one Diagnosis Code (as parent).

### performed_procedure references medical_record (`performed_procedure_medical_record_id_ref`): Medical Record - Performed Procedure

performed_procedure.medical_record_id references medical_record

- **Type:** one-to-many
- **Medical Record** as *parent*: exactly one (min 1, max 1)
- **Performed Procedure** as *child*: zero or more (min 0, max N)
- Each Medical Record is associated with zero or more Performed Procedure (as child).
- Each Performed Procedure is associated with exactly one Medical Record (as parent).

### performed_procedure references procedure_catalog (`performed_procedure_procedure_catalog_id_ref`): Procedure Catalog - Performed Procedure

performed_procedure.procedure_catalog_id references procedure_catalog

- **Type:** one-to-many
- **Procedure Catalog** as *parent*: exactly one (min 1, max 1)
- **Performed Procedure** as *child*: zero or more (min 0, max N)
- Each Procedure Catalog is associated with zero or more Performed Procedure (as child).
- Each Performed Procedure is associated with exactly one Procedure Catalog (as parent).

### procedure_assistant references performed_procedure (`procedure_assistant_performed_procedure_id_ref`): Performed Procedure - Procedure Assistant

procedure_assistant.performed_procedure_id references performed_procedure

- **Type:** one-to-many
- **Performed Procedure** as *parent*: exactly one (min 1, max 1)
- **Procedure Assistant** as *child*: zero or more (min 0, max N)
- Each Performed Procedure is associated with zero or more Procedure Assistant (as child).
- Each Procedure Assistant is associated with exactly one Performed Procedure (as parent).

### procedure_assistant references staff (`procedure_assistant_staff_id_ref`): Staff - Procedure Assistant

procedure_assistant.staff_id references staff

- **Type:** one-to-many
- **Staff** as *parent*: exactly one (min 1, max 1)
- **Procedure Assistant** as *child*: zero or more (min 0, max N)
- Each Staff is associated with zero or more Procedure Assistant (as child).
- Each Procedure Assistant is associated with exactly one Staff (as parent).

### vaccination references performed_procedure (`vaccination_performed_procedure_id_ref`): Performed Procedure - Vaccination

vaccination.performed_procedure_id references performed_procedure

- **Type:** one-to-one
- **Performed Procedure** as *parent*: exactly one (min 1, max 1)
- **Vaccination** as *child*: zero or one (min 0, max 1)
- Each Performed Procedure is associated with zero or one Vaccination (as child).
- Each Vaccination is associated with exactly one Performed Procedure (as parent).

### prescription references medical_record (`prescription_medical_record_id_ref`): Medical Record - Prescription

prescription.medical_record_id references medical_record

- **Type:** one-to-one
- **Medical Record** as *parent*: exactly one (min 1, max 1)
- **Prescription** as *child*: zero or one (min 0, max 1)
- Each Medical Record is associated with zero or one Prescription (as child).
- Each Prescription is associated with exactly one Medical Record (as parent).

### prescription references veterinarian (`prescription_prescriber_vet_id_ref`): Veterinarian - Prescription

prescription.prescriber_vet_id references veterinarian

- **Type:** one-to-many
- **Veterinarian** as *parent*: exactly one (min 1, max 1)
- **Prescription** as *child*: zero or more (min 0, max N)
- Each Veterinarian is associated with zero or more Prescription (as child).
- Each Prescription is associated with exactly one Veterinarian (as parent).

### prescription_line references prescription (`prescription_line_prescription_id_ref`): Prescription - Prescription Line

prescription_line.prescription_id references prescription

- **Type:** one-to-many
- **Prescription** as *parent*: exactly one (min 1, max 1)
- **Prescription Line** as *child*: zero or more (min 0, max N)
- Each Prescription is associated with zero or more Prescription Line (as child).
- Each Prescription Line is associated with exactly one Prescription (as parent).

### prescription_line references product (`prescription_line_product_id_ref`): Product - Prescription Line

prescription_line.product_id references product

- **Type:** one-to-many
- **Product** as *parent*: exactly one (min 1, max 1)
- **Prescription Line** as *child*: zero or more (min 0, max N)
- Each Product is associated with zero or more Prescription Line (as child).
- Each Prescription Line is associated with exactly one Product (as parent).

### lab_test_parameter references lab_test_type (`lab_test_parameter_lab_test_type_id_ref`): Lab Test Type - Lab Test Parameter

lab_test_parameter.lab_test_type_id references lab_test_type

- **Type:** one-to-many
- **Lab Test Type** as *parent*: exactly one (min 1, max 1)
- **Lab Test Parameter** as *child*: zero or more (min 0, max N)
- Each Lab Test Type is associated with zero or more Lab Test Parameter (as child).
- Each Lab Test Parameter is associated with exactly one Lab Test Type (as parent).

### lab_test_parameter references lab_parameter (`lab_test_parameter_lab_parameter_id_ref`): Lab Parameter - Lab Test Parameter

lab_test_parameter.lab_parameter_id references lab_parameter

- **Type:** one-to-many
- **Lab Parameter** as *parent*: exactly one (min 1, max 1)
- **Lab Test Parameter** as *child*: zero or more (min 0, max N)
- Each Lab Parameter is associated with zero or more Lab Test Parameter (as child).
- Each Lab Test Parameter is associated with exactly one Lab Parameter (as parent).

### lab_order references medical_record (`lab_order_medical_record_id_ref`): Medical Record - Lab Order

lab_order.medical_record_id references medical_record

- **Type:** one-to-many
- **Medical Record** as *parent*: exactly one (min 1, max 1)
- **Lab Order** as *child*: zero or more (min 0, max N)
- Each Medical Record is associated with zero or more Lab Order (as child).
- Each Lab Order is associated with exactly one Medical Record (as parent).

### lab_order references lab_test_type (`lab_order_lab_test_type_id_ref`): Lab Test Type - Lab Order

lab_order.lab_test_type_id references lab_test_type

- **Type:** one-to-many
- **Lab Test Type** as *parent*: exactly one (min 1, max 1)
- **Lab Order** as *child*: zero or more (min 0, max N)
- Each Lab Test Type is associated with zero or more Lab Order (as child).
- Each Lab Order is associated with exactly one Lab Test Type (as parent).

### lab_order references veterinarian (`lab_order_ordered_by_vet_id_ref`): Veterinarian - Lab Order

lab_order.ordered_by_vet_id references veterinarian

- **Type:** one-to-many
- **Veterinarian** as *parent*: exactly one (min 1, max 1)
- **Lab Order** as *child*: zero or more (min 0, max N)
- Each Veterinarian is associated with zero or more Lab Order (as child).
- Each Lab Order is associated with exactly one Veterinarian (as parent).

### lab_result references lab_order (`lab_result_lab_order_id_ref`): Lab Order - Lab Result

lab_result.lab_order_id references lab_order

- **Type:** one-to-many
- **Lab Order** as *parent*: exactly one (min 1, max 1)
- **Lab Result** as *child*: zero or more (min 0, max N)
- Each Lab Order is associated with zero or more Lab Result (as child).
- Each Lab Result is associated with exactly one Lab Order (as parent).

### lab_result references lab_test_parameter (`lab_result_lab_test_parameter_id_ref`): Lab Test Parameter - Lab Result

lab_result.lab_test_parameter_id references lab_test_parameter

- **Type:** one-to-many
- **Lab Test Parameter** as *parent*: exactly one (min 1, max 1)
- **Lab Result** as *child*: zero or more (min 0, max N)
- Each Lab Test Parameter is associated with zero or more Lab Result (as child).
- Each Lab Result is associated with exactly one Lab Test Parameter (as parent).

### clinical_attachment references medical_record (`clinical_attachment_medical_record_id_ref`): Medical Record - Clinical Attachment

clinical_attachment.medical_record_id references medical_record

- **Type:** one-to-many
- **Medical Record** as *parent*: exactly one (min 1, max 1)
- **Clinical Attachment** as *child*: zero or more (min 0, max N)
- Each Medical Record is associated with zero or more Clinical Attachment (as child).
- Each Clinical Attachment is associated with exactly one Medical Record (as parent).

### clinical_attachment references lab_order (`clinical_attachment_lab_order_id_ref`): Lab Order - Clinical Attachment

clinical_attachment.lab_order_id references lab_order

- **Type:** one-to-many
- **Lab Order** as *parent*: zero or one (min 0, max 1)
- **Clinical Attachment** as *child*: zero or more (min 0, max N)
- Each Lab Order is associated with zero or more Clinical Attachment (as child).
- Each Clinical Attachment is associated with zero or one Lab Order (as parent).

### clinical_attachment references staff (`clinical_attachment_uploaded_by_staff_id_ref`): Staff - Clinical Attachment

clinical_attachment.uploaded_by_staff_id references staff

- **Type:** one-to-many
- **Staff** as *parent*: exactly one (min 1, max 1)
- **Clinical Attachment** as *child*: zero or more (min 0, max N)
- Each Staff is associated with zero or more Clinical Attachment (as child).
- Each Clinical Attachment is associated with exactly one Staff (as parent).

### supplier_product references supplier (`supplier_product_supplier_id_ref`): Supplier - Supplier Product

supplier_product.supplier_id references supplier

- **Type:** one-to-many
- **Supplier** as *parent*: exactly one (min 1, max 1)
- **Supplier Product** as *child*: zero or more (min 0, max N)
- Each Supplier is associated with zero or more Supplier Product (as child).
- Each Supplier Product is associated with exactly one Supplier (as parent).

### supplier_product references product (`supplier_product_product_id_ref`): Product - Supplier Product

supplier_product.product_id references product

- **Type:** one-to-many
- **Product** as *parent*: exactly one (min 1, max 1)
- **Supplier Product** as *child*: zero or more (min 0, max N)
- Each Product is associated with zero or more Supplier Product (as child).
- Each Supplier Product is associated with exactly one Product (as parent).

### inventory_batch references product (`inventory_batch_product_id_ref`): Product - Inventory Batch

inventory_batch.product_id references product

- **Type:** one-to-many
- **Product** as *parent*: exactly one (min 1, max 1)
- **Inventory Batch** as *child*: zero or more (min 0, max N)
- Each Product is associated with zero or more Inventory Batch (as child).
- Each Inventory Batch is associated with exactly one Product (as parent).

### inventory_batch references supplier (`inventory_batch_supplier_id_ref`): Supplier - Inventory Batch

inventory_batch.supplier_id references supplier

- **Type:** one-to-many
- **Supplier** as *parent*: zero or one (min 0, max 1)
- **Inventory Batch** as *child*: zero or more (min 0, max N)
- Each Supplier is associated with zero or more Inventory Batch (as child).
- Each Inventory Batch is associated with zero or one Supplier (as parent).

### branch_batch_stock references branch (`branch_batch_stock_branch_id_ref`): Branch - Branch Batch Stock

branch_batch_stock.branch_id references branch

- **Type:** one-to-many
- **Branch** as *parent*: exactly one (min 1, max 1)
- **Branch Batch Stock** as *child*: zero or more (min 0, max N)
- Each Branch is associated with zero or more Branch Batch Stock (as child).
- Each Branch Batch Stock is associated with exactly one Branch (as parent).

### branch_batch_stock references inventory_batch (`branch_batch_stock_inventory_batch_id_ref`): Inventory Batch - Branch Batch Stock

branch_batch_stock.inventory_batch_id references inventory_batch

- **Type:** one-to-many
- **Inventory Batch** as *parent*: exactly one (min 1, max 1)
- **Branch Batch Stock** as *child*: zero or more (min 0, max N)
- Each Inventory Batch is associated with zero or more Branch Batch Stock (as child).
- Each Branch Batch Stock is associated with exactly one Inventory Batch (as parent).

### branch_item_setting references branch (`branch_item_setting_branch_id_ref`): Branch - Branch Item Setting

branch_item_setting.branch_id references branch

- **Type:** one-to-many
- **Branch** as *parent*: exactly one (min 1, max 1)
- **Branch Item Setting** as *child*: zero or more (min 0, max N)
- Each Branch is associated with zero or more Branch Item Setting (as child).
- Each Branch Item Setting is associated with exactly one Branch (as parent).

### branch_item_setting references product (`branch_item_setting_product_id_ref`): Product - Branch Item Setting

branch_item_setting.product_id references product

- **Type:** one-to-many
- **Product** as *parent*: exactly one (min 1, max 1)
- **Branch Item Setting** as *child*: zero or more (min 0, max N)
- Each Product is associated with zero or more Branch Item Setting (as child).
- Each Branch Item Setting is associated with exactly one Product (as parent).

### stock_transfer references branch (`stock_transfer_source_branch_id_ref`): Branch - Stock Transfer

stock_transfer.source_branch_id references branch

- **Type:** one-to-many
- **Branch** as *parent*: exactly one (min 1, max 1)
- **Stock Transfer** as *child*: zero or more (min 0, max N)
- Each Branch is associated with zero or more Stock Transfer (as child).
- Each Stock Transfer is associated with exactly one Branch (as parent).

### stock_transfer references branch (`stock_transfer_dest_branch_id_ref`): Branch - Stock Transfer

stock_transfer.dest_branch_id references branch

- **Type:** one-to-many
- **Branch** as *parent*: exactly one (min 1, max 1)
- **Stock Transfer** as *child*: zero or more (min 0, max N)
- Each Branch is associated with zero or more Stock Transfer (as child).
- Each Stock Transfer is associated with exactly one Branch (as parent).

### stock_transfer references staff (`stock_transfer_created_by_staff_id_ref`): Staff - Stock Transfer

stock_transfer.created_by_staff_id references staff

- **Type:** one-to-many
- **Staff** as *parent*: exactly one (min 1, max 1)
- **Stock Transfer** as *child*: zero or more (min 0, max N)
- Each Staff is associated with zero or more Stock Transfer (as child).
- Each Stock Transfer is associated with exactly one Staff (as parent).

### stock_movement references branch (`stock_movement_branch_id_ref`): Branch - Stock Movement

stock_movement.branch_id references branch

- **Type:** one-to-many
- **Branch** as *parent*: exactly one (min 1, max 1)
- **Stock Movement** as *child*: zero or more (min 0, max N)
- Each Branch is associated with zero or more Stock Movement (as child).
- Each Stock Movement is associated with exactly one Branch (as parent).

### stock_movement references inventory_batch (`stock_movement_inventory_batch_id_ref`): Inventory Batch - Stock Movement

stock_movement.inventory_batch_id references inventory_batch

- **Type:** one-to-many
- **Inventory Batch** as *parent*: exactly one (min 1, max 1)
- **Stock Movement** as *child*: zero or more (min 0, max N)
- Each Inventory Batch is associated with zero or more Stock Movement (as child).
- Each Stock Movement is associated with exactly one Inventory Batch (as parent).

### stock_movement references staff (`stock_movement_handled_by_staff_id_ref`): Staff - Stock Movement

stock_movement.handled_by_staff_id references staff

- **Type:** one-to-many
- **Staff** as *parent*: exactly one (min 1, max 1)
- **Stock Movement** as *child*: zero or more (min 0, max N)
- Each Staff is associated with zero or more Stock Movement (as child).
- Each Stock Movement is associated with exactly one Staff (as parent).

### stock_movement references stock_transfer (`stock_movement_stock_transfer_id_ref`): Stock Transfer - Stock Movement

stock_movement.stock_transfer_id references stock_transfer

- **Type:** one-to-many
- **Stock Transfer** as *parent*: zero or one (min 0, max 1)
- **Stock Movement** as *child*: zero or more (min 0, max N)
- Each Stock Transfer is associated with zero or more Stock Movement (as child).
- Each Stock Movement is associated with zero or one Stock Transfer (as parent).

### stock_movement references performed_procedure (`stock_movement_performed_procedure_id_ref`): Performed Procedure - Stock Movement

stock_movement.performed_procedure_id references performed_procedure

- **Type:** one-to-many
- **Performed Procedure** as *parent*: zero or one (min 0, max 1)
- **Stock Movement** as *child*: zero or more (min 0, max N)
- Each Performed Procedure is associated with zero or more Stock Movement (as child).
- Each Stock Movement is associated with zero or one Performed Procedure (as parent).

### inventory_return references stock_movement (`inventory_return_stock_movement_id_ref`): Stock Movement - Inventory Return

inventory_return.stock_movement_id references stock_movement

- **Type:** one-to-one
- **Stock Movement** as *parent*: exactly one (min 1, max 1)
- **Inventory Return** as *child*: zero or one (min 0, max 1)
- Each Stock Movement is associated with zero or one Inventory Return (as child).
- Each Inventory Return is associated with exactly one Stock Movement (as parent).

### product_price_history references product (`product_price_history_product_id_ref`): Product - Product Price History

product_price_history.product_id references product

- **Type:** one-to-many
- **Product** as *parent*: exactly one (min 1, max 1)
- **Product Price History** as *child*: zero or more (min 0, max N)
- Each Product is associated with zero or more Product Price History (as child).
- Each Product Price History is associated with exactly one Product (as parent).

### procedure_price_history references procedure_catalog (`procedure_price_history_procedure_catalog_id_ref`): Procedure Catalog - Procedure Price History

procedure_price_history.procedure_catalog_id references procedure_catalog

- **Type:** one-to-many
- **Procedure Catalog** as *parent*: exactly one (min 1, max 1)
- **Procedure Price History** as *child*: zero or more (min 0, max N)
- Each Procedure Catalog is associated with zero or more Procedure Price History (as child).
- Each Procedure Price History is associated with exactly one Procedure Catalog (as parent).

### vaccination references product (`vaccination_vaccine_product_id_ref`): Product - Vaccination

vaccination.vaccine_product_id references product

- **Type:** one-to-many
- **Product** as *parent*: exactly one (min 1, max 1)
- **Vaccination** as *child*: zero or more (min 0, max N)
- Each Product is associated with zero or more Vaccination (as child).
- Each Vaccination is associated with exactly one Product (as parent).

### vaccination references inventory_batch (`vaccination_batch_id_ref`): Inventory Batch - Vaccination

vaccination.batch_id references inventory_batch

- **Type:** one-to-many
- **Inventory Batch** as *parent*: exactly one (min 1, max 1)
- **Vaccination** as *child*: zero or more (min 0, max N)
- Each Inventory Batch is associated with zero or more Vaccination (as child).
- Each Vaccination is associated with exactly one Inventory Batch (as parent).

### invoice references branch (`invoice_branch_id_ref`): Branch - Invoice

invoice.branch_id references branch

- **Type:** one-to-many
- **Branch** as *parent*: exactly one (min 1, max 1)
- **Invoice** as *child*: zero or more (min 0, max N)
- Each Branch is associated with zero or more Invoice (as child).
- Each Invoice is associated with exactly one Branch (as parent).

### invoice references appointment (`invoice_appointment_id_ref`): Appointment - Invoice

invoice.appointment_id references appointment

- **Type:** one-to-many
- **Appointment** as *parent*: zero or one (min 0, max 1)
- **Invoice** as *child*: zero or more (min 0, max N)
- Each Appointment is associated with zero or more Invoice (as child).
- Each Invoice is associated with zero or one Appointment (as parent).

### invoice references owner (`invoice_billed_owner_id_ref`): Owner - Invoice

invoice.billed_owner_id references owner

- **Type:** one-to-many
- **Owner** as *parent*: zero or one (min 0, max 1)
- **Invoice** as *child*: zero or more (min 0, max N)
- Each Owner is associated with zero or more Invoice (as child).
- Each Invoice is associated with zero or one Owner (as parent).

### invoice references invoice (`invoice_replaces_invoice`): Invoice - Invoice

invoice.replaces_invoice_id references invoice

- **Type:** one-to-many
- **Invoice** as *parent*: zero or one (min 0, max 1)
- **Invoice** as *child*: zero or more (min 0, max N)
- Each Invoice is associated with zero or more Invoice (as child).
- Each Invoice is associated with zero or one Invoice (as parent).

### invoice_line references invoice (`invoice_line_invoice_id_ref`): Invoice - Invoice Line

invoice_line.invoice_id references invoice

- **Type:** one-to-many
- **Invoice** as *parent*: exactly one (min 1, max 1)
- **Invoice Line** as *child*: zero or more (min 0, max N)
- Each Invoice is associated with zero or more Invoice Line (as child).
- Each Invoice Line is associated with exactly one Invoice (as parent).

### invoice_line references procedure_catalog (`invoice_line_procedure_catalog_id_ref`): Procedure Catalog - Invoice Line

invoice_line.procedure_catalog_id references procedure_catalog

- **Type:** one-to-many
- **Procedure Catalog** as *parent*: zero or one (min 0, max 1)
- **Invoice Line** as *child*: zero or more (min 0, max N)
- Each Procedure Catalog is associated with zero or more Invoice Line (as child).
- Each Invoice Line is associated with zero or one Procedure Catalog (as parent).

### invoice_line references product (`invoice_line_product_id_ref`): Product - Invoice Line

invoice_line.product_id references product

- **Type:** one-to-many
- **Product** as *parent*: zero or one (min 0, max 1)
- **Invoice Line** as *child*: zero or more (min 0, max N)
- Each Product is associated with zero or more Invoice Line (as child).
- Each Invoice Line is associated with zero or one Product (as parent).

### stock_movement references invoice_line (`stock_movement_invoice_line_id_ref`): Invoice Line - Stock Movement

stock_movement.invoice_line_id references invoice_line

- **Type:** one-to-many
- **Invoice Line** as *parent*: zero or one (min 0, max 1)
- **Stock Movement** as *child*: zero or more (min 0, max N)
- Each Invoice Line is associated with zero or more Stock Movement (as child).
- Each Stock Movement is associated with zero or one Invoice Line (as parent).

### payment references invoice (`payment_invoice_id_ref`): Invoice - Payment

payment.invoice_id references invoice

- **Type:** one-to-many
- **Invoice** as *parent*: exactly one (min 1, max 1)
- **Payment** as *child*: zero or more (min 0, max N)
- Each Invoice is associated with zero or more Payment (as child).
- Each Payment is associated with exactly one Invoice (as parent).

### payment references staff (`payment_received_by_staff_id_ref`): Staff - Payment

payment.received_by_staff_id references staff

- **Type:** one-to-many
- **Staff** as *parent*: exactly one (min 1, max 1)
- **Payment** as *child*: zero or more (min 0, max N)
- Each Staff is associated with zero or more Payment (as child).
- Each Payment is associated with exactly one Staff (as parent).

### payment_allocation references payment (`payment_allocation_payment_id_ref`): Payment - Payment Allocation

payment_allocation.payment_id references payment

- **Type:** one-to-many
- **Payment** as *parent*: exactly one (min 1, max 1)
- **Payment Allocation** as *child*: zero or more (min 0, max N)
- Each Payment is associated with zero or more Payment Allocation (as child).
- Each Payment Allocation is associated with exactly one Payment (as parent).

### payment_allocation references invoice (`payment_allocation_invoice_id_ref`): Invoice - Payment Allocation

payment_allocation.invoice_id references invoice

- **Type:** one-to-many
- **Invoice** as *parent*: exactly one (min 1, max 1)
- **Payment Allocation** as *child*: zero or more (min 0, max N)
- Each Invoice is associated with zero or more Payment Allocation (as child).
- Each Payment Allocation is associated with exactly one Invoice (as parent).

### financial_adjustment references invoice (`financial_adjustment_invoice_id_ref`): Invoice - Financial Adjustment

financial_adjustment.invoice_id references invoice

- **Type:** one-to-many
- **Invoice** as *parent*: exactly one (min 1, max 1)
- **Financial Adjustment** as *child*: zero or more (min 0, max N)
- Each Invoice is associated with zero or more Financial Adjustment (as child).
- Each Financial Adjustment is associated with exactly one Invoice (as parent).

### financial_adjustment references staff (`financial_adjustment_authorized_by_staff_id_ref`): Staff - Financial Adjustment

financial_adjustment.authorized_by_staff_id references staff

- **Type:** one-to-many
- **Staff** as *parent*: exactly one (min 1, max 1)
- **Financial Adjustment** as *child*: zero or more (min 0, max N)
- Each Staff is associated with zero or more Financial Adjustment (as child).
- Each Financial Adjustment is associated with exactly one Staff (as parent).

### refund references payment (`refund_payment_id_ref`): Payment - Refund

refund.payment_id references payment

- **Type:** one-to-many
- **Payment** as *parent*: exactly one (min 1, max 1)
- **Refund** as *child*: zero or more (min 0, max N)
- Each Payment is associated with zero or more Refund (as child).
- Each Refund is associated with exactly one Payment (as parent).

### refund references staff (`refund_authorized_by_staff_id_ref`): Staff - Refund

refund.authorized_by_staff_id references staff

- **Type:** one-to-many
- **Staff** as *parent*: exactly one (min 1, max 1)
- **Refund** as *child*: zero or more (min 0, max N)
- Each Staff is associated with zero or more Refund (as child).
- Each Refund is associated with exactly one Staff (as parent).

### customer_credit references owner (`customer_credit_owner_id_ref`): Owner - Customer Credit

customer_credit.owner_id references owner

- **Type:** one-to-many
- **Owner** as *parent*: exactly one (min 1, max 1)
- **Customer Credit** as *child*: zero or more (min 0, max N)
- Each Owner is associated with zero or more Customer Credit (as child).
- Each Customer Credit is associated with exactly one Owner (as parent).

### customer_credit references payment (`customer_credit_payment_id_ref`): Payment - Customer Credit

customer_credit.payment_id references payment

- **Type:** one-to-many
- **Payment** as *parent*: exactly one (min 1, max 1)
- **Customer Credit** as *child*: zero or more (min 0, max N)
- Each Payment is associated with zero or more Customer Credit (as child).
- Each Customer Credit is associated with exactly one Payment (as parent).

### credit_transfer references customer_credit (`credit_transfer_customer_credit_id_ref`): Customer Credit - Credit Transfer

credit_transfer.customer_credit_id references customer_credit

- **Type:** one-to-many
- **Customer Credit** as *parent*: exactly one (min 1, max 1)
- **Credit Transfer** as *child*: zero or more (min 0, max N)
- Each Customer Credit is associated with zero or more Credit Transfer (as child).
- Each Credit Transfer is associated with exactly one Customer Credit (as parent).

### credit_transfer references invoice (`credit_transfer_invoice_id_ref`): Invoice - Credit Transfer

credit_transfer.invoice_id references invoice

- **Type:** one-to-many
- **Invoice** as *parent*: exactly one (min 1, max 1)
- **Credit Transfer** as *child*: zero or more (min 0, max N)
- Each Invoice is associated with zero or more Credit Transfer (as child).
- Each Credit Transfer is associated with exactly one Invoice (as parent).

### credit_transfer references staff (`credit_transfer_authorized_by_staff_id_ref`): Staff - Credit Transfer

credit_transfer.authorized_by_staff_id references staff

- **Type:** one-to-many
- **Staff** as *parent*: exactly one (min 1, max 1)
- **Credit Transfer** as *child*: zero or more (min 0, max N)
- Each Staff is associated with zero or more Credit Transfer (as child).
- Each Credit Transfer is associated with exactly one Staff (as parent).

### reminder references owner (`reminder_owner_id_ref`): Owner - Reminder

reminder.owner_id references owner

- **Type:** one-to-many
- **Owner** as *parent*: exactly one (min 1, max 1)
- **Reminder** as *child*: zero or more (min 0, max N)
- Each Owner is associated with zero or more Reminder (as child).
- Each Reminder is associated with exactly one Owner (as parent).

### reminder references pet (`reminder_pet_id_ref`): Pet - Reminder

reminder.pet_id references pet

- **Type:** one-to-many
- **Pet** as *parent*: zero or one (min 0, max 1)
- **Reminder** as *child*: zero or more (min 0, max N)
- Each Pet is associated with zero or more Reminder (as child).
- Each Reminder is associated with zero or one Pet (as parent).

### reminder references appointment (`reminder_appointment_id_ref`): Appointment - Reminder

reminder.appointment_id references appointment

- **Type:** one-to-many
- **Appointment** as *parent*: zero or one (min 0, max 1)
- **Reminder** as *child*: zero or more (min 0, max N)
- Each Appointment is associated with zero or more Reminder (as child).
- Each Reminder is associated with zero or one Appointment (as parent).

### reminder references vaccination (`reminder_vaccination_id_ref`): Vaccination - Reminder

reminder.vaccination_id references vaccination

- **Type:** one-to-many
- **Vaccination** as *parent*: zero or one (min 0, max 1)
- **Reminder** as *child*: zero or more (min 0, max N)
- Each Vaccination is associated with zero or more Reminder (as child).
- Each Reminder is associated with zero or one Vaccination (as parent).

### reminder_attempt references reminder (`reminder_attempt_reminder_id_ref`): Reminder - Reminder Attempt

reminder_attempt.reminder_id references reminder

- **Type:** one-to-many
- **Reminder** as *parent*: exactly one (min 1, max 1)
- **Reminder Attempt** as *child*: zero or more (min 0, max N)
- Each Reminder is associated with zero or more Reminder Attempt (as child).
- Each Reminder Attempt is associated with exactly one Reminder (as parent).

### reminder_attempt references staff (`reminder_attempt_staff_caller_id_ref`): Staff - Reminder Attempt

reminder_attempt.staff_caller_id references staff

- **Type:** one-to-many
- **Staff** as *parent*: zero or one (min 0, max 1)
- **Reminder Attempt** as *child*: zero or more (min 0, max N)
- Each Staff is associated with zero or more Reminder Attempt (as child).
- Each Reminder Attempt is associated with zero or one Staff (as parent).

### audit_event references app_account (`audit_event_actor_account_id_ref`): App Account - Audit Event

audit_event.actor_account_id references app_account

- **Type:** one-to-many
- **App Account** as *parent*: zero or one (min 0, max 1)
- **Audit Event** as *child*: zero or more (min 0, max N)
- Each App Account is associated with zero or more Audit Event (as child).
- Each Audit Event is associated with zero or one App Account (as parent).

### security_event references app_account (`security_event_actor_account_id_ref`): App Account - Security Event

security_event.actor_account_id references app_account

- **Type:** one-to-many
- **App Account** as *parent*: zero or one (min 0, max 1)
- **Security Event** as *child*: zero or more (min 0, max N)
- Each App Account is associated with zero or more Security Event (as child).
- Each Security Event is associated with zero or one App Account (as parent).

### weight_measurement references medical_record (`weight_measurement_medical_record_id_ref`): Medical Record - Weight Measurement

weight_measurement.medical_record_id references medical_record

- **Type:** one-to-many
- **Medical Record** as *parent*: zero or one (min 0, max 1)
- **Weight Measurement** as *child*: zero or more (min 0, max N)
- Each Medical Record is associated with zero or more Weight Measurement (as child).
- Each Weight Measurement is associated with zero or one Medical Record (as parent).

### clinical_access_grant references appointment (`clinical_access_grant_appointment_id_ref`): Appointment - Clinical Access Grant

clinical_access_grant.appointment_id references appointment

- **Type:** one-to-many
- **Appointment** as *parent*: zero or one (min 0, max 1)
- **Clinical Access Grant** as *child*: zero or more (min 0, max N)
- Each Appointment is associated with zero or more Clinical Access Grant (as child).
- Each Clinical Access Grant is associated with zero or one Appointment (as parent).

## ER Diagram

Crow's-foot notation. Many-to-many relationships are drawn directly; their junction tables belong to the logical schema. Dashed lines are non-identifying relationships, solid lines identifying ones. `PK` marks the primary identifier, `UK` an alternative identifier.

```mermaid
erDiagram
    branch {
        integer branch_id PK
        string name UK
        text address
        string phone
        string timezone
        enum status
    }
    branch_hours {
        integer branch_hours_id PK
        integer weekday
        time opens_at
        time closes_at
        boolean closes_next_day
        date effective_from
        date effective_to "optional"
        integer branch_id
    }
    branch_closure {
        integer branch_closure_id PK
        datetime start_at
        datetime end_at
        text reason
        integer branch_id
    }
    staff {
        integer staff_id PK
        string full_name
        string national_id UK
        string phone
        string email "optional"
        date hire_date
        date employment_end "optional"
        decimal salary
        enum primary_role
        boolean active
    }
    staff_role {
        integer staff_role_id PK
        enum role_name
        date valid_from
        date valid_to "optional"
        integer staff_id
    }
    staff_branch_assignment {
        integer staff_branch_assignment_id PK
        date start_date
        date end_date "optional"
        integer staff_id
        integer branch_id
    }
    veterinarian {
        integer veterinarian_id PK
        string license_number UK
        integer years_experience
        integer staff_id UK
    }
    specialty {
        integer specialty_id PK
        string name UK
        text description "optional"
    }
    vet_specialty {
        integer vet_specialty_id PK
        date assigned_on
        integer veterinarian_id
        integer specialty_id
    }
    vet_schedule {
        integer vet_schedule_id PK
        integer weekday
        time start_time
        time end_time
        boolean ends_next_day
        date effective_from
        date effective_to "optional"
        integer veterinarian_id
        integer branch_id
    }
    branch_management {
        integer branch_management_id PK
        datetime starts_at
        datetime ends_at "optional"
        boolean interim
        integer branch_id
        integer manager_staff_id
    }
    app_account {
        integer app_account_id PK
        string username UK
        string credential_hash "optional"
        datetime last_login "optional"
        enum status
        integer staff_id UK
    }
    role_permission {
        integer role_permission_id PK
        string role_name
        string permission_code
        enum access_scope
    }
    clinical_access_grant {
        integer clinical_access_grant_id PK
        datetime starts_at
        datetime ends_at
        text reason
        enum status
        integer app_account_id
        integer pet_id
        integer appointment_id "optional"
    }
    owner {
        integer owner_id PK
        string full_name
        string national_id UK
        string email "optional"
        enum preferred_contact
        date registered_on
        enum loyalty_tier
        boolean active
    }
    owner_phone {
        integer owner_phone_id PK
        string phone_number
        boolean is_primary
        boolean active
        integer owner_id
    }
    owner_address {
        integer owner_address_id PK
        text address
        boolean is_primary
        date starts_on
        date ends_on "optional"
        integer owner_id
    }
    owner_contact_permission {
        integer owner_contact_permission_id PK
        enum channel
        boolean allowed
        date effective_on
        integer owner_id
    }
    species {
        integer species_id PK
        string name UK
    }
    breed {
        integer breed_id PK
        string name
        integer species_id
    }
    pet {
        integer pet_id PK
        string name
        enum sex
        date birth_date "optional"
        boolean birth_approximate
        string color "optional"
        boolean neutered "optional"
        string microchip UK "optional"
        date deceased_on "optional"
        enum allergy_status
        enum ownership_status
        boolean active
        integer species_id
        integer breed_id "optional"
    }
    pet_ownership {
        integer pet_ownership_id PK
        date starts_on
        date ends_on "optional"
        boolean is_primary
        integer pet_id
        integer owner_id
    }
    pet_allergy {
        integer pet_allergy_id PK
        text allergen
        enum severity
        text notes "optional"
        date first_noted_on "optional"
        integer pet_id
    }
    weight_measurement {
        integer weight_measurement_id PK
        datetime measured_at
        decimal weight_kg
        integer pet_id
        integer medical_record_id "optional"
    }
    appointment {
        integer appointment_id PK
        datetime starts_at
        integer duration_minutes
        text reason
        enum status
        boolean is_emergency
        datetime created_at
        enum booked_source
        text cancel_reason "optional"
        enum cancel_initiator "optional"
        integer pet_id
        integer booking_owner_id "optional"
        integer branch_id
        integer booked_vet_id
        integer effective_vet_id
        integer actual_vet_id "optional"
    }
    appointment_change {
        integer appointment_change_id PK
        enum change_type
        datetime changed_at
        text reason
        json old_values "optional"
        json new_values "optional"
        integer appointment_id
        integer changed_by_staff_id "optional"
    }
    scheduling_exception {
        integer scheduling_exception_id PK
        text reason
        datetime authorized_at
        enum exception_type
        integer appointment_id UK
        integer authorized_by_staff_id
    }
    medical_record {
        integer medical_record_id PK
        text chief_complaint
        text symptoms "optional"
        decimal temperature_c "optional"
        decimal weight_kg "optional"
        text treatment_notes "optional"
        date followup_on "optional"
        enum status
        datetime created_at
        datetime finalized_at "optional"
        integer appointment_id UK
        integer treating_vet_id
    }
    medical_amendment {
        integer medical_amendment_id PK
        string section_name
        text old_value "optional"
        text new_value
        text reason
        datetime amended_at
        integer medical_record_id
        integer amended_by_staff_id
    }
    clinical_follow_up {
        integer clinical_follow_up_id PK
        date recommended_on "optional"
        text notes
        datetime created_at
        integer medical_record_id
    }
    diagnosis_code {
        integer diagnosis_code_id PK
        string code UK
        text description
    }
    record_diagnosis {
        integer record_diagnosis_id PK
        boolean is_primary
        text notes "optional"
        integer medical_record_id
        integer diagnosis_code_id
    }
    procedure_catalog {
        integer procedure_catalog_id PK
        string name UK
        string category
        decimal standard_price
        boolean active
    }
    performed_procedure {
        integer performed_procedure_id PK
        datetime performed_at
        decimal qty
        decimal unit_price
        text notes "optional"
        integer medical_record_id
        integer procedure_catalog_id
    }
    procedure_assistant {
        integer procedure_assistant_id PK
        enum assistant_role
        integer performed_procedure_id
        integer staff_id
    }
    vaccination {
        integer vaccination_id PK
        date administered_on
        date next_due_on
        integer performed_procedure_id UK
        integer vaccine_product_id
        integer batch_id
    }
    prescription {
        integer prescription_id PK
        datetime prescribed_at
        text notes "optional"
        integer medical_record_id UK
        integer prescriber_vet_id
    }
    prescription_line {
        integer prescription_line_id PK
        decimal dose_amount
        string dose_unit
        string frequency
        integer duration_days
        decimal prescribed_qty
        string quantity_unit
        text instructions "optional"
        integer prescription_id
        integer product_id
    }
    lab_test_type {
        integer lab_test_type_id PK
        string name UK
        text description "optional"
    }
    lab_parameter {
        integer lab_parameter_id PK
        string name UK
        enum value_kind
        string default_unit "optional"
    }
    lab_test_parameter {
        integer lab_test_parameter_id PK
        decimal reference_low "optional"
        decimal reference_high "optional"
        text reference_text "optional"
        string unit "optional"
        integer display_order
        integer lab_test_type_id
        integer lab_parameter_id
    }
    lab_order {
        integer lab_order_id PK
        datetime ordered_at
        enum status
        string external_reference "optional"
        integer medical_record_id
        integer lab_test_type_id
        integer ordered_by_vet_id
    }
    lab_result {
        integer lab_result_id PK
        decimal numeric_value "optional"
        text text_value "optional"
        string unit "optional"
        decimal reference_low "optional"
        decimal reference_high "optional"
        text reference_text "optional"
        datetime measured_at
        integer version_number
        enum status
        integer lab_order_id
        integer lab_test_parameter_id
    }
    clinical_attachment {
        integer clinical_attachment_id PK
        text file_path
        string file_type
        integer file_size_bytes
        datetime uploaded_at
        integer medical_record_id
        integer lab_order_id "optional"
        integer uploaded_by_staff_id
    }
    product {
        integer product_id PK
        string sku UK
        string name
        enum category
        string unit
        string manufacturer "optional"
        decimal default_price
        string active_ingredient "optional"
        boolean prescription_only
        boolean active
    }
    supplier {
        integer supplier_id PK
        string name UK
        string contact_person "optional"
        string phone "optional"
        string email "optional"
        text address "optional"
    }
    supplier_product {
        integer supplier_product_id PK
        string supplier_code "optional"
        integer supplier_id
        integer product_id
    }
    inventory_batch {
        integer inventory_batch_id PK
        string batch_number "optional"
        date expiry_on "optional"
        date purchase_on
        decimal purchase_price
        integer product_id
        integer supplier_id "optional"
    }
    branch_batch_stock {
        integer branch_batch_stock_id PK
        decimal available_qty
        decimal quarantined_qty
        integer branch_id
        integer inventory_batch_id
    }
    branch_item_setting {
        integer branch_item_setting_id PK
        decimal reorder_qty
        integer branch_id
        integer product_id
    }
    stock_transfer {
        integer stock_transfer_id PK
        datetime requested_at
        datetime completed_at "optional"
        enum status
        text reason "optional"
        integer source_branch_id
        integer dest_branch_id
        integer created_by_staff_id
    }
    stock_movement {
        integer stock_movement_id PK
        enum movement_type
        decimal qty_delta
        datetime occurred_at
        text reason "optional"
        integer branch_id
        integer inventory_batch_id
        integer handled_by_staff_id
        integer stock_transfer_id "optional"
        integer performed_procedure_id "optional"
        integer invoice_line_id "optional"
    }
    inventory_return {
        integer inventory_return_id PK
        datetime returned_at
        enum condition
        enum disposition
        text reason
        integer stock_movement_id UK
    }
    product_price_history {
        integer product_price_history_id PK
        decimal price
        date effective_from
        date effective_to "optional"
        integer product_id
    }
    procedure_price_history {
        integer procedure_price_history_id PK
        decimal price
        date effective_from
        date effective_to "optional"
        integer procedure_catalog_id
    }
    invoice {
        integer invoice_id PK
        string invoice_number UK
        integer invoice_year
        integer sequence_no
        datetime issued_at "optional"
        datetime created_at
        enum status
        enum billing_responsibility
        enum discount_type
        decimal discount_value
        decimal tax_total
        decimal invoice_total
        enum applied_loyalty_tier
        integer branch_id
        integer appointment_id "optional"
        integer billed_owner_id "optional"
        integer replaces_invoice_id "optional"
    }
    invoice_line {
        integer invoice_line_id PK
        enum line_type
        text description
        decimal qty
        decimal unit_price
        decimal line_discount
        decimal invoice_discount_allocated
        decimal tax_rate
        decimal tax_amount
        decimal line_total
        integer invoice_id
        integer procedure_catalog_id "optional"
        integer product_id "optional"
    }
    payment {
        integer payment_id PK
        datetime paid_at
        decimal amount
        enum method
        string reference_number "optional"
        integer invoice_id
        integer received_by_staff_id
    }
    payment_allocation {
        integer payment_allocation_id PK
        decimal amount
        datetime allocated_at
        integer payment_id
        integer invoice_id
    }
    financial_adjustment {
        integer financial_adjustment_id PK
        enum adjustment_type
        decimal amount
        datetime effective_at
        text reason
        integer invoice_id
        integer authorized_by_staff_id
    }
    refund {
        integer refund_id PK
        datetime refunded_at
        decimal amount
        text reason
        integer payment_id
        integer authorized_by_staff_id
    }
    customer_credit {
        integer customer_credit_id PK
        decimal amount_available
        datetime created_at
        integer owner_id
        integer payment_id
    }
    credit_transfer {
        integer credit_transfer_id PK
        decimal amount
        datetime transferred_at
        integer customer_credit_id
        integer invoice_id
        integer authorized_by_staff_id
    }
    loyalty_tier_rule {
        integer loyalty_tier_rule_id PK
        enum tier
        decimal min_spend
        decimal discount_percent
        date effective_from
        date effective_to "optional"
    }
    reminder {
        integer reminder_id PK
        enum reminder_type
        datetime scheduled_at
        enum channel
        enum status
        datetime sent_at "optional"
        string idempotency_key UK
        integer owner_id
        integer pet_id "optional"
        integer appointment_id "optional"
        integer vaccination_id "optional"
    }
    reminder_attempt {
        integer reminder_attempt_id PK
        integer attempt_no
        datetime attempted_at
        enum channel
        enum outcome
        string external_reference "optional"
        text failure_reason "optional"
        integer reminder_id
        integer staff_caller_id "optional"
    }
    audit_event {
        integer audit_event_id PK
        string target_table
        string target_id
        string action
        datetime occurred_at
        json before_snapshot "optional"
        json after_snapshot "optional"
        integer actor_account_id "optional"
    }
    security_event {
        integer security_event_id PK
        string target_table "optional"
        string target_id "optional"
        string action
        datetime occurred_at
        enum outcome
        text reason "optional"
        integer actor_account_id "optional"
    }
    legacy_import {
        integer legacy_import_id PK
        string source_system
        string original_record_id
        string record_type
        enum validation_status
        text missing_fields "optional"
        datetime imported_at
    }
    branch ||..o{ branch_hours : "branch_hours references branch (parent / child)"
    branch ||..o{ branch_closure : "branch_closure references branch (parent / child)"
    staff ||..o{ staff_role : "staff_role references staff (parent / child)"
    staff ||..o{ staff_branch_assignment : "staff_branch_assignment references staff (parent / child)"
    branch ||..o{ staff_branch_assignment : "staff_branch_assignment references branch (parent / child)"
    staff ||..o| veterinarian : "veterinarian references staff (parent / child)"
    veterinarian ||..o{ vet_specialty : "vet_specialty references veterinarian (parent / child)"
    specialty ||..o{ vet_specialty : "vet_specialty references specialty (parent / child)"
    veterinarian ||..o{ vet_schedule : "vet_schedule references veterinarian (parent / child)"
    branch ||..o{ vet_schedule : "vet_schedule references branch (parent / child)"
    branch ||..o{ branch_management : "branch_management references branch (parent / child)"
    staff ||..o{ branch_management : "branch_management references staff (parent / child)"
    staff ||..o| app_account : "app_account references staff (parent / child)"
    app_account ||..o{ clinical_access_grant : "clinical_access_grant references app_account (parent / child)"
    pet ||..o{ clinical_access_grant : "clinical_access_grant references pet (parent / child)"
    owner ||..o{ owner_phone : "owner_phone references owner (parent / child)"
    owner ||..o{ owner_address : "owner_address references owner (parent / child)"
    owner ||..o{ owner_contact_permission : "owner_contact_permission references owner (parent / child)"
    species ||..o{ breed : "breed references species (parent / child)"
    species ||..o{ pet : "pet references species (parent / child)"
    breed |o..o{ pet : "pet references breed (parent / child)"
    pet ||..o{ pet_ownership : "pet_ownership references pet (parent / child)"
    owner ||..o{ pet_ownership : "pet_ownership references owner (parent / child)"
    pet ||..o{ pet_allergy : "pet_allergy references pet (parent / child)"
    pet ||..o{ weight_measurement : "weight_measurement references pet (parent / child)"
    pet ||..o{ appointment : "appointment references pet (parent / child)"
    owner |o..o{ appointment : "appointment references owner (parent / child)"
    branch ||..o{ appointment : "appointment references branch (parent / child)"
    veterinarian ||..o{ appointment : "appointment references veterinarian (parent / child)"
    veterinarian ||..o{ appointment : "appointment references veterinarian (parent / child)"
    veterinarian |o..o{ appointment : "appointment references veterinarian (parent / child)"
    appointment ||..o{ appointment_change : "appointment_change references appointment (parent / child)"
    staff |o..o{ appointment_change : "appointment_change references staff (parent / child)"
    appointment ||..o| scheduling_exception : "scheduling_exception references appointment (parent / child)"
    staff ||..o{ scheduling_exception : "scheduling_exception references staff (parent / child)"
    appointment ||..o| medical_record : "medical_record references appointment (parent / child)"
    veterinarian ||..o{ medical_record : "medical_record references veterinarian (parent / child)"
    medical_record ||..o{ medical_amendment : "medical_amendment references medical_record (parent / child)"
    staff ||..o{ medical_amendment : "medical_amendment references staff (parent / child)"
    medical_record ||..o{ clinical_follow_up : "clinical_follow_up references medical_record (parent / child)"
    medical_record ||..o{ record_diagnosis : "record_diagnosis references medical_record (parent / child)"
    diagnosis_code ||..o{ record_diagnosis : "record_diagnosis references diagnosis_code (parent / child)"
    medical_record ||..o{ performed_procedure : "performed_procedure references medical_record (parent / child)"
    procedure_catalog ||..o{ performed_procedure : "performed_procedure references procedure_catalog (parent / child)"
    performed_procedure ||..o{ procedure_assistant : "procedure_assistant references performed_procedure (parent / child)"
    staff ||..o{ procedure_assistant : "procedure_assistant references staff (parent / child)"
    performed_procedure ||..o| vaccination : "vaccination references performed_procedure (parent / child)"
    medical_record ||..o| prescription : "prescription references medical_record (parent / child)"
    veterinarian ||..o{ prescription : "prescription references veterinarian (parent / child)"
    prescription ||..o{ prescription_line : "prescription_line references prescription (parent / child)"
    product ||..o{ prescription_line : "prescription_line references product (parent / child)"
    lab_test_type ||..o{ lab_test_parameter : "lab_test_parameter references lab_test_type (parent / child)"
    lab_parameter ||..o{ lab_test_parameter : "lab_test_parameter references lab_parameter (parent / child)"
    medical_record ||..o{ lab_order : "lab_order references medical_record (parent / child)"
    lab_test_type ||..o{ lab_order : "lab_order references lab_test_type (parent / child)"
    veterinarian ||..o{ lab_order : "lab_order references veterinarian (parent / child)"
    lab_order ||..o{ lab_result : "lab_result references lab_order (parent / child)"
    lab_test_parameter ||..o{ lab_result : "lab_result references lab_test_parameter (parent / child)"
    medical_record ||..o{ clinical_attachment : "clinical_attachment references medical_record (parent / child)"
    lab_order |o..o{ clinical_attachment : "clinical_attachment references lab_order (parent / child)"
    staff ||..o{ clinical_attachment : "clinical_attachment references staff (parent / child)"
    supplier ||..o{ supplier_product : "supplier_product references supplier (parent / child)"
    product ||..o{ supplier_product : "supplier_product references product (parent / child)"
    product ||..o{ inventory_batch : "inventory_batch references product (parent / child)"
    supplier |o..o{ inventory_batch : "inventory_batch references supplier (parent / child)"
    branch ||..o{ branch_batch_stock : "branch_batch_stock references branch (parent / child)"
    inventory_batch ||..o{ branch_batch_stock : "branch_batch_stock references inventory_batch (parent / child)"
    branch ||..o{ branch_item_setting : "branch_item_setting references branch (parent / child)"
    product ||..o{ branch_item_setting : "branch_item_setting references product (parent / child)"
    branch ||..o{ stock_transfer : "stock_transfer references branch (parent / child)"
    branch ||..o{ stock_transfer : "stock_transfer references branch (parent / child)"
    staff ||..o{ stock_transfer : "stock_transfer references staff (parent / child)"
    branch ||..o{ stock_movement : "stock_movement references branch (parent / child)"
    inventory_batch ||..o{ stock_movement : "stock_movement references inventory_batch (parent / child)"
    staff ||..o{ stock_movement : "stock_movement references staff (parent / child)"
    stock_transfer |o..o{ stock_movement : "stock_movement references stock_transfer (parent / child)"
    performed_procedure |o..o{ stock_movement : "stock_movement references performed_procedure (parent / child)"
    stock_movement ||..o| inventory_return : "inventory_return references stock_movement (parent / child)"
    product ||..o{ product_price_history : "product_price_history references product (parent / child)"
    procedure_catalog ||..o{ procedure_price_history : "procedure_price_history references procedure_catalog (parent / child)"
    product ||..o{ vaccination : "vaccination references product (parent / child)"
    inventory_batch ||..o{ vaccination : "vaccination references inventory_batch (parent / child)"
    branch ||..o{ invoice : "invoice references branch (parent / child)"
    appointment |o..o{ invoice : "invoice references appointment (parent / child)"
    owner |o..o{ invoice : "invoice references owner (parent / child)"
    invoice |o..o{ invoice : "invoice references invoice (parent / child)"
    invoice ||..o{ invoice_line : "invoice_line references invoice (parent / child)"
    procedure_catalog |o..o{ invoice_line : "invoice_line references procedure_catalog (parent / child)"
    product |o..o{ invoice_line : "invoice_line references product (parent / child)"
    invoice_line |o..o{ stock_movement : "stock_movement references invoice_line (parent / child)"
    invoice ||..o{ payment : "payment references invoice (parent / child)"
    staff ||..o{ payment : "payment references staff (parent / child)"
    payment ||..o{ payment_allocation : "payment_allocation references payment (parent / child)"
    invoice ||..o{ payment_allocation : "payment_allocation references invoice (parent / child)"
    invoice ||..o{ financial_adjustment : "financial_adjustment references invoice (parent / child)"
    staff ||..o{ financial_adjustment : "financial_adjustment references staff (parent / child)"
    payment ||..o{ refund : "refund references payment (parent / child)"
    staff ||..o{ refund : "refund references staff (parent / child)"
    owner ||..o{ customer_credit : "customer_credit references owner (parent / child)"
    payment ||..o{ customer_credit : "customer_credit references payment (parent / child)"
    customer_credit ||..o{ credit_transfer : "credit_transfer references customer_credit (parent / child)"
    invoice ||..o{ credit_transfer : "credit_transfer references invoice (parent / child)"
    staff ||..o{ credit_transfer : "credit_transfer references staff (parent / child)"
    owner ||..o{ reminder : "reminder references owner (parent / child)"
    pet |o..o{ reminder : "reminder references pet (parent / child)"
    appointment |o..o{ reminder : "reminder references appointment (parent / child)"
    vaccination |o..o{ reminder : "reminder references vaccination (parent / child)"
    reminder ||..o{ reminder_attempt : "reminder_attempt references reminder (parent / child)"
    staff |o..o{ reminder_attempt : "reminder_attempt references staff (parent / child)"
    app_account |o..o{ audit_event : "audit_event references app_account (parent / child)"
    app_account |o..o{ security_event : "security_event references app_account (parent / child)"
    medical_record |o..o{ weight_measurement : "weight_measurement references medical_record (parent / child)"
    appointment |o..o{ clinical_access_grant : "clinical_access_grant references appointment (parent / child)"
```

## Business Rules

- **staff_unique** (stated by the client): National IDs of staff members are unique.
- **vet_license** (stated by the client): Veterinarian license number is globally unique.
- **owner_id_unique** (stated by the client): Owner government ID is globally unique.
- **microchip_unique** (stated by the client): Known pet microchips are globally unique; NULL indicates unknown.
- **sku_unique** (stated by the client): Product SKUs are globally unique.
- **appt_duration** (stated by the client): Appointments last exactly 15, 30 or 60 minutes.
- **medical_one** (stated by the client): At most one medical record belongs to one appointment.
- **prescription_one** (stated by the client): At most one prescription exists for a medical record.
- **batch_stock_nonnegative** (stated by the client): Available and quarantined stock quantities cannot be negative.
- **valid_payment** (stated by the client): Payment amounts must be positive.
- **reminder_unique** (stated by the client): Reminder idempotency keys must be unique.
- **per_branch_invoice_sequence** (stated by the client): Invoice branch/year sequence is unique.
- **no_neg_amounts** (stated by the client): Invoice total, tax and discount values must not be negative.
- **unique_lab_version** (stated by the client): Each parameter observation version per order is unique.
- **primary_ownership** (stated by the client): Exactly one active primary owner per owned pet, allow documented ownerless emergency pets.
- **primary_phone** (stated by the client): Every owner with phone numbers has exactly one active primary phone.
- **primary_address** (stated by the client): Owners may keep multiple addresses with one active primary.
- **breed_species** (stated by the client): Pet breed must belong to the selected species.
- **employment_assignment** (stated by the client): Staff are assigned to at least one branch while employed and may have additional roles.
- **branch_manager** (stated by the client): Every operational branch has exactly one assigned active manager, preserving handover history.
- **vet_schedule_no_overlap** (stated by the client): Effective-dated veterinarian schedules cannot overlap across branches for the same vet.
- **booked_owner_valid** (stated by the client): Non-emergency booking owners have a valid ownership interval for that pet.
- **booking_window** (stated by the client): Appointments must fit active vet shifts, branch hours and closures unless an audited emergency exception exists.
- **nonoverlap_vet** (stated by the client): Scheduled, confirmed and completed appointments cannot overlap for the effective veterinarian across branches.
- **nonoverlap_pet** (stated by the client): Scheduled, confirmed and completed appointments cannot overlap for the same pet.
- **booked_actual_vet** (stated by the client): Assignment changes atomically switch reservation while preserving original booked vet.
- **status_transitions** (stated by the client): Appointment statuses follow valid transitions and completed status cannot be reopened.
- **record_completion** (stated by the client): A completed appointment has exactly one medical record, created transactionally.
- **clinical_authorship** (stated by the client): The actual treating vet signs the medical record; historical amendments are append-only.
- **lab_parameter_matches_order** (stated by the client): Every lab result parameter must belong to its order test type.
- **vaccination_batch** (stated by the client): Vaccination product must equal the stock batch product and not be expired at administration.
- **prescription_medicine** (stated by the client): Prescription lines reference medicine products, preserving prescribed vs dispensed totals.
- **fefo** (stated by the client): Stock use/sales allocate eligible batches in earliest expiry order and exclude expired or quarantined stock.
- **inventory_atomic** (stated by the client): All stock mutations must be serialized per branch/batch to avoid negative balances and duplicate consumption.
- **transfer_atomic** (stated by the client): Transfers produce paired source/destination entries in one transaction preserving batch identity.
- **returns_quarantine** (stated by the client): Unsafe returns are quarantined until approved disposition, not automatically resalable.
- **price_effective** (stated by the client): Catalog price history has non-overlapping effective intervals for each item/procedure.
- **invoice_current_one** (stated by the client): At most one non-cancelled invoice exists per appointment; replacements preserve cancelled history.
- **invoice_issued_immutable** (stated by the client): Issued invoice lines, amounts and prices cannot be directly modified; corrections create credit/reversal and replacement.
- **invoice_line_math** (stated by the client): Apply ordered discounts, allocate remainders deterministically and compute tax with two-decimal rounding.
- **no_overpayment** (stated by the client): Atomic payments/credits/refunds/transfers cannot exceed collected or outstanding invoice balances.
- **invoice_credit_nondup** (stated by the client): Cancellations reverse only remaining uncredited billed revenue, not earlier credit adjustments twice.
- **loyalty_rolling** (stated by the client): Loyalty tiers use rolling 12-month net invoice spending excluding tax, without counting reversals twice.
- **reminder_target** (stated by the client): Appointment/vaccine reminders target current authorized owner and avoid duplicates.
- **reminder_retry** (stated by the client): Unknown provider outcomes require idempotent retry or manual review, never blind duplicate sending.
- **sensitive_rls** (stated by the client): Staff branch and clinical access policies restrict cross-branch data, salary and sensitive owner information.
- **append_only_audit** (stated by the client): All medical and financial changes are auditable with actor and timestamps; security rejects logged outside rolled-back transaction.
- **medical_retention** (stated by the client): Medical records are retained 10 years or longer, no physical deletion.
- **migration_legacy** (stated by the client): Incomplete legacy records remain staged, flagged and unmodified until reconciled.
- **anonymous_emergency** (stated by the client): Authorized emergency encounters may proceed without an owner and may be clinic-funded.

## Assumptions

- **A1:** All six current branches share one configured local IANA time zone; future branches may differ. _Rationale: One city today, configurable for growth._ (related to: branch)
- **A2:** The exact local currency is not named; use a single configurable currency with amounts rounded to two decimals. _Rationale: Client specified single currency but no currency code._ (related to: invoice)
- **A3:** Silver and gold loyalty thresholds and tax rates remain configurable with effective dates. _Rationale: Client did not specify threshold figures or statutory tax rates._ (related to: loyalty_tier_rule)
- **A4:** Emergency unidentified pets can be treated with authorized nullable booking owner; costs may be clinic funded. _Rationale: Client requires emergency care and explicitly discussed missing owners._ (related to: appointment, invoice)
- **A5:** Partial invoice payments and refunds are recorded as immutable financial events and allocations. _Rationale: Avoid double count under concurrent corrections._ (related to: payment, payment_allocation)
- **A6:** Quantities use up to three fractional digits, unit prices four, while posted line amounts use two. _Rationale: Pricing policy established during follow-up interview._ (related to: stock_movement, invoice_line)
- **A7:** Date-of-expiry is the final usable local calendar day for an expiring batch. _Rationale: Decision from interview follow-up._ (related to: inventory_batch)
- **A8:** Medical records can be draft after encounter completion; late results remain separately timestamped child records. _Rationale: Follow-up answer allows pending laboratory results._ (related to: medical_record, lab_result)
- **A9:** Cross-branch veterinarian access uses configurable 24-hour pre-visit and 30-day post-visit windows. _Rationale: Explicitly identified as defaults, not hard client requirements._ (related to: clinical_access_grant)
- **A10:** An unknown allergy history is distinct from a confirmed absence of allergies. _Rationale: Clinical safety and explicit follow-up answer._ (related to: pet)
- **A11:** No direct SMS/email service, payment gateway or external laboratory API is required in version one. _Rationale: Client requires storage and future integration readiness._ (related to: reminder, lab_order)
- **A12:** Record IDs are BIGINT surrogate identifiers to simplify referencing and long-lived history. _Rationale: Expected millions of history rows over ten years._ (related to: appointment, medical_record)

## Remaining Ambiguities

- **Q1:** What are the configured tax rules and statutory currency code? _Impact: Must be supplied before financial deployment._
- **Q2:** What loyalty thresholds and discount percentages should be used? _Impact: Needed to activate automatic tier computation._
- **Q3:** What are the recovery point and recovery time objectives? _Impact: Needed for WAL archiving and backup strategy._
- **Q4:** What are the SMS/email provider idempotency and status lookup capabilities? _Impact: Controls safe reminder retry behavior._
- **Q5:** How many concurrent users can the final Linux server support at measured peak? _Impact: Initial 50-75 is only a planning estimate._
- **Q6:** What audit log retention policy applies to sensitive reads and failed access attempts? _Impact: Needed to set log retention and privacy controls._
- Unresolved from the interview: What are the exact silver and gold loyalty thresholds and their effective dates?
- Unresolved from the interview: What is PawCare's local currency, and which system-level currency identifier should be configured?
- Unresolved from the interview: What are the required recovery time objective and recovery point objective?
- Unresolved from the interview: What exact uptime target and measured peak concurrent-user counts should be used beyond the stated planning estimates?
- Unresolved from the interview: What are the exact spreadsheet formats, paper-record coverage, missing-data percentages and verified completeness and accuracy of legacy records?
- Unresolved from the interview: Which IANA time-zone identifier applies to the current branches?
- Unresolved from the interview: Which tax rates, tax-rule effective dates and product or service classifications apply in practice?
- Unresolved from the interview: Which external notification provider will be used, and does it support idempotency keys or delivery-status queries?
- Unresolved from the interview: Who has the network-administrator role for the operator's requested network-wide reports, given that consolidated reports are restricted to network administrators?
- Unresolved from the interview: What consistent denominators should be used for appointment cancellation and no-show rates?
- Unresolved from the interview: What are the organization's audit-log and security-log retention periods beyond the specified medical-record minimum?
- Unresolved from the interview: What configurable reminder lead times, retry limits and retry intervals should be used?
- Unresolved from the interview: What specific approval and reconciliation process applies when an ownerless emergency is invoiced as clinic-funded or uncollectible?
