# Educational Platform Database

The original full schema is preserved at
`../educational_platform_schema_postgresql.sql`.
This folder contains the same schema divided into ordered SQL modules.

## Run order

Run each file once, in filename order, against a **fresh PostgreSQL 15+ database**:

1. `00_identity_and_tenants.sql` - users, tenants, memberships, roles, permissions
2. `01_teacher_profiles.sql` - teacher and organization profiles
3. `02_academic_catalog.sql` - education systems, grades, subjects, offerings, years
4. `03_students_and_guardians.sql` - students, parents, guardian links
5. `04_groups_schedule_bookings.sql` - locations, groups, sessions, bookings, attendance
6. `05_content_and_assessments.sql` - files, learning resources, questions, assessments
7. `06_finance.sql` - invoices, payments, refunds, subscriptions
8. `07_messaging_notifications.sql` - notifications and conversations
9. `08_teacher_community.sql` - community posts and shared resources
10. `09_ai_studio.sql` - AI jobs and usage
11. `10_audit_consents_integrations.sql` - audit, consents, integrations, webhooks
12. `11_indexes_and_seed_data.sql` - indexes and initial education-system rows

Each module is wrapped in its own transaction. The modules depend on earlier
modules and are not intended to be run independently or out of order. They are
initial-schema scripts, not repeatable migrations; do not run them against a
database that already contains these tables.

For an existing database, create versioned migrations that account for its
current schema and data. Do not replace or edit the original SQL file manually
in production.

## Suggested MVP implementation

Build first: identity and teacher profile, academic catalog, students/guardians,
groups and schedule, booking, attendance, learning resources, and optionally
manual cash-payment tracking.

Defer AI Studio, teacher community, online payment processing, messaging
integrations, and advanced assessments until pilot feedback supports them.
The SQL modules for these later capabilities are included for planning, not as
a requirement to ship them in the MVP.

## Before production

- Implement and test Row-Level Security policies for every tenant-owned table.
- Apply tenant-consistency constraints to the remaining modules as they are
  enabled.
- Enforce group capacity in a transaction; the unique indexes prevent duplicate
  active bookings but do not prevent over-capacity.
- Validate file access, backups and restoration, and workflows for student data
  and guardian consent.

`ERD_MVP.md` contains a readable ERD for the first-release core. It intentionally
does not diagram the deferred modules.
