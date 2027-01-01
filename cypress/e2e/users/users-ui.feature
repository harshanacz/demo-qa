Feature: Users and Dashboard UI (224203E Viduranga G.J.S.)
  Scenarios run in order and share the same data.

  Background:
    Given I am logged in to the Admin app

  # Check that the user list shows the right columns, status badges and action buttons.
  Scenario: TC_USER_UI_01 Verify user list columns and badges
    Given the account nimal_01 is "Inactive"
    When I open "/admin/users"
    Then the users table has the headers "Username,Full Name,Email,Registered,Status"
    And column 1 of the users table is "user,nimal_01" in any order
    And the row of "user@qatraining.local" contains "Deactivate"
    And the row of "nimal_01" contains "Activate"
    And the element "#users-body .status-active" contains "Active"
    And the element "#users-body .status-inactive" contains "Inactive"

  # Check that users can be searched by username and by email.
  Scenario: TC_USER_UI_02 Verify search users
    When I open "/admin/users"
    And I search the user list for "NIMAL"
    Then column 1 of the users table is "nimal_01" in order
    When I search the user list for "qatraining"
    Then column 1 of the users table is "user" in order

  # Check that the status filter works for All, Active and Inactive.
  Scenario: TC_USER_UI_03 Verify filter by status
    Given the account nimal_01 is "Active"
    When I open "/admin/users"
    Then the "status" list shows "All"
    When I choose "Active" in the "status" list
    And I click the "user-search-button" button
    Then column 1 of the users table is "user,nimal_01" in any order
    When I choose "Inactive" in the "status" list
    And I click the "user-search-button" button
    Then the users table shows "No users found"
    When I choose "All" in the "status" list
    And I click the "user-search-button" button
    Then column 1 of the users table is "user,nimal_01" in any order

  # Check that the newest user is first, and the Username header sorts up and down.
  Scenario: TC_USER_UI_04 Verify default sort and username sort
    When I open "/admin/users"
    Then column 1 of the users table is "nimal_01,user" in order
    When I click the "Username" column header
    Then column 1 of the users table is "nimal_01,user" in order
    When I click the "Username" column header
    Then column 1 of the users table is "user,nimal_01" in order

  # Check that "No users found" is shown when a search has no matches.
  Scenario: TC_USER_UI_05 Verify no users message
    When I open "/admin/users"
    And I search the user list for "zzzzzz"
    Then the users table shows "No users found"

  # Check that Deactivate shows a confirmation box and changes nothing before OK is clicked.
  Scenario: TC_USER_UI_06 Verify deactivate confirmation prompt
    Given the account nimal_01 is "Active"
    When I open "/admin/users"
    And I click "Deactivate" on the row of "nimal_01"
    Then the element "[data-testid='confirm-message']" contains "Are you sure you want to deactivate nimal_01?"
    And the element "[data-testid='confirm-ok']" is shown
    And the element "[data-testid='confirm-cancel']" is shown
    And the account nimal_01 has status "ACTIVE"

  # Check that clicking OK deactivates the user and shows the Inactive badge.
  Scenario: TC_USER_UI_07 Verify deactivate confirmed
    Given the account nimal_01 is "Active"
    When I open "/admin/users"
    And I click "Deactivate" on the row of "nimal_01"
    And I click OK in the confirmation prompt
    Then the page shows "User deactivated successfully."
    And the row of "nimal_01" contains "Inactive"
    And the row of "nimal_01" contains "Activate"

  # Check that clicking Cancel keeps the user active. Fails because of BUG-009.
  Scenario: TC_USER_UI_08 Verify deactivate cancelled
    Given the account nimal_01 is "Active"
    When I open "/admin/users"
    And I click "Deactivate" on the row of "nimal_01"
    And I click Cancel in the confirmation prompt
    And I wait for the page to settle
    And I reload the page
    Then the row of "nimal_01" contains "Deactivate"
    And the account nimal_01 has status "ACTIVE"

  # Check that activating a user works at once, without a confirmation box.
  Scenario: TC_USER_UI_09 Verify activate without confirmation
    Given the account nimal_01 is "Inactive"
    When I open "/admin/users"
    And I click "Activate" on the row of "nimal_01"
    Then the element "[data-testid='confirm-ok']" does not exist or is hidden
    And the page shows "User activated successfully."
    And the row of "nimal_01" contains "Deactivate"

  # Check that a logged-in Client is logged out after being deactivated.
  Scenario: TC_USER_UI_10 Verify logged-in client session ended by deactivation
    Given the account nimal_01 is "Active"
    And I am logged in to the Client app as "nimal_01"
    When I open "/client/purchases"
    # The Admin action from "browser A" is done through the API.
    Given the account nimal_01 is "Inactive"
    When I reload the page
    Then I am on "/client/login"
    And the page shows "Your account is inactive. Please contact support."

  # Check that plants can still be viewed as a guest when the Client's account is inactive.
  Scenario: TC_USER_UI_11 Verify inactive client browses as Guest
    Given the account nimal_01 is "Inactive"
    When I open "/client/plants"
    And I click the element "#plant-grid a[href='/client/plants/2']"
    Then the element "#plant-name" contains "Basil"
    And the element "[data-testid='header-login']" is shown
    And the element "[data-testid='header-register']" is shown

  # Check that the sales of an inactive Client are still shown in the Sales list.
  Scenario: TC_USER_UI_12 Verify inactive client sales still in Admin list
    Given the account nimal_01 is "Inactive"
    When I open "/admin/sales"
    And I search the sale list for "nimal_01"
    Then column 1 of the sales table is "Mint" in order
    And the row of "Mint" contains "nimal_01"

  # Check that the Dashboard shows the correct counts and revenue.
  Scenario: TC_USER_UI_13 Verify Dashboard summary counts
    Given the account nimal_01 is "Active"
    When I open "/admin/dashboard"
    Then the dashboard shows these counts
      | dashboard-main-categories | 3     |
      | dashboard-sub-categories  | 3     |
      | dashboard-total-plants    | 16    |
      | dashboard-low-stock       | 3     |
      | dashboard-total-sales     | 3     |
      | dashboard-total-revenue   | 26.00 |
      | dashboard-total-users     | 2     |
      | dashboard-active-users    | 2     |
      | dashboard-inactive-users  | 0     |

  # Check that the Dashboard counts match the totals on the list pages.
  Scenario: TC_USER_UI_14 Verify Dashboard counts match lists
    When I open "/admin/dashboard"
    Then the dashboard shows these counts
      | dashboard-main-categories | 3  |
      | dashboard-sub-categories  | 3  |
      | dashboard-total-plants    | 16 |
      | dashboard-total-sales     | 3  |
      | dashboard-total-users     | 2  |
    When I open "/admin/categories"
    Then the element "#list-summary" contains "of 6"
    When I open "/admin/plants"
    Then the element "#list-summary" contains "of 16"
    When I open "/admin/sales"
    Then the element "#list-summary" contains "of 3"
    When I open "/admin/users"
    Then the element "#list-summary" contains "of 2"

  # Check that only the menu item of the open page is highlighted.
  Scenario: TC_USER_UI_15 Verify navigation highlights active page
    When I open "/admin/dashboard"
    Then only the menu item "Dashboard" is highlighted
    When I click "Users" in the menu
    Then only the menu item "Users" is highlighted
