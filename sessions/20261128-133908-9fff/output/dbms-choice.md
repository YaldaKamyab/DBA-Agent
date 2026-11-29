# DBMS Selection - PawCare Clinic Network

## Selected DBMS: PostgreSQL

PostgreSQL is the best fit for PawCare’s concurrent scheduling, inventory and financial integrity requirements, and supports its preferred single Linux server deployment. Its exclusion constraints, row-level security and recovery facilities closely match the stated design.

## Requirements That Drove the Decision

- Six branches, growing to approximately 12, with an estimated 50–75 simultaneous staff users initially and 100–150 later.
- Approximately 438,000 appointments annually, potentially exceeding 650,000 after three years, with several million historical appointments and related records.
- Database-enforced prevention of overlapping veterinarian and pet appointments, negative stock, overpayments and duplicate financial allocations.
- Role- and branch-scoped access, including time-limited cross-branch clinical access and audited exceptions.
- Branch-local and network reporting with historical financial adjustments, generally within a few seconds.
- Preference for a free or open-source DBMS on one Linux server, with encrypted backups and point-in-time recovery.
- Controlled migration of incomplete historical records without inventing missing data.

## Justification

PostgreSQL directly supports the most demanding integrity requirements: exclusion constraints can reject overlapping half-open appointment ranges under concurrency, while transactions, row locks, partial unique indexes and controlled procedures support stock and financial operations. Row-level security and controlled views can provide a database-level layer for branch and clinical restrictions. Its SQL and indexing capabilities also suit the specified historical and branch-local reporting.

## Comparison Table

| Criterion | Relevance for this system | PostgreSQL (selected) | MySQL/MariaDB | SQLite | SQL Server |
|---|---|---|---|---|---|
| **Data volume and growth** | PawCare has 130,000 pets and about 438,000 appointments per year, with 15% projected growth and accumulating clinical, financial and audit history. The actual storage size and attachment growth are not specified. | Suitable for the projected relational volumes on appropriately sized hardware; index and archive growing history. | Suitable for the projected volumes with appropriate indexes and capacity planning. | The record counts alone are not decisive, but the shared, growing database must also serve many concurrent branch users. | Suitable for the projected volumes; confirm edition limits and costs for the eventual database size. |
| **Concurrency and multi-user access** | An estimated 50–75 concurrent users, rising to 100–150, will book appointments and update shared stock and invoices; actual peaks remain unmeasured. | Strong fit: exclusion constraints reject overlapping bookings, and row-level locking supports atomic stock and financial updates. | Transactional locking can support these operations, but overlap prevention needs carefully designed and tested reservation logic. | A single writer would contend with simultaneous booking, stock and payment updates; application mediation would also be needed for branch access. | Transactional locking can support the workload, but overlap prevention requires carefully designed and tested locking or reservation logic. |
| **Transactions and data integrity** | Conflicting bookings, insufficient stock, duplicate refunds and overpayments must fail atomically; completed appointments and medical records must also remain consistent. | Exclusion constraints, partial unique indexes, deferred validation and controlled transactions closely match the stated rules. | Transactions and constraints help, but overlap and conditional uniqueness rules require more custom enforcement. | Transactions and constraints exist, but its single-writer model makes the required multi-user transactional workload less suitable. | Transactions, filtered unique indexes and procedures support many rules, but scheduling overlaps need custom concurrency-safe enforcement. |
| **Security, roles and privacy** | Personal, salary and clinical data require least privilege, branch isolation, narrowly scoped cross-branch access and auditability. | Roles, row-level security and controlled views support the preferred layered model; policies and trusted identity propagation must be tested. | Roles and views help, but branch and treatment-relationship isolation would rely more heavily on application and controlled-query enforcement. | File-level access does not provide the requested database roles or row-level security; a trusted service would need to enforce isolation. | Roles, row-level security and auditing can support the stated controls, subject to edition and implementation choices. |
| **Reporting and query needs** | Managers need branch-local monthly reports, while network administrators need consolidated totals, historical financial adjustments and operational filters within a few seconds. | Rich SQL, indexing and materialized summaries suit the reports; local-period boundaries and adjustment logic require explicit implementation. | Can produce the reports with appropriate indexes and summaries; the historical accounting logic still needs careful implementation. | Can query the data, but heavy reports competing with a centralized multi-user transactional workload make it less attractive here. | Strong SQL and reporting options suit the reports, though any additional reporting components and their costs must be evaluated. |
| **Deployment, hosting and cost** | PawCare prefers one administrator, one Linux server, open-source software, no unnecessary cloud dependency, encrypted backups and tested recovery. | Runs on Linux without license fees or cloud dependency and supports WAL-based point-in-time recovery. | Runs on Linux without a required cloud service; backup and point-in-time recovery must be configured and tested for the chosen variant. | Simple to deploy, but a shared application service and coordinated backup of the database and attachments would still be necessary. | Runs on Linux, but edition, licensing and operational tooling must be checked against PawCare’s cost and recovery needs. |
| **Maintainability and team skills** | One administrator must operate the system, migrate six branches and maintain complex rules. Actual team DBMS and application skills are not stated. | Matches PawCare’s preference and many explicitly PostgreSQL-oriented requirements, but policies, procedures, backups and monitoring still require specialist care. | Familiarity could favor it if the team already has relevant skills, but several specified controls would need alternative implementations. | Low administration overhead does not offset the additional service-level concurrency and authorization logic this system would need. | Existing SQL Server expertise could improve maintainability, but no such skill or Microsoft-centered environment is stated. |

## Why the Other Options Were Rejected

### MySQL/MariaDB

- Concurrent overlap prevention for veterinarians and pets would require a custom, concurrency-safe reservation design rather than PostgreSQL’s exclusion constraints.
- The stated branch and treatment-relationship isolation would rely more on controlled application access and views than on native row-level security.

### SQLite

- Its single-writer model is a poor fit for estimated concurrent booking, stock and payment activity across six to twelve branches.
- Database-level roles and row-level security are absent, so a trusted application service would have to enforce the requested isolation.

### SQL Server

- It can meet many requirements, but scheduling overlap prevention needs custom concurrency-safe enforcement.
- Its edition and licensing choices need evaluation against the preference for an open-source Linux deployment; no existing SQL Server skills or Microsoft-centered environment are stated.

## Caveats and Mitigations

- A single server is a failure and maintenance bottleneck. Define the uptime target and recovery time and point objectives, then test restoration from encrypted off-server backups and WAL archives; add redundancy if those objectives require it.
- Row-level security is not sufficient by itself: use non-owner, non-bypass application roles, securely propagate user identity, restrict privileged functions and test every branch and temporary clinical-access path.
- Complex procedures, locks and audit policies need ongoing expertise. Document them, automate monitoring and recovery tests, and load-test against measured peak concurrency and report latency.
- Back up and restore external attachments consistently with database metadata; PostgreSQL recovery alone does not restore files.
- The notification provider’s idempotency and status-query capabilities are unknown. Preserve uncertain outcomes and route them to review when safe automatic retry is not possible.
- Migration quality, local time zones, tax and loyalty configuration, audit retention and the administrator role for network reports remain unresolved and must be settled before acceptance.

## Implications for the Design

- Use half-open timestamp ranges and exclusion constraints for effective veterinarian and pet reservations across branches, with predicates for scheduled, confirmed and completed appointments. Reassignment must update the effective resource atomically.
- Use transactional procedures with consistent lock ordering for stock, invoice, payment and credit operations; enforce positive amounts, unique idempotency keys and relevant partial unique indexes.
- Use deferred validation or a controlled transaction to enforce completion with exactly one medical record, and append-only amendments for finalized records.
- Store actual event timestamps as TIMESTAMPTZ and branch calendars with IANA time-zone identifiers; define and test handling of ambiguous or nonexistent local times.
- Use NUMERIC with the specified monetary, quantity and price scales; persist issued-line prices, tax, discount allocations and rounding results.
- Model effective-dated assignments, ownership, schedules, financial adjustments and stock movements as history; use staging and flagged legacy structures for incomplete imports without weakening new-record rules.
- Implement scoped roles, row-level policies, controlled views and protected audit paths; log rejected access outside the failed transaction.
- Index branch, date, veterinarian, pet, batch and invoice access paths; validate report performance before introducing summaries or partitioning.
