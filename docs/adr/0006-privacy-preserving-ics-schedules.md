# 0006: Privacy-preserving `.ics` schedule storage

**Status:** Accepted

## Context

Roommates asked to import academic and external `.ics` schedules (such as university portals like Howdy, Google Calendar, Apple Calendar, or Outlook) into Roommate OS so household members can coordinate around each other's busy hours on the shared calendar. Storing raw `.ics` files or importing original event titles, course codes, and room numbers would expose private academic or personal details to the entire household.

## Decision

In the context of calendar schedule import (Issues #84, #85; PRs #86, #93), we decided to parse uploaded `.ics` files in memory via `IcsScheduleParser` and persist only anonymized time intervals (`start_time` and `end_time` scoped to `user_id`) in the `class_schedules` table (`ClassSchedule`).

- Supported recurrences (`DAILY` and `WEEKLY` with positive `INTERVAL`, `COUNT`, `UNTIL`, and `EXDATE`) are expanded during import while preserving each `VEVENT`'s `TZID` across Daylight Saving Time transitions; unsupported frequencies (such as `MONTHLY` or `YEARLY`) are rejected explicitly.
- All records are validated before replacing the user's prior schedule inside a database transaction (`ClassSchedule.import_for_user`), preserving existing schedules on invalid uploads.
- On the calendar, entries render anonymously (without titles, course codes, or locations) and can be shown or hidden via the client/URL **Imported Schedules** toggle without excluding records from server payloads.

## Consequences

- Raw `.ics` files and sensitive event metadata are never written to disk or the database.
- Household views can group matching intervals across roommates cleanly without leaking course details.
- Users can toggle **Imported Schedules** on or off after month/week/day navigation without extra server fetches.
- Modifying or deleting individual imported events inside Roommate OS is intentionally unsupported; users re-upload a fresh `.ics` file or clear their imported schedule.
