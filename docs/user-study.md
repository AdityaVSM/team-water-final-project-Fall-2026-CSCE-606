
# Roommate OS — Usability Study and Feedback

## 1. Overview

Roommate OS participated in a usability study conducted by Professor Philip Ritchey as part of CSCE 606 Software Engineering.

Classmates acted as users and evaluated the application from an end-user perspective.

The study helped identify usability issues, missing functionality, and opportunities to improve the overall user experience before the final project submission.

The feedback was discussed within the development team and used to identify priorities for the final sprint.

## 2. Study Objectives

The usability study aimed to evaluate:

- How easily users could navigate Roommate OS.
- Whether users could understand the household management workflows.
- How effectively the application supported household coordination.
- Whether important functionality was missing or difficult to access.
- How consistently the interface followed the project's original design.

## 3. Participants and Study Context

**Study facilitator:** Professor Philip Ritchey

**Participants:** Classmates participating in the usability study

**Application:** Roommate OS

**Study format:** Classroom usability evaluation

**Evidence source:** Feedback communicated to the development team following the study.

The Sprint 3 Review records six participants. Individual participant records and task completion results are not included in this summary.

## 4. Usability Feedback and Findings

The following improvements were identified from the usability testing feedback.

### 4.1 Forgot Password

Users needed a way to recover access to their accounts when they forgot their passwords.

**Recommended improvement:**
- Implement a password recovery workflow.
- Allow users to reset their passwords securely.

### 4.2 Household Search

The existing household joining process relied on invitation codes.

**Recommended improvement:**
- Allow users to search for households by name.
- Let users enter the invitation code after selecting a household.

This would make the joining process easier to understand while preserving invitation-code-based access control.

### 4.3 Predefined Chore Options

Creating household chores could be simplified through commonly used chore options.

**Recommended improvement:**
- Provide a dropdown containing predefined chores.
- Include examples such as taking out the trash, cleaning the kitchen, washing dishes, and vacuuming.
- Continue supporting custom chore creation.

### 4.4 Calendar Integration

Users wanted better visibility into academic and household responsibilities.

**Recommended improvement:**
- Explore integration of academic schedules with the Roommate OS calendar.
- Allow students to view classes and household commitments together, if technically feasible.

### 4.5 Household Administrator Leaving

The administrator departure workflow required additional review.

**Recommended improvement:**
- Improve the process for an administrator leaving a household.
- Ensure household management can continue after the administrator departs.

### 4.6 Room and Household Management

Users needed a more convenient way to navigate and manage their households.

**Recommended improvement:**
- Provide a centralized view of households.
- Display household member counts.
- Simplify household access and invitation sharing.
- Reduce dependence on manually exchanging invitation codes or email links.

### 4.7 User Interface Consistency

The team identified inconsistencies between some implemented pages and the original UI mockups.

Navigation could also become confusing when multiple links led to the same destination.

**Recommended improvement:**
- Maintain a consistent visual design across application pages.
- Align implemented interfaces with the original mockups.
- Remove redundant navigation links.
- Simplify the overall navigation experience.

## 5. Impact on Sprint 4 Planning

The usability feedback informed the team's final sprint priorities.

| Feedback Area | Planned Improvement |
|---|---|
| Forgot Password | Implement password recovery and reset |
| Household Search | Add household name search with invitation-code joining |
| Chore Entry | Add predefined chore options while retaining custom chores |
| Calendar | Explore academic schedule integration |
| Administrator Leaving | Review and refine administrator departure |
| Household Management | Improve household discovery and navigation |
| UI Consistency | Align page designs and simplify navigation |

The team discussed dividing these improvements among members and prioritizing them for implementation during the final sprint.

## 6. Related Implementation Evidence

The following GitHub pull requests relate to improvements identified during the usability study:

- [PR #66 — Forgot Password and Password Reset](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/66)
- [PR #78 — Household Search](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/78)
- [PR #79 — Household UI and Navigation Improvements](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/79)

These pull requests demonstrate subsequent development activity. Their existence does not, by itself, establish that all improvements were merged or deployed.

Other planned improvements should be linked to their corresponding issues or pull requests when verified.

## 7. Study Outcomes

The usability study helped the team identify improvements affecting account access, household onboarding, chore entry, calendar functionality, administrator responsibilities, and interface consistency.

The feedback contributed to the prioritization of Sprint 4 development work.

The team used these findings to guide implementation planning and improve the usability of Roommate OS.

## 8. Evidence and References

- Professor-facilitated classroom usability study.
- Team group-chat summary of feedback collected from the study.
- [Sprint 3 Review](sprint_docs/sprint_review.md)
- [Sprint 4 Planning](sprint_docs/sprint_planning.md)
- [Product Backlog](backlog.md)
- [GitHub Project Board](https://github.com/orgs/tamu-edu-students/projects/203)

**Documentation note:** This report summarizes the feedback communicated to the team. It is not a participant-level transcript or a quantitative analysis of individual user responses.
