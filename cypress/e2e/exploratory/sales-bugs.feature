Feature: Bugs found by exploratory testing (224070P Harshana A.M.K.)
  Not part of the 180 test cases. Each scenario checks the correct behaviour
  and fails until the bug is fixed.

  # Check that filtering sales by a valid leap day (29 Feb 2028) returns 200 with an empty list.
  Scenario: BUG-007 Sales can be filtered by 29 February
    When the "Admin" sends GET "/api/admin/sales?soldFrom=2028-02-29&soldTo=2028-02-29"
    Then the status code is 200
    And the list has 0 items
