@us05
Feature: Complete household chores
  As a roommate
  I want to mark assigned chores as complete
  So that my household can track completed responsibilities

  Background:
    Given a chore completion household with two roommates

  Scenario: An assigned roommate completes a chore
    Given an unfinished one-time chore exists
    When the assigned roommate completes the chore
    Then one completion record should be saved for that roommate

  Scenario: Completing the same chore twice does not duplicate history
    Given an unfinished one-time chore exists
    When the assigned roommate completes the chore twice
    Then only one chore completion should exist

  Scenario: An unassigned roommate cannot complete a chore
    Given an unfinished one-time chore exists
    When an unassigned roommate attempts to complete it
    Then the request should be forbidden and the chore remain unfinished

  Scenario: A completed chore appears in completion history
    Given an unfinished one-time chore exists
    When the assigned roommate completes the chore
    And the roommate opens the completed chores history
    Then the completed chore should appear in history

  Scenario: Completing a chore removes its occurrence from the calendar
    Given an unfinished one-time chore exists
    When the assigned roommate completes the chore
    Then its completed occurrence should disappear from the calendar

  Scenario: Completing one recurring occurrence preserves future occurrences
    Given a daily recurring chore exists
    When the assigned roommate completes the chore
    Then the current occurrence should be completed
    And a future recurring occurrence should remain scheduled
