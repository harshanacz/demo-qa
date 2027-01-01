Feature: Access Control and Navigation UI (224060K Gunathilaka S.G.S.K.)
  Scenarios run in order and share the same data.

  # Check that a visitor who is not logged in is sent from the Dashboard to the Admin login page.
  Scenario: TC_ACC_UI_01 Verify Guest opens Admin Dashboard URL
    When I visit "/admin/dashboard" directly
    Then I am on "/admin/login"

  # Check that a visitor who is not logged in cannot see the Sell Plant form and is sent to login.
  Scenario: TC_ACC_UI_02 Verify Guest opens Sell Plant URL
    When I visit "/admin/sales/new" directly
    Then I am on "/admin/login"
    And the element "#sell-form" does not exist

  # Check that a guest who opens My Purchases is sent to the Client login page.
  Scenario: TC_ACC_UI_03 Verify Guest opens My Purchases URL
    When I visit "/client/purchases" directly
    Then I am on "/client/login"

  # Check that a guest who opens a Buy Plant page is sent to the Client login page.
  Scenario: TC_ACC_UI_04 Verify Guest opens Buy Plant URL
    When I visit "/client/plants/6/buy" directly
    Then I am on "/client/login"

  # Check that a guest who clicks Buy must log in first, and then returns to the same Buy page.
  Scenario: TC_ACC_UI_05 Verify Guest clicks Buy on Plant Details
    When I open "/client/plants/2"
    And I click the element "#buy-button"
    Then I am on "/client/login"
    When I type "user" into "username"
    And I type "User@123" into "password"
    And I click the element "#login-submit"
    Then I am on "/client/plants/2/buy"

  # Check that an Admin login does not work as a login for the Client App.
  Scenario: TC_ACC_UI_06 Verify Admin session does not cover Client App
    Given I am logged in to the Admin app
    When I visit "/client/purchases" directly
    Then I am on "/client/login"
    And the element "[data-testid='header-login']" is shown

  # Check that a Client login does not work as a login for the Admin App.
  Scenario: TC_ACC_UI_07 Verify Client session does not cover Admin App
    Given I am logged in to the Client app as "user"
    When I visit "/admin/dashboard" directly
    Then I am on "/admin/login"

  # Check that a guest sees only Login and Register in the header.
  Scenario: TC_ACC_UI_08 Verify Guest header links
    When I open "/client/plants"
    Then the header is for a Guest

  # Check that a logged-in Client sees the username, My Purchases and Logout in the header.
  Scenario: TC_ACC_UI_09 Verify Client header items
    Given I am logged in to the Client app as "user"
    When I open "/client/plants"
    Then the header is for the Client "user"

  # Check that opening /client goes to the Plant Catalog.
  Scenario: TC_ACC_UI_10 Verify Client base URL redirect
    When I visit "/client" directly
    Then I am on "/client/plants"

  # Check that the correct header is shown on different Client pages, for a guest and for a Client.
  Scenario: TC_ACC_UI_11 Verify header on every Client page
    When I open "/client/plants/2"
    Then the header is for a Guest
    When I open "/client/register"
    Then the header is for a Guest
    Given I am logged in to the Client app as "user"
    When I open "/client/plants/2"
    Then the header is for the Client "user"
    When I open "/client/purchases"
    Then the header is for the Client "user"

  # Check that the Register link in the header opens the registration form with all 5 fields.
  Scenario: TC_ACC_UI_12 Verify header Register link
    When I open "/client/plants"
    And I click the "header-register" button
    Then I am on "/client/register"
    And the element "#fullName" is shown
    And the element "#email" is shown
    And the element "#username" is shown
    And the element "#password" is shown
    And the element "#confirmPassword" is shown

  # Check that the My Purchases link in the header opens the Client's purchases.
  Scenario: TC_ACC_UI_13 Verify header My Purchases link
    Given I am logged in to the Client app as "user"
    When I open "/client/plants"
    And I click the "header-my-purchases" button
    Then I am on "/client/purchases"
    And the purchases table shows "Lavender"

  # Check that each item in the Admin menu opens the correct page.
  Scenario: TC_ACC_UI_14 Verify Admin navigation menu links
    Given I am logged in to the Admin app
    Then these menu items open these pages
      | Dashboard  | /admin/dashboard  |
      | Categories | /admin/categories |
      | Plants     | /admin/plants     |
      | Sales      | /admin/sales      |
      | Users      | /admin/users      |

  # Check that an expired Admin session is sent back to the login page.
  Scenario: TC_ACC_UI_15 Verify expired Admin session
    Given I am logged in to the Admin app
    And the saved Admin session is past its expiry time
    When I visit "/admin/plants" directly
    Then I am on "/admin/login"
