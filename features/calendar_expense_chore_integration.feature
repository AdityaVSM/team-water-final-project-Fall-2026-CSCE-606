Feature: Expenses and chores on the household calendar
  As a roommate
  I want the calendar to reflect bills and chore completion
  So that I can see only responsibilities that still need attention

  Background:
    Given an expense dashboard household with two roommates

  Scenario: An upcoming bill appears on the household calendar
    When my roommate adds an Internet expense for 60 dollars through the app
    And I request the household calendar for the next two days
    Then the calendar should include the Internet expense
    And the calendar expense should have the correct amount

  Scenario: A fully paid expense disappears from the calendar
    Given my roommate has added an Internet expense
    When both roommates mark their Internet shares paid
    And I request the household calendar for the next two days
    Then the calendar should not include the Internet expense

  Scenario: An upcoming chore appears on the household calendar
    When I add "Clean kitchen" due in 1 days through the chores page
    And I request the household calendar for the next two days
    Then the calendar should include the Clean kitchen chore

  Scenario: Completing a chore removes it from the calendar
    Given I have added an assigned chore due tomorrow
    When I complete the calendar chore
    And I request the household calendar for the next two days
    Then the calendar should not include the Clean kitchen chore
