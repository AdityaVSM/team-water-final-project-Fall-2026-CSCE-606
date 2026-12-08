
# ADR 0007: Database-Enforced Reservation Conflict Prevention

## Status

Accepted

## Context

Multiple household members may attempt to reserve the same resource for overlapping time periods.

Application-level availability checks alone cannot guarantee correctness when concurrent requests attempt to reserve the same resource.

## Decision

Use a combination of:

- Rails model validation.
- Resource-level database locking.
- Transactional reservation creation and updates.
- PostgreSQL GiST exclusion constraints.
- Database check constraints for valid reservation durations.

Reservation intervals use half-open time ranges, allowing one booking to begin exactly when another ends.

Application validation provides meaningful conflict information to users, while PostgreSQL provides a final integrity safeguard against concurrent conflicting writes.

## Alternatives Considered

- Application-level overlap validation alone.
- Fixed-duration booking slots.
- Manual reservation approval.

These alternatives either provide weaker concurrency protection or introduce unnecessary restrictions and interaction overhead.

## Consequences

### Benefits

- Prevents overlapping reservations at the database level.
- Protects against concurrent booking requests.
- Supports flexible reservation durations.
- Provides useful conflict feedback.

### Trade-offs

- Depends on PostgreSQL-specific exclusion constraints.
- Requires the `btree_gist` PostgreSQL extension.
- Concurrent database conflicts require appropriate error handling.

## Implementation Evidence

- [PR #94](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/94)
- [Resource Reservations Documentation](../resource-reservations.md)
- `app/models/reservation.rb`
- `db/schema.rb`
- `spec/models/reservation_concurrency_spec.rb`
