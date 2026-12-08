
# ADR 0009: Independent Email and In-App Notification Delivery

## Status

Accepted

## Context

Household members need to receive relevant updates about chores, expenses, inventory, and household activities.

Email delivery depends on external infrastructure, while in-app notifications can be stored and accessed directly within Roommate OS.

Users also require control over the types of emails they receive.

## Decision

Maintain separate email and in-app notification mechanisms.

Email notifications use Action Mailer, Active Job, and account-wide notification preferences.

In-app notifications use persistent Notification records associated with individual recipients and households.

Upcoming responsibility reminders are generated through a dedicated reminder service and job.

Reminder records use unique deduplication keys to prevent repeated notifications for the same responsibility, occurrence, and recipient.

## Alternatives Considered

- Email-only notifications.
- In-app-only notifications.
- A single preference setting controlling all notification mechanisms.

Separate delivery mechanisms allow users to customize email delivery without losing access to in-app notifications.

## Consequences

### Benefits

- Provides persistent in-app notification history.
- Supports independent email notification preferences.
- Reduces dependence on email for accessing household updates.
- Supports reusable notification dispatching logic.
- Prevents duplicate scheduled reminder records.

### Trade-offs

- Requires maintenance of separate notification mechanisms.
- Email delivery depends on external SMTP configuration.
- Automatic reminders require configured job scheduling.
- Production delivery must be verified independently of automated application tests.

## Implementation Evidence

- [PR #81](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/81)
- [PR #99](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/99)
- `app/models/notification.rb`
- `app/models/notification_preference.rb`
- `app/services/household_notification_dispatcher.rb`
- `app/services/in_app_notification_dispatcher.rb`
- `app/services/in_app_due_reminder_service.rb`
- `app/jobs/notification_reminder_job.rb`
