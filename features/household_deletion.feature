Feature: Delete a household
  As a household administrator
  I want to permanently delete my household
  So that households that are no longer needed can be removed

  Background:
    Given a household security test group exists

  Scenario: Admin successfully deletes a household
    When the administrator deletes the household
    Then the household should be permanently deleted
    And the household users should still exist

  Scenario: Regular members cannot delete a household
    When a regular member attempts to delete the household
    Then household deletion should be denied

  Scenario: Admin can delete a household after all roommates leave
    Given only the administrator remains in the household
    When the administrator deletes the household
    Then the household should be permanently deleted
