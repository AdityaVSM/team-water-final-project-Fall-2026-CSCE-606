Feature: Household membership security and invitations
  As a household administrator
  I want to manage members and invitations safely
  So that household access remains protected

  Background:
    Given a household security test group exists

  Scenario: Admin removes a roommate and revokes the old invitation code
    When the admin removes a regular roommate
    Then the roommate should be removed and the invitation code rotated

  Scenario: Regular members cannot remove roommates
    When a regular member tries to remove another roommate
    Then household member removal should be denied

  Scenario: Admin cannot remove themselves
    When the admin tries to remove their own membership
    Then the administrator should remain a member

  Scenario: Admin cannot remove another admin
    When the admin tries to remove a second administrator
    Then the second administrator should remain a member

  Scenario: Admin sends an invitation email
    When the admin invites a new roommate by email
    Then the invitation should be delivered with the household code

  Scenario: Invalid email invitations are rejected
    When the admin invites an invalid email address
    Then the invitation should be rejected

  Scenario: Existing household members cannot be invited again
    When the admin invites an existing roommate
    Then the existing roommate invitation should be rejected
