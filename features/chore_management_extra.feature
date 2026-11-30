Feature: Chore creation and saved templates
  As a household member
  I want to create, edit, and reuse chores safely
  So that household responsibilities stay organized

  Background:
    Given an expense dashboard household with two roommates

  Scenario: Select a built-in common chore
    When I open the chores page with the trash template
    Then the trash template should be available

  Scenario: Save a custom chore as a common chore
    When I create and save a custom common chore
    Then the saved common chore should be reusable

  Scenario: Do not duplicate a built-in common chore
    When I create a chore matching a built-in template
    Then no duplicate saved common chore should exist

  Scenario: Reject a chore without a title
    When I submit a chore without a title
    Then the invalid chore should not be saved

  Scenario: Reject an invalid reassignment
    Given I have a chore for editing
    When I update the chore with an invalid assignee
    Then the chore assignment should remain unchanged

  Scenario: Reject an invalid chore title update
    Given I have a chore for editing
    When I update the chore with an empty title
    Then the original chore title should remain

  Scenario: A regular member cannot delete another member's chore
    Given the household admin owns a chore
    When I try to delete the admin's chore
    Then the admin's chore should still exist
