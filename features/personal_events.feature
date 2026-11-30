Feature: Personal event management
  As a roommate
  I want to manage private and shared personal events
  So that I can organize my schedule and share selected plans

  Background:
    Given a personal event household with two roommates

  Scenario: Create a private personal event
    When I create a private personal event
    Then the personal event should be saved privately
    And I should be able to view my personal event

  Scenario: Share a personal event with a roommate
    When I create a shared personal event
    Then the selected roommate should be invited
    And the roommate should be able to view the event

  Scenario: Reject sharing without selecting a roommate
    When I try to share an event without selecting a roommate
    Then the personal event should not be created

  Scenario: Reject sharing with someone outside the household
    When I try to share an event with an outsider
    Then the personal event should not be created

  Scenario: Update a personal event
    Given I have created a private personal event
    When I update my personal event
    Then the personal event should contain the updated details

  Scenario: Delete a personal event
    Given I have created a private personal event
    When I delete my personal event
    Then the personal event should be removed

  Scenario: Prevent a roommate from changing a shared event
    Given I have created a shared personal event
    When the invited roommate tries to edit or delete the event
    Then the personal event should remain unchanged

  Scenario: Prevent outsiders from viewing private events
    Given I have created a private personal event
    When an outsider tries to view the personal event
    Then the personal event should not be accessible

  Scenario: Open the form to create a personal event
    When I open the new personal event form
    Then the personal event creation form should appear

  Scenario: Open the form to edit my personal event
    Given I have created a private personal event
    When I open its edit page
    Then the personal event edit form should appear

  Scenario: Reject a personal event without a title
    When I submit a personal event without a title
    Then the invalid personal event should not be saved

  Scenario: Reject an invalid update to an existing personal event
    Given I have created a private personal event
    When I remove the title from my personal event
    Then the existing personal event should keep its original title

  Scenario: Changing a shared event to private removes its invitations
    Given I have created a shared personal event
    When I change the shared event to private
    Then the event should no longer be shared with roommates
