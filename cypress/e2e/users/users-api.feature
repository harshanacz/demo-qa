Feature: Users and Dashboard API (224203E Viduranga G.J.S.)
  Scenarios run in order and share the same data.

  Scenario: TC_USER_API_01 Verify list users returns clients only
    When the "Admin" sends GET "/api/admin/users"
    Then the status code is 200
    And the listed "username" values are "nimal_01,user"
    And every listed item has "username,fullName,email,status,registeredAt"

  Scenario: TC_USER_API_02 Verify default user sort
    When the "Admin" sends GET "/api/admin/users"
    Then the status code is 200
    And the listed "username" values are "nimal_01,user"

  Scenario: TC_USER_API_03 Verify search users by email
    When the "Admin" sends GET "/api/admin/users?search=QATRAINING"
    Then the status code is 200
    And the listed "username" values are "user"

  Scenario: TC_USER_API_04 Verify filter users by INACTIVE
    Given the account nimal_01 is "Inactive"
    When the "Admin" sends GET "/api/admin/users?status=INACTIVE"
    Then the status code is 200
    And the listed "username" values are "nimal_01"

  Scenario: TC_USER_API_05 Verify invalid status filter
    When the "Admin" sends GET "/api/admin/users?status=BLOCKED"
    Then the status code is 400
    And the message is "Invalid value for parameter 'status'"

  Scenario: TC_USER_API_06 Verify deactivate active user
    Given the account nimal_01 is "Active"
    When the "Admin" sends PATCH "/api/admin/users/3/deactivate"
    Then the status code is 200
    And the message is "User deactivated successfully."
    And the field "data.status" is "INACTIVE"

  Scenario: TC_USER_API_07 Verify deactivate already inactive user
    Given the account nimal_01 is "Inactive"
    When the "Admin" sends PATCH "/api/admin/users/3/deactivate"
    Then the status code is 409
    And the message is "User is already inactive"

  Scenario: TC_USER_API_08 Verify activate inactive user
    Given the account nimal_01 is "Inactive"
    When the "Admin" sends PATCH "/api/admin/users/3/activate"
    Then the status code is 200
    And the message is "User activated successfully."
    And the field "data.status" is "ACTIVE"

  Scenario: TC_USER_API_09 Verify activate already active user
    Given the account nimal_01 is "Active"
    When the "Admin" sends PATCH "/api/admin/users/3/activate"
    Then the status code is 409
    And the message is "User is already active"

  Scenario: TC_USER_API_10 Verify deactivate Admin account
    When the "Admin" sends PATCH "/api/admin/users/1/deactivate"
    Then the status code is 404
    And the message is "User not found"

  Scenario: TC_USER_API_11 Verify existing token invalid after deactivation
    Given the account nimal_01 is "Active"
    When I keep the current token of "nimal_01"
    And the kept token sends GET "/api/client/me"
    Then the status code is 200
    Given the account nimal_01 is "Inactive"
    When the kept token sends GET "/api/client/me"
    Then the status code is 401
    And the message is "Your account is inactive. Please contact support."

  Scenario: TC_USER_API_12 Verify old token not restored after reactivation
    Given the account nimal_01 is "Active"
    When I keep the current token of "nimal_01"
    Given the account nimal_01 is "Inactive"
    And the account nimal_01 is "Active"
    When the kept token sends GET "/api/client/me"
    Then the status code is 401
    And the message is "Invalid or expired token"
    When the "nimal_01" sends GET "/api/client/me"
    Then the status code is 200
    And the message is "Account details retrieved successfully"

  Scenario: TC_USER_API_13 Verify Sales history kept for inactive client
    Given the account nimal_01 is "Inactive"
    When the "Admin" sends GET "/api/admin/sales?search=nimal_01"
    Then the status code is 200
    And the listed "plantName" values are "Mint"
    And the listed "id" values are "3"

  Scenario: TC_USER_API_14 Verify Dashboard summary
    Given the account nimal_01 is "Active"
    When the "Admin" sends GET "/api/admin/dashboard/summary"
    Then the status code is 200
    And the field "data.categories.mainCategories" is "3"
    And the field "data.categories.subCategories" is "3"
    And the field "data.plants.total" is "16"
    And the field "data.plants.lowStock" is "3"
    And the field "data.sales.total" is "3"
    And the field "data.sales.revenue" is "26"
    And the field "data.users.total" is "2"
    And the field "data.users.active" is "2"
    And the field "data.users.inactive" is "0"

  Scenario: TC_USER_API_15 Verify Dashboard low stock includes quantity 0
    When the "Admin" sends GET "/api/admin/dashboard/summary"
    Then the status code is 200
    And the field "data.plants.lowStock" is "3"
