## Daily Scrum 1 — October 20, 2026

**Scrum:** Sprint 2 — Feature Planning and Task Distribution

**Time:** team discussion, beginning at 4:10 PM

**Attendance:** Wyatt, Aditi, Vasanth, Bhaumik, Aditya, Dheeraj (participants in the discussion)

**Overview:**
Aditi added the initial application setup and foundational implementation to serve as the basis for further feature development. The team discussed and prioritized MVP features ahead of the mid-project deadline, distributed user stories among all six members, and agreed to use separate feature branches to support parallel development and smoother integration.

User stories were assigned as follows:
- Aditi — Household Creation & Invitations
- Bhaumik — Household Dashboard
- Wyatt — Shared Expense Management
- Aditya — Chore Management
- Vasanth — Inventory & Shopping List
- Dheeraj — House Rules & Voting

The team also discussed creating a simple landing page to provide a consistent starting point for the application.

**Actionable plan:**

- Begin implementation of assigned user stories on separate branches.
- Move prioritized features into the Sprint Backlog.
- Coordinate shared interfaces and dependencies before integration.
- Establish a simple landing page and connect completed features through the household dashboard.

---

## Daily Scrum 2 — October 23, 2026

**Scrum:** Sprint 2 — Authentication and Shared Module Integration

**Time:** team updates, 7:49 AM–6:49 PM

**Attendance:** Aditi, Aditya, Bhaumik (participants in the discussion)

**Overview:**

The team reviewed progress on the application's foundational household functionality and identified dependencies between user stories.

Aditi completed the initial US01 implementation, including user authentication, household creation, and invitations. The team agreed to merge US01 into `main` so that other features could use the existing authentication and household models.

Aditya began developing a common calendar module intended to support chores, events, and potentially bills. The team discussed sharing API documentation and ensuring the authenticated user's ID remained accessible through the session.

GitHub repository access was also coordinated to support collaboration.

**Actionable plan:**

- Merge US01 into `main` to provide a shared foundation.
- Ensure authenticated user information is stored in the Rails session.
- Continue development of the shared calendar APIs and documentation.
- Integrate upcoming features with the existing household and authentication workflows.

---

## Daily Scrum 3 — October 25, 2026

**Scrum:** Sprint 2 — Feature Progress and Role Permissions

**Time:** team updates, beginning at 7:23 PM

**Attendance:** Aditi, Wyatt, Aditya (participants in the discussion)

**Overview:**

The team discussed progress on expense management and calendar/chore development.

Wyatt reported that US02 was nearly complete and undergoing testing. During review of the calendar implementation, the team identified a design question concerning household administrator permissions.

The discussion focused on whether household creators should receive special privileges and how to align role management with the project's authorization requirements.

**Actionable plan:**

- Complete testing for shared expense management.
- Clarify administrator and member authorization requirements.
- Coordinate the calendar module with existing household membership functionality.
- Continue reviewing feature dependencies before integration.

---

## Daily Scrum 4 — October 27, 2026

**Scrum:** Sprint 2 — Expense Readiness and Authorization Design

**Time:** team updates, beginning 8:08 AM

**Attendance:** Aditi, Aditya, Wyatt (participants in the discussion)

**Overview:**

The team continued discussing household role permissions. Aditi suggested keeping the creator's administrator role nominal to preserve fairness among roommates, while Aditya proposed allowing administrators to manage shared scheduled events.

Wyatt reported completion of the US02 shared expense implementation and requested guidance on whether to merge it immediately or wait for dashboard integration.

This revealed dependencies between expense management, household roles, and the dashboard.

**Actionable plan:**

- Finalize administrator and member permission behavior.
- Coordinate the merge sequence for expenses and dashboard functionality.
- Prepare shared expense functionality for code review and integration.
- Ensure household authorization rules remain consistent across modules.

---

## Daily Scrum 5 — October 28, 2026

**Scrum:** Sprint 2 — Dashboard and Expense Integration

**Time:** Asynchronous team updates, 10:33 AM–11:41 PM

**Attendance:** Aditi, Wyatt, Bhaumik (participants in the discussion)

**Overview:**

The team clarified that administrators could manage certain household items while individual creators retained permission to edit their own items, addressing earlier confusion about role privileges.

Bhaumik opened PR #29 for the household dashboard foundation, connecting authentication and household membership with the dashboard. The implementation passed 52 RSpec examples and 18 Cucumber scenarios locally.

Wyatt reviewed and merged the dashboard PR and coordinated the integration of shared expenses. The team agreed that US02 could be integrated directly with the dashboard rather than waiting for every other module to be completed.

The shared expense PR was subsequently submitted for review.

**Actionable plan:**

- Review the shared expense PR and its integration tests.
- Connect expense balances and pending payments to the household dashboard.
- Verify that the dashboard displays information for the authenticated user and selected household.
- Continue integrating modules incrementally as they become available.

---

## Daily Scrum 6 — October 31, 2026

**Scrum:** Sprint 2 — Calendar and Chore Module Review

**Time:** team update, 12:44 PM

**Attendance:** Aditya (recorded update)

**Overview:**

Aditya reported completing the calendar and chore-management modules, including the calendar interface and chore integration.

Following earlier review feedback, updates were made to the calendar implementation, and PR #27 was retargeted to `main` for integration with the shared application.

The module introduced household administrator and member roles, with the household creator assigned the administrator role by default. Further integration and review were still required.

**Actionable plan:**

- Review PR #27 for calendar and chore functionality.
- Verify integration with existing household membership and authentication code.
- Check authorization behavior and regression tests.
- Resolve outstanding issues before merging the changes into the main application.

---

## Daily Scrum 7 — November 1, 2026

**Scrum:** Sprint 2 — Integration and Mid-Review Preparation

**Time:** team updates, 2:00 PM– 3:00 PM

**Attendance:** Wyatt, Aditi, Aditya, Bhaumik (participants in the discussion)

**Overview:**

The team shifted attention toward completing the required mid-project deliverables while continuing feature integration.

Wyatt added submission documentation and recommended prioritizing deliverables once calendar and chore integration was resolved. Aditi also updated project documentation and identified remaining Scrum documentation work.

Aditya requested final review of PR #27. Bhaumik opened PR #33 to integrate chores and calendar functionality with the existing expense dashboard, reporting that CI checks were passing.

Wyatt approved PR #33 and recommended postponing incomplete inventory and voting integration until after the immediate submission requirements were addressed.

**Actionable plan:**

- Complete review and integration of PR #33.
- Avoid duplicating PR #27 changes when merging the combined integration branch.
- Prioritize required Scrum artifacts, testing evidence, and project documentation.
- Defer unfinished optional integration work until after the immediate submission deadline.
- Coordinate remaining inventory and voting module dependencies.

---

## Daily Scrum 8 — November 2, 2026

**Scrum:** Sprint 2 — Household Rules and Final Submission Readiness

**Time:** team update, 2:01 AM

**Attendance:** Dheeraj (recorded update)

**Overview:**

Dheeraj reported completing US09 Household Rules & Agreements and opening a pull request for review.

The implementation includes household rule proposals, majority-based voting, amendments, version history, and five user-interface views.

The update adds another feature ready for review as the team approaches its mid-project submission deadline. The team still needs to verify integration readiness and prioritize the required deliverables.

**Actionable plan:**

- Review the US09 pull request and provide feedback.
- Verify whether the module can be integrated without delaying submission.
- Complete outstanding Sprint documentation and testing evidence.
- Confirm the status of incomplete features and prepare the mid-project submission.

Daily Scrum 9 — November 4, 2026
Scrum: Sprint 3 — Post-Review Feedback and Deployment Planning

Format: Team group-chat channel

Time: 15-minute update 

Attendance: Aditi, Bhaumik, Wyatt, Vasanth (participants in the discussion)

Overview:

After the mid-project review, Aditi shared the professor's suggestions to strengthen household invitation-code security and planned to develop those improvements while coordinating when to push changes. Deployment platform selection became an immediate priority. Aditi offered to investigate Heroku student credits, while Bhaumik and Vasanth expressed support for Heroku. Wyatt offered to research Heroku and work on the expense improvements raised during the review.

Actionable plan:
- Investigate Heroku student credits and alternative deployment options.
- Develop household invitation-code security improvements and address review feedback.
- Continue expense improvements while coordinating the merge timeline.
- Agree on a hosting approach and share findings in the team channel.

Daily Scrum 10 — November 7, 2026
Scrum: Sprint 3 — Household Invitations, Notifications, and Review Coordination

Format: Team group-chat channel

Time: 15-minute update 

Attendance: Aditi, Bhaumik, Wyatt, Aditya (participants in the discussion)

Overview:

Aditi reported implementing household email invitations and beginning issue #20, which covers configurable email preferences and notifications for new expenses, chore assignments, new household members, and household rule proposals. Scheduled due-date reminders remained unfinished. Bhaumik reviewed the household security and invitation work and requested graceful email-failure handling, configurable SMTP settings, and a production application URL instead of a hardcoded example link. Aditi agreed to address the feedback. The team proposed discussing remaining work and task allocation during Monday's class. Aditya emphasized the need to prioritize deployment.

Actionable plan:
- Address invitation email error handling and configurable production settings.
- Continue notification work, including outstanding scheduled reminders.
- Evaluate how in-app notifications could reuse email-notification logic.
- Coordinate remaining tasks and make deployment a priority.

Daily Scrum 11 — November 9, 2026
Scrum: Sprint 3 — Deployment Options, Expense Review, and Backlog Priorities

Format: Team group-chat channel

Time: 15-minute update (suggested timebox; actual discussion recorded as asynchronous discussion, November 8 afternoon–November 9 morning)

Attendance: Aditi, Aditya, Dheeraj, Vasanth, Bhaumik, Wyatt (participants in the discussion)

Overview:

The team discussed deploying temporarily on Heroku while student credits were pending versus using Render as a lower-cost interim option. Wyatt volunteered to investigate Render, and a deployment PR was opened for review. The team also discussed possible SMTP constraints on the alternative hosting setup. Aditi indicated that the invitation PR had been updated. Bhaumik identified a discrepancy between expense split controls shown in an edit form and the update controller's behavior; Wyatt reported fixing the issue. Aditi circulated a follow-up work list covering the frontend, guest visits and resource reservations, calendar integration and filters, household rules, chore completion, in-app notifications, password reset, and dashboard summaries.

Actionable plan:
- Continue deployment configuration and review the Render option.
- Verify that expense form controls match controller behavior.
- Finalize priorities and distribute remaining feature work.
- Continue improving household email invitations and notification delivery.

Daily Scrum 12 — November 12, 2026
Scrum: Sprint 3 — Household Security and Notification Integration

Format: GitHub PR review

Time: 30-minute review block 

Attendance: Full Team

Overview:

Household security changes were integrated through PR #51 on November 13. PR #52's review history documents updates for email-delivery error handling, configurable production SMTP values, configurable APP_URL, and regression testing for failed invitations. Configurable household-activity email notifications were merged through PR #57 on November 14. These milestones advanced security and communication functionality, but did not establish that scheduled due-date reminders were complete.

Actionable plan:
- Verify invitation behavior and production email configuration after integration.
- Continue work on scheduled reminders and related notification requirements.
- Maintain regression coverage for household access and email-delivery failures.

Daily Scrum 13 — November 16, 2026
Scrum: Sprint 3 — Frontend, Expense, and Calendar Integration Reviews

Format: GitHub PR review 

Time: 30-minute review block 

Attendance: Full Team

Overview:

Review of dashboard UI changes in PR #59 raised concerns about duplicate sidebar logic, hardcoded chart percentages, and expense presentation. Follow-up discussion preceded the PR's merge on November 15. PR #63, covering authentication, household management, and notification UI, merged on November 16. Expense PR #64 received a review comment about an incomplete view; the reviewer later confirmed the fix and passing CI before merge. The calendar category filters PR #65 was also opened for review, but was not merged in this period.

Actionable plan:
- Verify that frontend controls reflect actual application state and behavior.
- Re-run affected regression and UI tests after integration.
- Continue reviewing calendar filters and unresolved frontend improvements.
- Coordinate changes to shared views to reduce integration conflicts.

Daily Scrum 14 — November 18, 2026
Scrum: Sprint 3 — Household Hub Security and Test Verification

Format: GitHub PR review 

Time: 30-minute review block

Attendance: Full Team

Overview:

PR #68 developed House Hub, vault management, profile avatars, map-related fields, notifications presentation, and mobile navigation improvements. Review on November 20 identified security concerns related to inserting hotline content into an inline click handler and insufficient validation of a map link. The changes were reviewed and merged later that day. A successful GitHub Actions run on November 20 recorded 324 passing RSpec examples with 95.32% line coverage and 78.90% branch coverage, alongside 80 passing Cucumber scenarios and 478 steps with 82.92% line coverage and 59.55% branch coverage. The Cucumber line figure remained below the 90% project target.

Actionable plan:
- Confirm security review fixes are preserved in the merged code.
- Expand acceptance tests to improve Cucumber coverage.
- Run regression tests after changes to shared dashboard and household views.
- Continue documenting production and user-facing verification.

Daily Scrum 15 — November 23, 2026
Scrum: Sprint 4 — Inventory Improvements and Household Search

Format: GitHub PR review 

Time: 30-minute review block 

Attendance: Full Team

Overview:

The team prepared PR #76 for optional inventory item ownership, PR #77 for inventory change history, and PR #78 for household search and invitation-code joining. Review of PR #77 on November 24 identified a concurrency risk: an item's recorded history could use a stale starting quantity if another roommate updated it during the same interval. The review recommended locking and reloading the item within the update transaction before recording history. These features remained under review at the time of this checkpoint.

Actionable plan:
- Address inventory history concurrency before merging PR #77.
- Verify inventory ownership and household-search access restrictions.
- Continue PR reviews and align accepted changes with documentation.

Thanksgiving Break — November 25–27, 2026
No team Scrum meeting or group-chat check-in is documented for Wednesday, November 25; Thursday, November 26; or Friday, November 27, 2026. Any individual development activity on these dates should not be presented as a scheduled team meeting.

Daily Scrum 16 — November 28–29, 2026
Scrum: Sprint 4 — Notification Features, Chore Completion, and Final Quality Checks

Format: GitHub PR review and local testing checkpoint 

Time: 30-minute review block 

Attendance: Full Team

Overview:

Reviews continued on inventory ownership and household search. PR #81 was opened for in-app notifications involving chores, inventory, and due dates, while PR #83 introduced chore completion tracking, completion history, and calendar integration. The locally tested feature/chore-completion revision passed 382 RSpec examples and 150 Cucumber scenarios (744 steps). RSpec line coverage was 94.87%; Cucumber line coverage was 91.68%; combined line coverage reached 97.10%. RuboCop inspected 168 files with zero offenses. These measurements were from the feature branch and did not establish final merged-`main` or production compliance.

Actionable plan:
- Review and merge approved outstanding PRs in a coordinated order.
- Rerun RSpec, Cucumber, combined coverage, and RuboCop on the final integrated revision.
- Verify the Heroku deployment and key user workflows.
- Update Sprint 4 Review, Retrospective, and backlog statuses based on actually merged changes.
