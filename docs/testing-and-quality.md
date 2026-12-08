# Roommate OS — Testing, Quality Assurance, and Definition of Done

## 1. Overview

Roommate OS uses automated testing and code quality checks to verify its functionality, security, and reliability.

The project uses:

- **RSpec:** Unit, model, service, and request tests.
- **Cucumber:** Behavior-driven acceptance tests.
- **SimpleCov:** Code coverage measurement.
- **RuboCop:** Ruby static analysis and style verification.
- **GitHub Actions:** Automated test execution for pull requests and changes to `main`.

The project's final Definition of Done requires passing tests, adequate coverage, code quality compliance, reviewed changes, and production deployment.

The team must maintain **at least 90% RSpec line coverage, 90% Cucumber line coverage, and 90% combined line coverage** throughout development and final integration.

## 2. Testing Strategy

### RSpec

RSpec tests verify the application's internal functionality, including model validations, controller behavior, service calculations, authorization, and error handling.

Important areas include:

- User authentication and household membership
- Household access restrictions and invitations
- Chore creation, assignment, recurring schedules, and completion
- Calendar scheduling, Day/Week/Month timescale views, `.ics` schedule parsing (`IcsScheduleParser`), and recurrence
- Personal event management, `.ics` schedule visibility toggling, and shared resource reservations
- Expense splitting, recurring expenses, analytics, and payment tracking
- Inventory, activity history, and shopping list operations
- Household rule voting, amendments, House Hub vault, and residence map links
- Dashboard calculations, profile avatars (`ProfilesController`), and Light/Dark theme support
- Email notifications, in-app notifications, and preferences

RSpec tests are located in the `spec/` directory.

### Cucumber

Cucumber acceptance tests verify application behavior from a user's perspective.

Scenarios describe expected behavior using Given, When, and Then steps.

Acceptance coverage includes:

- **Happy paths:** Valid actions with expected successful outcomes.
- **Sad paths:** Invalid inputs, unauthorized actions, duplicate operations, and other failures.

Scenarios should be independent, executable, and understandable without knowledge of implementation details.

Executable Cucumber features are located in the `features/` directory, and their Ruby step definitions are located in `features/step_definitions/`.

### Expanded Acceptance Testing

During the final testing improvements on `feature/chore-completion`, additional Cucumber scenarios were introduced for:

- Personal event creation, editing, deletion, sharing, and access restrictions
- Household member removal and invitation security
- Household invitation email delivery
- Household administration, leaving, and successor reassignment
- Notification preferences and profile avatars
- Saved chore templates and chore validation
- Chore completion, duplicate-completion prevention, and completion history
- Calendar integration with completed chores and paid expenses
- Recurring expense generation and duplicate prevention
- Household activity notification delivery
- Household invitation validation
- Household rule permissions, voting restrictions, and House Hub vault management (`features/household_rules_security.feature`, `spec/requests/rules_spec.rb`)
- `.ics` schedule upload validation, DST/timezone recurrence (`DAILY`/`WEEKLY` + `INTERVAL`), Day/Week/Month views, and **Imported Schedules** toggle (`features/class_schedule.feature`, `spec/services/ics_schedule_parser_spec.rb`, `spec/models/class_schedule_spec.rb`, `spec/requests/class_schedules_spec.rb`, `spec/requests/calendar_class_schedules_spec.rb`, `spec/requests/calendar_timescale_views_spec.rb`)
- Profile avatar selection and Light/Dark theme support (`spec/requests/profiles_spec.rb`, `spec/requests/theme_spec.rb`)

These scenarios improve acceptance coverage of implemented workflows and provide regression protection for future development.

## 3. Running Automated Tests

### Prepare the Test Environment

Install project dependencies:

```bash
bundle install
```

Prepare the test database:

```bash
RAILS_ENV=test bin/rails db:prepare
```

### Run RSpec

```bash
bundle exec rspec
```

RSpec reports the number of examples, failures, and pending examples.

SimpleCov generates an RSpec coverage report at:

`coverage/rspec/index.html`

### Run Cucumber

```bash
bundle exec cucumber --publish-quiet
```

Cucumber reports executed scenarios and steps, including any failures.

The Cucumber coverage report is located at:

`coverage/cucumber/index.html`

Running only an individual feature file generates coverage for that subset of scenarios. Use the complete Cucumber suite when reporting overall acceptance-test coverage.

### Generate Combined Coverage

Run both RSpec and Cucumber before generating the combined report:

```bash
bundle exec rspec
bundle exec cucumber --publish-quiet
bundle exec ruby script/coverage_report.rb
```

The reporting script uses `SimpleCov.collate` to combine the result sets from both suites.

The combined report is generated under:

`coverage/combined/`

Coverage results must be generated from the same code revision to provide a meaningful combined measurement.

## 4. Code Quality Verification

Run RuboCop:

```bash
bundle exec rubocop
```

The final Definition of Done requires zero RuboCop offenses in models, controllers, helpers, and tests.

Any remaining offenses should be investigated and resolved or documented according to team policy.

Code quality should be verified again after integrating feature branches into `main`.

### Latest RuboCop Verification

On December 7, 2026, RuboCop was executed locally after completing the final quality cleanup and password recovery acceptance testing improvements.

```text
Inspecting 238 files
238 files inspected, no offenses detected
```

All 62 previously reported formatting offenses were resolved using safe RuboCop autocorrections.

The locally verified revision satisfies the project's code quality requirement of zero RuboCop offenses.

Historical code quality results are retained in Section 8 for comparison and traceability.

## 5. Continuous Integration

Roommate OS uses GitHub Actions for continuous integration.

The workflow is defined in:

`.github/workflows/ci.yml`

The workflow executes when:

- A pull request is opened or updated.
- Changes are pushed to `main`.

The workflow:

1. Checks out the repository.
2. Installs system dependencies.
3. Configures Ruby 3.4.10.
4. Starts PostgreSQL 18.
5. Prepares the test database.
6. Executes RSpec.
7. Executes Cucumber.

RuboCop and combined coverage generation are not currently explicit steps in this CI workflow. They must be verified separately unless the workflow is updated.

**GitHub Actions:** https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/actions

### Pull Request Quality Expectations

Before requesting a review, contributors should:

- Run the complete RSpec and Cucumber suites.
- Confirm both suites have at least 90% line coverage.
- Confirm that the new feature has appropriate happy-path and sad-path tests.
- Run RuboCop.
- Review coverage changes introduced by the new code.
- Update relevant user and technical documentation.
- Provide test evidence in the pull request description.

New functionality may increase the total executable line count and reduce coverage if corresponding tests are not included.

## 6. Final Quality Requirements

The final project rubric specifies the following requirements:

| Requirement | Passing Criterion |
|---|---|
| RSpec | All tests passing |
| Cucumber | All scenarios passing |
| RSpec line coverage | At least 90% |
| Cucumber line coverage | At least 90% |
| Combined line coverage | At least 90% |
| RuboCop | Zero offenses in the required code areas |
| Acceptance scenarios | Happy and sad paths |
| Production deployment | Working deployed Increment |
| Code reviews | Changes reviewed through pull requests |

An Increment meets the Definition of Done only when the required quality and deployment criteria have been verified.

Branch coverage is also recorded by SimpleCov as an additional measure of test thoroughness. The explicitly tracked 90% coverage targets in this document refer to line coverage.

## 7. Historical Testing Evidence

The Sprint 2 Review documents the following results from November 2, 2026:

| Metric | Sprint 2 Result |
|---|---|
| RSpec | 253 examples, 0 failures |
| Cucumber | 80 scenarios, 455 steps, all passed |
| RSpec line coverage | 96.06% |
| Cucumber line coverage | 91.10% |
| Combined line coverage | 97.09% |
| RuboCop | 121 files inspected, 0 offenses |

Source: [Sprint Review Documentation](sprint_docs/sprint_review.md).

These results describe the historical Sprint 2 revision. They do not establish coverage for the final submission revision.

## 8. Latest Testing Results

### 8.1 GitHub Actions Baseline — Main Branch

The following results were obtained from the successful GitHub Actions workflow on November 29, 2026, for `main`.

**Commit:** `764a578c739599ce7007f4a7a78162cd0345a6fc`

[GitHub Actions Verification](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/actions/runs/46297534139)

| Verification | Result | Status |
|---|---|---|
| RSpec | 366 examples, 0 failures | Passed |
| RSpec line coverage | 94.86% | Meets requirement |
| RSpec branch coverage | 80.28% | Informational |
| Cucumber | 82 scenarios, 82 passed | Passed |
| Cucumber steps | 492 steps, 492 passed | Passed |
| Cucumber line coverage | 79.16% | Below requirement on this revision |
| Cucumber branch coverage | 53.86% | Informational |
| Combined line coverage | Not verified in this run | Pending |
| RuboCop offenses | Not checked by this workflow | Pending |
| Production smoke test | Not verified by this workflow | Pending |

All RSpec examples and Cucumber scenarios passed on this revision. However, the Cucumber line coverage was below the required 90% threshold, motivating the subsequent acceptance-test expansion.

These values represent the historical `main` baseline and should not be confused with the newer feature-branch results.

### 8.2 Latest Local Quality Verification — Feature Branch

**Date:** November 29, 2026

**Branch:** `feature/chore-completion`

**Verification method:** Local WSL execution of the complete RSpec and Cucumber test suites, combined SimpleCov coverage generation, and RuboCop.

**Related Pull Request:** [PR #83 — Chore Completion and Acceptance Testing](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/83)

| Verification | Result | Status |
|---|---|---|
| RSpec | 382 examples, 0 failures | Passed |
| RSpec line coverage | **94.87%** (1,575 / 1,660) | Meets requirement |
| RSpec branch coverage | 80.76% | Informational |
| Cucumber | 150 scenarios, 150 passed | Passed |
| Cucumber steps | 744 steps, 744 passed | Passed |
| Cucumber line coverage | **91.68%** (1,522 / 1,660) | Meets requirement |
| Cucumber branch coverage | 71.34% | Informational |
| Combined line coverage | **97.10%** (1,612 / 1,660) | Meets requirement |
| Combined branch coverage | 85.38% | Informational |
| RuboCop | 168 files inspected, 0 offenses | Passed |
| Production deployment | Feature branch not yet confirmed deployed | Pending |

**Commands executed:**

```bash
bundle exec rspec
bundle exec cucumber --publish-quiet
bundle exec ruby script/coverage_report.rb
bundle exec rubocop
```

All 382 RSpec examples and 150 Cucumber scenarios passed successfully.

Both test suites independently exceeded the required 90% line coverage threshold. Combined coverage reached 97.10%, and RuboCop reported zero offenses across 168 inspected files.

These results establish that the locally tested feature-branch revision satisfies the automated testing and code-quality requirements.

The results must be reverified after PR #83 is merged into `main`, since integration with other changes may affect coverage and test behavior.

### 8.3 Acceptance Coverage Improvement

The acceptance-testing improvements increased Cucumber coverage as follows:

| Metric | Initial Result | Updated Result |
|---|---:|---:|
| Scenarios passed | 82 | 150 |
| Steps passed | 492 | 744 |
| Lines covered | 1,243 | 1,522 |
| Total executable lines | 1,660 | 1,660 |
| Cucumber line coverage | 74.87% | **91.68%** |
| Cucumber branch coverage | 52.11% | 71.34% |

The comparison uses the original local Cucumber baseline from `feature/chore-completion`, rather than the earlier GitHub Actions `main` baseline.

This represents an improvement of **16.81 percentage points in Cucumber line coverage**, with 279 additional application lines exercised.

The expanded tests include household security, personal events, chore completion, calendar integration, recurring expenses, notification delivery, and household rule permissions.

### 8.4 Quality Assessment and Remaining Verification

Roommate OS has undergone continuous automated testing and quality verification throughout its development sprints.

The final local quality cleanup achieved:

- 667 passing RSpec examples.
- 215 passing Cucumber scenarios.
- 1,107 passing Cucumber steps.
- 95.85% RSpec line coverage.
- 90.71% Cucumber line coverage.
- 97.46% combined line coverage.
- Zero RuboCop offenses across 238 inspected files.

These results demonstrate that the locally tested revision meets the project's documented automated testing and code quality requirements.

The final release process requires:

1. Verification that the quality cleanup changes are integrated into `main`.
2. Successful continuous integration execution on the final revision.
3. Confirmation that the deployed Heroku release corresponds to the intended application revision.
4. Production smoke testing of the major user-facing workflows.
5. Synchronization of the README, user guide, system design, and Sprint 4 documentation with the final implementation.

The GitHub Actions workflow executes RSpec and Cucumber automatically. Combined coverage and RuboCop verification are currently performed separately.

Detailed final local verification results are provided in Section 8.7.

### 8.5 Production Smoke Test

After the final deployment, verify that:

- The application opens successfully.
- Registration and login work.
- Household creation and invitations work.
- Administrators can manage members and invitation codes.
- Chores can be created and assigned.
- Chores can be marked complete, and history is preserved.
- Expense splitting and payment tracking work.
- Recurring expenses generate correctly.
- Calendar activities are displayed correctly.
- Completed chores and fully paid bills are handled correctly in the calendar.
- Personal events respect visibility and sharing permissions.
- Inventory and shopping lists work.
- Household rules and voting work.
- Notification preferences and email delivery are configured correctly.
- Users cannot access households they do not belong to.

Additional functionality should be tested when its implementation has been merged and deployed.

### 8.6 Integrated Main Branch Verification (December 6, 2026)

Executed locally on integrated `main` (`38a86d5`) after merging all Sprint 4 PRs including House Hub/Vault (#68), Dark Mode (#74), Calendar `.ics` Import & Timescale Views (#86), Timezone & Toggle Rename Fix (#93), Resource Reservations (#94), Household Deletion (#95), Notification Settings (#99), and Household History & Rename (#104):

| Verification | Result | Status |
|---|---|---|
| RSpec | 667 examples, 0 failures | Passed |
| RSpec line coverage | **95.85%** (2,497 / 2,605) | Meets requirement |
| RSpec branch coverage | 83.04% (730 / 879) | Informational |
| Cucumber | 210 scenarios, 210 passed | Passed |
| Cucumber steps | 1,087 steps, 1,087 passed | Passed |
| Cucumber line coverage | **89.55%** (2,333 / 2,605) | Slightly below 90% on combined `main` |
| Cucumber branch coverage | 71.55% (629 / 879) | Informational |
| Combined line coverage | **97.46%** (2,539 / 2,605) | Meets requirement |
| Combined branch coverage | 86.68% (762 / 879) | Informational |
| RuboCop | 237 files inspected, 62 offenses detected (34 autocorrectable) | Cleanup needed in newer files |

*Note:* All 24 scenarios in `features/class_schedule.feature` and all specs for `IcsScheduleParser`, `ClassSchedule`, `ClassSchedulesController`, `RulesController`, `ProfilesController`, and theme toggling passed cleanly in this run. Global `main` Cucumber line coverage stands at 89.55% following later feature merges and needs ~12 more covered lines in Cucumber to re-cross the 90% threshold.

### 8.7 Final Quality Cleanup and Password Recovery Acceptance Testing

**Date:** December 7, 2026

**Verification environment:** Local Ubuntu environment using Windows Subsystem for Linux (WSL).

**Branch:** `fix/final-quality-cleanup`

Following the integration of the final application features, the team identified two remaining quality concerns:

- Cucumber line coverage was slightly below the required 90% threshold.
- RuboCop reported 62 formatting-related offenses.

To address these concerns, additional acceptance scenarios were implemented for password recovery, and safe RuboCop autocorrections were applied.

#### Acceptance Testing Improvements

Five additional Cucumber scenarios were introduced in:

- `features/password_recovery.feature`
- `features/step_definitions/password_recovery_steps.rb`

The scenarios verify:

1. Password reset email delivery to registered users.
2. Privacy-preserving responses for unknown email addresses.
3. Successful password resets and invalidation of used reset tokens.
4. Rejection of mismatched passwords.
5. Rejection of invalid password reset links.

These scenarios strengthen acceptance coverage of account recovery, authentication security, and invalid-input handling.

#### Code Quality Improvements

The existing RuboCop offenses involved the following formatting rules:

- `Layout/SpaceInsideArrayLiteralBrackets`
- `Layout/TrailingEmptyLines`
- `Layout/EmptyLinesAroundBlockBody`

Safe autocorrections were applied using:

```bash
bundle exec rubocop -a
```

The corrections resolved all reported offenses without requiring changes to application business logic.

#### Latest Local Regression Testing Results

| Verification Metric | Result | Status |
|---|---|---|
| RSpec examples | 667 | Passed |
| RSpec failures | 0 | Passed |
| RSpec line coverage | 95.85% (2,497 / 2,605) | Meets requirement |
| RSpec branch coverage | 83.04% (730 / 879) | Informational |
| Cucumber scenarios | 215 | Passed |
| Cucumber scenarios passed | 215 | Passed |
| Cucumber steps | 1,107 | Passed |
| Cucumber steps passed | 1,107 | Passed |
| Cucumber line coverage | 90.71% (2,363 / 2,605) | Meets requirement |
| Cucumber branch coverage | 72.35% (636 / 879) | Informational |
| Combined line coverage | 97.46% (2,539 / 2,605) | Meets requirement |
| Combined branch coverage | 86.68% (762 / 879) | Informational |
| RuboCop files inspected | 238 | Passed |
| RuboCop offenses | 0 | Meets requirement |

#### Quality Improvement Comparison

| Metric | Before Cleanup | After Cleanup |
|---|---:|---:|
| RSpec examples | 667 | 667 |
| RSpec failures | 0 | 0 |
| Cucumber scenarios | 210 | 215 |
| Cucumber steps | 1,087 | 1,107 |
| RSpec line coverage | 95.85% | 95.85% |
| Cucumber line coverage | 89.55% | 90.71% |
| Cucumber branch coverage | 71.55% | 72.35% |
| Combined line coverage | 97.46% | 97.46% |
| Combined branch coverage | 86.68% | 86.68% |
| RuboCop offenses | 62 | 0 |

The additional acceptance scenarios increased Cucumber line coverage by 1.16 percentage points and exercised 30 additional executable application lines.

All automated tests passed, all three line coverage measurements exceeded the required 90% threshold, and no RuboCop offenses remained.

#### Verification Commands

The complete regression suite was executed using:

```bash
rm -rf coverage
bundle exec rspec
bundle exec cucumber --publish-quiet
bundle exec ruby script/coverage_report.rb
bundle exec rubocop
```

Coverage reports were generated at:

- `coverage/rspec/index.html`
- `coverage/cucumber/index.html`
- `coverage/combined/index.html`

#### Quality Assessment

The locally tested cleanup branch satisfies all documented automated testing, line coverage, and RuboCop requirements.

Final integration, peer review, GitHub Actions verification, and production deployment verification are tracked separately. These local results must not be interpreted as independent confirmation of production functionality.

## 9. Test Quality and Maintainability

Tests should follow the FIRST principles:

- **Fast:** Execute efficiently.
- **Independent:** Do not rely on the outcome of another test.
- **Repeatable:** Produce consistent results.
- **Self-validating:** Report success or failure automatically.
- **Timely:** Be created alongside or before implementation.

Acceptance scenarios should be clear, concise, and executable, generally containing three to eight steps.

The team should maintain descriptive test names, avoid ambiguous step definitions, and ensure assertions validate actual application behavior.

Passing tests alone do not guarantee complete functional coverage. Security boundaries, invalid input handling, recurring behavior, and integration between household modules must also be considered.

## 10. Definition of Done Checklist

Before marking an Increment complete:

- [ ] Implementation meets the user story acceptance criteria.
- [ ] Happy-path Cucumber scenarios are present and passing.
- [ ] Sad-path Cucumber scenarios are present and passing.
- [ ] RSpec tests are passing.
- [ ] RSpec line coverage is at least 90%.
- [ ] Cucumber line coverage is at least 90%.
- [ ] Combined line coverage is at least 90%.
- [ ] No RuboCop offenses remain in required code areas.
- [ ] Changes are committed to an appropriately named branch.
- [ ] Pull request changes have been reviewed and approved.
- [ ] The Increment is deployed to production.
- [ ] The deployed functionality has been verified.
- [ ] User stories and supporting documentation are updated.
- [ ] Final test results are recorded using the integrated revision.

## 11. Documentation Maintenance Responsibilities

All team members are responsible for keeping testing evidence and documentation aligned with their implementation work.

When adding or modifying functionality:

- **`README.md`:** Update the project overview, feature summary, and relevant documentation links.
- **`docs/user-guide.md`:** Document user-facing functionality, workflows, and instructions.
- **`docs/technical-setup.md`:** Update setup, environment configuration, testing, and deployment instructions when needed.
- **`docs/design.md`:** Update architecture, model relationships, integrations, and significant technical decisions.
- **`docs/adr/`:** Add or update records for important architecture decisions.
- **`docs/sprint_docs/`:** Record sprint planning, progress, review results, retrospective outcomes, and Scrum evidence.
- **`docs/backlog.md` and `docs/user_stories.md`:** Keep feature scope and implementation status accurate.
- **`docs/testing-and-quality.md`:** Record verified test results, coverage changes, and code quality evidence.

Teammates should update the relevant documentation as part of their feature work rather than postponing all documentation until final submission.

Test figures must be associated with the branch or commit where they were measured. Results from older revisions must not be presented as evidence for the final integrated application.

## 12. References

- [Technical Setup and Deployment Guide](technical-setup.md)
- [User Guide](user-guide.md)
- [Sprint Reviews](sprint_docs/sprint_review.md)
- [Architecture Decision Records](adr/README.md)
- [GitHub Project Board](https://github.com/orgs/tamu-edu-students/projects/203)
- [GitHub Actions](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/actions)
