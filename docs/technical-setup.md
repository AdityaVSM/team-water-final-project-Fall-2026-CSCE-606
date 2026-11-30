# Roommate OS - Technical Setup and Deployment Guide

## 1. Overview

Roommate OS is a cloud-hosted household management application developed using Ruby on Rails and PostgreSQL. This guide explains how to clone the repository, configure a development environment, run automated tests, and deploy the application to Heroku.

**Repository:** https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606

**Live Application:** https://roommate-os-f05137c13f1c.herokuapp.com/

## 2. Technology Stack

| Component | Technology |
|---|---|
| Backend | Ruby on Rails 8.1.4 |
| Programming language | Ruby 3.4.10 |
| Database | PostgreSQL |
| Frontend | ERB, HTML, CSS, JavaScript, Stimulus |
| Web server | Puma |
| Unit and request testing | RSpec |
| Acceptance testing | Cucumber |
| Test coverage | SimpleCov |
| Hosting | Heroku |
| Production database | Heroku Postgres |
| Version control | Git and GitHub |

## 3. Prerequisites

Before installing the application, ensure that the following are available:

- Git
- Ruby 3.4.10
- Bundler
- PostgreSQL
- A supported development environment, such as Linux, macOS, or Windows with WSL2
- A web browser

For production deployment, additional requirements include:

- A Heroku account
- A Heroku application
- A provisioned Heroku PostgreSQL database
- An SMTP email provider
- Access to configure the deployment environment

## 4. Clone the Repository

Open a terminal and run:

```bash
git clone https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606.git
```

Navigate to the project directory:

```bash
cd team-water-final-project-Fall-2026-CSCE-606
```

Verify the required Ruby version:

```bash
ruby -v
```

The project uses Ruby 3.4.10.

If the installed version differs, install and activate the required version using your Ruby version manager.

## 5. Install Application Dependencies

Install the project's required Ruby gems:

```bash
bundle install
```

Bundler uses the repository's `Gemfile` and `Gemfile.lock` to install compatible dependencies.

Verify that dependencies are installed:

```bash
bundle check
```

If any dependency fails to install, confirm that PostgreSQL development libraries and the necessary build tools are available.

## 6. PostgreSQL Configuration

Roommate OS uses PostgreSQL in development, testing, and production.

The database configuration is defined in:

`config/database.yml`

The development and test databases are named:

- `roommate_os_development`
- `roommate_os_test`

### Start PostgreSQL

On an Ubuntu-based development environment:

```bash
sudo service postgresql start
```

Confirm that the PostgreSQL server is running and that the local PostgreSQL role has permission to create databases.

The default local configuration uses PostgreSQL's local connection settings. If necessary, configure an appropriate PostgreSQL role or connection credentials for your environment.

### Prepare the Database

Run:

```bash
bin/rails db:prepare
```

This prepares the database and applies the required schema and migrations.

### Verify the Database

```bash
bin/rails db:migrate:status
```

Migrations should be marked as applied.

## 7. Start the Development Server

Run:

```bash
bin/rails server
```

Open:

http://localhost:3000

The application should display its landing page.

### Initial Application Verification

1. Open the application in a browser.
2. Register a user account.
3. Log in.
4. Create a household.
5. Open the household dashboard.
6. Verify that the available household features can be accessed.

This confirms the basic application workflow and database connectivity.

## 8. Application Architecture

Roommate OS follows the Model-View-Controller (MVC) architectural pattern.

### Main Components

**Models:** Handle application data, validations, relationships, and domain logic.

**Controllers:** Process requests, enforce access permissions, and coordinate application workflows.

**Views:** Render user interfaces using ERB templates, HTML, CSS, and JavaScript.

**Services:** Implement reusable business logic, including calendar occurrence generation and expense balance calculations.

**Database:** PostgreSQL stores user accounts, households, memberships, chores, expenses, inventory, rules, and other domain information.

### Main Application Modules

- User authentication and profile management
- Household creation, membership, and invitations
- Household dashboards
- Chore assignment and scheduling
- Shared calendar and personal events
- Expense management and balance calculation
- Inventory and shopping lists
- Household rules and voting
- Notification preferences and email dispatching

Architectural diagrams and database relationships are maintained in the repository README. Architecture Decision Records are available in `docs/adr/`.

## 9. Automated Testing

Roommate OS uses RSpec and Cucumber for automated verification.

### Run RSpec Tests

```bash
bundle exec rspec
```

RSpec covers application components such as models, services, and request workflows.

### Run Cucumber Tests

```bash
bundle exec cucumber --publish-quiet
```

Cucumber verifies application behavior through executable acceptance scenarios.

### Generate Combined Coverage

After running the two suites:

```bash
bundle exec ruby script/coverage_report.rb
```

Coverage reports are generated under:

- `coverage/rspec/index.html`
- `coverage/cucumber/index.html`

The combined coverage process is provided through the repository's reporting script.

### Run RuboCop

```bash
bundle exec rubocop
```

Resolve relevant RuboCop offenses before considering an Increment complete.

### Quality Requirements

The project's Definition of Done requires:

- All automated tests passing
- RSpec coverage of at least 90%
- Cucumber coverage of at least 90%
- Combined coverage of at least 90%
- Zero RuboCop offenses in models, controllers, helpers, and tests
- Successful production deployment

Coverage results must be checked against actual execution reports rather than assumed from the presence of tests.

## 10. Continuous Integration

The repository contains a GitHub Actions workflow:

`.github/workflows/ci.yml`

The CI configuration provides automated checks for repository changes.

Developers should review CI execution results in the GitHub Actions tab before merging feature branches.

The project uses feature branches and pull requests for code development. Completed features should be reviewed and approved according to the team's workflow.

## 11. Heroku Deployment

Roommate OS is deployed using Heroku with Heroku Postgres for persistent application data.

### 11.1 Create a Heroku Application

1. Sign in to the Heroku Dashboard.
2. Select **New → Create new app**.
3. Enter a unique application name.
4. Choose the appropriate deployment region.
5. Create the application.

The resulting application URL typically uses the `herokuapp.com` domain.

### 11.2 Provision PostgreSQL

1. Open the Heroku application's Resources section.
2. Add a Heroku Postgres database.
3. Select a suitable database plan.
4. Confirm that the database is attached to the application.

Heroku supplies the database connection string through the `DATABASE_URL` configuration variable.

The production database configuration reads this variable in `config/database.yml`.

### 11.3 Connect GitHub

1. Open the application's Deploy section.
2. Select GitHub as the deployment method.
3. Authorize access if required.
4. Search for the Roommate OS repository.
5. Connect the repository.
6. Select the intended deployment branch.

The production release should correspond to reviewed and merged code.

### 11.4 Configure Environment Variables

Open the Heroku application's Settings section and select **Reveal Config Vars**.

Configure the following variables:

| Variable | Description |
|---|---|
| `APP_URL` | Public HTTPS URL of the application |
| `SMTP_ADDRESS` | SMTP server hostname |
| `SMTP_PORT` | SMTP port, commonly 587 |
| `SMTP_DOMAIN` | SMTP domain; optional, defaults to the application host |
| `SMTP_USERNAME` | SMTP account username |
| `SMTP_PASSWORD` | SMTP account password or application password |
| `MAIL_FROM` | Sender address used by application emails |
| `DATABASE_URL` | PostgreSQL connection URL, normally supplied by Heroku |

The production configuration requires `APP_URL` to be a valid HTTPS URL.

The production mailer uses SMTP authentication and STARTTLS.

Use an SMTP provider compatible with this configuration and its authentication requirements.

**Security:** Never commit passwords, SMTP credentials, Rails secrets, or production database credentials into the GitHub repository.

If application credentials are required, supply them securely through the deployment environment.

### 11.5 Configure Rails Secrets

Production Rails deployments require the appropriate application secrets or credentials.

Provide the necessary values through Heroku Config Vars, such as `RAILS_MASTER_KEY` when encrypted Rails credentials are used.

The master key must match the encrypted credentials in the deployed application and must never be committed publicly.

### 11.6 Deploy the Application

From the Heroku Deploy section:

1. Confirm that the correct GitHub repository is connected.
2. Select the intended branch.
3. Choose **Deploy Branch** for a manual deployment.
4. Review the build output and deployment result.

The application uses the repository's `Procfile`:

```procfile
web: bundle exec puma -C config/puma.rb
release: bin/rails db:migrate
```

The `web` process starts the Puma application server.

The `release` process applies database migrations as part of the Heroku release workflow.

### 11.7 Verify Deployment

After the deployment succeeds:

1. Open the Heroku application URL.
2. Confirm that the landing page loads.
3. Register or log in using a test account.
4. Create or join a household.
5. Open the dashboard.
6. Test household features.
7. Verify database-backed operations such as creating chores or expenses.
8. Check application logs if errors occur.

The application also exposes the standard Rails health-check endpoint:

`/up`

The health endpoint helps verify that the Rails application starts successfully.

A successful health response does not replace full end-to-end testing.

## 12. Production Troubleshooting

### Application Does Not Start

- Check Heroku application logs.
- Confirm all required production environment variables are present.
- Verify the PostgreSQL add-on is provisioned.
- Confirm application migrations completed.
- Check for missing Rails credentials.

### Database Connection Errors

- Verify that Heroku Postgres is attached.
- Confirm `DATABASE_URL` is available.
- Inspect database migration errors in the release logs.

### Authentication Problems

- Confirm migrations completed.
- Review session and authentication-related application errors.
- Check the application logs for failed requests.
- Verify authentication locally before redeploying.

### Email Delivery Problems

- Confirm the configured SMTP hostname, port, username, and password.
- Check whether the SMTP provider requires an application-specific password.
- Verify the sender address.
- Review logs for SMTP authentication or delivery errors.

### Assets or Pages Do Not Load Correctly

- Review the build output for asset compilation errors.
- Confirm the deployed commit includes the required assets.
- Check browser errors and application logs.

## 13. Production Safety and Maintenance

- Do not store production credentials in source control.
- Use HTTPS for the deployed application.
- Maintain database backups according to the selected Heroku Postgres plan.
- Review GitHub pull requests before deploying new application functionality.
- Keep application dependencies up to date.
- Run migrations as part of the deployment process.
- Monitor application errors and resolve regressions.
- Never run destructive database reset commands against production.

## 14. Relevant Project Files

| File or Directory | Purpose |
|---|---|
| `Gemfile` / `Gemfile.lock` | Ruby dependencies |
| `.ruby-version` | Required Ruby version |
| `config/database.yml` | Database configuration |
| `config/routes.rb` | Application routes |
| `config/environments/production.rb` | Production settings |
| `Procfile` | Heroku web and release processes |
| `app/models/` | Domain models |
| `app/controllers/` | Request handling |
| `app/views/` | Application UI |
| `app/services/` | Shared business logic |
| `db/migrate/` | Database migrations |
| `spec/` | RSpec tests |
| `features/` | Cucumber acceptance tests |
| `.github/workflows/ci.yml` | Continuous integration |
| `docs/adr/` | Architecture Decision Records |

## 15. Additional Resources

- [GitHub Repository](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606)
- [Project Board](https://github.com/orgs/tamu-edu-students/projects/203)
- [Sprint Insights](https://github.com/orgs/tamu-edu-students/projects/203/insights)
- [Architecture Decision Records](adr/README.md)
- [User Guide](user-guide.md)

---

*This document describes the repository's current architecture and deployment configuration. Deployment verification and quality metrics should be updated from actual build, test, and production evidence before final submission.*
