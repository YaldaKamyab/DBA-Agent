# Changelog

Accepted revisions of the design, newest last. Every entry lists what changed (computed by comparing `design.json` before and after), why, and which files were regenerated.

## Revision 1 - 2026-11-13T20:43:42+00:00

**Request:** Add one requirement: Book catalog search must support filtering by title, ISBN, authors, and categories. Search results must also show the number of currently available physical copies. Preserve all existing requirements, entities, relationships, constraints, and unresolved questions.

**Change types:** add_business_rule

**What changed:** Added a catalog-search requirement covering title, ISBN, author, and category filters, with currently available physical-copy counts in results.

**Why:** The requested search capability can be supported by the existing Book, Author, Category, Physical Copy, and active-loan structures. Existing primary keys, junction tables, lookup indexes, copy-condition index, and active-loan partial unique index support the required filtering and availability calculation, so no entities, attributes, relationships, or physical constraints need to change.

**Affected elements**

- Entities: none
- Relationships: none
- Tables: none
- Constraints and indexes: none
- Business rules: added: `catalog_search_and_available_copy_count`

**Files regenerated:** `design.json`, `conceptual-model.md`, `logical-schema.md`, `normalization.md`, `assumptions.md`, `changelog.md`

**Assumptions introduced:** Available-copy counts are calculated at query time as copies whose condition is 'good' and which have no active Borrowing Record; the count is not stored.; Author and category filtering matches associated Author and Category records through the existing many-to-many junction tables.; A Book appears once in search results even when it has multiple matching authors or categories; the available-copy count is aggregated per ISBN.; A7: Catalog search calculates an available-copy count per Book ISBN at query time by counting Physical Copies in good condition that have no Borrowing Record with status active.

**Warnings:** Availability counts are dynamic and must be calculated using the current physical-copy condition and active-loan status at query execution time.

**Checks:** design validated; documents consistent with design.json: yes; normalization re-run (0 warning(s) in total).
