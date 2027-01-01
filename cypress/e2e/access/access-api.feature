Feature: Access Control and Common API Rules (224060K Gunathilaka S.G.S.K.)
  Scenarios run in order and share the same data.

  Scenario: TC_ACC_API_01 Verify Admin API without token
    When the "Guest" sends GET "/api/admin/categories"
    Then the status code is 401
    And the field "success" is "false"
    And the message is "Authentication required"

  Scenario: TC_ACC_API_02 Verify Admin API with Client token
    When the "Client" sends GET "/api/admin/categories"
    Then the status code is 403
    And the field "success" is "false"
    And the message is "You do not have permission to access this resource"

  Scenario: TC_ACC_API_03 Verify Client Protected API with Admin token
    When the "Admin" sends GET "/api/client/purchases"
    Then the status code is 403
    And the message is "You do not have permission to access this resource"

  Scenario: TC_ACC_API_04 Verify Protected API with invalid token
    When a request with token "abc.def.ghi" sends GET "/api/admin/dashboard/summary"
    Then the status code is 401
    And the message is "Invalid or expired token"

  Scenario: TC_ACC_API_05 Verify Public API ignores invalid token
    When a request with token "invalidtoken" sends GET "/api/client/public/plants"
    Then the status code is 200
    And the message is "Plants retrieved successfully"
    And the field "data.totalElements" is "16"

  Scenario: TC_ACC_API_06 Verify Client Protected API without token
    When the "Guest" sends GET "/api/client/me"
    Then the status code is 401
    And the message is "Authentication required"

  Scenario: TC_ACC_API_07 Verify Equal sort values ordered by ID
    When the "Admin" sends GET "/api/admin/plants?sortBy=price&sortDir=asc&size=3"
    Then the status code is 200
    And the field "data.content.0.name" is "Parsley"
    And the field "data.content.1.name" is "Oregano"

  Scenario: TC_ACC_API_08 Verify Health endpoint
    When the "Guest" sends GET "/api/health"
    Then the status code is 200
    And the message is "Application is running"
    And the field "data.database" is "UP"
    And the field "data.status" is "UP"

  Scenario: TC_ACC_API_09 Verify unsupported HTTP method
    When the "Admin" sends PATCH "/api/admin/plants" with body '{}'
    Then the status code is 405
    And the message is "Method PATCH is not supported for this endpoint"

  Scenario: TC_ACC_API_10 Verify non-JSON body on Sales API
    When the "Admin" sends POST "/api/admin/sales" as plain text "plantId=6"
    Then the status code is 415
    And the message is "Content-Type must be application/json"

  Scenario: TC_ACC_API_11 Verify Unknown URL
    When the "Admin" sends GET "/api/admin/unknown"
    Then the status code is 404
    And the message is "Resource not found"

  Scenario: TC_ACC_API_12 Verify malformed JSON body
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":'
    Then the status code is 400
    And the field "success" is "false"
    And the message is "Malformed request body"

  Scenario: TC_ACC_API_13 Verify page after the last page
    When the "Admin" sends GET "/api/admin/plants?page=99"
    Then the status code is 200
    And the list has 0 items
    And the field "data.totalElements" is "16"
    And the field "data.totalPages" is "2"

  Scenario: TC_ACC_API_14 Verify search treats percent and underscore as normal characters
    When the "Admin" sends GET "/api/admin/plants?search=%25"
    Then the status code is 200
    And the list has 0 items
    When the "Admin" sends GET "/api/admin/plants?search=_"
    Then the status code is 200
    And the list has 0 items

  Scenario: TC_ACC_API_15 Verify invalid sortDir value
    When the "Admin" sends GET "/api/admin/plants?sortDir=up"
    Then the status code is 400
    And the message is "Invalid sortDir value. Allowed: asc, desc"
