
# ADR 0008: Centralized Household Activity History

## Status

Accepted

## Context

Roommate OS contains multiple collaborative modules where household members can create, modify, and remove shared information.

Without consolidated activity history, roommates may have difficulty understanding what changed, who performed an action, and when it occurred.

The application already contains dedicated inventory activity records.

## Decision

Implement centralized household activity logging using:

- HouseholdActivity for persistent activity records.
- HouseholdActivityLogger for reusable logging behavior.
- HouseholdActivityQuery for consolidated history retrieval.
- Existing InventoryActivity records for inventory-specific history.
- A household-scoped Activity History modal accessible through House Hub.

Relevant activity records are created alongside the associated application mutations.

Actor names and subject names are retained for historical reference.

Sensitive household values, including confidential vault information and invitation codes, are excluded from activity descriptions.

## Alternatives Considered

- Maintaining separate history interfaces for every application module.
- Duplicating existing inventory history into the centralized activity table.
- Relying exclusively on server logs.

These alternatives would increase duplication, reduce usability, or make household history difficult for users to access.

## Consequences

### Benefits

- Provides a unified household activity history.
- Improves transparency and accountability.
- Reuses existing inventory history.
- Centralizes logging and retrieval logic.
- Supports household-scoped search and category filtering.

### Trade-offs

- Additional database records are created during supported household activities.
- Historical activities cannot be fully reconstructed for periods before logging was enabled.
- Consolidated filtering and pagination currently involve in-memory processing.
- Activity history is not a complete tamper-proof compliance audit system.

## Implementation Evidence

- [Issue #22](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/22)
- [PR #104](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/104)
- `app/models/household_activity.rb`
- `app/services/household_activity_logger.rb`
- `app/services/household_activity_query.rb`
