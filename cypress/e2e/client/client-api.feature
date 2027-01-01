Feature: Client App API (224238N Jayawardhana W.A.J.M.)
  Scenarios run in order and share the same data.

  Scenario: TC_CLIENT_API_01 Verify register new client
    When the "Guest" sends POST "/api/client/public/auth/register" with body '{"fullName":"John Doe","email":"john01@example.com","username":"John_01","password":"Passw0rd","confirmPassword":"Passw0rd"}'
    Then the status code is 201
    And the message is "Registration successful. Please log in."
    And the field "data.role" is "CLIENT"
    And the field "data.status" is "ACTIVE"
    And the field "data.token" is empty

  Scenario: TC_CLIENT_API_02 Verify register cannot create Admin
    When the "Guest" sends POST "/api/client/public/auth/register" with body '{"fullName":"Evil Admin","email":"evil@example.com","username":"evil_1","password":"Passw0rd","confirmPassword":"Passw0rd","role":"ADMIN"}'
    Then the status code is 201
    And the field "data.role" is "CLIENT"
    When the "Admin" sends GET "/api/admin/users?search=evil_1"
    Then the listed "username" values are "evil_1"

  Scenario: TC_CLIENT_API_03 Verify register validation messages
    When the "Guest" sends POST "/api/client/public/auth/register" with body '{}'
    Then the status code is 400
    And the "fullName" error is "Full name is required"
    And the "email" error is "Email is required"
    And the "username" error is "Username is required"
    And the "password" error is "Password is required"
    And the "confirmPassword" error is "Please confirm your password"

  Scenario: TC_CLIENT_API_04 Verify register password rules
    When the "Guest" sends POST "/api/client/public/auth/register" with body '{"fullName":"Jo","email":"a@b.co","username":"abcd","password":"abcdefgh","confirmPassword":"abcdefgh"}'
    Then the status code is 400
    And the "password" error is "Password must contain at least one uppercase letter, one lowercase letter and one number"
    When the "Guest" sends POST "/api/client/public/auth/register" with body '{"fullName":"Jo","email":"a@b.co","username":"abcd","password":"Ab1","confirmPassword":"Ab1"}'
    Then the status code is 400
    And the "password" error is "Password must be between 8 and 20 characters"

  Scenario: TC_CLIENT_API_05 Verify register passwords mismatch
    When the "Guest" sends POST "/api/client/public/auth/register" with body '{"fullName":"Jo","email":"a2@b.co","username":"abcd","password":"Passw0rd","confirmPassword":"Passw1rd"}'
    Then the status code is 400
    And the "confirmPassword" error is "Passwords do not match"

  Scenario: TC_CLIENT_API_06 Verify register invalid username characters
    When the "Guest" sends POST "/api/client/public/auth/register" with body '{"fullName":"Jo","email":"a2@b.co","username":"john-01","password":"Passw0rd","confirmPassword":"Passw0rd"}'
    Then the status code is 400
    And the "username" error is "Username can only contain letters, numbers and underscores"

  Scenario: TC_CLIENT_API_07 Verify register invalid email format
    When the "Guest" sends POST "/api/client/public/auth/register" with body '{"fullName":"Jo","email":"john@domain.c","username":"abcd","password":"Passw0rd","confirmPassword":"Passw0rd"}'
    Then the status code is 400
    And the "email" error is "Please enter a valid email address"

  Scenario: TC_CLIENT_API_08 Verify register duplicate username
    When the "Guest" sends POST "/api/client/public/auth/register" with body '{"fullName":"Jo","email":"new@b.co","username":"john_01","password":"Passw0rd","confirmPassword":"Passw0rd"}'
    Then the status code is 409
    And the "username" error is "Username is already taken"

  Scenario: TC_CLIENT_API_09 Verify register with reserved admin email
    When the "Guest" sends POST "/api/client/public/auth/register" with body '{"fullName":"Jo","email":"ADMIN@qatraining.local","username":"newone","password":"Passw0rd","confirmPassword":"Passw0rd"}'
    Then the status code is 409
    And the "email" error is "Email is already registered"

  Scenario: TC_CLIENT_API_10 Verify catalog default paging
    When the "Guest" sends GET "/api/client/public/plants"
    Then the status code is 200
    And the list has 12 items
    And the field "data.totalElements" is "16"
    And the field "data.content.0.name" is "Aloe Vera"

  Scenario: TC_CLIENT_API_11 Verify stock detail only for 1 to 4
    When the "Guest" sends GET "/api/client/public/plants?size=16"
    Then the status code is 200
    And the catalog entry "Cactus Mini" has label "Out of Stock", can buy "false" and quantity "null"
    And the catalog entry "Basil" has label "Only 3 left", can buy "true" and quantity "3"
    And the catalog entry "Rose Red" has label "In Stock", can buy "true" and quantity "null"

  Scenario: TC_CLIENT_API_12 Verify get plant details not found
    When the "Guest" sends GET "/api/client/public/plants/999999"
    Then the status code is 404
    And the message is "Plant not found"

  Scenario: TC_CLIENT_API_13 Verify Client purchases plant
    When the "Client" sends POST "/api/client/purchases" with body '{"plantId":6,"quantity":2}'
    Then the status code is 201
    And the message is "Purchase completed successfully."
    And the field "data.unitPrice" is "20"
    And the field "data.totalPrice" is "40"
    And plant 6 has stock 8
    When the "Admin" sends GET "/api/admin/sales?search=Snake"
    Then the listed "customer" values are "user"

  Scenario: TC_CLIENT_API_14 Verify purchase over stock and out of stock
    When the "Client" sends POST "/api/client/purchases" with body '{"plantId":2,"quantity":4}'
    Then the status code is 400
    And the "quantity" error is "Only 3 items available in stock"
    When the "Client" sends POST "/api/client/purchases" with body '{"plantId":3,"quantity":1}'
    Then the status code is 409
    And the message is "This plant is out of stock"
    And plant 2 has stock 3
    And plant 3 has stock 0

  Scenario: TC_CLIENT_API_15 Verify My purchases shows own records only
    When the "nimal_01" sends GET "/api/client/purchases"
    Then the status code is 200
    And the listed "plantName" values are "Mint"
    When the "Guest" sends GET "/api/client/purchases"
    Then the status code is 401
    And the message is "Authentication required"
