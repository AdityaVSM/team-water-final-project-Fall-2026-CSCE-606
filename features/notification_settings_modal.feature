Feature: Notification settings from the household notification panel
  As a roommate
  I want to manage my email notification preferences from the notification panel
  So that I can update my settings without leaving my household page

  Background:
    Given a household for notification delivery testing

  Scenario: Notification settings are removed from the home page
    When I open the household selection page for notification settings
    Then the home page should not display notification settings

  Scenario: Notification settings are available from the household notification panel
    When I open the notification household dashboard
    Then the notification settings modal should be available
    And all three email notification options should be displayed

  Scenario: A roommate saves email notification preferences
    When I save notification preferences through the modal endpoint
    Then my updated notification preferences should be saved
    And the settings response should not redirect

  Scenario: Previously saved preferences are displayed
    Given I have previously saved email notification preferences
    When I open the notification household dashboard
    Then the notification modal should display my saved preferences

  Scenario: Regular household members can manage notification preferences
    Given I am logged in as "notification-member@example.com"
    When I open the notification household dashboard
    Then the notification settings modal should be available
