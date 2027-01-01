Feature: Sales Management UI (224070P Harshana A.M.K)
  Scenarios run in order and share the same data.

  Background:
    Given I am logged in to the Admin app

  # Check that the sales table shows the right columns and lists the newest sale first.
  Scenario: TC_SALE_UI_01 Verify Sales list columns
    When I open "/admin/sales"
    Then the table headers include "Plant,Quantity,Total,Sold,Customer"
    And the plants listed are "Mint,Lavender,Peace Lily" in order

  # Check that the Customer column shows "Admin" for admin sales and the username for client sales.
  Scenario: TC_SALE_UI_02 Verify customer column values
    When I open "/admin/sales"
    Then the sale of "Peace Lily" shows customer "Admin"
    And the sale of "Lavender" shows customer "user"

  # Check that searching by part of a plant name filters the sales list.
  Scenario: TC_SALE_UI_03 Verify search by plant name
    When I open "/admin/sales"
    And I search sales for "LAV"
    Then the plants listed are "Lavender" in order

  # Check that searching "admin" shows only sales made by the admin.
  Scenario: TC_SALE_UI_04 Verify search by customer admin
    When I open "/admin/sales"
    And I search sales for "admin"
    Then the plants listed are "Peace Lily" in order

  # Check that the customer type dropdown filters sales by All, Admin, and Client.
  Scenario: TC_SALE_UI_05 Verify filter by customer type
    When I open "/admin/sales"
    Then the customer type filter shows "All"
    When I filter sales by customer type "Admin"
    Then the plants listed are "Peace Lily" in any order
    When I filter sales by customer type "Client"
    Then the plants listed are "Lavender,Mint" in any order
    When I filter sales by customer type "All"
    Then the plants listed are "Peace Lily,Lavender,Mint" in any order

  # Check that filtering by date range shows matching sales for today and none for tomorrow.
  Scenario: TC_SALE_UI_06 Verify filter by sold date range
    When I open "/admin/sales"
    And I filter sales from today to today
    Then the plants listed are "Peace Lily,Lavender,Mint" in any order
    When I filter sales from tomorrow to tomorrow
    Then the table shows "No sales found"

  # Check that an error is shown when the From date is after the To date.
  Scenario: TC_SALE_UI_07 Verify from date after To date
    When I open "/admin/sales"
    And I filter sales from "2026-11-10" to "2026-11-01"
    Then the page shows "soldFrom must be on or before soldTo"

  # Check that clicking the Total header sorts sales from lowest to highest and highest to lowest.
  Scenario: TC_SALE_UI_08 Verify sort by total price
    When I open "/admin/sales"
    And I click the "Total" column header
    Then the first plant listed is "Mint"
    When I click the "Total" column header
    Then the first plant listed is "Peace Lily"

  # Check that "No sales found" is shown when a search has no matching sales.
  Scenario: TC_SALE_UI_09 Verify no sales message
    When I open "/admin/sales"
    And I search sales for "zzzzzz"
    Then the table shows "No sales found"

  # Check that the Sell Plant dropdown only lists in-stock plants in alphabetical order.
  Scenario: TC_SALE_UI_10 Verify Sell Plant dropdown content
    When I open "/admin/sales"
    And I click Sell Plant
    Then the plant dropdown has only in-stock plants sorted by name

  # Check that selling a plant succeeds, adds the sale as Admin, and reduces the plant stock.
  Scenario: TC_SALE_UI_11 Verify Sell plant success
    When I open "/admin/sales/new"
    And I sell 2 of "Snake Plant"
    Then I am on "/admin/sales"
    And the page shows "Sale completed successfully"
    And the sale of "Snake Plant" shows customer "Admin"
    And plant 6 has stock 8

  # Check that selling more than the available stock shows an error and keeps the stock unchanged.
  Scenario: TC_SALE_UI_12 Verify quantity above stock
    When I open "/admin/sales/new"
    And I sell 6 of "Rose Red"
    Then the page shows "Only 5 items available in stock"
    And I am on "/admin/sales/new"
    And plant 4 has stock 5

  # Check that submitting a sale without selecting a plant shows a required field error.
  Scenario: TC_SALE_UI_13 Verify Plant not selected
    When I open "/admin/sales/new"
    And I submit a sale of 1 without choosing a plant
    Then the "plantId" field shows "Plant is required"
    And I am on "/admin/sales/new"

  # Check that deleting a sale removes it and restores the plant stock.
  Scenario: TC_SALE_UI_14 Verify delete sale and stock restored
    When I open "/admin/sales"
    And I delete the sale of "Peace Lily" and confirm
    Then the page shows "Sale deleted successfully"
    And plant 16 has stock 9

  # Check that clicking Cancel on the Sell Plant form returns to the list without creating a sale.
  Scenario: TC_SALE_UI_15 Verify Sell Plant Cancel button
    When I open "/admin/sales/new"
    And I fill a sale of 1 "Aloe Vera" and click Cancel
    Then I am on "/admin/sales"
    And plant 1 has stock 10
    And there is no sale of "Aloe Vera"
