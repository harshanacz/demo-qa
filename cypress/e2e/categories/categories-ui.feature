Feature: Category Management UI (224188J Sumanarathna H.M.D.B.)
  Scenarios run in order and share the same data.

  Background:
    Given I am logged in to the Admin app

  Scenario: TC_CAT_UI_01 Verify Category list default view
    Given 5 extra main categories Cat01 to Cat05 exist
    When I open "/admin/categories"
    Then column 1 of the categories table is "1,2,3,4,5,6,7,8,9,10" in order
    And the element "[data-testid='add-category']" is shown
    And the row of "Indoor" contains "Edit"
    And the row of "Indoor" contains "Delete"
    When I go to page 2
    Then column 1 of the categories table is "11" in order
    And the extra categories are removed

  Scenario: TC_CAT_UI_02 Verify search categories by name
    When I open "/admin/categories"
    And I search the category list for "indoo"
    Then column 2 of the categories table is "Indoor" in order

  Scenario: TC_CAT_UI_03 Verify filter by parent category
    When I open "/admin/categories"
    And I choose "Indoor" in the "parentId" list
    And I click the "category-search-button" button
    Then column 2 of the categories table is "Herbs,Succulents" in any order

  Scenario: TC_CAT_UI_04 Verify sort by Parent descending
    When I open "/admin/categories"
    And I click the "Parent" column header
    Then column 2 of the categories table is "Indoor,Outdoor,Seasonal,Herbs,Succulents,Flowers" in order
    When I click the "Parent" column header
    Then column 2 of the categories table starts with "Flowers,Herbs,Succulents"

  Scenario: TC_CAT_UI_05 Verify empty result message
    When I open "/admin/categories"
    And I search the category list for "zzzzzz"
    Then the categories table shows "No category found"

  Scenario: TC_CAT_UI_06 Verify add main category success
    When I open "/admin/categories"
    And I click the "add-category" button
    And I type "Garden" into "name"
    And I click the element "#save-button"
    Then I am on "/admin/categories"
    And the page shows "Category created successfully"
    And the categories table shows "Garden"

  Scenario: TC_CAT_UI_07 Verify add category with empty name
    When I open "/admin/categories/add"
    And I click the element "#save-button"
    Then the "name" field shows "Category name is required"
    And I am on "/admin/categories/add"

  Scenario: TC_CAT_UI_08 Verify add category with 2-character name
    When I open "/admin/categories/add"
    And I type "ab" into "name"
    And I click the element "#save-button"
    Then the "name" field shows "Category name must be between 3 and 10 characters"

  Scenario: TC_CAT_UI_09 Verify duplicate category name
    When I open "/admin/categories/add"
    And I type "indoor" into "name"
    And I click the element "#save-button"
    Then the "name" field shows "Category name already exists"

  Scenario: TC_CAT_UI_10 Verify name is trimmed before validation
    When I open "/admin/categories/add"
    And I type "  Herb  " into "name"
    And I click the element "#save-button"
    Then the page shows "Category created successfully"
    And column 2 of the categories table does not include "  Herb  "
    And the categories table shows "Herb"

  Scenario: TC_CAT_UI_11 Verify parent dropdown lists only main categories
    When I open "/admin/categories/add"
    Then the "parentId" list does not offer "Herbs,Succulents,Flowers"
    And the "parentId" list offers "Indoor,Outdoor,Seasonal"

  Scenario: TC_CAT_UI_12 Verify Edit page excludes itself from parent list
    When I open "/admin/categories/edit/1"
    Then the input "name" has value "Indoor"
    And the "parentId" list offers "Outdoor,Seasonal"
    And the "parentId" list does not offer "Indoor"

  Scenario: TC_CAT_UI_13 Verify Edit with non-existent ID
    When I visit "/admin/categories/edit/999999" directly
    Then the element "#not-found" contains "Category not found"
    And the element "#category-form" is not shown

  Scenario: TC_CAT_UI_14 Verify delete category with sub-categories blocked
    When I open "/admin/categories"
    And I click "Delete" on the row of "Indoor"
    And I click OK in the confirmation prompt
    Then the page shows "Category cannot be deleted because it has 2 sub-categories."
    And the categories table shows "Indoor"

  Scenario: TC_CAT_UI_15 Verify delete unused category and Cancel button
    When I open "/admin/categories"
    And I click "Delete" on the row of "Seasonal"
    And I click OK in the confirmation prompt
    Then the page shows "Category deleted successfully"
    And column 2 of the categories table does not include "Seasonal"
    When I open "/admin/categories/add"
    And I click the "category-cancel" button
    Then I am on "/admin/categories"
