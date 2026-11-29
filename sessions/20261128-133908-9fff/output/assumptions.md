# Assumptions and Open Issues - PawCare Clinic Network

Everything the design step had to assume, plus what is still unclear. Generated from `design.json`.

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

## Assumed Business Rules

_None._

## Rules Not Fully Enforced by the Schema

- **primary_ownership** (trigger): Exactly one active primary owner per owned pet, allow documented ownerless emergency pets. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **primary_phone** (trigger): Every owner with phone numbers has exactly one active primary phone. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **primary_address** (trigger): Owners may keep multiple addresses with one active primary. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **breed_species** (trigger): Pet breed must belong to the selected species. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **employment_assignment** (trigger): Staff are assigned to at least one branch while employed and may have additional roles. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **branch_manager** (trigger): Every operational branch has exactly one assigned active manager, preserving handover history. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **vet_schedule_no_overlap** (trigger): Effective-dated veterinarian schedules cannot overlap across branches for the same vet. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **booked_owner_valid** (trigger): Non-emergency booking owners have a valid ownership interval for that pet. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **booking_window** (trigger): Appointments must fit active vet shifts, branch hours and closures unless an audited emergency exception exists. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **nonoverlap_vet** (trigger): Scheduled, confirmed and completed appointments cannot overlap for the effective veterinarian across branches. _How: Use PostgreSQL btree_gist GiST exclusion constraint on effective_vet_id and half-open tstzrange(start,end), for active/completed statuses; add concurrently safe validation._
- **nonoverlap_pet** (trigger): Scheduled, confirmed and completed appointments cannot overlap for the same pet. _How: Use PostgreSQL btree_gist GiST exclusion constraint on pet_id and half-open tstzrange(start,end) for active/completed statuses._
- **booked_actual_vet** (trigger): Assignment changes atomically switch reservation while preserving original booked vet. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **status_transitions** (trigger): Appointment statuses follow valid transitions and completed status cannot be reopened. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **record_completion** (trigger): A completed appointment has exactly one medical record, created transactionally. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **clinical_authorship** (trigger): The actual treating vet signs the medical record; historical amendments are append-only. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **lab_parameter_matches_order** (trigger): Every lab result parameter must belong to its order test type. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **vaccination_batch** (trigger): Vaccination product must equal the stock batch product and not be expired at administration. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **prescription_medicine** (trigger): Prescription lines reference medicine products, preserving prescribed vs dispensed totals. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **fefo** (trigger): Stock use/sales allocate eligible batches in earliest expiry order and exclude expired or quarantined stock. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **inventory_atomic** (trigger): All stock mutations must be serialized per branch/batch to avoid negative balances and duplicate consumption. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **transfer_atomic** (trigger): Transfers produce paired source/destination entries in one transaction preserving batch identity. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **returns_quarantine** (trigger): Unsafe returns are quarantined until approved disposition, not automatically resalable. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **price_effective** (trigger): Catalog price history has non-overlapping effective intervals for each item/procedure. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **invoice_current_one** (trigger): At most one non-cancelled invoice exists per appointment; replacements preserve cancelled history. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **invoice_issued_immutable** (trigger): Issued invoice lines, amounts and prices cannot be directly modified; corrections create credit/reversal and replacement. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **invoice_line_math** (trigger): Apply ordered discounts, allocate remainders deterministically and compute tax with two-decimal rounding. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **no_overpayment** (trigger): Atomic payments/credits/refunds/transfers cannot exceed collected or outstanding invoice balances. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **invoice_credit_nondup** (trigger): Cancellations reverse only remaining uncredited billed revenue, not earlier credit adjustments twice. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **loyalty_rolling** (trigger): Loyalty tiers use rolling 12-month net invoice spending excluding tax, without counting reversals twice. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **reminder_target** (trigger): Appointment/vaccine reminders target current authorized owner and avoid duplicates. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **reminder_retry** (application): Unknown provider outcomes require idempotent retry or manual review, never blind duplicate sending. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **sensitive_rls** (trigger): Staff branch and clinical access policies restrict cross-branch data, salary and sensitive owner information. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **append_only_audit** (trigger): All medical and financial changes are auditable with actor and timestamps; security rejects logged outside rolled-back transaction. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **medical_retention** (trigger): Medical records are retained 10 years or longer, no physical deletion. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **migration_legacy** (application): Incomplete legacy records remain staged, flagged and unmodified until reconciled. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._
- **anonymous_emergency** (trigger): Authorized emergency encounters may proceed without an owner and may be clinic-funded. _How: Policy requires implementation and verification in later SQL/application stages; canonical Stage 4 alone does not create the required procedural enforcement._

## Remaining Ambiguities

- **Q1:** What are the configured tax rules and statutory currency code? _Impact: Must be supplied before financial deployment._
- **Q2:** What loyalty thresholds and discount percentages should be used? _Impact: Needed to activate automatic tier computation._
- **Q3:** What are the recovery point and recovery time objectives? _Impact: Needed for WAL archiving and backup strategy._
- **Q4:** What are the SMS/email provider idempotency and status lookup capabilities? _Impact: Controls safe reminder retry behavior._
- **Q5:** How many concurrent users can the final Linux server support at measured peak? _Impact: Initial 50-75 is only a planning estimate._
- **Q6:** What audit log retention policy applies to sensitive reads and failed access attempts? _Impact: Needed to set log retention and privacy controls._

## Unresolved Requirements from the Interview

- What are the exact silver and gold loyalty thresholds and their effective dates?
- What is PawCare's local currency, and which system-level currency identifier should be configured?
- What are the required recovery time objective and recovery point objective?
- What exact uptime target and measured peak concurrent-user counts should be used beyond the stated planning estimates?
- What are the exact spreadsheet formats, paper-record coverage, missing-data percentages and verified completeness and accuracy of legacy records?
- Which IANA time-zone identifier applies to the current branches?
- Which tax rates, tax-rule effective dates and product or service classifications apply in practice?
- Which external notification provider will be used, and does it support idempotency keys or delivery-status queries?
- Who has the network-administrator role for the operator's requested network-wide reports, given that consolidated reports are restricted to network administrators?
- What consistent denominators should be used for appointment cancellation and no-show rates?
- What are the organization's audit-log and security-log retention periods beyond the specified medical-record minimum?
- What configurable reminder lead times, retry limits and retry intervals should be used?
- What specific approval and reconciliation process applies when an ownerless emergency is invoiced as clinic-funded or uncollectible?

## Design Review Warnings

_None._
