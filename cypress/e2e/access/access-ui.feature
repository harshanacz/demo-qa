Feature: Access Control and Navigation UI (224060K Gunathilaka S.G.S.K.)
  Scenarios run in order and share the same data.

  Scenario: TC_ACC_UI_01 Verify Guest opens Admin Dashboard URL
    When I visit "/admin/dashboard" directly
    Then I am on "/admin/login"

  Scenario: TC_ACC_UI_02 Verify Guest opens Sell Plant URL
    When I visit "/admin/sales/new" directly
    Then I am on "/admin/login"
    And the element "#sell-form" does not exist

  Scenario: TC_ACC_UI_03 Verify Guest opens My Purchases URL
    When I visit "/client/purchases" directly
    Then I am on "/client/login"

  Scenario: TC_ACC_UI_04 Verify Guest opens Buy Plant URL
    When I visit "/client/plants/6/buy" directly
    Then I am on "/client/login"

  Scenario: TC_ACC_UI_05 Verify Guest clicks Buy on Plant Details
    When I open "/client/plants/2"
    And I click the element "#buy-button"
    Then I am on "/client/login"
    When I type "user" into "username"
    And I type "User@123" into "password"
    And I click the element "#login-submit"
    Then I am on "/client/plants/2/buy"

  Scenario: TC_ACC_UI_06 Verify Admin session does not cover Client App
    Given I am logged in to the Admin app
    When I visit "/client/purchases" directly
    Then I am on "/client/login"
    And the element "[data-testid='header-login']" is shown

  Scenario: TC_ACC_UI_07 Verify Client session does not cover Admin App
    Given I am logged in to the Client app as "user"
    When I visit "/admin/dashboard" directly
    Then I am on "/admin/login"

  Scenario: TC_ACC_UI_08 Verify Guest header links
    When I open "/client/plants"
    Then the header is for a Guest

  Scenario: TC_ACC_UI_09 Verify Client header items
    Given I am logged in to the Client app as "user"
    When I open "/client/plants"
    Then the header is for the Client "user"

  Scenario: TC_ACC_UI_10 Verify Client base URL redirect
    When I visit "/client" directly
    Then I am on "/client/plants"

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

  Scenario: TC_ACC_UI_12 Verify header Register link
    When I open "/client/plants"
    And I click the "header-register" button
    Then I am on "/client/register"
    And the element "#fullName" is shown
    And the element "#email" is shown
    And the element "#username" is shown
    And the element "#password" is shown
    And the element "#confirmPassword" is shown

  Scenario: TC_ACC_UI_13 Verify header My Purchases link
    Given I am logged in to the Client app as "user"
    When I open "/client/plants"
    And I click the "header-my-purchases" button
    Then I am on "/client/purchases"
    And the purchases table shows "Lavender"

  Scenario: TC_ACC_UI_14 Verify Admin navigation menu links
    Given I am logged in to the Admin app
    Then these menu items open these pages
      | Dashboard  | /admin/dashboard  |
      | Categories | /admin/categories |
      | Plants     | /admin/plants     |
      | Sales      | /admin/sales      |
      | Users      | /admin/users      |

  Scenario: TC_ACC_UI_15 Verify expired Admin session
    Given I am logged in to the Admin app
    And the saved Admin session is past its expiry time
    When I visit "/admin/plants" directly
    Then I am on "/admin/login"
