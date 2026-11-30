Feature: Household invitation validation
  As a roommate
  I want invalid invitations to be rejected clearly
  So that I know when an invitation cannot be used

  Background:
    Given a household named "Invite Test House" exists
    And I am logged in as "invite-test@example.com"

  Scenario: Reject an empty invitation code
    When I submit an empty household invitation code
    Then the household join form should reject the empty code

  Scenario: Explain an invalid invitation link
    When I open an invalid household invitation link
    Then I should see the expired invitation message
