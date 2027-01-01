Feature: Plant Management API (224019U Bandara H.G.P.M.)
  Scenarios run in order and share the same data.

  # Check that a plant can be created with the price 12.5 and returns 201.
  Scenario: TC_PLANT_API_01 Verify create plant with one decimal price
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"Spider Plant","categoryId":3,"price":12.5,"quantity":10}'
    Then the status code is 201
    And the message is "Plant created successfully"
    And the field "data.price" is "12.5"
    And the field "data.quantity" is "10"
    And the field "data.lowStock" is "false"

  # Check that an empty plant name returns 400 "Plant name is required".
  Scenario: TC_PLANT_API_02 Verify Plant name missing
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"","categoryId":3,"price":5,"quantity":1}'
    Then the status code is 400
    And the "name" error is "Plant name is required"

  # Check that a 3-character name is accepted, and names of 2 and 26 characters are rejected.
  Scenario: TC_PLANT_API_03 Verify Plant name length boundaries
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"abc","categoryId":3,"price":5,"quantity":1}'
    Then the status code is 201
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"ab","categoryId":3,"price":5,"quantity":1}'
    Then the status code is 400
    And the "name" error is "Plant name must be between 3 and 25 characters"
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"aaaaaaaaaaaaaaaaaaaaaaaaaa","categoryId":3,"price":5,"quantity":1}'
    Then the status code is 400
    And the "name" error is "Plant name must be between 3 and 25 characters"

  # Check that a plant name that already exists returns 409, even in capital letters.
  Scenario: TC_PLANT_API_04 Verify duplicate plant name case-insensitive
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"ALOE VERA","categoryId":3,"price":5,"quantity":1}'
    Then the status code is 409
    And the message is "Validation failed"
    And the "name" error is "Plant name already exists"

  # Check that a price of 0 is rejected with 400. Fails because of BUG-004.
  Scenario: TC_PLANT_API_05 Verify price zero rejected
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"Cactus","categoryId":3,"price":0,"quantity":1}'
    Then the status code is 400
    And the "price" error is "Price must be greater than 0"

  # Check that the price 10000.00 is accepted and 10000.01 is rejected.
  Scenario: TC_PLANT_API_06 Verify price upper boundary
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"Rare One","categoryId":3,"price":10000.00,"quantity":1}'
    Then the status code is 201
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"Rare Two","categoryId":3,"price":10000.01,"quantity":1}'
    Then the status code is 400
    And the "price" error is "Price cannot exceed 10000.00"

  # Check that a price with 3 decimal places returns 400.
  Scenario: TC_PLANT_API_07 Verify price with too many decimals
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"Dec Three","categoryId":3,"price":10.505,"quantity":1}'
    Then the status code is 400
    And the "price" error is "Price can have at most 2 decimal places"

  # Check that the price 10.500 is accepted and saved as 10.5.
  Scenario: TC_PLANT_API_08 Verify trailing zeros accepted
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"Trail Zero","categoryId":3,"price":10.500,"quantity":1}'
    Then the status code is 201
    And the field "data.price" is "10.5"

  # Check that text in the price field returns 400 "Price must be a number".
  Scenario: TC_PLANT_API_09 Verify price as text
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"Text Price","categoryId":3,"price":"abc","quantity":1}'
    Then the status code is 400
    And the only error is for "price"
    And the "price" error is "Price must be a number"

  # Check that a decimal quantity and a negative quantity both return 400.
  Scenario: TC_PLANT_API_10 Verify quantity decimal and negative
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"Qty Dec","categoryId":3,"price":5,"quantity":2.5}'
    Then the status code is 400
    And the "quantity" error is "Quantity must be a whole number"
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"Qty Neg","categoryId":3,"price":5,"quantity":-1}'
    Then the status code is 400
    And the "quantity" error is "Quantity cannot be negative"

  # Check that a plant cannot be added to a main category, only to a sub-category.
  Scenario: TC_PLANT_API_11 Verify Category is a main category
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"Fern One","categoryId":1,"price":5,"quantity":1}'
    Then the status code is 400
    And the message is "Validation failed"
    And the "categoryId" error is "Category must be a sub-category"

  # Check that a category that does not exist returns 400 "Category not found".
  Scenario: TC_PLANT_API_12 Verify Category does not exist
    When the "Admin" sends POST "/api/admin/plants" with body '{"name":"Fern Two","categoryId":999999,"price":5,"quantity":1}'
    Then the status code is 400
    And the message is "Validation failed"
    And the "categoryId" error is "Category not found"

  # Check that the price of a plant can be updated.
  Scenario: TC_PLANT_API_13 Verify update plant price
    When the "Admin" sends PUT "/api/admin/plants/1" with body '{"name":"Aloe Vera","categoryId":4,"price":15,"quantity":10}'
    Then the status code is 200
    And the message is "Plant updated successfully"
    And the field "data.price" is "15"

  # Check that a plant that has sales cannot be deleted and returns 409.
  Scenario: TC_PLANT_API_14 Verify delete plant that has sales
    When the "Admin" sends DELETE "/api/admin/plants/16"
    Then the status code is 409
    And the message is "Plant cannot be deleted because it has sales records."

  # Check that a plant ID that does not exist returns 404 "Plant not found".
  Scenario: TC_PLANT_API_15 Verify get non-existent plant
    When the "Admin" sends GET "/api/admin/plants/999999"
    Then the status code is 404
    And the message is "Plant not found"
