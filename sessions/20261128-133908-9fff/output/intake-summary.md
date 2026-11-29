# Intake Summary - PawCare Clinic Network

## Overview

PawCare needs a shared database to replace spreadsheets and paper files across its veterinary clinic network. It should support pet care, appointments, medical records, branch stock, billing, vaccination reminders, and monthly reporting.

## Actors and User Roles

- **Pet owner** - A customer who owns one or more pets.
  - Responsibilities: Book appointments for pets, Receive vaccination reminders
- **Veterinarian** - A licensed staff member with one or more specialties, who may work at multiple branches.
  - Responsibilities: Attend appointments, Write medical records, Possibly prescribe medicines or order lab tests
- **Nurse** - A member of clinic staff.
- **Receptionist** - A member of clinic staff.
- **PawCare operator** - The person running the clinic network and requesting network-wide reporting.
  - Responsibilities: Review monthly reports

## Potential Entities

- **Branch** - A clinic location in the network.
  - Candidate attributes: Name, Address, Phone number, Opening hours
- **Staff member** - A veterinarian, nurse, or receptionist working in the network.
  - Candidate attributes: Role, Veterinarian license number, Veterinarian specialties
- **Staff branch assignment** - A candidate representation of where and on which days staff work.
  - Candidate attributes: Staff member, Branch, Working days
- **Specialty** - A veterinarian's area of practice, such as surgery, dentistry, or dermatology.
  - Candidate attributes: Name
- **Pet owner** - A customer associated with one or more pets.
  - Candidate attributes: Contact details
- **Pet** - An animal receiving care, potentially associated with multiple owners.
  - Candidate attributes: Name, Species, Breed, Date of birth, Sex, Microchip number if present, Known allergies
- **Appointment** - A booking for a pet with a specific veterinarian at a specific branch and time.
  - Candidate attributes: Booking owner, Pet, Veterinarian, Branch, Time slot
- **Appointment history** - A candidate record of appointment cancellations and rescheduling.
  - Candidate attributes: Appointment, Cancellation or rescheduling
- **Medical record** - The veterinarian's record after an appointment takes place.
  - Candidate attributes: Appointment, Complaints, Diagnosis, Treatments performed
- **Prescription** - A possible prescription associated with an appointment's medical record.
- **Lab test** - A test that may be ordered, with results that can arrive later.
  - Candidate attributes: Order, Result
- **Medicine or supply** - An item sold or used by the clinics.
  - Candidate attributes: Item type
- **Medicine batch** - A batch of medicine with an expiry date.
  - Candidate attributes: Medicine, Expiry date
- **Branch stock** - The quantity of medicines and supplies held at each branch.
  - Candidate attributes: Branch, Item, Quantity
- **Invoice** - A bill produced for a visit.
  - Candidate attributes: Visit, Billed owner
- **Invoice line item** - An invoiced consultation, procedure, medicine, or product.
  - Candidate attributes: Invoice, Item category
- **Payment** - A payment toward an invoice, potentially one of several installments.
  - Candidate attributes: Invoice, Amount, Payment method
- **Vaccination** - A candidate record needed to determine when a pet's next vaccine is due.
  - Candidate attributes: Pet, Vaccine, Next due date
- **Vaccination reminder** - A candidate record of a reminder to an owner about a pet's upcoming vaccine.
  - Candidate attributes: Owner, Pet, Vaccine due

## Main Processes and Operations

- **Maintain branch and staff information** - Keep branch details, veterinarian specialties, and branch working days available across the network.
- **Maintain owner and pet information** - Keep owner contact details and pet records, including pets with multiple owners.
  - Actors involved: Pet owner
- **Book and manage appointments** - Book appointments and retain the history of cancellations and rescheduling.
  - Actors involved: Pet owner
- **Record veterinary care** - After an appointment, record complaints, diagnoses, treatments, and any prescription.
  - Actors involved: Veterinarian
- **Order tests and record results** - Order lab tests when needed and capture results when they arrive later.
  - Actors involved: Veterinarian
- **Manage stock and medicine expiry** - Track branch stock and prevent expired medicine batches from being used or sold.
- **Invoice and accept payments** - Produce invoices for visits with multiple line items and record payments, including installments.
  - Actors involved: Pet owner
- **Send vaccination reminders** - Notify owners when a pet's next vaccine is due.
  - Actors involved: Pet owner
- **Produce monthly reports** - Report revenue, busiest veterinarians, and most-used medicines per branch.
  - Actors involved: PawCare operator

## Important Requirements

- [functional] Maintain information for the entire network, including branch contact details and opening hours.
- [business rule] Each veterinarian has a license number and one or more specialties; some veterinarians work at more than one branch on different days.
- [business rule] A pet can have multiple owners, and an owner can have multiple pets.
- [functional] Store pet details, including an optional microchip number and known allergies.
- [business rule] An appointment is booked by an owner for a pet with a specific veterinarian at a specific branch and time slot.
- [functional] Allow appointments to be cancelled or rescheduled and retain their history.
- [functional] Record medical details after an appointment, including any prescription and lab tests whose results may arrive later.
- [functional] Track the quantity of medicines and supplies at each branch and the expiry dates of medicine batches.
- [business rule] An expired medicine batch must never be used or sold.
- [business rule] Each visit produces an invoice with several line items.
- [functional] Support payment in multiple installments and by different methods.
- [functional] Send vaccination reminders to owners when a pet's next vaccine is due.
- [functional] Provide monthly reports on revenue, busiest veterinarians, and most-used medicines per branch.

## Missing or Ambiguous Information

- Which operations may veterinarians, nurses, receptionists, owners, and network operators perform, and do any external laboratories or other systems interact with PawCare? _(why it matters: This determines workflow ownership, access boundaries, and integration needs.)_
- What staff details are needed, and can staff have multiple roles or branch assignments? How are working days, exceptions, and changes over time recorded? _(why it matters: This affects staff records, scheduling, and the ability to interpret historical appointments.)_
- What owner contact details are required, how is shared ownership maintained, and can ownership change over time? _(why it matters: This affects contact records, pet-owner associations, billing, and reminder recipients.)_
- Must microchip numbers or veterinarian license numbers be unique, and how should unknown pet details and allergies be represented? _(why it matters: This affects identification, validation, and data quality.)_
- What are the appointment slot lengths and statuses, what prevents double booking, and must the veterinarian be scheduled at the branch at that time? _(why it matters: These rules determine scheduling constraints and availability checks.)_
- What details of cancellations and rescheduling must be retained, such as prior times, reasons, timestamps, and who made the change? _(why it matters: This determines the scope and usefulness of appointment history.)_
- Can an appointment have multiple medical records, diagnoses, treatments, prescriptions, or lab tests? What prescription and test details and statuses are required? _(why it matters: The clinical record structure and relationships depend on these cardinalities and workflows.)_
- How are medicine batches identified and distributed between branches, and must every use or sale be traced to a specific batch? _(why it matters: Batch-level stock and traceability may be needed to enforce the expiry rule reliably.)_
- How are stock receipts, transfers, adjustments, returns, and expired stock handled, and are supplies also tracked by batch or expiry? _(why it matters: These rules determine how branch quantities are maintained and audited.)_
- What constitutes a visit, which owner is billed when a pet has multiple owners, and can an invoice be changed, cancelled, credited, or split? _(why it matters: This affects the relationship between appointments, visits, invoices, owners, and financial history.)_
- What invoice amounts, taxes, discounts, payment dates, currencies, refunds, and payment methods need to be recorded? _(why it matters: These details are needed for accurate balances and revenue reporting.)_
- How are vaccination dates and next due dates determined, which owners receive reminders, and what timing, delivery channels, and reminder history are required? _(why it matters: This determines the data and workflow needed to generate and track reminders.)_
- Does branch-level breakdown apply to all monthly reports? How are revenue, veterinarian busyness, and medicine usage defined, including the relevant dates and treatment of cancellations or refunds? _(why it matters: Clear measures and reporting periods are necessary for consistent reports.)_
- What are the expected numbers of branches, staff, pets, appointments, stock movements, and historical records, and are there performance or availability targets? _(why it matters: Volumes and service targets influence storage, indexing, and operational planning.)_
- What privacy, security, audit, retention, backup, and regulatory requirements apply to owner, medical, and payment information? _(why it matters: These requirements affect access controls, retention, recovery, and protection of sensitive data.)_
- Which spreadsheet and paper records must be migrated, and how complete and consistent are they? _(why it matters: Migration scope and data quality affect initial loading, reconciliation, and historical completeness.)_

## Original Description

> Hello, I run PawCare, a network of veterinary clinics in a mid-sized city. We currently manage everything with spreadsheets and paper files, and it has become a mess. We want a proper database for the whole network.
>
>
> We have several branches. Each branch has a name, address, phone number and opening hours. Our staff includes veterinarians, nurses and receptionists. Veterinarians have a license number and one or more specialties (for example surgery, dentistry, dermatology), and some of them work in more than one branch on different days.
>
>
> Our customers are pet owners. We keep their contact details and we also keep records of their pets: name, species, breed, date of birth, sex, microchip number if there is one, and any known allergies. A pet can belong to more than one owner, for example a family, and an owner can have many pets.
>
>
> The main activity is appointments. A pet owner books an appointment for a pet with a specific veterinarian at a specific branch for a specific time slot. Appointments can be cancelled or rescheduled, and we want to remember the history of that. After an appointment takes place, the veterinarian writes a medical record: complaints, diagnosis, treatments performed, and possibly a prescription. Sometimes lab tests are ordered, and the results come back later.
>
>
> We sell and use medicines and supplies, and we need to know how much stock each branch has. Medicines come in batches with expiry dates, and we must never use or sell an expired batch.
>
>
> We also bill the owners. Each visit produces an invoice with several line items (consultation, procedures, medicines, products). Payments can be made in several installments and by different methods.
>
>
> Finally, we want to send vaccination reminders to owners when a pet's next vaccine is due, and to get monthly reports on revenue, busiest veterinarians, and most-used medicines per branch.
>
>
> Please design the database for us.
