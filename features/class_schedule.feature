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

  Scenario: Toggling class schedules back on after navigation reveals them
    Given "alice@example.com" has uploaded a class schedule from 9:10 to 10:00 on "2026-11-10"
    When I view my personal calendar for "2026-11" with class schedules toggled off
    Then I should not see "Class Hours" on the calendar
    When I navigate to month "2026-11" with class schedules toggled back on
    Then I should see "Class Hours" on my personal calendar

  Scenario: Reject upload without selecting a file
    When I attempt to upload a class schedule without choosing a file
    Then I should see an alert "Please select an .ics file to upload."

  Scenario: Reject upload with an invalid file type
    When I attempt to upload a non-ics file named "notes.txt"
    Then I should see an alert "Invalid file type. Please upload a .ics calendar file."

  Scenario: Reject upload when file is empty
    When I attempt to upload an empty .ics file
    Then I should see an alert "The uploaded file is empty. Please upload a valid .ics calendar file."

  Scenario: Reject upload when file has no calendar events
    When I attempt to upload an .ics file containing no events
    Then I should see an alert "No valid class schedule events found in the uploaded file."

  Scenario: Reject upload when file exceeds size limit
    When I attempt to upload an oversized .ics file
    Then I should see an alert "File is too large. Maximum allowed size is 5 MB."

  Scenario: Handle malformed calendar dates without losing existing schedule
    Given "alice@example.com" has uploaded a class schedule from 9:10 to 10:00 on "2026-11-10"
    When I attempt to upload an .ics file with malformed dates
    Then I should see an alert containing "Malformed calendar data"
    And "alice@example.com" should still have a class schedule on "2026-11-10"

  Scenario: Handle unsupported recurrence frequency without losing existing schedule
    Given "alice@example.com" has uploaded a class schedule from 9:10 to 10:00 on "2026-11-10"
    When I attempt to upload an .ics file with unsupported recurrence "FREQ=YEARLY"
    Then I should see an alert containing "Unsupported recurrence rule in .ics file"
    And "alice@example.com" should still have a class schedule on "2026-11-10"

  Scenario: Clear an existing class schedule
    Given "alice@example.com" has uploaded a class schedule from 9:10 to 10:00 on "2026-11-10"
    When I clear my uploaded class schedule
    Then I should see a notice "Cleared your uploaded class schedule."
    And "alice@example.com" should have no class schedules

  Scenario: Bi-weekly recurring class appears only on alternating weeks
    When I upload a bi-weekly .ics class schedule for Mondays starting "2026-11-02"
    Then I should see class hours on "2026-11-02" and "2026-11-16"
    And I should not see class hours on "2026-11-09" or "2026-11-23"

  Scenario: View personal calendar in day view timescale
    Given "alice@example.com" has uploaded a class schedule from 9:10 to 10:00 on "2026-11-10"
    When I view my personal calendar in "day" view on "2026-11-10"
    Then I should see the day view header for "Tuesday, November 10, 2026"
    And I should see timed class hours in the day view

  Scenario: View personal calendar in week view timescale
    Given "alice@example.com" has uploaded a class schedule from 9:10 to 10:00 on "2026-11-10"
    When I view my personal calendar in "week" view on "2026-11-10"
    Then I should see 7 day columns in the week view
    And I should see timed class hours in the week view

  Scenario: Calendar navigation buttons navigate periods
    When I navigate to the calendar with period "day" and date "2026-11-10"
    Then the previous day link should target "2026-11-09"
    And the next day link should target "2026-11-11"
    When I navigate to the calendar with period "week" and date "2026-11-10"
    Then the previous week link should target "2026-11-03"
    And the next week link should target "2026-11-17"
    When I navigate to the calendar with period "month" and date "2026-11-10"
    Then the previous month link should target "2026-10"
    And the next month link should target "2026-12"

  Scenario: Reject upload when DTEND is before DTSTART
    When I attempt to upload an .ics file with DTEND before DTSTART
    Then I should see an alert containing "Malformed calendar data"

  Scenario: Upload schedule with EXDATE exception and verify excluded date
    When I upload a schedule for Mondays and Wednesdays with Wednesday "2026-11-04" excluded
    Then I should see class hours on "2026-11-02"
    And I should not see class hours on "2026-11-04"

  Scenario: Upload single non-recurring class event with DURATION
    When I upload a single class event with duration of 50 minutes on "2026-11-05"
    Then I should see "Class Hours" on my personal calendar

  Scenario: Upload daily recurring class with INTERVAL
    When I upload a daily class schedule with interval 2 on "2026-11-01"
    Then I should see class hours on "2026-11-01" and "2026-11-03"

  Scenario: Today timescale view in personal calendar
    When I view my personal calendar in "today" view
    Then I should see today in the calendar period title

  Scenario: Overlapping timed classes layout in day view
    Given "alice@example.com" has uploaded a class schedule from 9:10 to 10:00 on "2026-11-10"
    And "alice@example.com" has uploaded a class schedule from 9:30 to 10:20 on "2026-11-10"
    When I view my personal calendar in "day" view on "2026-11-10"
    Then I should see multiple event clusters in the day view

  Scenario: Week view spanning across month boundaries
    When I view my personal calendar in "week" view on "2026-10-31"
    Then I should see a cross-month week header
