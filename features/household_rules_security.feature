@rules_security
Feature: Household rules permissions and management
  As a household member
  I want voting and household settings to be protected
  So that only authorized actions change our agreements

  Background:
    Given a rules security household with two roommates

  Scenario: Open the rule proposal form
    When the rules admin opens the new rule form
    Then the rule proposal form should be available

  Scenario: View a proposed household rule
    Given a rules security proposal exists
    When the rules admin views the proposal
    Then the proposed rule details should be visible

  Scenario: Reject an invalid voting decision
    Given a rules security proposal exists
    When the other roommate submits an invalid vote
    Then the proposal should remain open without their vote

  Scenario: Reject votes after a proposal is approved
    Given a rules security proposal exists
    And the other roommate approves the proposal
    When that roommate votes again on the approved proposal
    Then the closed proposal should reject another vote

  Scenario: A proposed rule cannot be amended
    Given a rules security proposal exists
    When the rules admin tries to amend the proposed rule
    Then the amendment request should be rejected

  Scenario: A regular roommate cannot change household vault details
    When the rules roommate changes household vault details
    Then the unauthorized vault update should be rejected

  Scenario: An admin can update household vault details
    When the rules admin updates household vault details
    Then the household vault details should be saved

  Scenario: View the history of an approved rule
    Given a rules security proposal exists
    And the other roommate approves the proposal
    When the rules admin opens its revision history
    Then the approved rule history should be available
