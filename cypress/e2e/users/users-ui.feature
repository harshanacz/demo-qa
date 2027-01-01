Feature: Users and Dashboard UI (224203E Viduranga G.J.S.)
  Scenarios run in order and share the same data.

  Background:
    Given I am logged in to the Admin app

  Scenario: TC_USER_UI_01 Verify user list columns and badges
    Given the account nimal_01 is "Inactive"
    When I open "/admin/users"
    Then the users table has the headers "Username,Full Name,Email,Registered,Status"
    And column 1 of the users table is "user,nimal_01" in any order
    And the row of "user@qatraining.local" contains "Deactivate"
    And the row of "nimal_01" contains "Activate"
    And the element "#users-body .status-active" contains "Active"
    And the element "#users-body .status-inactive" contains "Inactive"

  Scenario: TC_USER_UI_02 Verify search users
    When I open "/admin/users"
    And I search the user list for "NIMAL"
    Then column 1 of the users table is "nimal_01" in order
    When I search the user list for "qatraining"
    Then column 1 of the users table is "user" in order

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

  Scenario: TC_USER_UI_04 Verify default sort and username sort
    When I open "/admin/users"
    Then column 1 of the users table is "nimal_01,user" in order
    When I click the "Username" column header
    Then column 1 of the users table is "nimal_01,user" in order
    When I click the "Username" column header
    Then column 1 of the users table is "user,nimal_01" in order

  Scenario: TC_USER_UI_05 Verify no users message
    When I open "/admin/users"
    And I search the user list for "zzzzzz"
    Then the users table shows "No users found"

  Scenario: TC_USER_UI_06 Verify deactivate confirmation prompt
    Given the account nimal_01 is "Active"
    When I open "/admin/users"
    And I click "Deactivate" on the row of "nimal_01"
    Then the element "[data-testid='confirm-message']" contains "Are you sure you want to deactivate nimal_01?"
    And the element "[data-testid='confirm-ok']" is shown
    And the element "[data-testid='confirm-cancel']" is shown
    And the account nimal_01 has status "ACTIVE"

  Scenario: TC_USER_UI_07 Verify deactivate confirmed
    Given the account nimal_01 is "Active"
    When I open "/admin/users"
    And I click "Deactivate" on the row of "nimal_01"
    And I click OK in the confirmation prompt
    Then the page shows "User deactivated successfully."
    And the row of "nimal_01" contains "Inactive"
    And the row of "nimal_01" contains "Activate"

  Scenario: TC_USER_UI_08 Verify deactivate cancelled
    Given the account nimal_01 is "Active"
    When I open "/admin/users"
    And I click "Deactivate" on the row of "nimal_01"
    And I click Cancel in the confirmation prompt
    And I wait for the page to settle
    And I reload the page
    Then the row of "nimal_01" contains "Deactivate"
    And the account nimal_01 has status "ACTIVE"

  Scenario: TC_USER_UI_09 Verify activate without confirmation
    Given the account nimal_01 is "Inactive"
    When I open "/admin/users"
    And I click "Activate" on the row of "nimal_01"
    Then the element "[data-testid='confirm-ok']" does not exist or is hidden
    And the page shows "User activated successfully."
    And the row of "nimal_01" contains "Deactivate"

  Scenario: TC_USER_UI_10 Verify logged-in client session ended by deactivation
    Given the account nimal_01 is "Active"
    And I am logged in to the Client app as "nimal_01"
    When I open "/client/purchases"
    # The Admin action from "browser A" is done through the API.
    Given the account nimal_01 is "Inactive"
    When I reload the page
    Then I am on "/client/login"
    And the page shows "Your account is inactive. Please contact support."

  Scenario: TC_USER_UI_11 Verify inactive client browses as Guest
    Given the account nimal_01 is "Inactive"
    When I open "/client/plants"
    And I click the element "#plant-grid a[href='/client/plants/2']"
    Then the element "#plant-name" contains "Basil"
    And the element "[data-testid='header-login']" is shown
    And the element "[data-testid='header-register']" is shown

  Scenario: TC_USER_UI_12 Verify inactive client sales still in Admin list
    Given the account nimal_01 is "Inactive"
    When I open "/admin/sales"
    And I search the sale list for "nimal_01"
    Then column 1 of the sales table is "Mint" in order
    And the row of "Mint" contains "nimal_01"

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

  Scenario: TC_USER_UI_15 Verify navigation highlights active page
    When I open "/admin/dashboard"
    Then only the menu item "Dashboard" is highlighted
    When I click "Users" in the menu
    Then only the menu item "Users" is highlighted
