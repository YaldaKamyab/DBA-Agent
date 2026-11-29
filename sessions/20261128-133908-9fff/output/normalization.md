# Normalization Analysis - PawCare Clinic Network

Functional dependencies (FDs) come from the design step; keys come from the declared PRIMARY KEY / UNIQUE constraints. For each table the attribute closure of every determinant was computed to find candidate keys and to test 2NF, 3NF and BCNF. See *Limitations* at the end.

## Summary

| Table | Candidate keys | Highest normal form | Status |
|---|---|---|---|
| `branch` | (branch_id); (name) | BCNF | OK |
| `branch_hours` | (branch_hours_id) | BCNF | OK |
| `branch_closure` | (branch_closure_id) | BCNF | OK |
| `staff` | (staff_id); (national_id) | BCNF | OK |
| `staff_role` | (staff_role_id) | BCNF | OK |
| `staff_branch_assignment` | (staff_branch_assignment_id); (staff_id, branch_id, start_date) | BCNF | OK |
| `veterinarian` | (veterinarian_id); (staff_id); (license_number) | BCNF | OK |
| `specialty` | (specialty_id); (name) | BCNF | OK |
| `vet_specialty` | (vet_specialty_id); (veterinarian_id, specialty_id) | BCNF | OK |
| `vet_schedule` | (vet_schedule_id) | BCNF | OK |
| `branch_management` | (branch_management_id) | BCNF | OK |
| `app_account` | (app_account_id); (staff_id); (username) | BCNF | OK |
| `role_permission` | (role_permission_id) | BCNF | OK |
| `clinical_access_grant` | (clinical_access_grant_id) | BCNF | OK |
| `owner` | (owner_id); (national_id) | BCNF | OK |
| `owner_phone` | (owner_phone_id); (owner_id, phone_number) | BCNF | OK |
| `owner_address` | (owner_address_id) | BCNF | OK |
| `owner_contact_permission` | (owner_contact_permission_id) | BCNF | OK |
| `species` | (species_id); (name) | BCNF | OK |
| `breed` | (breed_id); (species_id, name) | BCNF | OK |
| `pet` | (pet_id); (microchip) | BCNF | OK |
| `pet_ownership` | (pet_ownership_id); (pet_id, owner_id, starts_on) | BCNF | OK |
| `pet_allergy` | (pet_allergy_id) | BCNF | OK |
| `weight_measurement` | (weight_measurement_id) | BCNF | OK |
| `appointment` | (appointment_id) | BCNF | OK |
| `appointment_change` | (appointment_change_id) | BCNF | OK |
| `scheduling_exception` | (scheduling_exception_id); (appointment_id) | BCNF | OK |
| `medical_record` | (medical_record_id); (appointment_id) | BCNF | OK |
| `medical_amendment` | (medical_amendment_id) | BCNF | OK |
| `clinical_follow_up` | (clinical_follow_up_id) | BCNF | OK |
| `diagnosis_code` | (diagnosis_code_id); (code) | BCNF | OK |
| `record_diagnosis` | (record_diagnosis_id); (medical_record_id, diagnosis_code_id) | BCNF | OK |
| `procedure_catalog` | (procedure_catalog_id); (name) | BCNF | OK |
| `performed_procedure` | (performed_procedure_id) | BCNF | OK |
| `procedure_assistant` | (procedure_assistant_id); (performed_procedure_id, staff_id) | BCNF | OK |
| `vaccination` | (vaccination_id); (performed_procedure_id) | BCNF | OK |
| `prescription` | (prescription_id); (medical_record_id) | BCNF | OK |
| `prescription_line` | (prescription_line_id) | BCNF | OK |
| `lab_test_type` | (lab_test_type_id); (name) | BCNF | OK |
| `lab_parameter` | (lab_parameter_id); (name) | BCNF | OK |
| `lab_test_parameter` | (lab_test_parameter_id); (lab_test_type_id, lab_parameter_id) | BCNF | OK |
| `lab_order` | (lab_order_id) | BCNF | OK |
| `lab_result` | (lab_result_id); (lab_order_id, lab_test_parameter_id, version_number) | BCNF | OK |
| `clinical_attachment` | (clinical_attachment_id) | BCNF | OK |
| `product` | (product_id); (sku) | BCNF | OK |
| `supplier` | (supplier_id); (name) | BCNF | OK |
| `supplier_product` | (supplier_product_id); (supplier_id, product_id) | BCNF | OK |
| `inventory_batch` | (inventory_batch_id); (product_id, batch_number, purchase_on) | BCNF | OK |
| `branch_batch_stock` | (branch_batch_stock_id); (branch_id, inventory_batch_id) | BCNF | OK |
| `branch_item_setting` | (branch_item_setting_id); (branch_id, product_id) | BCNF | OK |
| `stock_transfer` | (stock_transfer_id) | BCNF | OK |
| `stock_movement` | (stock_movement_id) | BCNF | OK |
| `inventory_return` | (inventory_return_id); (stock_movement_id) | BCNF | OK |
| `product_price_history` | (product_price_history_id); (product_id, effective_from) | BCNF | OK |
| `procedure_price_history` | (procedure_price_history_id); (procedure_catalog_id, effective_from) | BCNF | OK |
| `invoice` | (invoice_id); (branch_id, invoice_year, sequence_no); (invoice_number) | BCNF | OK |
| `invoice_line` | (invoice_line_id) | BCNF | OK |
| `payment` | (payment_id) | BCNF | OK |
| `payment_allocation` | (payment_allocation_id) | BCNF | OK |
| `financial_adjustment` | (financial_adjustment_id) | BCNF | OK |
| `refund` | (refund_id) | BCNF | OK |
| `customer_credit` | (customer_credit_id) | BCNF | OK |
| `credit_transfer` | (credit_transfer_id) | BCNF | OK |
| `loyalty_tier_rule` | (loyalty_tier_rule_id); (tier, effective_from) | BCNF | OK |
| `reminder` | (reminder_id); (idempotency_key) | BCNF | OK |
| `reminder_attempt` | (reminder_attempt_id); (reminder_id, attempt_no) | BCNF | OK |
| `audit_event` | (audit_event_id) | BCNF | OK |
| `security_event` | (security_event_id) | BCNF | OK |
| `legacy_import` | (legacy_import_id); (source_system, original_record_id, record_type) | BCNF | OK |

## Per-Table Analysis

### `branch`

**Columns:** `branch_id`, `name`, `address`, `phone`, `timezone`, `status`

**Declared functional dependencies:**

- `branch_id` -> `address`, `name`, `phone`, `status`, `timezone`

**Candidate keys:** (branch_id); (name)
**Prime attributes:** `branch_id`, `name`
**Non-prime attributes:** `address`, `phone`, `timezone`, `status`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `branch_hours`

**Columns:** `branch_hours_id`, `weekday`, `opens_at`, `closes_at`, `closes_next_day`, `effective_from`, `effective_to`, `branch_id`

**Declared functional dependencies:**

- `branch_hours_id` -> `branch_id`, `closes_at`, `closes_next_day`, `effective_from`, `effective_to`, `opens_at`, `weekday`

**Candidate keys:** (branch_hours_id)
**Prime attributes:** `branch_hours_id`
**Non-prime attributes:** `weekday`, `opens_at`, `closes_at`, `closes_next_day`, `effective_from`, `effective_to`, `branch_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `branch_closure`

**Columns:** `branch_closure_id`, `start_at`, `end_at`, `reason`, `branch_id`

**Declared functional dependencies:**

- `branch_closure_id` -> `branch_id`, `end_at`, `reason`, `start_at`

**Candidate keys:** (branch_closure_id)
**Prime attributes:** `branch_closure_id`
**Non-prime attributes:** `start_at`, `end_at`, `reason`, `branch_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `staff`

**Columns:** `staff_id`, `full_name`, `national_id`, `phone`, `email`, `hire_date`, `employment_end`, `salary`, `primary_role`, `active`

**Declared functional dependencies:**

- `staff_id` -> `active`, `email`, `employment_end`, `full_name`, `hire_date`, `national_id`, `phone`, `primary_role`, `salary`

**Candidate keys:** (staff_id); (national_id)
**Prime attributes:** `staff_id`, `national_id`
**Non-prime attributes:** `full_name`, `phone`, `email`, `hire_date`, `employment_end`, `salary`, `primary_role`, `active`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `staff_role`

**Columns:** `staff_role_id`, `role_name`, `valid_from`, `valid_to`, `staff_id`

**Declared functional dependencies:**

- `staff_role_id` -> `role_name`, `staff_id`, `valid_from`, `valid_to`

**Candidate keys:** (staff_role_id)
**Prime attributes:** `staff_role_id`
**Non-prime attributes:** `role_name`, `valid_from`, `valid_to`, `staff_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `staff_branch_assignment`

**Columns:** `staff_branch_assignment_id`, `start_date`, `end_date`, `staff_id`, `branch_id`

**Declared functional dependencies:**

- `staff_branch_assignment_id` -> `branch_id`, `end_date`, `staff_id`, `start_date`

**Candidate keys:** (staff_branch_assignment_id); (staff_id, branch_id, start_date)
**Prime attributes:** `staff_branch_assignment_id`, `start_date`, `staff_id`, `branch_id`
**Non-prime attributes:** `end_date`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `veterinarian`

**Columns:** `veterinarian_id`, `license_number`, `years_experience`, `staff_id`

**Declared functional dependencies:**

- `veterinarian_id` -> `license_number`, `staff_id`, `years_experience`

**Candidate keys:** (veterinarian_id); (staff_id); (license_number)
**Prime attributes:** `veterinarian_id`, `license_number`, `staff_id`
**Non-prime attributes:** `years_experience`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `specialty`

**Columns:** `specialty_id`, `name`, `description`

**Declared functional dependencies:**

- `specialty_id` -> `description`, `name`

**Candidate keys:** (specialty_id); (name)
**Prime attributes:** `specialty_id`, `name`
**Non-prime attributes:** `description`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `vet_specialty`

**Columns:** `vet_specialty_id`, `assigned_on`, `veterinarian_id`, `specialty_id`

**Declared functional dependencies:**

- `vet_specialty_id` -> `assigned_on`, `specialty_id`, `veterinarian_id`

**Candidate keys:** (vet_specialty_id); (veterinarian_id, specialty_id)
**Prime attributes:** `vet_specialty_id`, `veterinarian_id`, `specialty_id`
**Non-prime attributes:** `assigned_on`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `vet_schedule`

**Columns:** `vet_schedule_id`, `weekday`, `start_time`, `end_time`, `ends_next_day`, `effective_from`, `effective_to`, `veterinarian_id`, `branch_id`

**Declared functional dependencies:**

- `vet_schedule_id` -> `branch_id`, `effective_from`, `effective_to`, `end_time`, `ends_next_day`, `start_time`, `veterinarian_id`, `weekday`

**Candidate keys:** (vet_schedule_id)
**Prime attributes:** `vet_schedule_id`
**Non-prime attributes:** `weekday`, `start_time`, `end_time`, `ends_next_day`, `effective_from`, `effective_to`, `veterinarian_id`, `branch_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `branch_management`

**Columns:** `branch_management_id`, `starts_at`, `ends_at`, `interim`, `branch_id`, `manager_staff_id`

**Declared functional dependencies:**

- `branch_management_id` -> `branch_id`, `ends_at`, `interim`, `manager_staff_id`, `starts_at`

**Candidate keys:** (branch_management_id)
**Prime attributes:** `branch_management_id`
**Non-prime attributes:** `starts_at`, `ends_at`, `interim`, `branch_id`, `manager_staff_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `app_account`

**Columns:** `app_account_id`, `username`, `credential_hash`, `last_login`, `status`, `staff_id`

**Declared functional dependencies:**

- `app_account_id` -> `credential_hash`, `last_login`, `staff_id`, `status`, `username`

**Candidate keys:** (app_account_id); (staff_id); (username)
**Prime attributes:** `app_account_id`, `username`, `staff_id`
**Non-prime attributes:** `credential_hash`, `last_login`, `status`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `role_permission`

**Columns:** `role_permission_id`, `role_name`, `permission_code`, `access_scope`

**Declared functional dependencies:**

- `role_permission_id` -> `access_scope`, `permission_code`, `role_name`

**Candidate keys:** (role_permission_id)
**Prime attributes:** `role_permission_id`
**Non-prime attributes:** `role_name`, `permission_code`, `access_scope`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `clinical_access_grant`

**Columns:** `clinical_access_grant_id`, `starts_at`, `ends_at`, `reason`, `status`, `app_account_id`, `pet_id`, `appointment_id`

**Declared functional dependencies:**

- `clinical_access_grant_id` -> `app_account_id`, `appointment_id`, `ends_at`, `pet_id`, `reason`, `starts_at`, `status`

**Candidate keys:** (clinical_access_grant_id)
**Prime attributes:** `clinical_access_grant_id`
**Non-prime attributes:** `starts_at`, `ends_at`, `reason`, `status`, `app_account_id`, `pet_id`, `appointment_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `owner`

**Columns:** `owner_id`, `full_name`, `national_id`, `email`, `preferred_contact`, `registered_on`, `loyalty_tier`, `active`

**Declared functional dependencies:**

- `owner_id` -> `active`, `email`, `full_name`, `loyalty_tier`, `national_id`, `preferred_contact`, `registered_on`

**Candidate keys:** (owner_id); (national_id)
**Prime attributes:** `owner_id`, `national_id`
**Non-prime attributes:** `full_name`, `email`, `preferred_contact`, `registered_on`, `loyalty_tier`, `active`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `owner_phone`

**Columns:** `owner_phone_id`, `phone_number`, `is_primary`, `active`, `owner_id`

**Declared functional dependencies:**

- `owner_phone_id` -> `active`, `is_primary`, `owner_id`, `phone_number`

**Candidate keys:** (owner_phone_id); (owner_id, phone_number)
**Prime attributes:** `owner_phone_id`, `phone_number`, `owner_id`
**Non-prime attributes:** `is_primary`, `active`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `owner_address`

**Columns:** `owner_address_id`, `address`, `is_primary`, `starts_on`, `ends_on`, `owner_id`

**Declared functional dependencies:**

- `owner_address_id` -> `address`, `ends_on`, `is_primary`, `owner_id`, `starts_on`

**Candidate keys:** (owner_address_id)
**Prime attributes:** `owner_address_id`
**Non-prime attributes:** `address`, `is_primary`, `starts_on`, `ends_on`, `owner_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `owner_contact_permission`

**Columns:** `owner_contact_permission_id`, `channel`, `allowed`, `effective_on`, `owner_id`

**Declared functional dependencies:**

- `owner_contact_permission_id` -> `allowed`, `channel`, `effective_on`, `owner_id`

**Candidate keys:** (owner_contact_permission_id)
**Prime attributes:** `owner_contact_permission_id`
**Non-prime attributes:** `channel`, `allowed`, `effective_on`, `owner_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `species`

**Columns:** `species_id`, `name`

**Declared functional dependencies:**

- `species_id` -> `name`

**Candidate keys:** (species_id); (name)
**Prime attributes:** `species_id`, `name`
**Non-prime attributes:** none

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `breed`

**Columns:** `breed_id`, `name`, `species_id`

**Declared functional dependencies:**

- `breed_id` -> `name`, `species_id`

**Candidate keys:** (breed_id); (species_id, name)
**Prime attributes:** `breed_id`, `name`, `species_id`
**Non-prime attributes:** none

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `pet`

**Columns:** `pet_id`, `name`, `sex`, `birth_date`, `birth_approximate`, `color`, `neutered`, `microchip`, `deceased_on`, `allergy_status`, `ownership_status`, `active`, `species_id`, `breed_id`

**Declared functional dependencies:**

- `pet_id` -> `active`, `allergy_status`, `birth_approximate`, `birth_date`, `breed_id`, `color`, `deceased_on`, `microchip`, `name`, `neutered`, `ownership_status`, `sex`, `species_id`

**Candidate keys:** (pet_id); (microchip)
**Prime attributes:** `pet_id`, `microchip`
**Non-prime attributes:** `name`, `sex`, `birth_date`, `birth_approximate`, `color`, `neutered`, `deceased_on`, `allergy_status`, `ownership_status`, `active`, `species_id`, `breed_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

- Note: UNIQUE (microchip) contains nullable columns; SQL treats NULLs as distinct, so it is treated as a key only for non-NULL values.
**Conclusion:** highest normal form detected: **BCNF** (OK).

### `pet_ownership`

**Columns:** `pet_ownership_id`, `starts_on`, `ends_on`, `is_primary`, `pet_id`, `owner_id`

**Declared functional dependencies:**

- `pet_ownership_id` -> `ends_on`, `is_primary`, `owner_id`, `pet_id`, `starts_on`

**Candidate keys:** (pet_ownership_id); (pet_id, owner_id, starts_on)
**Prime attributes:** `pet_ownership_id`, `starts_on`, `pet_id`, `owner_id`
**Non-prime attributes:** `ends_on`, `is_primary`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `pet_allergy`

**Columns:** `pet_allergy_id`, `allergen`, `severity`, `notes`, `first_noted_on`, `pet_id`

**Declared functional dependencies:**

- `pet_allergy_id` -> `allergen`, `first_noted_on`, `notes`, `pet_id`, `severity`

**Candidate keys:** (pet_allergy_id)
**Prime attributes:** `pet_allergy_id`
**Non-prime attributes:** `allergen`, `severity`, `notes`, `first_noted_on`, `pet_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `weight_measurement`

**Columns:** `weight_measurement_id`, `measured_at`, `weight_kg`, `pet_id`, `medical_record_id`

**Declared functional dependencies:**

- `weight_measurement_id` -> `measured_at`, `medical_record_id`, `pet_id`, `weight_kg`

**Candidate keys:** (weight_measurement_id)
**Prime attributes:** `weight_measurement_id`
**Non-prime attributes:** `measured_at`, `weight_kg`, `pet_id`, `medical_record_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `appointment`

**Columns:** `appointment_id`, `starts_at`, `duration_minutes`, `reason`, `status`, `is_emergency`, `created_at`, `booked_source`, `cancel_reason`, `cancel_initiator`, `pet_id`, `booking_owner_id`, `branch_id`, `booked_vet_id`, `effective_vet_id`, `actual_vet_id`

**Declared functional dependencies:**

- `appointment_id` -> `actual_vet_id`, `booked_source`, `booked_vet_id`, `booking_owner_id`, `branch_id`, `cancel_initiator`, `cancel_reason`, `created_at`, `duration_minutes`, `effective_vet_id`, `is_emergency`, `pet_id`, `reason`, `starts_at`, `status`

**Candidate keys:** (appointment_id)
**Prime attributes:** `appointment_id`
**Non-prime attributes:** `starts_at`, `duration_minutes`, `reason`, `status`, `is_emergency`, `created_at`, `booked_source`, `cancel_reason`, `cancel_initiator`, `pet_id`, `booking_owner_id`, `branch_id`, `booked_vet_id`, `effective_vet_id`, `actual_vet_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `appointment_change`

**Columns:** `appointment_change_id`, `change_type`, `changed_at`, `reason`, `old_values`, `new_values`, `appointment_id`, `changed_by_staff_id`

**Declared functional dependencies:**

- `appointment_change_id` -> `appointment_id`, `change_type`, `changed_at`, `changed_by_staff_id`, `new_values`, `old_values`, `reason`

**Candidate keys:** (appointment_change_id)
**Prime attributes:** `appointment_change_id`
**Non-prime attributes:** `change_type`, `changed_at`, `reason`, `old_values`, `new_values`, `appointment_id`, `changed_by_staff_id`

- **1NF:** check needed - column(s) `old_values`, `new_values` may hold several values per cell.
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `scheduling_exception`

**Columns:** `scheduling_exception_id`, `reason`, `authorized_at`, `exception_type`, `appointment_id`, `authorized_by_staff_id`

**Declared functional dependencies:**

- `scheduling_exception_id` -> `appointment_id`, `authorized_at`, `authorized_by_staff_id`, `exception_type`, `reason`

**Candidate keys:** (scheduling_exception_id); (appointment_id)
**Prime attributes:** `scheduling_exception_id`, `appointment_id`
**Non-prime attributes:** `reason`, `authorized_at`, `exception_type`, `authorized_by_staff_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `medical_record`

**Columns:** `medical_record_id`, `chief_complaint`, `symptoms`, `temperature_c`, `weight_kg`, `treatment_notes`, `followup_on`, `status`, `created_at`, `finalized_at`, `appointment_id`, `treating_vet_id`

**Declared functional dependencies:**

- `medical_record_id` -> `appointment_id`, `chief_complaint`, `created_at`, `finalized_at`, `followup_on`, `status`, `symptoms`, `temperature_c`, `treating_vet_id`, `treatment_notes`, `weight_kg`

**Candidate keys:** (medical_record_id); (appointment_id)
**Prime attributes:** `medical_record_id`, `appointment_id`
**Non-prime attributes:** `chief_complaint`, `symptoms`, `temperature_c`, `weight_kg`, `treatment_notes`, `followup_on`, `status`, `created_at`, `finalized_at`, `treating_vet_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `medical_amendment`

**Columns:** `medical_amendment_id`, `section_name`, `old_value`, `new_value`, `reason`, `amended_at`, `medical_record_id`, `amended_by_staff_id`

**Declared functional dependencies:**

- `medical_amendment_id` -> `amended_at`, `amended_by_staff_id`, `medical_record_id`, `new_value`, `old_value`, `reason`, `section_name`

**Candidate keys:** (medical_amendment_id)
**Prime attributes:** `medical_amendment_id`
**Non-prime attributes:** `section_name`, `old_value`, `new_value`, `reason`, `amended_at`, `medical_record_id`, `amended_by_staff_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `clinical_follow_up`

**Columns:** `clinical_follow_up_id`, `recommended_on`, `notes`, `created_at`, `medical_record_id`

**Declared functional dependencies:**

- `clinical_follow_up_id` -> `created_at`, `medical_record_id`, `notes`, `recommended_on`

**Candidate keys:** (clinical_follow_up_id)
**Prime attributes:** `clinical_follow_up_id`
**Non-prime attributes:** `recommended_on`, `notes`, `created_at`, `medical_record_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `diagnosis_code`

**Columns:** `diagnosis_code_id`, `code`, `description`

**Declared functional dependencies:**

- `diagnosis_code_id` -> `code`, `description`

**Candidate keys:** (diagnosis_code_id); (code)
**Prime attributes:** `diagnosis_code_id`, `code`
**Non-prime attributes:** `description`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `record_diagnosis`

**Columns:** `record_diagnosis_id`, `is_primary`, `notes`, `medical_record_id`, `diagnosis_code_id`

**Declared functional dependencies:**

- `record_diagnosis_id` -> `diagnosis_code_id`, `is_primary`, `medical_record_id`, `notes`

**Candidate keys:** (record_diagnosis_id); (medical_record_id, diagnosis_code_id)
**Prime attributes:** `record_diagnosis_id`, `medical_record_id`, `diagnosis_code_id`
**Non-prime attributes:** `is_primary`, `notes`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `procedure_catalog`

**Columns:** `procedure_catalog_id`, `name`, `category`, `standard_price`, `active`

**Declared functional dependencies:**

- `procedure_catalog_id` -> `active`, `category`, `name`, `standard_price`

**Candidate keys:** (procedure_catalog_id); (name)
**Prime attributes:** `procedure_catalog_id`, `name`
**Non-prime attributes:** `category`, `standard_price`, `active`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `performed_procedure`

**Columns:** `performed_procedure_id`, `performed_at`, `qty`, `unit_price`, `notes`, `medical_record_id`, `procedure_catalog_id`

**Declared functional dependencies:**

- `performed_procedure_id` -> `medical_record_id`, `notes`, `performed_at`, `procedure_catalog_id`, `qty`, `unit_price`

**Candidate keys:** (performed_procedure_id)
**Prime attributes:** `performed_procedure_id`
**Non-prime attributes:** `performed_at`, `qty`, `unit_price`, `notes`, `medical_record_id`, `procedure_catalog_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `procedure_assistant`

**Columns:** `procedure_assistant_id`, `assistant_role`, `performed_procedure_id`, `staff_id`

**Declared functional dependencies:**

- `procedure_assistant_id` -> `assistant_role`, `performed_procedure_id`, `staff_id`

**Candidate keys:** (procedure_assistant_id); (performed_procedure_id, staff_id)
**Prime attributes:** `procedure_assistant_id`, `performed_procedure_id`, `staff_id`
**Non-prime attributes:** `assistant_role`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `vaccination`

**Columns:** `vaccination_id`, `administered_on`, `next_due_on`, `performed_procedure_id`, `vaccine_product_id`, `batch_id`

**Declared functional dependencies:**

- `vaccination_id` -> `administered_on`, `batch_id`, `next_due_on`, `performed_procedure_id`, `vaccine_product_id`

**Candidate keys:** (vaccination_id); (performed_procedure_id)
**Prime attributes:** `vaccination_id`, `performed_procedure_id`
**Non-prime attributes:** `administered_on`, `next_due_on`, `vaccine_product_id`, `batch_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `prescription`

**Columns:** `prescription_id`, `prescribed_at`, `notes`, `medical_record_id`, `prescriber_vet_id`

**Declared functional dependencies:**

- `prescription_id` -> `medical_record_id`, `notes`, `prescribed_at`, `prescriber_vet_id`

**Candidate keys:** (prescription_id); (medical_record_id)
**Prime attributes:** `prescription_id`, `medical_record_id`
**Non-prime attributes:** `prescribed_at`, `notes`, `prescriber_vet_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `prescription_line`

**Columns:** `prescription_line_id`, `dose_amount`, `dose_unit`, `frequency`, `duration_days`, `prescribed_qty`, `quantity_unit`, `instructions`, `prescription_id`, `product_id`

**Declared functional dependencies:**

- `prescription_line_id` -> `dose_amount`, `dose_unit`, `duration_days`, `frequency`, `instructions`, `prescribed_qty`, `prescription_id`, `product_id`, `quantity_unit`

**Candidate keys:** (prescription_line_id)
**Prime attributes:** `prescription_line_id`
**Non-prime attributes:** `dose_amount`, `dose_unit`, `frequency`, `duration_days`, `prescribed_qty`, `quantity_unit`, `instructions`, `prescription_id`, `product_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `lab_test_type`

**Columns:** `lab_test_type_id`, `name`, `description`

**Declared functional dependencies:**

- `lab_test_type_id` -> `description`, `name`

**Candidate keys:** (lab_test_type_id); (name)
**Prime attributes:** `lab_test_type_id`, `name`
**Non-prime attributes:** `description`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `lab_parameter`

**Columns:** `lab_parameter_id`, `name`, `value_kind`, `default_unit`

**Declared functional dependencies:**

- `lab_parameter_id` -> `default_unit`, `name`, `value_kind`

**Candidate keys:** (lab_parameter_id); (name)
**Prime attributes:** `lab_parameter_id`, `name`
**Non-prime attributes:** `value_kind`, `default_unit`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `lab_test_parameter`

**Columns:** `lab_test_parameter_id`, `reference_low`, `reference_high`, `reference_text`, `unit`, `display_order`, `lab_test_type_id`, `lab_parameter_id`

**Declared functional dependencies:**

- `lab_test_parameter_id` -> `display_order`, `lab_parameter_id`, `lab_test_type_id`, `reference_high`, `reference_low`, `reference_text`, `unit`

**Candidate keys:** (lab_test_parameter_id); (lab_test_type_id, lab_parameter_id)
**Prime attributes:** `lab_test_parameter_id`, `lab_test_type_id`, `lab_parameter_id`
**Non-prime attributes:** `reference_low`, `reference_high`, `reference_text`, `unit`, `display_order`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `lab_order`

**Columns:** `lab_order_id`, `ordered_at`, `status`, `external_reference`, `medical_record_id`, `lab_test_type_id`, `ordered_by_vet_id`

**Declared functional dependencies:**

- `lab_order_id` -> `external_reference`, `lab_test_type_id`, `medical_record_id`, `ordered_at`, `ordered_by_vet_id`, `status`

**Candidate keys:** (lab_order_id)
**Prime attributes:** `lab_order_id`
**Non-prime attributes:** `ordered_at`, `status`, `external_reference`, `medical_record_id`, `lab_test_type_id`, `ordered_by_vet_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `lab_result`

**Columns:** `lab_result_id`, `numeric_value`, `text_value`, `unit`, `reference_low`, `reference_high`, `reference_text`, `measured_at`, `version_number`, `status`, `lab_order_id`, `lab_test_parameter_id`

**Declared functional dependencies:**

- `lab_result_id` -> `lab_order_id`, `lab_test_parameter_id`, `measured_at`, `numeric_value`, `reference_high`, `reference_low`, `reference_text`, `status`, `text_value`, `unit`, `version_number`

**Candidate keys:** (lab_result_id); (lab_order_id, lab_test_parameter_id, version_number)
**Prime attributes:** `lab_result_id`, `version_number`, `lab_order_id`, `lab_test_parameter_id`
**Non-prime attributes:** `numeric_value`, `text_value`, `unit`, `reference_low`, `reference_high`, `reference_text`, `measured_at`, `status`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `clinical_attachment`

**Columns:** `clinical_attachment_id`, `file_path`, `file_type`, `file_size_bytes`, `uploaded_at`, `medical_record_id`, `lab_order_id`, `uploaded_by_staff_id`

**Declared functional dependencies:**

- `clinical_attachment_id` -> `file_path`, `file_size_bytes`, `file_type`, `lab_order_id`, `medical_record_id`, `uploaded_at`, `uploaded_by_staff_id`

**Candidate keys:** (clinical_attachment_id)
**Prime attributes:** `clinical_attachment_id`
**Non-prime attributes:** `file_path`, `file_type`, `file_size_bytes`, `uploaded_at`, `medical_record_id`, `lab_order_id`, `uploaded_by_staff_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `product`

**Columns:** `product_id`, `sku`, `name`, `category`, `unit`, `manufacturer`, `default_price`, `active_ingredient`, `prescription_only`, `active`

**Declared functional dependencies:**

- `product_id` -> `active`, `active_ingredient`, `category`, `default_price`, `manufacturer`, `name`, `prescription_only`, `sku`, `unit`

**Candidate keys:** (product_id); (sku)
**Prime attributes:** `product_id`, `sku`
**Non-prime attributes:** `name`, `category`, `unit`, `manufacturer`, `default_price`, `active_ingredient`, `prescription_only`, `active`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `supplier`

**Columns:** `supplier_id`, `name`, `contact_person`, `phone`, `email`, `address`

**Declared functional dependencies:**

- `supplier_id` -> `address`, `contact_person`, `email`, `name`, `phone`

**Candidate keys:** (supplier_id); (name)
**Prime attributes:** `supplier_id`, `name`
**Non-prime attributes:** `contact_person`, `phone`, `email`, `address`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `supplier_product`

**Columns:** `supplier_product_id`, `supplier_code`, `supplier_id`, `product_id`

**Declared functional dependencies:**

- `supplier_product_id` -> `product_id`, `supplier_code`, `supplier_id`

**Candidate keys:** (supplier_product_id); (supplier_id, product_id)
**Prime attributes:** `supplier_product_id`, `supplier_id`, `product_id`
**Non-prime attributes:** `supplier_code`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `inventory_batch`

**Columns:** `inventory_batch_id`, `batch_number`, `expiry_on`, `purchase_on`, `purchase_price`, `product_id`, `supplier_id`

**Declared functional dependencies:**

- `inventory_batch_id` -> `batch_number`, `expiry_on`, `product_id`, `purchase_on`, `purchase_price`, `supplier_id`

**Candidate keys:** (inventory_batch_id); (product_id, batch_number, purchase_on)
**Prime attributes:** `inventory_batch_id`, `batch_number`, `purchase_on`, `product_id`
**Non-prime attributes:** `expiry_on`, `purchase_price`, `supplier_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

- Note: UNIQUE (product_id, batch_number, purchase_on) contains nullable columns; SQL treats NULLs as distinct, so it is treated as a key only for non-NULL values.
**Conclusion:** highest normal form detected: **BCNF** (OK).

### `branch_batch_stock`

**Columns:** `branch_batch_stock_id`, `available_qty`, `quarantined_qty`, `branch_id`, `inventory_batch_id`

**Declared functional dependencies:**

- `branch_batch_stock_id` -> `available_qty`, `branch_id`, `inventory_batch_id`, `quarantined_qty`

**Candidate keys:** (branch_batch_stock_id); (branch_id, inventory_batch_id)
**Prime attributes:** `branch_batch_stock_id`, `branch_id`, `inventory_batch_id`
**Non-prime attributes:** `available_qty`, `quarantined_qty`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `branch_item_setting`

**Columns:** `branch_item_setting_id`, `reorder_qty`, `branch_id`, `product_id`

**Declared functional dependencies:**

- `branch_item_setting_id` -> `branch_id`, `product_id`, `reorder_qty`

**Candidate keys:** (branch_item_setting_id); (branch_id, product_id)
**Prime attributes:** `branch_item_setting_id`, `branch_id`, `product_id`
**Non-prime attributes:** `reorder_qty`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `stock_transfer`

**Columns:** `stock_transfer_id`, `requested_at`, `completed_at`, `status`, `reason`, `source_branch_id`, `dest_branch_id`, `created_by_staff_id`

**Declared functional dependencies:**

- `stock_transfer_id` -> `completed_at`, `created_by_staff_id`, `dest_branch_id`, `reason`, `requested_at`, `source_branch_id`, `status`

**Candidate keys:** (stock_transfer_id)
**Prime attributes:** `stock_transfer_id`
**Non-prime attributes:** `requested_at`, `completed_at`, `status`, `reason`, `source_branch_id`, `dest_branch_id`, `created_by_staff_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `stock_movement`

**Columns:** `stock_movement_id`, `movement_type`, `qty_delta`, `occurred_at`, `reason`, `branch_id`, `inventory_batch_id`, `handled_by_staff_id`, `stock_transfer_id`, `performed_procedure_id`, `invoice_line_id`

**Declared functional dependencies:**

- `stock_movement_id` -> `branch_id`, `handled_by_staff_id`, `inventory_batch_id`, `invoice_line_id`, `movement_type`, `occurred_at`, `performed_procedure_id`, `qty_delta`, `reason`, `stock_transfer_id`

**Candidate keys:** (stock_movement_id)
**Prime attributes:** `stock_movement_id`
**Non-prime attributes:** `movement_type`, `qty_delta`, `occurred_at`, `reason`, `branch_id`, `inventory_batch_id`, `handled_by_staff_id`, `stock_transfer_id`, `performed_procedure_id`, `invoice_line_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `inventory_return`

**Columns:** `inventory_return_id`, `returned_at`, `condition`, `disposition`, `reason`, `stock_movement_id`

**Declared functional dependencies:**

- `inventory_return_id` -> `condition`, `disposition`, `reason`, `returned_at`, `stock_movement_id`

**Candidate keys:** (inventory_return_id); (stock_movement_id)
**Prime attributes:** `inventory_return_id`, `stock_movement_id`
**Non-prime attributes:** `returned_at`, `condition`, `disposition`, `reason`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `product_price_history`

**Columns:** `product_price_history_id`, `price`, `effective_from`, `effective_to`, `product_id`

**Declared functional dependencies:**

- `product_price_history_id` -> `effective_from`, `effective_to`, `price`, `product_id`

**Candidate keys:** (product_price_history_id); (product_id, effective_from)
**Prime attributes:** `product_price_history_id`, `effective_from`, `product_id`
**Non-prime attributes:** `price`, `effective_to`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `procedure_price_history`

**Columns:** `procedure_price_history_id`, `price`, `effective_from`, `effective_to`, `procedure_catalog_id`

**Declared functional dependencies:**

- `procedure_price_history_id` -> `effective_from`, `effective_to`, `price`, `procedure_catalog_id`

**Candidate keys:** (procedure_price_history_id); (procedure_catalog_id, effective_from)
**Prime attributes:** `procedure_price_history_id`, `effective_from`, `procedure_catalog_id`
**Non-prime attributes:** `price`, `effective_to`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `invoice`

**Columns:** `invoice_id`, `invoice_number`, `invoice_year`, `sequence_no`, `issued_at`, `created_at`, `status`, `billing_responsibility`, `discount_type`, `discount_value`, `tax_total`, `invoice_total`, `applied_loyalty_tier`, `branch_id`, `appointment_id`, `billed_owner_id`, `replaces_invoice_id`

**Declared functional dependencies:**

- `invoice_id` -> `applied_loyalty_tier`, `appointment_id`, `billed_owner_id`, `billing_responsibility`, `branch_id`, `created_at`, `discount_type`, `discount_value`, `invoice_number`, `invoice_total`, `invoice_year`, `issued_at`, `replaces_invoice_id`, `sequence_no`, `status`, `tax_total`

**Candidate keys:** (invoice_id); (branch_id, invoice_year, sequence_no); (invoice_number)
**Prime attributes:** `invoice_id`, `invoice_number`, `invoice_year`, `sequence_no`, `branch_id`
**Non-prime attributes:** `issued_at`, `created_at`, `status`, `billing_responsibility`, `discount_type`, `discount_value`, `tax_total`, `invoice_total`, `applied_loyalty_tier`, `appointment_id`, `billed_owner_id`, `replaces_invoice_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `invoice_line`

**Columns:** `invoice_line_id`, `line_type`, `description`, `qty`, `unit_price`, `line_discount`, `invoice_discount_allocated`, `tax_rate`, `tax_amount`, `line_total`, `invoice_id`, `procedure_catalog_id`, `product_id`

**Declared functional dependencies:**

- `invoice_line_id` -> `description`, `invoice_discount_allocated`, `invoice_id`, `line_discount`, `line_total`, `line_type`, `procedure_catalog_id`, `product_id`, `qty`, `tax_amount`, `tax_rate`, `unit_price`

**Candidate keys:** (invoice_line_id)
**Prime attributes:** `invoice_line_id`
**Non-prime attributes:** `line_type`, `description`, `qty`, `unit_price`, `line_discount`, `invoice_discount_allocated`, `tax_rate`, `tax_amount`, `line_total`, `invoice_id`, `procedure_catalog_id`, `product_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `payment`

**Columns:** `payment_id`, `paid_at`, `amount`, `method`, `reference_number`, `invoice_id`, `received_by_staff_id`

**Declared functional dependencies:**

- `payment_id` -> `amount`, `invoice_id`, `method`, `paid_at`, `received_by_staff_id`, `reference_number`

**Candidate keys:** (payment_id)
**Prime attributes:** `payment_id`
**Non-prime attributes:** `paid_at`, `amount`, `method`, `reference_number`, `invoice_id`, `received_by_staff_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `payment_allocation`

**Columns:** `payment_allocation_id`, `amount`, `allocated_at`, `payment_id`, `invoice_id`

**Declared functional dependencies:**

- `payment_allocation_id` -> `allocated_at`, `amount`, `invoice_id`, `payment_id`

**Candidate keys:** (payment_allocation_id)
**Prime attributes:** `payment_allocation_id`
**Non-prime attributes:** `amount`, `allocated_at`, `payment_id`, `invoice_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `financial_adjustment`

**Columns:** `financial_adjustment_id`, `adjustment_type`, `amount`, `effective_at`, `reason`, `invoice_id`, `authorized_by_staff_id`

**Declared functional dependencies:**

- `financial_adjustment_id` -> `adjustment_type`, `amount`, `authorized_by_staff_id`, `effective_at`, `invoice_id`, `reason`

**Candidate keys:** (financial_adjustment_id)
**Prime attributes:** `financial_adjustment_id`
**Non-prime attributes:** `adjustment_type`, `amount`, `effective_at`, `reason`, `invoice_id`, `authorized_by_staff_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `refund`

**Columns:** `refund_id`, `refunded_at`, `amount`, `reason`, `payment_id`, `authorized_by_staff_id`

**Declared functional dependencies:**

- `refund_id` -> `amount`, `authorized_by_staff_id`, `payment_id`, `reason`, `refunded_at`

**Candidate keys:** (refund_id)
**Prime attributes:** `refund_id`
**Non-prime attributes:** `refunded_at`, `amount`, `reason`, `payment_id`, `authorized_by_staff_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `customer_credit`

**Columns:** `customer_credit_id`, `amount_available`, `created_at`, `owner_id`, `payment_id`

**Declared functional dependencies:**

- `customer_credit_id` -> `amount_available`, `created_at`, `owner_id`, `payment_id`

**Candidate keys:** (customer_credit_id)
**Prime attributes:** `customer_credit_id`
**Non-prime attributes:** `amount_available`, `created_at`, `owner_id`, `payment_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `credit_transfer`

**Columns:** `credit_transfer_id`, `amount`, `transferred_at`, `customer_credit_id`, `invoice_id`, `authorized_by_staff_id`

**Declared functional dependencies:**

- `credit_transfer_id` -> `amount`, `authorized_by_staff_id`, `customer_credit_id`, `invoice_id`, `transferred_at`

**Candidate keys:** (credit_transfer_id)
**Prime attributes:** `credit_transfer_id`
**Non-prime attributes:** `amount`, `transferred_at`, `customer_credit_id`, `invoice_id`, `authorized_by_staff_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `loyalty_tier_rule`

**Columns:** `loyalty_tier_rule_id`, `tier`, `min_spend`, `discount_percent`, `effective_from`, `effective_to`

**Declared functional dependencies:**

- `loyalty_tier_rule_id` -> `discount_percent`, `effective_from`, `effective_to`, `min_spend`, `tier`

**Candidate keys:** (loyalty_tier_rule_id); (tier, effective_from)
**Prime attributes:** `loyalty_tier_rule_id`, `tier`, `effective_from`
**Non-prime attributes:** `min_spend`, `discount_percent`, `effective_to`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `reminder`

**Columns:** `reminder_id`, `reminder_type`, `scheduled_at`, `channel`, `status`, `sent_at`, `idempotency_key`, `owner_id`, `pet_id`, `appointment_id`, `vaccination_id`

**Declared functional dependencies:**

- `reminder_id` -> `appointment_id`, `channel`, `idempotency_key`, `owner_id`, `pet_id`, `reminder_type`, `scheduled_at`, `sent_at`, `status`, `vaccination_id`

**Candidate keys:** (reminder_id); (idempotency_key)
**Prime attributes:** `reminder_id`, `idempotency_key`
**Non-prime attributes:** `reminder_type`, `scheduled_at`, `channel`, `status`, `sent_at`, `owner_id`, `pet_id`, `appointment_id`, `vaccination_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `reminder_attempt`

**Columns:** `reminder_attempt_id`, `attempt_no`, `attempted_at`, `channel`, `outcome`, `external_reference`, `failure_reason`, `reminder_id`, `staff_caller_id`

**Declared functional dependencies:**

- `reminder_attempt_id` -> `attempt_no`, `attempted_at`, `channel`, `external_reference`, `failure_reason`, `outcome`, `reminder_id`, `staff_caller_id`

**Candidate keys:** (reminder_attempt_id); (reminder_id, attempt_no)
**Prime attributes:** `reminder_attempt_id`, `attempt_no`, `reminder_id`
**Non-prime attributes:** `attempted_at`, `channel`, `outcome`, `external_reference`, `failure_reason`, `staff_caller_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `audit_event`

**Columns:** `audit_event_id`, `target_table`, `target_id`, `action`, `occurred_at`, `before_snapshot`, `after_snapshot`, `actor_account_id`

**Declared functional dependencies:**

- `audit_event_id` -> `action`, `actor_account_id`, `after_snapshot`, `before_snapshot`, `occurred_at`, `target_id`, `target_table`

**Candidate keys:** (audit_event_id)
**Prime attributes:** `audit_event_id`
**Non-prime attributes:** `target_table`, `target_id`, `action`, `occurred_at`, `before_snapshot`, `after_snapshot`, `actor_account_id`

- **1NF:** check needed - column(s) `before_snapshot`, `after_snapshot` may hold several values per cell.
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `security_event`

**Columns:** `security_event_id`, `target_table`, `target_id`, `action`, `occurred_at`, `outcome`, `reason`, `actor_account_id`

**Declared functional dependencies:**

- `security_event_id` -> `action`, `actor_account_id`, `occurred_at`, `outcome`, `reason`, `target_id`, `target_table`

**Candidate keys:** (security_event_id)
**Prime attributes:** `security_event_id`
**Non-prime attributes:** `target_table`, `target_id`, `action`, `occurred_at`, `outcome`, `reason`, `actor_account_id`

- **1NF:** assumed satisfied (scalar column types; atomicity cannot be proven from a schema).
- **2NF:** satisfied
- **3NF:** satisfied
- **BCNF:** satisfied

**Conclusion:** highest normal form detected: **BCNF** (OK).

### `legacy_import`

**Columns:** `legacy_import_id`, `source_system`, `original_record_id`, `record_type`, `validation_status`, `missing_fields`, `imported_at`

**Declared functional dependencies:**

- `legacy_import_id` -> `imported_at`, `missing_fields`, `original_record_id`, `record_type`, `source_system`, `validation_status`

**Candidate keys:** (legacy_import_id); (source_system, original_record_id, record_type)
**Prime attributes:** `legacy_import_id`, `source_system`, `original_record_id`, `record_type`
**Non-prime attributes:** `validation_status`, `missing_fields`, `imported_at`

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
