Feature: Sales Management API (224070P Harshana A.M.K)
  Scenarios run in order and share the same data.

  # Check that Admin can sell a plant, gets 201 with the right total price, and stock goes down.
  Scenario: TC_SALE_API_01 Verify Admin sells plant successfully
    When the "Admin" sends POST "/api/admin/sales" with body '{"plantId":6,"quantity":3}'
    Then the status code is 201
    And the message is "Sale completed successfully"
    And the sale has customer "Admin", unit price 20 and total price 60
    And plant 6 has stock 7

  # Check that selling 0 quantity returns 400 with a quantity validation error.
  Scenario: TC_SALE_API_02 Verify Sale quantity zero
    When the "Admin" sends POST "/api/admin/sales" with body '{"plantId":6,"quantity":0}'
    Then the status code is 400
    And the "quantity" error is "Quantity must be greater than 0"

  # Check that selling more than available stock returns 400 and does not change stock.
  Scenario: TC_SALE_API_03 Verify Sale quantity exceeds stock
    When the "Admin" sends POST "/api/admin/sales" with body '{"plantId":4,"quantity":6}'
    Then the status code is 400
    And the "quantity" error is "Only 5 items available in stock"
    And plant 4 has stock 5

  # Check that selling a plant with 0 stock returns 409 out-of-stock error.
  Scenario: TC_SALE_API_04 Verify Sale of out-of-stock plant
    When the "Admin" sends POST "/api/admin/sales" with body '{"plantId":3,"quantity":1}'
    Then the status code is 409
    And the message is "This plant is out of stock"

  # Check that creating a sale without plantId returns 400 "Plant is required".
  Scenario: TC_SALE_API_05 Verify Sale with plantId missing
    When the "Admin" sends POST "/api/admin/sales" with body '{"quantity":1}'
    Then the status code is 400
    And the "plantId" error is "Plant is required"

  # Check that creating a sale with a non-existent plantId returns 400 "Plant not found".
  Scenario: TC_SALE_API_06 Verify Sale with unknown plant
    When the "Admin" sends POST "/api/admin/sales" with body '{"plantId":999999,"quantity":1}'
    Then the status code is 400
    And the message is "Validation failed"
    And the "plantId" error is "Plant not found"

  # Check that a decimal quantity like 1.5 returns 400 "Quantity must be a whole number".
  Scenario: TC_SALE_API_07 Verify Sale quantity decimal
    When the "Admin" sends POST "/api/admin/sales" with body '{"plantId":6,"quantity":1.5}'
    Then the status code is 400
    And the "quantity" error is "Quantity must be a whole number"

  # Check that a Client user cannot call the Admin sales endpoint and gets 403 Forbidden.
  Scenario: TC_SALE_API_08 Verify Sale endpoint with Client token
    When the "Client" sends POST "/api/admin/sales" with body '{"plantId":6,"quantity":1}'
    Then the status code is 403
    And the message is "You do not have permission to access this resource"
    And plant 6 has stock 7

  # Check that GET /api/admin/sales returns all 4 sales newest first with default page size 10.
  Scenario: TC_SALE_API_09 Verify Sales list default sort
    When the "Admin" sends GET "/api/admin/sales"
    Then the status code is 200
    And the message is "Sales retrieved successfully"
    And 4 sales are returned, newest first, with page size 10

  # Check that customerType=ADMIN returns only Admin sales and customerType=CLIENT returns only client sales.
  Scenario: TC_SALE_API_10 Verify filter sales by customerType ADMIN and CLIENT
    When the "Admin" sends GET "/api/admin/sales?customerType=ADMIN"
    Then the status code is 200
    And the customers returned are "Admin"
    When the "Admin" sends GET "/api/admin/sales?customerType=CLIENT"
    Then the status code is 200
    And the customers returned are "nimal_01,user"

  # Check that searching with search=admin returns only sales made by Admin.
  Scenario: TC_SALE_API_11 Verify search sales for admin
    When the "Admin" sends GET "/api/admin/sales?search=admin"
    Then the status code is 200
    And the customers returned are "Admin"

  # Check that setting soldFrom after soldTo returns 400 with a date range error.
  Scenario: TC_SALE_API_12 Verify date filter From after To
    When the "Admin" sends GET "/api/admin/sales?soldFrom=2026-11-10&soldTo=2026-11-01"
    Then the status code is 400
    And the message is "soldFrom must be on or before soldTo"

  # Check that filtering by today returns all 4 sales made today with UTC timestamps.
  Scenario: TC_SALE_API_13 Verify date range is inclusive for UTC days
    When the "Admin" asks for the sales sold today
    Then the status code is 200
    And 4 sales are returned with UTC sold dates

  # Check that deleting an existing sale returns 200 and adds the sold quantity back to plant stock.
  Scenario: TC_SALE_API_14 Verify delete sale restores stock
    When the "Admin" sends DELETE "/api/admin/sales/4"
    Then the status code is 200
    And the message is "Sale deleted successfully"
    And plant 6 has stock 10

  # Check that deleting a sale ID that does not exist returns 404 "Sale not found".
  Scenario: TC_SALE_API_15 Verify delete non-existent sale
    When the "Admin" sends DELETE "/api/admin/sales/999999"
    Then the status code is 404
    And the message is "Sale not found"
