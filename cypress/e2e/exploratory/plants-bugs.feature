Feature: Bugs found by exploratory testing (224019U Bandara H.G.P.M.)
  Not part of the 180 test cases. Each scenario checks the correct behaviour
  and fails until the bug is fixed.

  # Check that page 2 of the plant list starts with Peace Lily and no plant is missing.
  Scenario: BUG-005 Page 2 of the plant list does not skip a plant
    When the "Admin" sends GET "/api/admin/plants?page=2&size=10"
    Then the status code is 200
    And the listed "name" values are "Peace Lily,Rose Red,Rosemary,Sage,Snake Plant,Thyme"
