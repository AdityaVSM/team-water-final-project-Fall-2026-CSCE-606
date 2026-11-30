Feature: Recurring household expenses
  As a roommate
  I want recurring bills generated automatically
  So that regular expenses are not forgotten

  Background:
    Given a recurring expense household with two roommates

  Scenario Outline: Generate upcoming recurring bills
    Given a "<frequency>" recurring bill exists
    When I open the household expenses page
    Then the bill should generate its next occurrence
    And the generated bill should preserve the amount and participant shares

    Examples:
      | frequency |
      | weekly    |
      | biweekly  |
      | monthly   |
      | yearly    |

  Scenario: Reopening expenses does not duplicate generated bills
    Given a "weekly" recurring bill exists
    When I open the household expenses page twice
    Then the generated recurring bills should have unique due dates

  Scenario: Recurring bills require a due date
    When I submit a recurring bill without a due date
    Then the invalid recurring bill should not be saved
