# US09 & Story #43 — Product Ideation, System Architecture & UI/UX Design Artifacts

**Owner:** Dheeraj Sai Madhalam  
**Related Issues:** [#18](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/18), [#42](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/42), [#43](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/43), [#49](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/49), [#50](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/50), [#67](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/67), [#73](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/73)  
**Related Pull Requests:** [PR #34](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/34), [PR #59](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/59), [PR #68](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/68), [PR #74](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/74), [PR #86](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/86)

This directory contains the system architecture diagrams, domain Entity-Relationship Diagrams (ERD), and full-application UI/UX design mockups created for **Story #43 (Product Ideation, System Architecture & Application UI/UX Design Specification)** and **US-09**.

---

## 1. Architecture & Database Diagrams (`diagrams/`)

### 1.1 System & Application Tier Architecture
Layered MVC architecture across the presentation tier, Rails 8 / Puma application tier, authentication/membership boundaries, controllers, domain services (`BalanceCalculator`, `CalendarService`), ActiveRecord models, and PostgreSQL storage:

![Roommate OS System Architecture Diagram](diagrams/mermaid-diagram.svg)

*Source file:* [`diagrams/mermaid-diagram.svg`](diagrams/mermaid-diagram.svg)

### 1.2 Domain & Module Architecture Breakdown
Feature domain model rooted at `Household` across Identity & Access, Shared Expenses, Chores & Events, Supplies & Shopping, and Rules & Agreements:

![Roommate OS Domain Module Breakdown](diagrams/mermaid-diagram1.svg)

*Source file:* [`diagrams/mermaid-diagram1.svg`](diagrams/mermaid-diagram1.svg)

### 1.3 Entity-Relationship Diagram (ERD)
Relational database schema showing `USERS`, `HOUSEHOLDS`, `HOUSEHOLD_MEMBERSHIPS`, `EXPENSES`, `EXPENSE_PARTICIPANTS`, `CHORES`, and associated module tables:

![Roommate OS Entity Relationship Diagram](diagrams/mermaid-diagram2.svg)

*Source file:* [`diagrams/mermaid-diagram2.svg`](diagrams/mermaid-diagram2.svg)

---

## 2. Application UI/UX Mockups (`mockups/`)

End-to-end visual design specifications covering onboarding, core household modules, House Hub, and Dark Mode:

| Screen / Module | Mockup File |
|---|---|
| Household Onboarding & Authentication | [`01_household_onboarding.jpg`](mockups/01_household_onboarding.jpg) |
| Main Household Dashboard | [`02_main_dashboard.jpg`](mockups/02_main_dashboard.jpg) |
| Household Chores | [`03_household_chores.jpg`](mockups/03_household_chores.jpg) |
| Split Expenses & Billing | [`04_split_expenses_billing.jpg`](mockups/04_split_expenses_billing.jpg) |
| Shared Supplies & Pantry Inventory | [`05_shared_supplies_pantry.jpg`](mockups/05_shared_supplies_pantry.jpg) |
| House Hub, Rules & Calendar | [`06_house_hub_rules_calendar.jpg`](mockups/06_house_hub_rules_calendar.jpg) |
| Dark Mode ("Cozy Night" Palette) | [`07_dark_mode.png`](mockups/07_dark_mode.png) |

### Visual Gallery

#### 01. Household Onboarding
![Household Onboarding Mockup](mockups/01_household_onboarding.jpg)

#### 02. Main Dashboard
![Main Dashboard Mockup](mockups/02_main_dashboard.jpg)

#### 03. Household Chores
![Household Chores Mockup](mockups/03_household_chores.jpg)

#### 04. Split Expenses & Billing
![Split Expenses and Billing Mockup](mockups/04_split_expenses_billing.jpg)

#### 05. Shared Supplies & Pantry
![Shared Supplies and Pantry Mockup](mockups/05_shared_supplies_pantry.jpg)

#### 06. House Hub, Rules & Calendar
![House Hub Rules and Calendar Mockup](mockups/06_house_hub_rules_calendar.jpg)

#### 07. Dark Mode
![Dark Mode Mockup](mockups/07_dark_mode.png)
