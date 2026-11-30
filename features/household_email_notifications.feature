@notification_delivery
Feature: Household activity email notifications
  As a roommate
  I want to receive emails about household activities
  So that I stay informed about shared responsibilities

  Background:
    Given a household for notification delivery testing

  Scenario: A new expense emails the roommate who owes a share
    When the notification admin creates a shared expense
    Then the roommate should receive a new expense email

  Scenario: A new chore emails its assigned roommate
    When the notification admin assigns a chore to a roommate
    Then the roommate should receive a chore assignment email

  Scenario: A new household rule emails another member
    When the notification admin proposes a household rule
    Then the roommate should receive a rule proposal email

  Scenario: A new roommate joining emails existing members
    When a new roommate joins the notification household
    Then the existing members should receive joining emails
