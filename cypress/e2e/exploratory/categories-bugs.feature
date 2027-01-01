Feature: Bugs found by exploratory testing (224188J Sumanarathna H.M.D.B.)
  Not part of the 180 test cases. Each scenario checks the correct behaviour
  and fails until the bug is fixed.

  # Check that clicking Reset also clears the search box.
  Scenario: BUG-003 Reset clears the category search box
    Given I am logged in to the Admin app
    When I open "/admin/categories"
    And I search the category list for "indoo"
    Then column 2 of the categories table is "Indoor" in order
    When I click the "category-reset-button" button
    Then the categories table shows "Outdoor"
    And the input "search" has value ""
