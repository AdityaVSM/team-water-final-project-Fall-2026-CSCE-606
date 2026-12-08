Feature: Password recovery
  As a registered user
  I want to reset my forgotten password
  So that I can regain access to my account

  Background:
    Given a registered user for password recovery

  Scenario: Request a password reset email
    When the user opens the password recovery page
    And requests a password reset using their registered email
    Then the user should receive a password reset email

  Scenario: Request a reset for an unknown email
    When the user requests a password reset using an unknown email
    Then no password recovery email should be sent
    And the response should not disclose whether the account exists

  Scenario: Successfully reset a password
    When the user opens a valid password reset link
    And submits a valid new password
    Then the user's password should be updated
    And the used password reset token should become invalid

  Scenario: Reject mismatched passwords
    When the user submits mismatched reset passwords
    Then the password reset should be rejected
    And the user's original password should remain valid

  Scenario: Reject an invalid password reset link
    When the user opens an invalid password reset link
    Then the user should be redirected to password recovery
