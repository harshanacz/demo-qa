Feature: Category Management API (224188J Sumanarathna H.M.D.B.)
  Scenarios run in order and share the same data.

  Scenario: TC_CAT_API_01 Verify create main category
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"Garden","parentId":null}'
    Then the status code is 201
    And the message is "Category created successfully"
    And the field "success" is "true"
    And the field "data.name" is "Garden"
    And the field "data.parentId" is empty

  Scenario: TC_CAT_API_02 Verify create sub-category
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"Palms","parentId":2}'
    Then the status code is 201
    And the message is "Category created successfully"
    And the field "data.parentId" is "2"
    And the field "data.parentName" is "Outdoor"

  Scenario: TC_CAT_API_03 Verify Category name missing
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"   ","parentId":null}'
    Then the status code is 400
    And the message is "Validation failed"
    And the "name" error is "Category name is required"

  Scenario: TC_CAT_API_04 Verify Category name too short
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"ab"}'
    Then the status code is 400
    And the "name" error is "Category name must be between 3 and 10 characters"

  Scenario: TC_CAT_API_05 Verify Category name boundary 10 and 11 chars
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"abcdefghij"}'
    Then the status code is 201
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"abcdefghijk"}'
    Then the status code is 400
    And the "name" error is "Category name must be between 3 and 10 characters"

  Scenario: TC_CAT_API_06 Verify duplicate name under same parent
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"INDOOR","parentId":null}'
    Then the status code is 409
    And the message is "Validation failed"
    And the "name" error is "Category name already exists"

  Scenario: TC_CAT_API_07 Verify same name under different parents
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"Herbs","parentId":2}'
    Then the status code is 201
    And the message is "Category created successfully"
    And the field "data.parentName" is "Outdoor"

  Scenario: TC_CAT_API_08 Verify parent must be a main category
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"Basil","parentId":3}'
    Then the status code is 400
    And the message is "Validation failed"
    And the "parentId" error is "Parent category must be a main category"

  Scenario: TC_CAT_API_09 Verify Category cannot be its own parent
    When the "Admin" sends PUT "/api/admin/categories/1" with body '{"name":"Indoor","parentId":1}'
    Then the status code is 400
    And the message is "Validation failed"
    And the "parentId" error is "A category cannot be its own parent"

  Scenario: TC_CAT_API_10 Verify delete category with sub-categories
    When the "Admin" sends DELETE "/api/admin/categories/1"
    Then the status code is 409
    And the message is "Category cannot be deleted because it has 2 sub-categories."

  Scenario: TC_CAT_API_11 Verify delete sub-category with one plant
    When the "Admin" sends DELETE "/api/admin/categories/5"
    Then the status code is 409
    And the message is "Category cannot be deleted because it has 1 plant."

  Scenario: TC_CAT_API_12 Verify delete unused category
    When the "Admin" sends DELETE "/api/admin/categories/6"
    Then the status code is 200
    And the message is "Category deleted successfully"
    And the field "data" is empty
    When the "Admin" sends GET "/api/admin/categories/6"
    Then the status code is 404
    And the message is "Category not found"

  Scenario: TC_CAT_API_13 Verify invalid list parameters
    When the "Admin" sends GET "/api/admin/categories?size=101"
    Then the status code is 400
    And the message is "Size must be between 1 and 100"
    When the "Admin" sends GET "/api/admin/categories?page=0"
    Then the status code is 400
    And the message is "Page must be 1 or greater"

  Scenario: TC_CAT_API_14 Verify get non-existent category
    When the "Admin" sends GET "/api/admin/categories/999999"
    Then the status code is 404
    And the message is "Category not found"

  Scenario: TC_CAT_API_15 Verify non-JSON body rejected
    When the "Admin" sends POST "/api/admin/categories" as plain text "name=Indoor"
    Then the status code is 415
    And the message is "Content-Type must be application/json"
