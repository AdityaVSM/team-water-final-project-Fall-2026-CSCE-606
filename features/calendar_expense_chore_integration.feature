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

  Scenario: Weekly recurring chores appear across weeks on the calendar
    Given I have a weekly recurring chore "Vacuum living room" due tomorrow
    When I request the household calendar for the next 20 days
    Then the calendar should include multiple occurrences of "Vacuum living room"

  Scenario: Monthly recurring chores appear across months on the calendar
    Given I have a monthly recurring chore "Replace air filter" due tomorrow
    When I request the household calendar for the next 45 days
    Then the calendar should include multiple occurrences of "Replace air filter"
