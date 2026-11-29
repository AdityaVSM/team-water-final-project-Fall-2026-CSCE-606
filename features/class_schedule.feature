Feature: Shared and personal class schedule via .ics upload
  As a student roommate
  I want to upload my .ics class schedule from Howdy
  So that my roommates and I can see each other's class hours on the calendar without exposing private course codes

  Background:
    Given a household named "Aggie Villa" exists
    And I am logged in as "alice@example.com"
    And I am a member of "Aggie Villa"

  Scenario: Upload an .ics file and view class hours on personal calendar
    When I upload an .ics class schedule for November 2026
    Then I should see "Class Hours" on my personal calendar
    And I should not see course codes like "CSCE 606" on the calendar

  Scenario: Roommates view class hours on the household calendar
    Given "alice@example.com" has uploaded a class schedule from 9:10 to 10:00 on "2026-11-10"
    When I am logged in as "bob@example.com"
    And I am a member of "Aggie Villa"
    And I view the household calendar for "Aggie Villa" for "2026-11"
    Then I should see "Class Hours - Alice" on the household calendar

  Scenario: Two roommates sharing the exact same class hours are grouped together
    Given "alice@example.com" has uploaded a class schedule from 9:10 to 10:00 on "2026-11-10"
    And I am logged in as "bob@example.com"
    And I am a member of "Aggie Villa"
    And "bob@example.com" has uploaded a class schedule from 9:10 to 10:00 on "2026-11-10"
    When I view the household calendar for "Aggie Villa" for "2026-11"
    Then I should see "Class Hours - Alice, Bob" on the household calendar

  Scenario: Toggling off class schedules hides them from the calendar
    Given "alice@example.com" has uploaded a class schedule from 9:10 to 10:00 on "2026-11-10"
    When I view my personal calendar for "2026-11" with class schedules toggled off
    Then I should not see "Class Hours" on the calendar
