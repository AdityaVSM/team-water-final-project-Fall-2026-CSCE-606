## Sprint 1 Retrospective: Foundation & Infrastructure

### Overview:
Sprint 1 concluded with successful delivery of core authentication and infrastructure components. The team of 6 members completed 10 story points (F-001: User Authentication - 5 points, F-020: Docker & CI/CD - 5 points), establishing the foundation for Roommate OS. The retrospective identified key learnings about team coordination, technical setup challenges, and process improvements needed for Sprint 2.

### What Went Well
- **Test-First Approach Success:** The team's commitment to implementing a "basic test-first approach" resulted in robust authentication tests that caught several security issues early
- **RuboCop Integration:** Automated Ruby code analysis successfully detected code smells and style violations, improving code quality from the start
- **Definition of Done Adherence:** Team successfully met all criteria including "Core functionality does not depend on JavaScript" for authentication features
- **Docker Setup:** Containerization simplified development environment setup across all 6 team members, reducing "it works on my machine" issues
- **Daily Scrum Communication:** Group messages and GitHub integration kept everyone informed despite different schedules
- **Early Risk Mitigation:** Implementing authentication first addressed the "Security and Data Privacy" risk before handling sensitive household data

### Challenges Encountered
- **Sprint Planning:** Deciding what a completed initial sprint would be took some discussion
- **Work division:** CI/CO discussion was somewhat of a challenge due to different backgrounds and expertise

### Improvements for the Next Sprint
- **Sprint 2 Backlog Addition:** Add "Database seed script" task to quickly populate test data for development
- **Technical Debt Item:** Create comprehensive testing guide documentation before Sprint 2 begins
- **Definition of Done Update:** Add "Local development setup documented" to prevent future environment issues
- **Sprint Planning Adjustment:** Reduce Sprint 2 commitment from 34 to 25 points based on actual velocity
- **Code Review Process:** Require RuboCop checks to pass before PR approval, enforcing code quality standards

The team is better positioned for Sprint 2 with clearer processes, realistic velocity estimates, and improved technical foundation.

## Sprint 2 Retrospective: Core Household Management Features

### Overview:

Sprint 2 focused on implementing and integrating the core features of Roommate OS. The team successfully merged household management, shared expenses, chores and calendar events, household rules and voting, inventory management, and dashboard integrations.

### What Went Well

- **Feature Development:** Implemented and merged the major household management workflows, including inventory management (PR #35).
- **Testing and Quality:** RSpec and Cucumber tests passed, with each suite exceeding 90% line coverage in the latest verified inventory PR CI run.
- **Collaboration:** All six members contributed to assigned features using feature branches and pull requests.
- **Integration:** Successfully resolved conflicts between independently developed modules.
- **Code Reviews:** Peer reviews helped identify missing test cases, including household isolation for inventory.

### Challenges Encountered

- **Integration Conflicts:** Combining independently developed features required additional coordination and testing.
- **Sprint Scope:** The number of planned features made prioritization challenging.
- **Incomplete Functionality:** Chore completion tracking, dashboard voting summaries, and configurable low-stock alerts remain unfinished.
- **Deployment:** Production deployment is still pending.
- **Household Membership:** Leaving a household and admin succession have not yet been implemented.

### Improvements for the Next Sprint

- Prioritize production deployment using Heroku or Render.
- Implement household departure and admin succession.
- Add invitation code regeneration and revocation.
- Improve detailed expense history.
- Complete remaining dashboard integrations and chore completion tracking.
- Continue maintaining automated tests, code reviews, and accurate documentation.

### Retrospective Outcome

Sprint 2 resulted in substantial functional progress and successful integration of major features. The team identified deployment, unfinished workflows, and integration planning as the most important areas to address in the next sprint.
 resolving outstanding issues, and preparing Roommate OS for production deployment. The proposed improvements will be finalized following the team's retrospective discussion.

## Sprint 3 Retrospective: Preparing for User Study with MVP

### Overview
Sprint 3 focused on deploying Roommate OS and bringing every feature to an MVP that could be used in a user study. The team deployed the app publicly, completed the expense, chore and calendar, inventory, and voting workflows, and connected them on the dashboard. The study then surfaced the priorities for Sprint 4.

### What Went Well
- Deployment: The app was deployed to Heroku with a Procfile that runs migrations on each release, and the Render configuration was kept as a fallback.
- Core Feature MVP: All core features reached a usable MVP: household creation and invitations, the household dashboard, shared expense management, chores and the shared calendar, inventory and shopping alerts, and house rules and voting.
- Integration: Independently built modules were merged into one dashboard, with each card showing its feature's real data and linking to the right page.
- Testing and Quality: Model, controller, service, request, and Cucumber acceptance tests were expanded throughout development. A successful GitHub Actions run on November 20, 2026, recorded 324 passing RSpec examples with 95.32% line coverage and 78.90% branch coverage. Cucumber passed 80 scenarios and 478 steps, achieving 82.92% line coverage and 59.55% branch coverage. Although all tests passed, Cucumber coverage remained below the required 90% threshold, identifying an area for improvement in subsequent development. GitHub Actions evidence.
- Collaboration: Teammates worked on separate features through feature branches and pull requests, and reviews caught missing cases.
- User Study: The study produced clear, concrete feedback that shaped the Sprint 4 plan.

### Challenges Encountered
- Deployment Troubleshooting: The first and some subsequent release builds failed due to configuration issues with the email notification feature. This was fixed quickly with proper configuration
- Single Heroku Account: The Heroku credits belong to one teammate, so only they can deploy unless others are added as collaborators.
- Integration Conflicts: The dashboard was restructured by one module while other modules were still adding to it, so merging required careful conflict resolution and updates to tests written for the old layout.
- Test Breakage from Shared Changes: Changes to redirects, form defaults, and shared views broke existing specs, and some problems appeared only when a test exercised that page.
- Repository Rules: Branch protection blocked direct pushes, so work had to go through pull requests.
- Hosting Limits: The free hosting tiers can sleep or expire, which matters before each study session.
- Incomplete Functionality: Password recovery, household search, leaving a household and admin succession, and shared access without manual invitations are still missing.

### Improvements for the Next Sprint
- Add teammates as Heroku collaborators and document the deploy steps and app URL in the README.
- Run a fresh-database migration check and the full test suite before each deploy.
- Agree on who edits shared files, such as the dashboard view and controller, before changing them, to reduce conflicts.
- Implement the study findings: forgot password, household search, a chores dropdown, full calendar integration, admin leaving, and room management.
- Keep documentation and automated tests up to date as features change.

### Retrospective Outcome
Sprint 3 delivered a deployed MVP of all core features and a user study that gave direct, actionable feedback. The main risks going forward are the dependence on one deployment account and the integration effort between independently built modules. The team will take the study findings into Sprint 4.


## Sprint 4 Retrospective: Refinement from User Study

### Overview

Sprint 4 focused on refining Roommate OS based on user-study feedback, completing outstanding features, resolving integration issues, and preparing the application for final project delivery.

### What Went Well

- User-study feedback was translated into practical application improvements.
- The team integrated password recovery, household search, chore completion, calendar improvements, notifications, resource reservations, household deletion, and centralized activity history.
- Feature branches and pull requests supported parallel development and peer review.
- Automated testing identified regressions and helped preserve functionality during integration.
- Additional password recovery acceptance tests increased Cucumber line coverage above the required 90% threshold.
- Safe RuboCop autocorrections resolved all 62 previously reported formatting offenses.
- Technical documentation, user guides, database diagrams, architecture decision records, and backlog documentation were updated to reflect the integrated application.

### Final Quality Achievements

The final local verification on December 7, 2026, achieved:

- 667 RSpec examples with zero failures.
- 215 passing Cucumber scenarios.
- 1,107 passing Cucumber steps.
- 95.85% RSpec line coverage.
- 90.71% Cucumber line coverage.
- 97.46% combined line coverage.
- 86.68% combined branch coverage.
- Zero RuboCop offenses across 238 inspected files.

### Challenges Encountered

- Parallel development introduced merge conflicts in shared controllers, views, routes, and stylesheets.
- Integrating independently developed modules required regression testing and coordination.
- Additional features temporarily reduced acceptance test coverage below the required threshold.
- Production email delivery required environment-specific configuration.
- Documentation required repeated updates as features were integrated.
- Coordinating development, testing, deployment, and presentation preparation increased the workload toward the end of the sprint.

### Lessons Learned

- Integrating smaller changes frequently reduces the complexity of merge conflicts.
- Acceptance tests should be developed alongside new functionality.
- Running the complete regression suite after integration helps identify cross-module issues.
- Database constraints provide important safeguards for concurrent operations.
- Deployment configuration and production verification should be treated as part of feature delivery.
- Documentation should evolve alongside the implementation rather than being postponed until the final sprint.

### Recommended Process Improvements

| Improvement | Expected Benefit |
|---|---|
| Smaller and more frequent pull requests | Reduced integration conflicts |
| Earlier coordination of shared-file changes | Less duplicated effort |
| Automated RuboCop execution in CI | Earlier detection of formatting issues |
| Continuous coverage monitoring | Prevention of late coverage regressions |
| Regular documentation updates | Improved implementation traceability |
| Repeatable production smoke tests | Greater deployment confidence |
| Earlier configuration of production background jobs | More reliable scheduled notifications |

### Retrospective Outcome

Sprint 4 brought together the major Roommate OS modules into an integrated application with improved usability, security, and maintainability.

The final local testing results demonstrate that automated testing, coverage, and lint requirements were satisfied.

The development experience highlights the importance of continuous integration, meaningful automated tests, collaborative code review, incremental development, and maintaining documentation throughout the software development lifecycle.

Future development could extend external calendar synchronization, guest management, document storage, reservation functionality, and production notification operations.

**Last Updated:** December 7, 2026.

