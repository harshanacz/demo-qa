Feature: Bugs found by exploratory testing (224238N Jayawardhana W.A.J.M.)
  Not part of the 180 test cases. Each scenario checks the correct behaviour
  and fails until the bug is fixed.

  # Check that a Client who registers through the API can log in.
  Scenario: BUG-011 Client registered through the API can log in
    When the "Guest" sends POST "/api/client/public/auth/register" with body '{"fullName":"Kamal Silva","email":"kamal01@example.com","username":"kamal_01","password":"Kamal@123","confirmPassword":"Kamal@123"}'
    Then the status code is 201
    When the "Guest" sends POST "/api/client/public/auth/login" with body '{"username":"kamal_01","password":"Kamal@123"}'
    Then the status code is 200

  # Check that the total price for quantity 10 is 200.00.
  Scenario: BUG-015 Total Price is correct for quantity 10
    Given I am logged in to the Client app as "user"
    When I open "/client/plants/6/buy"
    And I type "9" into "quantity"
    Then the element "#total-price" contains "180.00"
    When I type "10" into "quantity"
    Then the element "#total-price" contains "200.00"

  # Check that quantity 0 shows the message from the SRS.
  Scenario: BUG-017 Correct message for quantity 0
    Given I am logged in to the Client app as "user"
    When I open "/client/plants/6/buy"
    And I type "0" into "quantity"
    And I click the element "#confirm-purchase"
    Then the "quantity" field shows "Quantity must be greater than 0"
