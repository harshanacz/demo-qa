Feature: Plant Management UI (224019U Bandara H.G.P.M.)
  Scenarios run in order and share the same data.

  Background:
    Given I am logged in to the Admin app

  # Check that the list shows the right columns and order, and Low only for stock below 5. Fails because of BUG-006.
  Scenario: TC_PLANT_UI_01 Verify Plant list default view
    When I open "/admin/plants"
    Then the plants table has the headers "Name,Category,Price,Quantity"
    And column 1 of the plants table starts with "Aloe Vera,Basil,Cactus Mini"
    And the row of "Aloe Vera" contains "12.50"
    And the Low badge is shown only for "Basil,Cactus Mini,Mint" across all pages

  # Check that searching by name works with capital letters.
  Scenario: TC_PLANT_UI_02 Verify search plants
    When I open "/admin/plants"
    And I search the plant list for "ALOE"
    Then column 1 of the plants table is "Aloe Vera" in order

  # Check that filtering by Indoor shows its plants and does not show Rose Red.
  Scenario: TC_PLANT_UI_03 Verify filter by main category
    When I open "/admin/plants"
    And I choose "Indoor" in the "categoryId" list
    And I click the "plant-search-button" button
    Then column 1 of the plants table does not include "Rose Red"
    And the plants table shows "Aloe Vera"
    And the plants table shows "Basil"

  # Check that clicking the Price header sorts from low to high, and clicking again from high to low.
  Scenario: TC_PLANT_UI_04 Verify sort by Price
    When I open "/admin/plants"
    And I click the "Price" column header
    Then column 1 of the plants table starts with "Parsley,Oregano"
    When I click the "Price" column header
    Then column 1 of the plants table starts with "Rose Red,Snake Plant"

  # Check that "No plants found" is shown when a search has no matches.
  Scenario: TC_PLANT_UI_05 Verify no plants message
    When I open "/admin/plants"
    And I search the plant list for "zzzzzz"
    Then the plants table shows "No plants found"

  # Check that a new plant can be added and appears in the list with the right details.
  Scenario: TC_PLANT_UI_06 Verify add plant success
    When I open "/admin/plants"
    And I click the "add-plant" button
    And I fill the plant form with "Spider Plant", "Herbs", "12.5", "10"
    Then I am on "/admin/plants"
    And the page shows "Plant created successfully"
    When I search the plant list for "Spider Plant"
    Then the row of "Spider Plant" contains "Herbs"
    And the row of "Spider Plant" contains "12.50"
    And the row of "Spider Plant" contains "10"

  # Check that saving an empty form shows an error under each field.
  Scenario: TC_PLANT_UI_07 Verify add plant with all fields empty
    When I open "/admin/plants/add"
    And I click the element "#save-button"
    Then the "name" field shows "Plant name is required"
    And the "price" field shows "Price is required"
    And the "quantity" field shows "Quantity is required"
    And the "categoryId" field shows "Category is required"

  # Check that a price above 10000.00 shows an error.
  Scenario: TC_PLANT_UI_08 Verify Plant price above maximum
    When I open "/admin/plants/add"
    And I fill the plant form with "Rare Two", "Herbs", "10000.01", "1"
    Then the "price" field shows "Price cannot exceed 10000.00"

  # Check that a price with 3 decimal places shows an error.
  Scenario: TC_PLANT_UI_09 Verify Plant price with 3 decimals
    When I open "/admin/plants/add"
    And I fill the plant form with "Dec Three", "Herbs", "10.505", "1"
    Then the "price" field shows "Price can have at most 2 decimal places"

  # Check that a decimal quantity shows an error.
  Scenario: TC_PLANT_UI_10 Verify quantity decimal in UI
    When I open "/admin/plants/add"
    And I fill the plant form with "Qty Dec", "Herbs", "5", "2.5"
    Then the "quantity" field shows "Quantity must be a whole number"

  # Check that a plant name that already exists shows an error.
  Scenario: TC_PLANT_UI_11 Verify duplicate plant name
    When I open "/admin/plants/add"
    And I fill the plant form with "aloe vera", "Succulents", "5", "1"
    Then the "name" field shows "Plant name already exists"

  # Check that the Category dropdown lists only sub-categories.
  Scenario: TC_PLANT_UI_12 Verify Category dropdown lists only sub-categories
    When I open "/admin/plants/add"
    Then the "categoryId" list has the options "Herbs,Succulents,Flowers"

  # Check that editing an ID that does not exist shows "Plant not found" and no form.
  Scenario: TC_PLANT_UI_13 Verify Edit plant not found
    When I visit "/admin/plants/edit/999999" directly
    Then the element "#not-found" contains "Plant not found"
    And the element "#plant-form" is not shown

  # Check that a plant without sales can be deleted.
  Scenario: TC_PLANT_UI_14 Verify delete plant success
    When I open "/admin/plants"
    And I search the plant list for "Parsley"
    And I click "Delete" on the row of "Parsley"
    And I click OK in the confirmation prompt
    Then the page shows "Plant deleted successfully"
    And the plants table shows "No plants found"

  # Check that a plant that has sales cannot be deleted and stays in the list.
  Scenario: TC_PLANT_UI_15 Verify delete plant with sales blocked
    When I open "/admin/plants"
    And I search the plant list for "Peace Lily"
    And I click "Delete" on the row of "Peace Lily"
    And I click OK in the confirmation prompt
    Then the page shows "Plant cannot be deleted because it has sales records."
    And the plants table shows "Peace Lily"
