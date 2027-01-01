Feature: Bugs found by exploratory testing (224203E Viduranga G.J.S.)
  Not part of the 180 test cases. Each scenario checks the correct behaviour
  and fails until the bug is fixed.

  # Check that the "View users" link on the Dashboard opens the Users page.
  Scenario: BUG-010 View users link opens the Users page
    Given I am logged in to the Admin app
    When I open "/admin/dashboard"
    Then the element "[data-testid='dashboard-total-users']" contains "2"
    When I click the "dashboard-link-users" button
    Then I am on "/admin/users"
