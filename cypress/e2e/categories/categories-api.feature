Feature: Category Management API (224188J Sumanarathna H.M.D.B.)
  Scenarios run in order and share the same data.

  # Check that a main category can be created without a parent and returns 201.
  Scenario: TC_CAT_API_01 Verify create main category
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"Garden","parentId":null}'
    Then the status code is 201
    And the message is "Category created successfully"
    And the field "success" is "true"
    And the field "data.name" is "Garden"
    And the field "data.parentId" is empty

  # Check that a sub-category can be created under a main category (Outdoor).
  Scenario: TC_CAT_API_02 Verify create sub-category
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"Palms","parentId":2}'
    Then the status code is 201
    And the message is "Category created successfully"
    And the field "data.parentId" is "2"
    And the field "data.parentName" is "Outdoor"

  # Check that a name with only spaces returns 400 "Category name is required".
  Scenario: TC_CAT_API_03 Verify Category name missing
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"   ","parentId":null}'
    Then the status code is 400
    And the message is "Validation failed"
    And the "name" error is "Category name is required"

  # Check that a 2-character name returns 400 because the minimum is 3.
  Scenario: TC_CAT_API_04 Verify Category name too short
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"ab"}'
    Then the status code is 400
    And the "name" error is "Category name must be between 3 and 10 characters"

  # Check that a 10-character name is accepted and an 11-character name is rejected.
  Scenario: TC_CAT_API_05 Verify Category name boundary 10 and 11 chars
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"abcdefghij"}'
    Then the status code is 201
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"abcdefghijk"}'
    Then the status code is 400
    And the "name" error is "Category name must be between 3 and 10 characters"

  # Check that the same name under the same parent returns 409, even in capital letters.
  Scenario: TC_CAT_API_06 Verify duplicate name under same parent
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"INDOOR","parentId":null}'
    Then the status code is 409
    And the message is "Validation failed"
    And the "name" error is "Category name already exists"

  # Check that the same name is allowed under a different parent.
  Scenario: TC_CAT_API_07 Verify same name under different parents
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"Herbs","parentId":2}'
    Then the status code is 201
    And the message is "Category created successfully"
    And the field "data.parentName" is "Outdoor"

  # Check that a sub-category cannot be used as a parent.
  Scenario: TC_CAT_API_08 Verify parent must be a main category
    When the "Admin" sends POST "/api/admin/categories" with body '{"name":"Basil","parentId":3}'
    Then the status code is 400
    And the message is "Validation failed"
    And the "parentId" error is "Parent category must be a main category"

  # Check that a category cannot be its own parent.
  Scenario: TC_CAT_API_09 Verify Category cannot be its own parent
    When the "Admin" sends PUT "/api/admin/categories/1" with body '{"name":"Indoor","parentId":1}'
    Then the status code is 400
    And the message is "Validation failed"
    And the "parentId" error is "A category cannot be its own parent"

  # Check that a category with 2 sub-categories cannot be deleted and returns 409.
  Scenario: TC_CAT_API_10 Verify delete category with sub-categories
    When the "Admin" sends DELETE "/api/admin/categories/1"
    Then the status code is 409
    And the message is "Category cannot be deleted because it has 2 sub-categories."

  # Check that a category with 1 plant cannot be deleted and returns 409.
  Scenario: TC_CAT_API_11 Verify delete sub-category with one plant
    When the "Admin" sends DELETE "/api/admin/categories/5"
    Then the status code is 409
    And the message is "Category cannot be deleted because it has 1 plant."

  # Check that an unused category can be deleted, and then it returns 404.
  Scenario: TC_CAT_API_12 Verify delete unused category
    When the "Admin" sends DELETE "/api/admin/categories/6"
    Then the status code is 200
    And the message is "Category deleted successfully"
    And the field "data" is empty
    When the "Admin" sends GET "/api/admin/categories/6"
    Then the status code is 404
    And the message is "Category not found"

  # Check that page size 101 and page number 0 both return 400.
  Scenario: TC_CAT_API_13 Verify invalid list parameters
    When the "Admin" sends GET "/api/admin/categories?size=101"
    Then the status code is 400
    And the message is "Size must be between 1 and 100"
    When the "Admin" sends GET "/api/admin/categories?page=0"
    Then the status code is 400
    And the message is "Page must be 1 or greater"

  # Check that a category ID that does not exist returns 404 "Category not found".
  Scenario: TC_CAT_API_14 Verify get non-existent category
    When the "Admin" sends GET "/api/admin/categories/999999"
    Then the status code is 404
    And the message is "Category not found"

  # Check that sending plain text instead of JSON returns 415.
  Scenario: TC_CAT_API_15 Verify non-JSON body rejected
    When the "Admin" sends POST "/api/admin/categories" as plain text "name=Indoor"
    Then the status code is 415
    And the message is "Content-Type must be application/json"
