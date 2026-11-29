# Requirements - Small Library Management System

> **WARNING - INCOMPLETE REQUIREMENTS:** the interview hit its round limit (4) with open questions. Later design stages must treat the items under 'Unresolved Requirements' as unknown.

## Summary

The system is a SQLite-based small library management database for a single librarian to manage catalog books, physical copies, members, borrowing, returns, and related history. It must support a catalog with multiple physical copies per ISBN, multiple authors and categories per book, and one borrowing record for each loaned physical copy. The system requires derived availability and overdue status, atomic loan, return, lost-copy, and damaged-return processing, append-only auditing, privacy-controlled member data, and simple operational reports. Initial volume is expected to remain below 500 total records, while the design must support reasonable future growth without redesign.

## Entities and their attributes

- The system must manage Book catalog entries, Physical Copy records, Member records, Borrowing Records, author records, category records, audit-trail entries, and records or information required for damage incidents and copy recovery.
- A Book catalog entry must store ISBN, title, author or authors, publisher, publication year, edition, language, and an optional description.
- Author, title, ISBN, and category information must be recorded for a Book whenever available.
- Publisher, publication year, language, and description may be absent when the information is unavailable.
- ISBN identifies a specific Book edition, and different editions of the same title may have different ISBNs.
- A Physical Copy must have its own unique copy ID or barcode and must store its condition and shelf location.
- Physical Copy condition values are good, damaged, under_repair, lost, and withdrawn.
- A Member must have a unique automatically generated member ID, a name, and an email address when available.
- A Member phone number is optional, and a home address is not required unless a future specific requirement arises.
- A Member account must support an inactive state when the member leaves the library.
- A Borrowing Record must store a borrowing date, due date, return date, and status.
- Borrowing Record status values are active, returned, lost, and voided.
- A voided Borrowing Record must retain its member ID, physical copy ID, original borrowing date, original due date, any recorded return date, and complete audit history.
- A required damage note for a copy marked damaged or under_repair must include a description of the damage, discovery date, and librarian identity.
- When a lost copy is found, the system must record its recovery date and condition after librarian inspection.
- An audit entry must include the affected record ID, operation type, changed fields, previous and new values where applicable, timestamp, and a reason for corrections or sensitive actions.
- An audit entry must record the current Windows account username as the actor identity and identify the actor role as Librarian.

## Relationships and cardinalities

- One Book catalog entry may have multiple Physical Copies, and each Physical Copy represents one Book edition identified by its ISBN.
- A Book may have multiple authors, and an author may be associated with multiple Books through separate related records rather than comma-separated text.
- A Book may have multiple categories, and a category may be associated with multiple Books through separate related records rather than comma-separated text.
- Each Borrowing Record must link to exactly one Member and exactly one Physical Copy.
- A Member may have multiple Borrowing Records over time.
- A Physical Copy may appear in multiple historical Borrowing Records but must not have more than one active Borrowing Record at the same time.
- Each Physical Copy borrowed by a Member must have a separate Borrowing Record, even when multiple copies are borrowed at the same time.
- A separate borrowing transaction grouping entity is not required.
- Historical Borrowing Records must retain a non-changing Member ID reference after member anonymization.
- Historical Borrowing Records must be preserved when a Physical Copy is withdrawn.

## Data volume and growth

- The expected initial volume is fewer than 500 records across the entire database, including Books, Physical Copies, Members, and Borrowing Records.
- The fewer-than-500-record estimate is a planning estimate rather than a strict technical limit.
- The database must support reasonable future growth beyond 500 records without requiring redesign.
- The library expects approximately 20 new Book titles per year.
- The library expects approximately 30 new Physical Copies per year.
- The library expects approximately 10 to 20 new Members per year.
- The library expects approximately 100 to 150 new Borrowing Records per year.
- Annual growth figures are planning estimates rather than strict limits.
- Historical Borrowing Records must be retained for reporting and auditing without automatic deletion.
- Borrowing-history retention must be configurable according to library policy, and older records may be eligible for archiving or anonymization when necessary.

## Read/write patterns and reporting needs

- The librarian must be able to search for Books and determine which Physical Copies are available, currently borrowed, or overdue.
- The system must provide quick access to Borrowing Records, including due dates and return dates.
- The librarian must be able to view an individual Member's current and historical Borrowing Records.
- The system must provide an overdue-loans report containing book title, copy ID, member name, email, due date, and calculated days overdue.
- The system must provide a current-loans report containing book title, copy ID, member name, borrowing date, and due date.
- The system must provide an available-copies report containing book title, ISBN, category, copy ID, and shelf location.
- The system must provide an individual Member borrowing-history report containing book titles, borrowing dates, due dates, return dates, and statuses.
- The borrowing-activity report must provide both summary statistics and a detailed row-level Borrowing Record list.
- Borrowing-activity summary statistics must include the total number of loans created, returned, marked lost, and voided during the selected period.
- The detailed borrowing-activity list must include Borrowing Record ID, book title, Physical Copy ID, Member ID, Member name where available, borrowing date, due date, return date, and current status.
- The librarian must be able to select a date range and choose whether borrowing-activity filtering uses borrowing date, return or status-change date, or both.
- The default borrowing-activity filter basis must be borrowing date.
- Voided transactions must be shown separately and excluded from normal borrowing-activity totals.
- Reports must support sorting and filtering and must support CSV and Excel export.
- Simple tables and searchable lists are sufficient, and complex charts or complex analytics are not required.
- Optional contact details must appear only when available.
- Reports containing personal Member information, including contact details when explicitly needed, must be accessible only to the librarian.

## Transactions, consistency and concurrency

- Recording a loan must be handled as a single atomic database transaction.
- For a loan, the Borrowing Record must be created successfully before the Physical Copy is considered unavailable.
- Processing a return must be handled as a single atomic database transaction.
- For a return, the Borrowing Record must be updated successfully before the Physical Copy becomes available again.
- If any part of a loan or return operation fails, the entire transaction must be rolled back.
- When a Borrowing Record is marked lost, changing the Borrowing Record status to lost and changing the associated Physical Copy condition to lost must occur in the same atomic database transaction.
- When a damaged copy is returned, changing the Borrowing Record status to returned and changing the Physical Copy condition to damaged or under_repair must occur in the same atomic database transaction.
- The database will initially be accessed and edited only by the single librarian on one primary computer.
- Simultaneous multi-user access and concurrent editing of a shared database file from multiple devices are not required.
- No automated external import process is currently expected.
- Backups may be copied to another device, but concurrent editing of the same database from multiple devices must not be supported unless the system is upgraded in the future.

## Security, user roles and privacy

- The initial system has one authorized user, the Librarian.
- Access to the database must be protected by the Windows user account and appropriate file-system permissions.
- A separate application-level login and multiple application-level user roles are not required for the initial version.
- The database file and its backups must be protected against unauthorized access because they contain Member personal information.
- Only the Librarian may view or export Member names and email addresses.
- Member contact information must not be exposed in reports intended for unauthorized users.
- If the system is expanded for multiple users or remote access, proper authentication and role-based permissions must be introduced.
- Only the Librarian may correct Borrowing Records.
- Only the Librarian may perform or approve Member anonymization.
- Inactive Member personal information should be anonymized by default two years after account closure when there are no active loans, outstanding obligations, or legitimate legal or auditing requirements to retain identifiable information.
- The Member anonymization retention period must be configurable by the Librarian according to applicable library policy.
- Member name, email address, and phone number must be anonymized or deleted when no longer necessary under the applicable retention policy.
- The Member's unique ID must remain as a permanent non-identifying reference after anonymization.
- Anonymization must be recorded in the append-only audit trail with the Member ID, timestamp, Librarian identity, and reason.
- Audit entries must be append-only and must not be permanently editable or deletable through the application.

## Business rules and constraints

- SQLite is the preferred database platform.
- ISBN must be unique for each Book title and edition in the Book catalog.
- Multiple Physical Copies with the same ISBN must be allowed, and each must have its own unique copy ID or barcode.
- Each Member must have a unique Member ID.
- Member email addresses must be unique to prevent duplicate Member registrations when an email address is present.
- A Member email address may be NULL when the Member does not have an email address.
- The system must validate ISBN, Physical Copy identity, Member ID, and applicable Member email uniqueness constraints when new Books, Physical Copies, or Members are added.
- Availability must be derived from Physical Copy condition and active Borrowing Records rather than stored redundantly.
- A Physical Copy in good condition may be available for borrowing only when it has no active Borrowing Record.
- Physical Copies in damaged, under_repair, lost, or withdrawn condition must be unavailable for new loans.
- A repaired copy must be inspected by the Librarian and changed to good condition before it becomes available again.
- A lost Physical Copy may be restored only after it is found, inspected, and confirmed usable.
- A recovered lost Physical Copy confirmed to be good may be restored to good condition and become available for new loans only when it has no active Borrowing Record.
- A recovered lost Physical Copy found to be damaged must be changed to damaged or under_repair condition and remain unavailable.
- A withdrawn Physical Copy is permanently removed from the collection and must never be available for borrowing.
- The Librarian may create an active Borrowing Record only for an available Physical Copy.
- The Librarian may mark an active loan as returned when the book is returned.
- The Librarian may mark a loan and its associated Physical Copy as lost when necessary.
- A returned damaged copy must remain unavailable until the Librarian inspects and restores its condition to good.
- A Physical Copy may be reported as damaged while it is on an active loan, but its condition must be formally updated when damage is confirmed by the Librarian, normally upon return or inspection.
- The system must allow the Librarian to record a damage incident discovered while a book is borrowed without incorrectly marking the Physical Copy as available.
- A damage note is required whenever a Physical Copy is marked damaged or under_repair.
- All Physical Copy condition changes and damage notes must be preserved in the audit history.
- The standard loan period is 14 calendar days from the borrowing date.
- The system must automatically calculate and store the due date when a Borrowing Record is created.
- The loan period must be configurable by the Librarian for future policy changes.
- The Librarian may adjust a due date when an exceptional extension is approved.
- A Borrowing Record is overdue when the current date is later than its due date and the book has not been returned.
- Overdue status must be derived automatically and must not be manually assigned.
- A Member may have multiple active Borrowing Records simultaneously.
- A Member may borrow a maximum of three Physical Copies at a time.
- Each Physical Copy counts as one active loan toward the Member borrowing limit.
- The maximum active-loan limit must be configurable by the Librarian.
- The system must prevent a Member from borrowing another Physical Copy when the active-loan limit has been reached.
- Returned and lost Borrowing Records must not count toward the active-loan limit.
- Borrowing dates must not be in the future.
- A due date must be later than or equal to its borrowing date.
- A return date must not be earlier than its borrowing date.
- Active and lost Borrowing Records must have a NULL return date.
- A returned Borrowing Record must have a non-NULL return date that is on or after its borrowing date.
- The system must validate Borrowing Record date rules whenever a Borrowing Record is created or updated.
- A voided Borrowing Record represents a transaction created entirely by mistake and must be distinct from a returned or lost loan.
- A Borrowing Record must never be permanently deleted, including records representing returned, lost, or voided transactions.
- The Librarian must provide a reason when voiding a Borrowing Record.
- The system must record the voiding timestamp and Librarian identity for a voided Borrowing Record.
- Voided Borrowing Records must be excluded from active Borrowing Records, current-loan lists, overdue reports, Physical Copy availability calculations, Member active-loan limits, and normal borrowing-activity statistics.
- Voided Borrowing Records must remain accessible through historical records and a separate audit or voided-transactions report.
- Voiding must release the associated Physical Copy for borrowing when the copy is otherwise in good condition and has no other active Borrowing Record.
- A genuine Borrowing Record must not be voided merely to correct an error and must instead be corrected while preserving its original audit history.
- Incorrect Borrowing Records may be corrected, but the audit trail must preserve changed fields, previous values, new values, correction timestamp, Librarian identity, and reason for correction.
- The system must distinguish legitimate status changes from corrections to incorrectly recorded information.
- Normal borrowing, return, and lost-book status changes must preserve transaction history.
- If a Member returns a previously lost book, the associated Borrowing Record may be changed to returned with the actual return date while preserving the prior lost status and history in the audit trail.
- Finding a lost Physical Copy independently must not automatically change its original lost Borrowing Record to returned.
- When a Member leaves, the Member account must be marked inactive rather than deleted.
- Inactive Members must not be allowed to borrow additional books.
- Historical Borrowing Records must remain intact for reporting, auditing, and record-keeping when a Member account is closed or anonymized.
- Anonymization must not delete historical Borrowing Records, break historical relationships, compromise database integrity, or prevent statistical reporting.
- The audit trail must record creation and editing of Books, Physical Copies, and Members; borrowing and return transactions; loan status changes; Physical Copy condition changes; Member deactivation; Member anonymization; and transaction corrections or voiding.

## Open Issues

- The exact anonymized replacement values for an inactive Member's name, email address, and phone number are unspecified, including whether these values must be NULL, generated non-identifying values, or shared labels.
- It is unresolved whether a former Member email address may be reused by a newly registered Member after the former Member has been anonymized while preserving uniqueness for non-anonymized Member email addresses.
- It is unresolved how anonymized Members should be displayed in historical reports beyond retaining their immutable Member IDs.

## Unresolved Requirements

- Open gap identified at the round limit (Security, user roles and privacy): When an inactive member is anonymized, must name, email, and phone be set to NULL, replaced by a non-identifying generated value, or replaced by a shared label such as "Anonymized Member"? In particular, may the former email address be reused by a newly registered member after anonymization, while preserving the requirement that non-anonymized member emails are unique?

## Interview Outcome

- Rounds conducted: 4
- Decision to stop: The catalog, copy, member, loan, audit, reporting, volume, atomic-operation, and single-librarian access requirements are sufficiently detailed to establish the main tables, relationships, constraints, and indexes. However, the anonymization requirement does not specify the exact treatment of unique member email addresses and names after anonymization, which affects enforceable uniqueness constraints, re-registration behavior, and privacy-safe historical display. Because privacy and member-identity rules must be precise before finalizing the Member design, this remains an unresolved design requirement. [Round limit (4) reached; interview closed with unresolved requirements.]

## Interview Transcript

### Round 1 (initial)

1. **[Entities and their attributes]** Can the library hold multiple physical copies of the same ISBN? If so, what information must be tracked for each individual copy, such as a copy number, condition, shelf location, or availability?
   - Answer: Yes. The library may hold multiple physical copies of the same ISBN. Each physical copy should have its own unique copy ID or barcode. The system should track its condition and shelf location. Availability should preferably be determined from its current borrowing status rather than maintained as duplicate information.
2. **[Entities and their attributes]** Besides name and email address, what identifying or contact details should be stored for each member, such as a member ID, phone number, or address?
   - Answer: Each member must have a unique member ID, preferably generated automatically. The system should store the member's name and email address. Phone number can be optional. A home address is not necessary for this small library unless a specific requirement arises.
3. **[Relationships and cardinalities]** Should every borrowing record link to exactly one member and exactly one book or physical copy?
   - Answer: Yes. Each borrowing record must be linked to exactly one member and exactly one physical book copy. A member may have multiple borrowing records over time, and each physical copy may appear in multiple historical borrowing records, but it cannot have more than one active borrowing record at the same time.
4. **[Relationships and cardinalities]** When a member borrows several books at once, should they be recorded as separate borrowing records or as one borrowing transaction containing multiple items?
   - Answer: Each physical book copy should have a separate borrowing record, even when a member borrows multiple books at the same time. Each record should independently track its borrowing date, due date, return date, and status. A separate transaction grouping is not necessary for this small library.
5. **[Data volume and growth]** When you say fewer than 500 records, does that mean fewer than 500 books or copies, members, borrowing records, or total records across the whole system?
   - Answer: The expected initial data volume is fewer than 500 records across the entire database, including books, physical copies, members, and borrowing records. This is an estimate rather than a strict technical limit. The database should support reasonable future growth beyond this number without requiring redesign.
6. **[Data volume and growth]** Approximately how many new books, members, and borrowing records do you expect to add in a typical year, and should old borrowing history be kept indefinitely?
   - Answer: The library expects approximately 20 new book titles, 30 physical copies, 10–20 new members, and 100–150 borrowing records per year. These are planning estimates, not strict limits. Historical borrowing records should be retained for reporting and auditing purposes, without automatic deletion. The retention period should be configurable according to library policy, with older records eligible for archiving or anonymization if necessary.
7. **[Read/write patterns and reporting needs]** Which information will the librarian need to view most often—for example, currently borrowed items, overdue items, a member's borrowing history, or all available books?
   - Answer: The librarian most frequently needs to search for books and check which physical copies are available, currently borrowed, or overdue. The system should provide quick access to borrowing records, including due dates and return dates. The librarian should also be able to view an individual member's current and historical borrowing records. Simple reports showing overdue books, currently borrowed books, and overall borrowing activity are useful. Complex analytics are not necessary.
8. **[Read/write patterns and reporting needs]** Do you need any regular reports or lists, such as overdue books with member contact details, books currently on loan, or borrowing activity by date range?
   - Answer: (skipped)
9. **[Transactions, consistency and concurrency]** When recording a loan or return, should the change be saved as one complete action so that a book cannot be left marked available while its borrowing record is active, or vice versa?
   - Answer: Yes. Recording a loan or processing a return must be handled as a single atomic database transaction. For a loan, the borrowing record must be created successfully before the physical copy is considered unavailable. For a return, the borrowing record must be updated successfully before the copy becomes available again. If any part of the operation fails, the entire transaction should be rolled back. Availability should preferably be derived from active borrowing records rather than stored redundantly.
10. **[Transactions, consistency and concurrency]** Will the database ever be opened or edited by anyone other than the single librarian, such as through a shared file, a second device, or an import process?
   - Answer: Initially, the database will be accessed and edited only by the single librarian, using one primary computer. Simultaneous access by multiple users or editing through a shared database file on multiple devices is not required. No automated external import process is currently expected. Backups may be copied to another device, but concurrent editing of the same database from multiple devices should not be supported unless the system is upgraded in the future.
11. **[Security, user roles and privacy]** Will the librarian need to sign in with a password, or will access to the database be controlled only by access to the computer or database file?
   - Answer: Initially, the system will have only one authorized user: the librarian. Access should be protected by the Windows user account and appropriate file-system permissions. A separate application-level login with multiple user roles is not necessary for the initial version. However, the database file and its backups must be protected against unauthorized access because they contain members' personal information. If the system is later expanded to support multiple users or remote access, proper authentication and role-based permissions should be introduced.
12. **[Security, user roles and privacy]** Are there any restrictions on who may see or export member names and email addresses, and should deleted members' contact details be retained in borrowing history?
   - Answer: Only the librarian should be authorized to view and export member names and email addresses. Member contact information must not be exposed in reports intended for unauthorized users. When a member leaves the library, historical borrowing records should be retained for legitimate record-keeping purposes, but personal contact details should be deleted or anonymized when they are no longer necessary, according to the library's retention policy. Historical borrowing transactions should not be deleted merely because a member's account is closed.
13. **[Business rules and constraints]** Which borrowing statuses should be allowed, such as active, returned, overdue, lost, or damaged, and which status changes should the librarian be allowed to make?
   - Answer: The borrowing record should support these states: active, returned, and lost. Overdue should be calculated automatically when an active borrowing record passes its due date without being returned, rather than manually assigned. Damaged should describe the physical book copy's condition, not the borrowing record's status. The librarian may create an active borrowing record only for an available copy, mark an active loan as returned when the book is returned, mark a loan and its associated copy as lost when necessary, and correct incorrectly recorded transactions. If a returned copy is damaged, it must remain unavailable until repaired. The librarian may then restore its availability. A physical copy must never have more than one active borrowing record at a time.
14. **[Business rules and constraints]** What is the normal loan period, and should the system automatically identify overdue loans based on the due date?
   - Answer: The standard loan period should be 14 calendar days from the borrowing date. The system should automatically calculate and store the due date when a borrowing record is created. The loan period should be configurable by the librarian for future policy changes. A borrowing record should automatically be considered overdue when the current date is later than its due date and it has not been returned. Overdue status should be derived automatically rather than manually assigned. The librarian should be able to adjust the due date when an exceptional extension is approved.
15. **[Business rules and constraints]** Can a member have more than one active loan at a time, and is there a maximum number of books they may borrow?
   - Answer: A member may have multiple active borrowing records simultaneously, but may borrow a maximum of 3 physical book copies at a time. Each physical copy counts as one active loan. The maximum borrowing limit should be configurable by the librarian so that the library can change its policy without redesigning the database. The system must prevent a member from borrowing another copy when the maximum limit has been reached. Returned and lost books should not count toward the active borrowing limit.
16. **[Business rules and constraints]** Should ISBN values be unique for book titles, and should each member email address be unique, or can duplicates be entered in either case?
   - Answer: ISBN must be unique for each book title and edition in the Book catalog, but multiple physical copies of the same ISBN must be allowed and identified by their own unique copy IDs or barcodes. Different editions of the same title may have different ISBNs. Each member must have a unique member ID, and email addresses should also be unique to prevent duplicate member registrations. The system should validate these constraints when new books, copies, or members are added. If a member does not have an email address, the system should allow it to be NULL.

### Round 2 (follow-up)

1. **[Read/write patterns and reporting needs]** You said simple reports are useful, but the question about regular reports was skipped. Which specific reports or lists are required, what columns must each include, and should any be filterable by date range? For example: overdue loans with member name/email/phone and days overdue; current loans with due date; available copies by title/category; and borrowing activity by date range.
   - Answer: The system should provide these reports: 1) Overdue loans, including book title, copy ID, member name, email, due date, and calculated days overdue; 2) Current loans, including book title, copy ID, member name, borrowing date, and due date; 3) Available copies, including book title, ISBN, category, copy ID, and shelf location; 4) Individual member borrowing history, including book titles, borrowing dates, due dates, return dates, and statuses; 5) Borrowing activity reports filterable by a start and end date. Reports containing personal member information must only be accessible to the librarian. Optional contact details should only appear when available. Simple tables and searchable lists are sufficient; complex charts are unnecessary.
2. **[Business rules and constraints]** Please define the allowed physical-copy condition values and their effect on availability. In particular, when a copy is marked damaged, lost, repaired, or removed from the collection, which conditions make it unavailable for new loans, and can a lost copy ever be restored?
   - Answer: The allowed physical-copy condition values should be good, damaged, under_repair, lost, and withdrawn. A copy in good condition may be available for borrowing only if it has no active borrowing record. Damaged, under_repair, lost, and withdrawn copies must be unavailable for new loans. When a damaged copy is repaired, the librarian should inspect it and change its condition back to good before it becomes available again. A lost copy may be restored if it is found, inspected, and confirmed usable; otherwise, it should remain lost or be marked withdrawn if it cannot be recovered. A withdrawn copy has been permanently removed from the collection and must not be available for borrowing. Historical borrowing records must be preserved even when a physical copy is withdrawn. Availability should be calculated from the copy's condition and active borrowing records rather than stored as redundant information.
3. **[Business rules and constraints]** When the librarian corrects an incorrectly recorded transaction, may they edit or delete any borrowing record, including returned and lost records? If a correction changes the member, copy, borrowing date, due date, return date, or status, must the original record be preserved in an audit trail?
   - Answer: Only the librarian should be authorized to correct borrowing records. Records representing actual borrowing transactions, including returned and lost books, must never be permanently deleted. Incorrect records may be corrected, but the original values must be preserved in an audit trail, including the changed fields, previous values, new values, correction timestamp, librarian identity, and reason for the correction. If a transaction was created entirely by mistake, it should be marked as void or cancelled rather than permanently deleted. Normal borrowing, returning, and lost-book status changes should also preserve their transaction history. The system should distinguish legitimate status changes from corrections to incorrectly recorded information.
4. **[Business rules and constraints]** What exact rules apply when a member leaves: should their member account be marked inactive rather than deleted, must inactive members be blocked from new loans, and what identifier (if any) should remain on historical borrowing records after their name, email, and phone are anonymized?
   - Answer: When a member leaves the library, their account should be marked inactive rather than deleted. Inactive members must not be allowed to borrow additional books. Historical borrowing records must remain intact for reporting, auditing, and record-keeping purposes. The member's unique ID should be preserved as a non-changing reference in historical transactions to maintain database integrity. Personal information, including name, email address, and phone number, should be anonymized or deleted when no longer necessary under the library's data-retention policy. Anonymization must not break historical relationships or statistical reporting.
5. **[Business rules and constraints]** What date validation rules should apply to borrowing records: may a borrowing date be in the future, must due date be on or after borrowing date, must return date be on or after borrowing date, and may a returned or lost loan have a NULL return date?
   - Answer: Borrowing dates must not be in the future. The due date must always be later than or equal to the borrowing date, and the standard due date should be 14 calendar days after borrowing, unless an extension is approved. A return date must never be earlier than the borrowing date. Active and lost borrowing records must have a NULL return date because the book has not been returned. A returned borrowing record must have a non-NULL return date that is on or after the borrowing date. The system should validate these rules whenever a borrowing record is created or updated.
6. **[Entities and their attributes]** For a Book catalog entry, beyond ISBN, title, and category, which fields are required or useful to store (for example author, publisher, publication year, edition, language, or description)? Also, may one title have multiple authors or multiple categories?
   - Answer: The Book catalog should include ISBN, title, author or authors, publisher, publication year, edition, language, and an optional description. Author, title, ISBN, and category information should be recorded whenever available. A book may have multiple authors and multiple categories. Authors and categories should be stored in separate related records rather than duplicated as comma-separated text. ISBN must identify a specific edition, while individual physical copies must retain their own unique copy IDs. Publisher, publication year, language, and description may be optional when the information is unavailable.

### Round 3 (follow-up)

1. **[Business rules and constraints]** You defined loan statuses as active, returned, and lost, but also said a wholly mistaken transaction must be marked void or cancelled. Is void/cancelled an additional borrowing-record status (and which exact value should be used), or a separate flag? For a voided record, must the member, copy, dates, and status history remain retained, and must it be excluded from availability checks, overdue lists, activity reports, and the member's active-loan limit?
   - Answer: (skipped)
2. **[Business rules and constraints]** When a loan is marked lost, must the linked physical copy automatically be changed to condition lost in the same transaction? If that copy is later found and restored to good, does the original borrowing record remain lost permanently, or may it be changed to returned with a return date?
   - Answer: (skipped)
3. **[Business rules and constraints]** Please specify when a copy's condition may be changed to damaged or under_repair: may this occur while it has an active loan, or only on/after return? If a borrower returns a damaged copy, should the return update and the condition change be one atomic operation, and is any separate damage note required?
   - Answer: (skipped)
4. **[Business rules and constraints]** For the required audit trail, should every create, update, status change, condition change, member deactivation, and anonymization event be recorded, or only corrections and loan status changes? Since there is one librarian and no application login, what value should be stored as the librarian identity in each audit entry?
   - Answer: (skipped)
5. **[Security, user roles and privacy]** What is the concrete retention/anonymization policy for inactive members: after what event or period should name, email, and phone be anonymized, who may perform it, and must the system retain a non-identifying display label or only the immutable member ID? Should anonymization itself be recorded in the audit trail?
   - Answer: (skipped)
6. **[Read/write patterns and reporting needs]** For the borrowing-activity report, which measure and columns are required: for example, number of loans created, number returned, number lost, and/or a row-level loan list? Should its selected date range filter by borrowing date, return date, both, or allow the librarian to choose?
   - Answer: (skipped)

### Round 4 (follow-up)

1. **[Business rules and constraints]** Please give a definitive rule for mistakenly created loans: should the allowed loan status list become active, returned, lost, and voided (using exactly `voided`), or should voiding be a separate flag? Confirm whether a voided record retains its member, copy, dates, and audit history but is excluded from copy availability, overdue/current-loan lists, active-loan limits, and normal borrowing-activity counts.
   - Answer: A separate borrowing-record status named exactly "voided" should be used for transactions created entirely by mistake. Voiding must be different from returning or losing a book. A voided record must never be permanently deleted and must retain its member ID, physical copy ID, original borrowing and due dates, any recorded return date, and complete audit history. The librarian must provide a reason for voiding, and the system must record the voiding timestamp and librarian identity. Voided records must be excluded from active borrowing records, current-loan lists, overdue reports, physical-copy availability calculations, member active-loan limits, and normal borrowing activity statistics. They should remain accessible through historical records and a separate audit or voided-transactions report. Voiding must release the physical copy for borrowing again if it is otherwise in good condition and has no other active borrowing record. A genuine borrowing transaction must never be voided merely to correct an error; it must be corrected while preserving its original audit history.
2. **[Business rules and constraints]** Please define the lost-copy workflow: when a loan is marked lost, must the copy condition be changed to `lost` in the same atomic transaction? If the copy is later found, should the original loan remain `lost` while the copy is restored to `good`, or should that loan be changed to `returned` with a return date?
   - Answer: When a borrowing record is marked lost, the borrowing status must change to "lost" and the physical copy condition must change to "lost" within the same atomic database transaction. If the copy is subsequently found by the librarian, the original loss event must be preserved in the audit history. The librarian must inspect the recovered copy and record its recovery date and condition. If it is confirmed to be in good condition, its physical-copy condition may be restored to "good" and it may become available for new loans, provided no active borrowing record exists. If it is damaged, its condition must be set to "damaged" or "under_repair" and it must remain unavailable. If the member actually returns a previously lost book, the borrowing record may be changed to "returned" with the actual return date, but the previous lost status and its history must remain in the audit trail. Finding a copy independently must not automatically change the original lost borrowing record to returned.
3. **[Business rules and constraints]** Please define condition-change timing: may a copy be marked `damaged` or `under_repair` while it is on an active loan, or only when returned? When a damaged copy is returned, must setting the loan to returned and changing the copy condition be one atomic transaction, and must a damage note be stored (optional or required)?
   - Answer: A physical copy may be reported as damaged while it is on an active loan, but its condition must be formally updated when the damage is confirmed by the librarian, normally upon return or inspection. If damage is discovered while the book is borrowed, the system should allow the librarian to record a damage incident without incorrectly marking the copy as available. When a damaged book is returned, updating the borrowing status to "returned" and changing the copy condition to "damaged" or "under_repair" must happen in one atomic database transaction. The copy must remain unavailable for new loans until the librarian inspects and restores its condition to "good". A damage note should be required whenever a copy is marked damaged or under_repair, including a description of the damage, discovery date, and librarian identity. The damage note and all condition changes must be preserved in the audit history.
4. **[Business rules and constraints]** Please specify the audit scope: must the audit trail record every create, edit, status change, copy-condition change, member deactivation, and anonymization, or only corrections and loan status changes? With no application login, should each audit entry record a fixed value such as `Librarian`, the Windows account name, or no actor identity?
   - Answer: The audit trail must record every significant data-changing operation, including creation and editing of books, physical copies, and members; borrowing and return transactions; loan status changes; copy-condition changes; member deactivation; anonymization; and corrections or voiding of transactions. Each audit entry must include the affected record ID, operation type, changed fields, previous and new values where applicable, timestamp, and reason for corrections or sensitive actions. Since the initial system has one librarian and no application-level login, the actor identity should be recorded using the current Windows account username, with the role identified as "Librarian". Audit entries must be append-only and must not be permanently editable or deletable through the application. This provides accountability without requiring a separate login system.
5. **[Security, user roles and privacy]** Please set a concrete inactive-member anonymization rule: after account closure, after a defined retention period, or only when the librarian decides it is no longer necessary? Confirm that only the librarian performs it, whether only immutable member ID remains or a non-identifying label is retained, and whether the anonymization event must be audited.
   - Answer: Inactive-member personal information should be anonymized 2 years after account closure by default, provided there are no active loans, outstanding obligations, or legitimate legal or auditing requirements to retain identifiable information. The retention period must be configurable by the librarian according to applicable library policy. Only the librarian is authorized to perform or approve anonymization. The member's unique ID must remain as a permanent, non-identifying reference so historical borrowing records and relationships remain intact. The member's name, email address, and phone number should be replaced with anonymized values. The anonymization operation must be recorded in the append-only audit trail, including the member ID, timestamp, librarian identity, and reason. Anonymization must not delete historical borrowing transactions or compromise database integrity.
6. **[Read/write patterns and reporting needs]** For the borrowing-activity report, state the required output: summary counts of loans created, returned, lost, and/or voided; a row-level loan list; or both. Also state whether its date range filters by borrowing date, return/status-change date, or a librarian-selected basis.
   - Answer: The borrowing-activity report should provide both summary statistics and a detailed row-level loan list. Summary statistics must include the total number of loans created, returned, marked lost, and voided during the selected period. The detailed list should include borrowing record ID, book title, physical copy ID, member ID and name where available, borrowing date, due date, return date, and current status. The librarian must be able to select a date range and choose the filtering basis: borrowing date, return or status-change date, or both. The default filtering basis should be borrowing date. Voided transactions must be shown separately and excluded from normal borrowing activity totals. The report should support sorting and filtering, with CSV and Excel export. Member contact details should only be included when explicitly needed and must remain restricted to the librarian.
