Feature: Sales Management API (224070P Harshana A.M.K)
  Scenarios run in order and share the same data.

  Scenario: TC_SALE_API_01 Verify Admin sells plant successfully
    When the "Admin" sends POST "/api/admin/sales" with body '{"plantId":6,"quantity":3}'
    Then the status code is 201
    And the message is "Sale completed successfully"
    And the sale has customer "Admin", unit price 20 and total price 60
    And plant 6 has stock 7

  Scenario: TC_SALE_API_02 Verify Sale quantity zero
    When the "Admin" sends POST "/api/admin/sales" with body '{"plantId":6,"quantity":0}'
    Then the status code is 400
    And the "quantity" error is "Quantity must be greater than 0"

  Scenario: TC_SALE_API_03 Verify Sale quantity exceeds stock
    When the "Admin" sends POST "/api/admin/sales" with body '{"plantId":4,"quantity":6}'
    Then the status code is 400
    And the "quantity" error is "Only 5 items available in stock"
    And plant 4 has stock 5

  Scenario: TC_SALE_API_04 Verify Sale of out-of-stock plant
    When the "Admin" sends POST "/api/admin/sales" with body '{"plantId":3,"quantity":1}'
    Then the status code is 409
    And the message is "This plant is out of stock"

  Scenario: TC_SALE_API_05 Verify Sale with plantId missing
    When the "Admin" sends POST "/api/admin/sales" with body '{"quantity":1}'
    Then the status code is 400
    And the "plantId" error is "Plant is required"

  Scenario: TC_SALE_API_06 Verify Sale with unknown plant
    When the "Admin" sends POST "/api/admin/sales" with body '{"plantId":999999,"quantity":1}'
    Then the status code is 400
    And the message is "Validation failed"
    And the "plantId" error is "Plant not found"

  Scenario: TC_SALE_API_07 Verify Sale quantity decimal
    When the "Admin" sends POST "/api/admin/sales" with body '{"plantId":6,"quantity":1.5}'
    Then the status code is 400
    And the "quantity" error is "Quantity must be a whole number"

  Scenario: TC_SALE_API_08 Verify Sale endpoint with Client token
    When the "Client" sends POST "/api/admin/sales" with body '{"plantId":6,"quantity":1}'
    Then the status code is 403
    And the message is "You do not have permission to access this resource"
    And plant 6 has stock 7

  Scenario: TC_SALE_API_09 Verify Sales list default sort
    When the "Admin" sends GET "/api/admin/sales"
    Then the status code is 200
    And the message is "Sales retrieved successfully"
    And 4 sales are returned, newest first, with page size 10

  Scenario: TC_SALE_API_10 Verify filter sales by customerType ADMIN and CLIENT
    When the "Admin" sends GET "/api/admin/sales?customerType=ADMIN"
    Then the status code is 200
    And the customers returned are "Admin"
    When the "Admin" sends GET "/api/admin/sales?customerType=CLIENT"
    Then the status code is 200
    And the customers returned are "nimal_01,user"

  Scenario: TC_SALE_API_11 Verify search sales for admin
    When the "Admin" sends GET "/api/admin/sales?search=admin"
    Then the status code is 200
    And the customers returned are "Admin"

  Scenario: TC_SALE_API_12 Verify date filter From after To
    When the "Admin" sends GET "/api/admin/sales?soldFrom=2026-11-10&soldTo=2026-11-01"
    Then the status code is 400
    And the message is "soldFrom must be on or before soldTo"

  Scenario: TC_SALE_API_13 Verify date range is inclusive for UTC days
    When the "Admin" asks for the sales sold today
    Then the status code is 200
    And 4 sales are returned with UTC sold dates

  Scenario: TC_SALE_API_14 Verify delete sale restores stock
    When the "Admin" sends DELETE "/api/admin/sales/4"
    Then the status code is 200
    And the message is "Sale deleted successfully"
    And plant 6 has stock 10

  Scenario: TC_SALE_API_15 Verify delete non-existent sale
    When the "Admin" sends DELETE "/api/admin/sales/999999"
    Then the status code is 404
    And the message is "Sale not found"
