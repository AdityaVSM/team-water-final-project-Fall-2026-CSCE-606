# Roommate OS

Roommate OS is a cloud-hosted Ruby on Rails application designed to simplify shared household management. It provides roommates with a centralized platform for coordinating household responsibilities, shared expenses, schedules, inventory, shopping lists, resource reservations, and household agreements.

The application addresses common challenges in shared living environments, including forgotten chores, unclear financial responsibilities, scheduling conflicts, and inefficient communication across multiple platforms.

Roommate OS integrates these workflows into a unified, responsive interface with household-based access control, customizable notifications, activity history, and light and dark mode support.

**Live Application:** [Roommate OS on Heroku](https://roommate-os-f05137c13f1c.herokuapp.com/)

**Course:** CSCE 606 — Software Engineering, Fall 2026

**Team:** Team Water

**Project Board:** [GitHub Projects](https://github.com/orgs/tamu-edu-students/projects/203)

## Documentation

- [User Guide](docs/user-guide.md)
- [Technical Setup and Deployment Guide](docs/technical-setup.md)
- [Testing, Quality Assurance, and Definition of Done](docs/testing-and-quality.md)
- [System Design](docs/design.md)
- [Architecture Decision Records](docs/adr/README.md)
- [User Stories](docs/user_stories.md)
- [Product Backlog](docs/backlog.md)
- [Sprint Documentation](docs/sprint_docs/)
- [Usability Study and Feedback](docs/user-study.md)

## Project Management

- [GitHub Project Board](https://github.com/orgs/tamu-edu-students/projects/203)
- [Sprint Insights and Burndown Charts](https://github.com/orgs/tamu-edu-students/projects/203/insights)
- [Pull Requests](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pulls)
- [GitHub Actions](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/actions)

## Quick Start

For full installation, troubleshooting, and deployment instructions, see the [Technical Setup and Deployment Guide](docs/technical-setup.md).

### Prerequisites

Before setting up Roommate OS, ensure the following are installed:

- Git
- Ruby 3.4.10
- Bundler
- PostgreSQL

### Clone the Repository

Clone the project from GitHub:

```bash
git clone https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606.git
```

Navigate to the project directory:

```bash
cd team-water-final-project-Fall-2026-CSCE-606
```

### Install Dependencies

```bash
bundle install
```

### Database Setup

Ensure PostgreSQL is running and the local database user has permission to create databases.

Prepare the development database:

```bash
bin/rails db:prepare
```

### Start the Application

```bash
bin/rails server
```

Open http://localhost:3000 in a browser.

### Run Automated Tests

RSpec:

```bash
bundle exec rspec
```

Cucumber:

```bash
bundle exec cucumber --publish-quiet
```

Combined coverage report:

```bash
bundle exec ruby script/coverage_report.rb
```

## Architecture

### System Architecture Diagram

Roommate OS follows the Model-View-Controller (MVC) architecture using Ruby on Rails and PostgreSQL.

```mermaid
flowchart TD
    U["Roommate / End User"]
    B["Web Browser"]
    R["Rails Routes"]
    C["Rails Controllers"]
    A["Session Authentication and Household Authorization"]
    V["ERB Views and Stimulus"]
    M["Active Record Models"]
    S["Application Services"]
    D[("PostgreSQL Database")]
    N["Action Mailer / Notification Dispatch"]
    E["SMTP Email Provider"]
    H["Heroku Hosting"]

    U --> B
    B -->|"HTTP Requests"| R
    R --> C
    C --> A
    A --> M
    C --> M
    C --> S
    S --> M
    M <-->|"Read / Write"| D
    C --> V
    V -->|"HTML Response"| B
    C --> N
    N --> E
    H -.->|"Hosts Rails App"| C
    H -.->|"Database Add-on"| D
```

### Architecture Components

- **Browser and frontend:** Server-rendered ERB pages with CSS and Stimulus enhancements.
- **Routes and controllers:** Handle HTTP requests and coordinate household workflows.
- **Authentication and authorization:** Require login and enforce household-specific permissions.
- **Models and PostgreSQL:** Persist household data with Active Record associations and validations.
- **Services:** Provide shared logic such as calendar recurrence and expense balances.
- **Email:** Application mailers and notification dispatching use a configured SMTP provider.
- **Hosting:** Heroku runs the Rails application with Heroku Postgres in production.

### Database Relationship Diagram

The following diagram illustrates the core database relationships in Roommate OS. PostgreSQL provides persistent storage, relational constraints, and data integrity across the application's household management modules.

The complete database structure, including table definitions, foreign keys, indexes, and constraints, is maintained in [db/schema.rb](db/schema.rb).

```mermaid
erDiagram
    USERS ||--o{ HOUSEHOLDS : creates
    USERS ||--o{ HOUSEHOLD_MEMBERSHIPS : has
    HOUSEHOLDS ||--o{ HOUSEHOLD_MEMBERSHIPS : contains
    HOUSEHOLDS ||--o{ EXPENSES : has
    USERS ||--o{ EXPENSES : creates
    EXPENSES ||--o{ EXPENSE_PARTICIPANTS : includes
    USERS ||--o{ EXPENSE_PARTICIPANTS : owes
    HOUSEHOLDS ||--o{ RULES : has
    USERS ||--o{ RULES : proposes
    RULES ||--o{ RULE_VOTES : receives
    USERS ||--o{ RULE_VOTES : casts
    RULES ||--o{ RULE_REVISIONS : tracks
    HOUSEHOLDS ||--o{ INVENTORY_ITEMS : stocks
    HOUSEHOLDS ||--o{ SHOPPING_ITEMS : lists
    USERS ||--o{ SHOPPING_ITEMS : adds
    INVENTORY_ITEMS |o--o{ SHOPPING_ITEMS : restocked_by
    HOUSEHOLDS ||--o{ CHORES : has
    USERS ||--o{ CHORES : creates
    CHORES ||--o{ CHORE_ASSIGNMENTS : assigned_through
    USERS ||--o{ CHORE_ASSIGNMENTS : assigned
    HOUSEHOLDS ||--o{ EVENTS : schedules
    USERS ||--o{ EVENTS : creates
    EVENTS ||--o{ EVENT_ATTENDEES : invites
    USERS ||--o{ EVENT_ATTENDEES : attends
    EVENTS ||--o{ EVENT_EXCEPTIONS : overrides
    USERS ||--o{ CLASS_SCHEDULES : imports

    USERS {
        bigint id PK
        string name
        string email
        string password_digest
        string avatar_key
    }

    HOUSEHOLDS {
        bigint id PK
        string name
        bigint creator_id FK
        string invite_code
        string wifi_ssid
        string wifi_password
        string trash_pickup
        string landlord_hotline
        string apartment_name
        text mailing_address
        string map_link
    }

    HOUSEHOLD_MEMBERSHIPS {
        bigint id PK
        bigint user_id FK
        bigint household_id FK
        string role
    }

    EXPENSES {
        bigint id PK
        bigint household_id FK
        bigint created_by_id FK
        string title
        decimal amount
        date due_date
    }

    EXPENSE_PARTICIPANTS {
        bigint id PK
        bigint expense_id FK
        bigint user_id FK
        decimal amount_owed
        string payment_status
    }

    RULES {
        bigint id PK
        bigint household_id FK
        bigint created_by_id FK
        string title
        text description
        string category
        string status
        datetime approved_at
    }

    RULE_VOTES {
        bigint id PK
        bigint rule_id FK
        bigint user_id FK
        string decision
    }

    RULE_REVISIONS {
        bigint id PK
        bigint rule_id FK
        bigint proposed_by_id FK
        text description
        text reason
        integer version
        datetime approved_at
    }

    INVENTORY_ITEMS {
        bigint id PK
        bigint household_id FK
        string room
        string name
        integer quantity
        integer low_stock_threshold
    }

    SHOPPING_ITEMS {
        bigint id PK
        bigint household_id FK
        bigint inventory_item_id FK
        bigint added_by_id FK
        bigint purchased_by_id FK
        string name
        integer quantity
        integer priority
        string category
        datetime purchased_at
    }

    CHORES {
        bigint id PK
        bigint household_id FK
        bigint created_by_id FK
        string title
        text description
        timestamptz due_at
        string frequency
    }

    CHORE_ASSIGNMENTS {
        bigint chore_id FK
        bigint user_id FK
    }

    EVENTS {
        bigint event_id PK
        bigint household_id FK
        bigint created_by FK
        string name
        timestamptz start_timestamp
        timestamptz end_timestamp
        boolean all_day
        string recurring
        date recurrence_until
    }

    EVENT_ATTENDEES {
        bigint event_id FK
        bigint user_id FK
    }

    EVENT_EXCEPTIONS {
        bigint event_id FK
        timestamptz original_start
        boolean is_cancelled
        timestamptz start_timestamp
        timestamptz end_timestamp
    }

    CLASS_SCHEDULES {
        bigint id PK
        bigint user_id FK
        datetime start_time
        datetime end_time
    }
```

### Key Relationships

- A user can create multiple households.
- A user can belong to multiple households.
- Each household can have multiple members.
- A household can contain multiple expenses.
- An expense can have multiple participants.
- Each expense participant records an amount owed and payment status.
- A household can contain multiple house rules and agreements and shared vault/residence details.
- Household members can vote on proposed rules with a majority threshold.
- Approved rules support amendments and maintain a complete revision history.
- A household tracks inventory items by room, each with a low-stock threshold.
- A household has a shared shopping list; each item records who added and bought it.
- Buying a shopping item linked to an inventory item restocks that item.
- A household has chores, each assigned to one or more members, with optional recurrence.
- A household has calendar events with attendees; moved or cancelled occurrences of a recurring event are stored as event exceptions.
- A user can import `.ics` schedules stored as anonymized `ClassSchedule` busy-time intervals and toggle their calendar visibility.


### Class Diagram

The following diagram illustrates the primary domain models and application services in Roommate OS.

```mermaid
classDiagram
    User "1" --> "*" HouseholdMembership
    Household "1" --> "*" HouseholdMembership

    Household "1" --> "*" Chore
    Chore "1" --> "*" ChoreAssignment
    User "1" --> "*" ChoreAssignment
    Chore "1" --> "*" ChoreCompletion
    Household "1" --> "*" ChoreTemplate

    Household "1" --> "*" Expense
    Expense "1" --> "*" ExpenseParticipant
    User "1" --> "*" ExpenseParticipant

    Household "1" --> "*" Event
    Event "1" --> "*" EventAttendee
    Event "1" --> "*" EventException

    User --> PersonalEvent
    PersonalEvent "1" --> "*" PersonalEventAttendee
    User "1" --> "*" ClassSchedule

    Household "1" --> "*" InventoryItem
    Household "1" --> "*" ShoppingItem
    Household "1" --> "*" InventoryActivity
    InventoryItem "0..1" --> "*" ShoppingItem

    Household "1" --> "*" Rule
    Rule "1" --> "*" RuleVote
    Rule "1" --> "*" RuleRevision

    Household "1" --> "*" SharedResource
    SharedResource "1" --> "*" Reservation
    User --> Reservation

    Household "1" --> "*" HouseholdActivity
    User --> Notification
    User "1" --> "0..1" NotificationPreference

    BalanceCalculator ..> ExpenseParticipant
    ExpenseAnalytics ..> Expense
    CalendarService ..> Event
    CalendarService ..> Chore
    CalendarService ..> Reservation
    CalendarService ..> ClassSchedule
    IcsScheduleParser ..> ClassSchedule
    ChoreTitleMatcher ..> Chore

    HouseholdActivityLogger ..> HouseholdActivity
    HouseholdActivityQuery ..> HouseholdActivity
    HouseholdActivityQuery ..> InventoryActivity

    HouseholdNotificationDispatcher ..> NotificationPreference
    InAppNotificationDispatcher ..> Notification
    NotificationReminderJob ..> InAppDueReminderService
    InAppDueReminderService ..> Notification
```

The application follows the Model-View-Controller architecture provided by Ruby on Rails. Reusable service objects encapsulate complex domain logic, including expense balance calculation, calendar recurrence, notification delivery, and household activity logging.

Database persistence is managed through Active Record and PostgreSQL.

For detailed architectural decisions and module-level design, refer to the [System Design Documentation](docs/design.md) and [Architecture Decision Records](docs/adr/README.md).

## Production Deployment

**Status:** Deployed on Heroku

Roommate OS is deployed as a cloud-hosted Ruby on Rails application using Heroku and PostgreSQL.

**Live Application:** Roommate OS

### Accessing the Deployed Application

1. Open the live application using the link above.
2. Select Sign Up to create an account with your name, email, and password, or log in with an existing account.
3. Create a new household or join an existing household using an invitation code.
4. Select your household to access its dashboard and available features, including chores, expenses, calendar, inventory, and household rules.
5. Log out when finished.

### Deployment Configuration

The application uses:

- Heroku for cloud hosting.
- Heroku Postgres for persistent database storage.
- GitHub integration for deploying application updates.
- Environment variables (Heroku Config Vars) for production configuration.

The following environment variables are used for application URLs and email delivery:

- `APP_URL` — Public HTTPS URL of the deployed application.
- `SMTP_ADDRESS` — SMTP server address.
- `SMTP_PORT` — SMTP server port.
- `SMTP_DOMAIN` — SMTP domain (optional; defaults to the application host).
- `SMTP_USERNAME` — SMTP authentication username.
- `SMTP_PASSWORD` — SMTP authentication password.
- `MAIL_FROM` — Sender email address for application emails.

For the complete fresh-clone-to-production workflow, including configuration, deployment verification, and troubleshooting, see [Technical Setup and Deployment Guide](docs/technical-setup.md).

## User Guide

For step-by-step instructions covering account creation, household invitations, chores, the calendar, expenses, inventory, shopping lists, household rules, and notifications, see the [complete User Guide](docs/user-guide.md).

## Feature Integration Status

Roommate OS integrates its core household management features into the `main` branch.

| Module | Functionality | Integration Status |
|---|---|---|
| Authentication | Registration, login, logout, and password recovery | Integrated |
| Household Management | Creation, search, invitations, member management, renaming, and deletion | Integrated |
| Chores | Assignment, predefined templates, recurring chores, completion tracking, and history | Integrated |
| Calendar | Personal and household events, recurring events, category filters, and imported schedules | Integrated |
| Expenses | Expense splitting, recurring expenses, payment tracking, balances, and analytics | Integrated |
| Inventory | Room-based inventory, ownership, low-stock alerts, and activity history | Integrated |
| Shopping List | Shared shopping items, purchase tracking, and inventory restocking | Integrated |
| Household Rules | Rule proposals, voting, amendments, and revision history | Integrated |
| Resource Reservations | Resource management, booking, conflict prevention, and calendar integration | Integrated |
| Notifications | In-app notifications, email notifications, and configurable preferences | Integrated |
| Household Activity History | Centralized activity logging, search, and category filtering | Integrated |
| User Interface | Responsive navigation, customizable avatars, and light/dark themes | Integrated |

Integration status refers to functionality merged into the main branch. Production availability depends on the deployed Heroku release and successful production verification.

## Current Implementation

Roommate OS is a web-based application designed to help roommates manage their shared household responsibilities.

The application is implemented using Ruby on Rails and PostgreSQL.

### Implemented Features

#### User Authentication

- User registration with name, email, and password
- Secure password hashing using bcrypt
- User login and logout
- Session-based authentication
- Protected pages accessible only to authenticated users

#### Household Management

- Create a household with a custom name
- Automatically add the creator as a household admin member
- View households associated with the logged-in user
- View household details and members
- Restrict household access to authorized members

#### Household Invitations

- Generate a unique invitation code for each household
- Allow existing members to share invitation codes
- Join a household using a valid code
- Prevent duplicate household memberships
- Display appropriate errors for invalid invitation codes

#### Chore Management

- Create household chores with optional due dates and descriptions
- Assign each chore to one or multiple household members
- Set chores to repeat daily, weekly, or monthly
- Allow household admins and chore creators to edit or delete chores
- Display due-dated chores in the calendar for their assigned members
- Provide full-page household chores and chore-edit views

#### Household Rules, House Hub & Emergency Vault

- Propose new rules and agreements by any household member
- Voting mechanism with majority threshold calculation
- Automatic status transitions (proposed -> approved or rejected)
- Prominent display of active approved house rules
- Amendment process for approved agreements with full version tracking and revision history log
- Shared House Hub vault storing Wi-Fi SSID/password (show/hide & copy), trash pickup schedule, landlord hotline, apartment details, and validated map links with embedded residence map
- Dashboard House Hub card linked to active rules, pending votes, and vault access

#### Shared Calendar & Imported `.ics` Schedules

- Multi-timescale views (**Today / Day**, **1 Week**, and **Month**) with 24-hour scrollable schedule grid, overlapping event clustering, and browser local-timezone current-time bar
- **My calendar** and **Household calendar** views with household selector
- `.ics` calendar file import (`IcsScheduleParser` + `ClassSchedule`) supporting DST-preserving time zones, `DAILY`/`WEEKLY` recurrence with `INTERVAL`, `EXDATE`, and `DURATION` (5 MB limit, transactional validation)
- Privacy-preserving display (hides course codes/event titles/locations) and **Imported Schedules** toggle persisted across navigation

#### Profiles, Theme & UI Enhancements

- Customizable profile avatars supporting initials, preset emoji avatars, and Gravatar (`ProfilesController`)
- Light mode (default) and Dark mode toggle (`dark_theme.css`, `theme_controller.js`) across public and authenticated pages
- Sticky top navigation header, responsive mobile navigation, and animated dismissible flash notifications (`flash_toast_controller.js`)

#### Inventory & Shopping List

- Track household supplies in five rooms, starting from default items
- Add, edit, delete, and quickly adjust item counts
- Per-item low-stock thresholds with alerts on the dashboard
- Shared shopping list with quantity, priority, and category
- Low-stock items suggested for the shopping list
- Bought items restock inventory and form the purchase history

### Household Roles and Permissions

Roommate OS supports two household roles: Admin and Member.

- The user who creates a household is assigned the Admin role.
- Users who join an existing household are assigned the Member role by default.
- Household members can access their own household's features, subject to feature-specific permissions.
- Admins can edit and delete chores created by any household member.
- Regular members can edit and delete chores they created themselves.
- All household members can create chores and assign them to household members.

These role-based chore permissions are part of the calendar and chore management integration.

## Technology Stack

- GitHub and GitHub Projects for source control and Scrum tracking
- Heroku and Heroku Postgres for production hosting
- Ruby 3.4.10
- Ruby on Rails 8.1.4
- PostgreSQL
- ERB, CSS, JavaScript, and Stimulus for frontend views
- Puma web server
- RSpec for automated model and request testing
- Cucumber for acceptance testing
- SimpleCov for code coverage

## Current Development Status

The Roommate OS application has progressed through four development sprints, including initial infrastructure development, core feature implementation, MVP deployment, usability evaluation, and final product refinement.

The integrated application supports household management, shared expenses, chore completion, calendar coordination, inventory management, shopping lists, household rules, resource reservations, notification preferences, and centralized household activity history.

The final sprint focused on addressing usability-study feedback, improving accessibility and interface consistency, strengthening household permissions, and integrating additional features into the main application.

Automated regression testing is performed using RSpec and Cucumber through GitHub Actions.

The application is hosted on Heroku with PostgreSQL. Production verification and release-specific testing evidence are maintained separately from source-code integration status.

Future development opportunities include expanded external calendar synchronization, dedicated guest management, shared document storage, and further usability improvements.


## Quality and Coverage Evidence

Roommate OS uses automated testing, continuous integration, code reviews, and coverage analysis to maintain application quality.

### Latest Verified GitHub Actions Results

The following results were recorded on December 6, 2026 (Central Time), corresponding to December 7, 2026 (UTC), on the integrated main branch.

- **Commit:** `94e69c13e`
- **Workflow:** Roommate OS CI
- **Status:** Passed
- **Evidence:** [GitHub Actions Run](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/actions/runs/47722404849)

| Quality Metric | Result |
|---|---|
| RSpec examples | 667 |
| RSpec failures | 0 |
| RSpec line coverage | 95.85% |
| RSpec branch coverage | 83.04% |
| Cucumber scenarios | 210 |
| Cucumber scenarios passed | 210 |
| Cucumber steps passed | 1,087 |
| Cucumber line coverage | 90.74% |
| Cucumber branch coverage | 71.55% |

Both automated test suites passed successfully and exceeded the required 90% line coverage threshold.

An earlier local integrated-main verification recorded 97.46% combined line coverage. Combined coverage and RuboCop results are verified separately because they are not currently executed by the GitHub Actions workflow.

The project maintains detailed testing procedures, historical results, quality requirements, and the Definition of Done in the [Testing and Quality Assurance Guide](docs/testing-and-quality.md).

Review [Sprint Documentation](docs/sprint_docs/), [User Stories](docs/user_stories.md), and the GitHub Project Board for Scrum and delivery evidence.
