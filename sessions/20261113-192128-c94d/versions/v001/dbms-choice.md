# DBMS Selection - Small Library Management System

## Selected DBMS: SQLite

SQLite is the most suitable choice because the system is explicitly SQLite-preferred, will be operated by one librarian on one primary computer, has very small expected volume, and does not require concurrent shared-file editing. It provides the required transactional integrity, constraints, triggers, and reporting capability without the operational overhead of a server DBMS.

## Requirements That Drove the Decision

- SQLite is the preferred database platform.
- The database will initially be accessed and edited only by the single librarian on one primary computer.
- Simultaneous multi-user access and concurrent editing of a shared database file from multiple devices are not required.
- Initial volume is fewer than 500 records across the database, with approximately 100 to 150 new Borrowing Records per year.
- Loan, return, lost-copy, and damaged-return processing must be atomic database transactions with rollback on failure.
- The system needs relational integrity for Books, Physical Copies, Members, Borrowing Records, authors, categories, damage information, and append-only audit records.
- Security is based on the Windows account and file-system permissions rather than separate application logins or multiple database roles.
- Reporting consists of searchable lists, operational reports, sorting, filtering, and CSV/Excel export; complex analytics are not required.

## Justification

SQLite fits the stated deployment model directly: a local database file used by one authorized librarian on one Windows computer. The expected data volume is extremely small and projected annual growth remains modest, while SQLite can comfortably support substantially more data than stated without a schema redesign. Its ACID transactions, foreign keys, CHECK constraints, unique indexes, partial unique indexes, views, and triggers can support the required loan lifecycle, copy availability rules, active-loan limit, derived overdue status, history preservation, and audit capture.

## Comparison Table

| Criterion | Relevance for this system | PostgreSQL | MySQL/MariaDB | SQLite (selected) | SQL Server |
|---|---|---|---|---|---|
| **Data volume and growth** | The initial database is expected to contain fewer than 500 total records, with modest annual additions of about 20 titles, 30 copies, 10 to 20 members, and 100 to 150 borrowing records. Historical loans are retained, but no high-volume workload is stated. | Technically excellent for current and future volume, but its server administration is disproportionate to the stated very small local deployment. | Easily handles the stated volume and future growth, but introduces unnecessary server deployment and administration for this single-computer system. | Excellent fit: the stated volume and reasonable future growth are far below SQLite capacity, and a single local database file is appropriate. | Easily handles the volume, but a server-oriented installation is more operationally heavy than required for fewer than 500 initial records. |
| **Concurrency and multi-user access** | Only one librarian on one primary computer will edit the database. Concurrent editing from multiple devices, shared database-file access, and automated imports are explicitly not required. | Strong multi-user concurrency, but that capability is not needed for the initial single-librarian model. | Supports concurrent users well, but this does not provide material benefit for one local editor. | Strong fit for a single-user local application. Its single-writer model is not a practical limitation under the stated no-concurrent-editing requirement. | Strong concurrent access capabilities, but they are unnecessary for the stated deployment. |
| **Transactions and data integrity** | Loan, return, lost-copy, damaged-return, and voiding operations must be atomic, with rollback on failure. The system also requires uniqueness, date validation, active-loan restrictions, preserved history, and derived availability. | Excellent support for ACID transactions, foreign keys, constraints, triggers, views, and complex integrity enforcement. | Adequate with InnoDB transactions, constraints, indexes, and triggers, although implementation details should be carefully controlled. | Strong fit: supports ACID transactions, foreign keys, CHECK constraints, unique and partial unique indexes, views, and triggers needed for this small system. | Excellent transactional and integrity support, though its additional platform complexity is not justified by the stated scale. |
| **Security, roles and privacy** | There is one authorized Librarian. Access must be protected through the Windows account and file-system permissions, while the database file and backups contain member personal information. Multiple application-level roles and database logins are not required initially. | Provides robust database authentication and roles, but these exceed the current one-user, Windows-permission-based security model. | Provides user accounts and privileges, but requires server credential administration that is not required initially. | Fits the specified Windows-account and file-system-permission model. However, it has no native per-user database roles or built-in encryption, so OS-level protection and encrypted-device or backup controls are essential. | Can integrate strongly with Windows authentication and roles, but its role model is more than the initial system requires. |
| **Reporting and query needs** | Required reporting is operational: overdue loans, current loans, available copies, member history, and borrowing activity summaries and details. Reports need sorting, filtering, date-range selection, CSV/Excel export, and privacy-controlled inclusion of member contact details. Complex charts and analytics are explicitly unnecessary. | Excellent SQL reporting capability, including advanced analytical features, but those advanced capabilities are not required. | Adequate for all specified operational reports, aggregates, views, filtering, and export through the application. | Fully adequate for the required joins, aggregates, date calculations, views, sorting, and filtering. CSV/Excel export is an application responsibility rather than a DBMS differentiator. | Excellent reporting ecosystem, but its enterprise reporting features are unnecessary for simple tables and searchable lists. |
| **Deployment, hosting and cost** | The application is local to one primary Windows computer, backups may be copied elsewhere, and a shared database file must not be concurrently edited from multiple devices unless the system is upgraded. SQLite is expressly preferred. | Requires a separately installed and maintained database server, increasing deployment and backup complexity beyond the stated need. | Requires a database server service and associated administration, which is unnecessary for a single local user. | Best fit: embedded, file-based deployment has minimal installation, operating cost, and administration, matching the explicit SQLite preference. | Can run locally, including Express editions, but requires more installation, service management, and operational setup than SQLite. |
| **Maintainability and team skills** | No existing team skills or operational DBA capability are stated. The system must remain maintainable as it grows reasonably, but it is a small single-librarian application with no stated requirement for server administration. | Maintainable with appropriate PostgreSQL expertise, but requires server patching, user management, backup operations, and monitoring not justified by the known scope. | Maintainable for teams familiar with common web-stack databases, but no such team or hosting environment is stated and server administration would still be required. | Best fit for the known scope because the database is a portable local file with no server process. Maintainability depends on disciplined application migrations, tested backups, and documented trigger logic. | Maintainable in a Microsoft-centred environment, but no SQL Server expertise, Microsoft infrastructure requirement, or server-management need is stated. |

## Why the Other Options Were Rejected

### PostgreSQL

- Its client-server deployment and administration are unnecessary for one librarian editing a local database on one computer.
- Its multi-user concurrency and advanced server capabilities do not address a stated initial requirement because simultaneous editing and remote access are explicitly not required.
- It does not improve the required operational reports or transactional rules enough to justify greater deployment and maintenance overhead over SQLite.

### MySQL/MariaDB

- It requires running and maintaining a database server despite the requirement for a small local, single-user database.
- The stated SQLite platform preference and no-concurrent-access model align more directly with SQLite's file-based deployment.
- Its web-hosting and multi-client strengths are not required because no hosted, web-stack, remote-access, or multi-user requirement is given.

### SQL Server

- Although Windows authentication could fit the environment, the requirements specify Windows file-system protection for a local database file rather than a database-server authentication model.
- SQL Server installation, service operation, patching, and administration are disproportionate to fewer than 500 initial records and one local editor.
- Enterprise concurrency, role management, and reporting integration are not needed for the stated simple operational reporting workload.

## Caveats and Mitigations

- SQLite permits only one writer at a time. This is suitable for the current single-librarian design, but the system should not place the database file on a shared drive for concurrent editing. If multiple users or remote access is introduced, migrate to a client-server DBMS such as PostgreSQL or SQL Server.
- SQLite has no native database user accounts, row-level security, or bundled encryption. Restrict the database, WAL/journal files, and backups with Windows NTFS permissions; protect the device and backup media with full-disk or backup encryption; and ensure only the Librarian's Windows account can access them.
- Append-only auditing can be enforced through the application and database triggers, but anyone with direct write access to the SQLite file could potentially alter audit records. Mitigate this by limiting file access, using a trusted application account and deployment process, retaining protected backups, and optionally periodically exporting or signing audit snapshots.
- Foreign-key enforcement must be explicitly enabled for every SQLite connection using PRAGMA foreign_keys = ON. Application startup should verify this setting and fail safely if it cannot be enabled.
- The unresolved anonymization rules could affect the unique email design. The final decision is still SQLite, but the schema must settle whether anonymized email becomes NULL, a generated non-identifying value, or remains reserved before implementation.

## Implications for the Design

- Use normalized tables for Book, PhysicalCopy, Member, BorrowingRecord, Author, BookAuthor, Category, BookCategory, DamageIncident or CopyConditionEvent, AuditEntry, and configurable policy settings such as loan period, active-loan limit, and anonymization retention period.
- Use INTEGER primary keys or stable text identifiers as appropriate, with a unique ISBN on Book, a unique barcode or copy ID on PhysicalCopy, and a unique Member ID. Model multiple authors and categories through junction tables rather than comma-separated columns.
- Enable foreign keys for every connection and use foreign-key relationships that preserve historical borrowing records. Do not cascade-delete Members, Physical Copies, or Borrowing Records.
- Use CHECK constraints for enumerated values such as copy condition and borrowing status, plus date rules where expressible: borrowing date cannot be future-dated, due date cannot precede borrowing date, returned loans require a valid return date, and active or lost loans require a NULL return date.
- Use a partial unique index on BorrowingRecord(physical_copy_id) WHERE status = 'active' to guarantee that one Physical Copy cannot have more than one active loan.
- Derive availability through a view or query from PhysicalCopy.condition = 'good' and absence of an active Borrowing Record; do not persist a separately editable availability flag.
- Derive overdue status in a view or report from active status and date('now') > due_date; do not store or manually update an overdue status.
- Implement loan, return, lost, damaged-return, recovery, and void operations as explicit BEGIN IMMEDIATE transactions in the application, with validation before commit and rollback on every failure.
- Use triggers and/or controlled application procedures to enforce rules that span rows, including active-loan limits, inactive-member borrowing prohibition, loan eligibility, mandatory damage notes, audit capture, and protection of append-only audit rows from application-level update or delete actions.
- Store audit entries as immutable logical history with affected entity and record ID, operation type, changed fields, prior and new values where applicable, timestamp, correction or sensitive-action reason, Windows username, and Librarian role.
- Use views for current loans, overdue loans, available copies, member borrowing history, voided transactions, and borrowing activity. Keep voided records excluded from availability, active-loan counts, overdue reporting, and normal activity totals.
- Index common report and validation paths, including Book ISBN and title, PhysicalCopy barcode and book ID, BorrowingRecord member ID, physical copy ID, status, borrowing date, due date, return date, and Member email with a uniqueness strategy consistent with the unresolved anonymization policy.
- Store dates in a consistent ISO-8601 representation such as TEXT in YYYY-MM-DD format, or use a consistently documented integer timestamp representation where timestamps are required. Apply one representation consistently for reliable SQLite comparisons and report filtering.
- Implement CSV and Excel export in the application layer, ensuring that exports containing member names, email addresses, or other personal data are available only in the Librarian-controlled application context.

## Unresolved Requirements That Could Affect This Choice

The decision above was made despite these open points (see requirements.md):

- When an inactive member is anonymized, must name, email, and phone be set to NULL, replaced by a non-identifying generated value, or replaced by a shared label such as "Anonymized Member"? In particular, may the former email address be reused by a newly registered member after anonymization, while preserving the requirement that non-anonymized member emails are unique?
