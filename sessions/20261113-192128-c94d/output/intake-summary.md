# Intake Summary - Small Library Management System

## Overview

A database is needed to manage a small library's books, members, and borrowing activity. It will record book details, member contact information, and the dates and status associated with each borrowing record. The system will be used by one librarian and is expected to contain fewer than 500 records.

## Actors and User Roles

- **Librarian** - The single user responsible for managing the library's data and borrowing records.
  - Responsibilities: Manage book information, Manage member information, Record borrowing and returns, Monitor borrowing status and due dates
- **Library Member** - A person registered with the library who may borrow books.
  - Responsibilities: Borrow books, Return borrowed books

## Potential Entities

- **Book** - A book managed by the library.
  - Candidate attributes: ISBN, title, category
- **Member** - A person registered with the library.
  - Candidate attributes: name, email address
- **Borrowing Record** - A record of a book being borrowed by a member.
  - Candidate attributes: borrowing date, due date, return date, status

## Main Processes and Operations

- **Book Management** - Maintain information about books held by the library.
  - Actors involved: Librarian
- **Member Management** - Maintain member names and email addresses.
  - Actors involved: Librarian
- **Borrowing Management** - Record when a member borrows a book, its due date, return date, and borrowing status.
  - Actors involved: Librarian, Library Member
- **Return Processing** - Update a borrowing record when a borrowed book is returned.
  - Actors involved: Librarian, Library Member

## Important Requirements

- [functional] The system must manage books, members, and borrowing records.
- [functional] Borrowing records must capture borrowing date, due date, return date, and status.
- [non-functional] SQLite is the preferred database platform.
- [data volume] The system is expected to contain fewer than 500 records.
- [business rule] The system is intended for a library with one librarian.

## Missing or Ambiguous Information

- It is not specified whether each ISBN represents one physical copy or whether the library can hold multiple copies of the same book. _(why it matters: The database may need to distinguish bibliographic book information from individual physical copies and their availability.)_
- It is not stated which member and which book or book copy are associated with each borrowing record. _(why it matters: Borrowing records need clear relationships to members and borrowed items.)_
- The allowed borrowing status values and the rules for changing status are not specified. _(why it matters: Status validation and workflows for active, returned, overdue, lost, or other conditions cannot be defined without this information.)_
- It is unclear whether a member may borrow multiple books at the same time or whether one borrowing transaction may include multiple books. _(why it matters: This affects the cardinality between members, borrowing transactions, and books.)_
- No rules are given for loan periods, overdue handling, renewals, reservations, fines, damaged books, or lost books. _(why it matters: These rules determine required data and borrowing lifecycle processes.)_
- It is not specified whether ISBN and member email address must be unique, or whether members require additional identifying information. _(why it matters: Unique identification and duplicate-prevention rules need to be established.)_
- The meaning of fewer than 500 records is unclear: it may refer to total database rows, books, members, borrowing records, or another measure. _(why it matters: Expected volume affects sizing assumptions and may clarify the intended scale of the system.)_

## Original Description

> I need a database for a small library. It manages books, members, and borrowing records. Books have ISBN, title, and category. Members have names and email addresses. Borrowing records have a borrowing date, due date, return date, and status. There is one librarian and fewer than 500 records. SQLite is preferred.
