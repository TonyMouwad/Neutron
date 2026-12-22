# Educational Platform - MVP ERD

These diagrams show the core relationships for the first release. They use
Mermaid ER syntax and can be previewed in a Mermaid-compatible Markdown viewer.
The full SQL schema also contains deferred modules that are not shown here.

## Identity, teachers, students and guardians

```mermaid
erDiagram
    USERS {
        uuid id PK
        string email
        string phone
        string full_name
    }
    TENANTS {
        uuid id PK
        uuid owner_user_id FK
        string name
        string tenant_type
    }
    TENANT_MEMBERSHIPS {
        uuid id PK
        uuid tenant_id FK
        uuid user_id FK
        string member_type
        string status
    }
    TEACHER_PROFILES {
        uuid tenant_id PK, FK
        uuid user_id FK
        string display_name
        string profile_visibility
    }
    STUDENT_PROFILES {
        uuid id PK
        uuid tenant_id FK
        uuid user_id FK
        string full_name
        string status
    }
    PARENT_PROFILES {
        uuid id PK
        uuid user_id FK
    }
    STUDENT_GUARDIANS {
        uuid id PK
        uuid tenant_id FK
        uuid student_id FK
        uuid parent_id FK
        boolean can_book
        boolean can_view_reports
    }

    USERS ||--o{ TENANTS : owns
    USERS ||--o{ TENANT_MEMBERSHIPS : joins
    TENANTS ||--o{ TENANT_MEMBERSHIPS : has
    TENANTS ||--o| TEACHER_PROFILES : profile
    USERS ||--o{ TEACHER_PROFILES : teaches_as
    TENANTS ||--o{ STUDENT_PROFILES : manages
    USERS o|--o{ STUDENT_PROFILES : optional_login
    USERS ||--o| PARENT_PROFILES : parent_account
    STUDENT_PROFILES ||--o{ STUDENT_GUARDIANS : linked_to
    PARENT_PROFILES ||--o{ STUDENT_GUARDIANS : guardian_of
```

## Academic catalog, groups, schedule and booking

```mermaid
erDiagram
    EDUCATION_SYSTEMS {
        uuid id PK
        string code
        string name
    }
    ACADEMIC_STAGES {
        uuid id PK
        uuid system_id FK
        string name
    }
    GRADE_LEVELS {
        uuid id PK
        uuid stage_id FK
        uuid system_id FK
        string name
    }
    SUBJECTS {
        uuid id PK
        string name
    }
    TENANT_OFFERINGS {
        uuid id PK
        uuid tenant_id FK
        uuid system_id FK
        uuid grade_level_id FK
        uuid subject_id FK
    }
    ACADEMIC_YEARS {
        uuid id PK
        uuid tenant_id FK
        string name
    }
    TERMS {
        uuid id PK
        uuid academic_year_id FK
        string name
    }
    TEACHING_GROUPS {
        uuid id PK
        uuid tenant_id FK
        uuid offering_id FK
        uuid academic_year_id FK
        uuid term_id FK
        int capacity
    }
    GROUP_INSTRUCTORS {
        uuid tenant_id FK
        uuid group_id FK
        uuid membership_id FK
    }
    GROUP_ENROLLMENTS {
        uuid id PK
        uuid tenant_id FK
        uuid group_id FK
        uuid student_id FK
        string status
    }
    LOCATIONS {
        uuid id PK
        uuid tenant_id FK
        string name
    }
    ROOMS {
        uuid id PK
        uuid location_id FK
        string name
    }
    TEACHING_SESSIONS {
        uuid id PK
        uuid tenant_id FK
        uuid group_id FK
        uuid room_id FK
        datetime starts_at
        datetime ends_at
    }
    BOOKINGS {
        uuid id PK
        uuid tenant_id FK
        uuid group_id FK
        uuid session_id FK
        uuid student_id FK
        string status
    }
    ATTENDANCE_RECORDS {
        uuid id PK
        uuid tenant_id FK
        uuid session_id FK
        uuid student_id FK
        string status
    }
    TENANTS {
        uuid id PK
    }
    TENANT_MEMBERSHIPS {
        uuid id PK
        uuid tenant_id FK
    }
    STUDENT_PROFILES {
        uuid id PK
        uuid tenant_id FK
    }

    EDUCATION_SYSTEMS ||--o{ ACADEMIC_STAGES : contains
    ACADEMIC_STAGES ||--o{ GRADE_LEVELS : contains
    TENANTS ||--o{ TENANT_OFFERINGS : offers
    EDUCATION_SYSTEMS ||--o{ TENANT_OFFERINGS : uses
    GRADE_LEVELS ||--o{ TENANT_OFFERINGS : for_grade
    SUBJECTS ||--o{ TENANT_OFFERINGS : for_subject
    TENANTS ||--o{ ACADEMIC_YEARS : defines
    ACADEMIC_YEARS ||--o{ TERMS : has
    TENANTS ||--o{ TEACHING_GROUPS : owns
    TENANT_OFFERINGS o|--o{ TEACHING_GROUPS : offered_as
    ACADEMIC_YEARS o|--o{ TEACHING_GROUPS : scheduled_in
    TERMS o|--o{ TEACHING_GROUPS : scheduled_in
    TEACHING_GROUPS ||--o{ GROUP_INSTRUCTORS : staffed_by
    TENANT_MEMBERSHIPS ||--o{ GROUP_INSTRUCTORS : instructor
    TEACHING_GROUPS ||--o{ GROUP_ENROLLMENTS : has_students
    STUDENT_PROFILES ||--o{ GROUP_ENROLLMENTS : enrolls
    TENANTS ||--o{ LOCATIONS : owns
    LOCATIONS ||--o{ ROOMS : contains
    TEACHING_GROUPS ||--o{ TEACHING_SESSIONS : schedules
    ROOMS o|--o{ TEACHING_SESSIONS : hosts
    STUDENT_PROFILES ||--o{ BOOKINGS : makes
    TEACHING_GROUPS o|--o{ BOOKINGS : group_booking
    TEACHING_SESSIONS o|--o{ BOOKINGS : session_booking
    TEACHING_SESSIONS ||--o{ ATTENDANCE_RECORDS : records
    STUDENT_PROFILES ||--o{ ATTENDANCE_RECORDS : attends
```

Each booking targets exactly one group or one session. Group capacity must be
checked transactionally by the application/database; the ERD does not express
that concurrency rule.

## Learning resources and basic payment tracking

```mermaid
erDiagram
    CONTENT_FOLDERS {
        uuid id PK
        uuid tenant_id FK
        uuid parent_id FK
        string name
    }
    FILES {
        uuid id PK
        uuid tenant_id FK
        uuid uploaded_by FK
        string storage_key
        string mime_type
    }
    LEARNING_RESOURCES {
        uuid id PK
        uuid tenant_id FK
        uuid folder_id FK
        uuid file_id FK
        uuid created_by FK
        string title
        string visibility
    }
    INVOICES {
        uuid id PK
        uuid tenant_id FK
        uuid student_id FK
        uuid group_id FK
        int total_minor
        string status
    }
    INVOICE_LINES {
        uuid id PK
        uuid invoice_id FK
        string description
        int line_total_minor
    }
    PAYMENTS {
        uuid id PK
        uuid tenant_id FK
        uuid student_id FK
        int amount_minor
        string payment_method
        string payment_status
    }
    PAYMENT_ALLOCATIONS {
        uuid payment_id PK, FK
        uuid invoice_id PK, FK
        int amount_minor
    }
    TENANTS {
        uuid id PK
    }
    STUDENT_PROFILES {
        uuid id PK
        uuid tenant_id FK
    }
    TEACHING_GROUPS {
        uuid id PK
        uuid tenant_id FK
    }

    CONTENT_FOLDERS o|--o{ CONTENT_FOLDERS : parent_of
    CONTENT_FOLDERS o|--o{ LEARNING_RESOURCES : organizes
    FILES o|--o{ LEARNING_RESOURCES : attached_to
    TENANTS ||--o{ INVOICES : bills
    STUDENT_PROFILES ||--o{ INVOICES : billed_to
    TEACHING_GROUPS o|--o{ INVOICES : related_group
    INVOICES ||--o{ INVOICE_LINES : contains
    STUDENT_PROFILES ||--o{ PAYMENTS : pays
    PAYMENTS ||--o{ PAYMENT_ALLOCATIONS : allocated
    INVOICES ||--o{ PAYMENT_ALLOCATIONS : settled_by
```

The full schema also defines communication, community, AI Studio, subscriptions,
audit and integrations. Those are intentionally outside this first-release ERD.
