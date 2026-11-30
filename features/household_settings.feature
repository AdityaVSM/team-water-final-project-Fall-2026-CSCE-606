Feature: Household and account settings
  As a roommate
  I want to manage household access and personal settings
  So that shared household information stays accurate and secure

  Background:
    Given a settings household with an admin and a roommate

  Scenario: An admin regenerates the invitation code
    When the settings admin regenerates the invitation code
    Then the old invitation code should be revoked

  Scenario: A regular roommate cannot regenerate invitation codes
    When the settings roommate tries to regenerate the invitation code
    Then the settings invitation code should remain unchanged

  Scenario: A roommate leaves a household
    When the settings roommate leaves the household
    Then that roommate should no longer be a member

  Scenario: The final admin must assign a successor before leaving
    When the settings admin tries to leave without a successor
    Then the settings admin should remain in the household

  Scenario: The final admin can transfer ownership and leave
    When the settings admin leaves with a valid successor
    Then the settings roommate should become an admin

  Scenario: The last member cannot leave a household
    Given the settings household has only its administrator
    When the settings admin tries to leave without a successor
    Then the settings admin should remain in the household

  Scenario: Save email notification preferences
    When the settings admin updates email notification preferences
    Then the notification preferences should be saved

  Scenario: Open notification preferences
    When the settings admin opens notification preferences
    Then the email notification settings should appear

  Scenario: Save a profile avatar
    When the settings admin changes their avatar
    Then the avatar selection should be saved

  Scenario: A chore creator removes their saved common chore
    Given the settings roommate has saved a common chore
    When the settings roommate removes the saved common chore
    Then the common chore should be removed

  Scenario: A different roommate cannot remove a saved common chore
    Given the settings admin has saved a common chore
    When the settings roommate tries to remove the saved common chore
    Then the common chore should remain available
