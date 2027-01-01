Feature: Client App UI (224238N Jayawardhana W.A.J.M.)
  Scenarios run in order and share the same data.

  Scenario: TC_CLIENT_UI_01 Verify registration page layout
    When I open "/client/register"
    Then the registration form has all five fields with masked passwords
    And the page shows "Already have an account?"
    And the element "#login-link" contains "Log in"

  Scenario: TC_CLIENT_UI_02 Verify register success
    When I open "/client/register"
    And I register with "John Doe", "john01@example.com", "John_01", "Passw0rd", "Passw0rd"
    Then I am on "/client/login"
    And the page shows "Registration successful. Please log in."
    And the element "[data-testid='header-login']" is shown

  Scenario: TC_CLIENT_UI_03 Verify register with empty form
    When I open "/client/register"
    And I click the element "#register-submit"
    Then the "fullName" field shows "Full name is required"
    And the "email" field shows "Email is required"
    And the "username" field shows "Username is required"
    And the "password" field shows "Password is required"
    And the "confirmPassword" field shows "Please confirm your password"

  Scenario: TC_CLIENT_UI_04 Verify register passwords do not match
    When I open "/client/register"
    And I register with "Jo", "a2@b.co", "abcd", "Passw0rd", "Passw1rd"
    Then the "confirmPassword" field shows "Passwords do not match"

  Scenario: TC_CLIENT_UI_05 Verify register duplicate username
    When I open "/client/register"
    And I register with "Jo", "new@b.co", "john_01", "Passw0rd", "Passw0rd"
    Then the "username" field shows "Username is already taken"

  Scenario: TC_CLIENT_UI_06 Verify logged-in client opens Register
    Given I am logged in to the Client app as "user"
    When I visit "/client/register" directly
    Then I am on "/client/plants"
    And the element "#register-form" does not exist

  Scenario: TC_CLIENT_UI_07 Verify catalog paging
    When I open "/client/plants"
    Then the catalog shows 12 plants from "Aloe Vera" to "Rose Red"
    When I go to page 2
    Then the catalog shows 4 plants from "Rosemary" to "Thyme"

  Scenario: TC_CLIENT_UI_08 Verify stock badges and Buy button
    When I open "/client/plants"
    Then the card of "Cactus Mini" has badge "Out of Stock" with class "text-bg-danger"
    And the Buy button of "Cactus Mini" is disabled
    And the card of "Basil" has badge "Only 3 left" with class "badge-orange"
    When I go to page 2
    Then the card of "Snake Plant" has badge "In Stock" with class "text-bg-success"

  Scenario: TC_CLIENT_UI_09 Verify catalog search and no result
    When I open "/client/plants"
    And I search the catalog list for "aloe"
    Then the catalog shows 1 plants from "Aloe Vera" to "Aloe Vera"
    When I search the catalog list for "zzzz"
    Then the element "#plant-grid" contains "No plants found"

  Scenario: TC_CLIENT_UI_10 Verify filter by main category and sort by price
    When I open "/client/plants"
    And I choose "All Indoor" in the "categoryId" list
    And I sort the catalog by "price-desc"
    Then the first catalog plant is "Snake Plant"
    And the catalog does not include "Rose Red"

  Scenario: TC_CLIENT_UI_11 Verify Plant details page
    When I open "/client/plants"
    And I click the element "#plant-grid a[href='/client/plants/2']"
    Then the element "#plant-name" contains "Basil"
    And the element "#plant-category" contains "Indoor > Herbs"
    And the element "#plant-price" contains "5.00"
    And the element "#stock-badge" contains "Only 3 left"
    And the element "#buy-button" is shown
    When I click the element "#back-to-catalog"
    Then I am on "/client/plants"

  Scenario: TC_CLIENT_UI_12 Verify Plant details not found
    When I visit "/client/plants/999999" directly
    Then the element "#plant-not-found" contains "Plant not found"
    And the element "#plant-details" is not shown

  Scenario: TC_CLIENT_UI_13 Verify Buy page for out-of-stock plant
    Given I am logged in to the Client app as "user"
    When I visit "/client/plants/3/buy" directly
    Then the element "#out-of-stock" contains "This plant is out of stock"
    And the Confirm Purchase button is disabled

  Scenario: TC_CLIENT_UI_14 Verify Buy page total updates
    Given I am logged in to the Client app as "user"
    When I open "/client/plants/6/buy"
    Then the element "#plant-name" contains "Snake Plant"
    And the element "#unit-price" contains "20.00"
    And the element "#available-stock" contains "10"
    And the input "quantity" has value "1"
    And the element "#total-price" contains "20.00"
    When I type "3" into "quantity"
    Then the element "#total-price" contains "60.00"

  Scenario: TC_CLIENT_UI_15 Verify purchase success and My Purchases
    Given I am logged in to the Client app as "user"
    When I open "/client/plants/6/buy"
    And I type "2" into "quantity"
    And I click the element "#confirm-purchase"
    Then I am on "/client/purchases"
    And the page shows "Purchase completed successfully."
    And the newest purchase is "Snake Plant", "2", "20.00", "40.00", made just now
