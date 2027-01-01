Feature: Bugs found by exploratory testing (224060K Gunathilaka S.G.S.K.)
  Not part of the 180 test cases. Each scenario checks the correct behaviour
  and fails until the bug is fixed.

  # Check that a deactivated Client's old token is rejected by the Admin APIs with 401.
  Scenario: BUG-001 Deactivated Client's token is rejected by the Admin APIs
    Given the account nimal_01 is "Active"
    When I keep the current token of "nimal_01"
    And the account nimal_01 is "Inactive"
    And the kept token sends GET "/api/admin/users"
    Then the status code is 401
    And the message is "Your account is inactive. Please contact support."

  # Check that the Admin header shows "QA Training App" with the correct spelling.
  Scenario: BUG-002 Admin header shows the correct application name
    Given I am logged in to the Admin app
    When I open "/admin/dashboard"
    Then the element ".navbar-brand" contains "QA Training App"
