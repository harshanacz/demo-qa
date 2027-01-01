# IS4600 Group 13 - Test Automation (Cypress + Cucumber)

15 API + 15 UI scenarios for each member, 180 in total, plus 9 scenarios for the bugs found by exploratory testing.

| Folder in cypress/e2e | Member | Run only this module |
|---|---|---|
| access | 224060K Gunathilaka S.G.S.K. | npm run test:access |
| categories | 224188J Sumanarathna H.M.D.B. | npm run test:categories |
| plants | 224019U Bandara H.G.P.M. | npm run test:plants |
| sales | 224070P Harshana A.M.K. | npm run test:sales |
| users | 224203E Viduranga G.J.S. | npm run test:users |
| client | 224238N Jayawardhana W.A.J.M. | npm run test:client |

## Where is Cucumber and where is Cypress
- Cucumber: the `.feature` files in `cypress/e2e/` (Given / When / Then)
- Step definitions (the code behind each line): `cypress/support/step_definitions/`
- Cypress: runs the steps in a browser and sends the API requests
- They are connected by `@badeball/cypress-cucumber-preprocessor`

## Page Object Model (POM)
`cypress/support/pages/` has one class for each page. It holds the selectors and the actions of that page.
The step definitions call these classes, so a change in the UI is fixed in one place.
- Shared: `BasePage` (open a page), `ListPage` (search, sort, table), `FormPage` (inputs, dropdowns, errors), `LoginPage`, `ConfirmDialog`, `AdminMenu`
- Access: `ClientHeader`, `AdminMenu`
- Categories: `CategoryFormPage`
- Plants: `PlantsPage`, `PlantFormPage`
- Sales: `SalesPage`, `SellPlantPage`
- Users and Dashboard: `DashboardPage`, `AdminMenu`
- Client: `RegisterPage`, `CatalogPage`, `BuyPlantPage`, `PurchasesPage`
- The general steps such as `the element "#buy-button" is shown` take the selector from the feature file.

## Before running
- Java, MySQL 8.0 and Node.js installed
- The application running on http://localhost:8080 (`npm run app` starts the Task 3 jar in `resources/`)
- WARNING: every run empties the `qa_training_app` database and loads the test data again
- DB settings are at the top of `cypress.config.js`

## Run
    npm install
    npm test            # everything: 180 test cases + 9 exploratory bugs, report in reports/report.html
    npm run test:cases  # only the 180 test cases
    npm run test:bugs   # only the 9 exploratory bugs
    npm run open        # watch it run in the browser

## GitHub Actions
`.github/workflows/tests.yml` runs all 189 scenarios on every push to main (or from the Actions tab).
- It runs the application from `resources/`.
- The result is 172 passed and 17 failed (the bugs below), so the run is marked red.
- The report and screenshots are in the `test-report` artifact of each run.

## Expected failures (bugs in the application, not in the test code)
| Test case | Bug |
|---|---|
| TC_PLANT_API_05 | BUG-004 price 0 accepted |
| TC_PLANT_UI_01 | BUG-006 Low badge at quantity 5 |
| TC_SALE_UI_07 | BUG-008 date message differs from the SRS |
| TC_USER_UI_08 | BUG-009 Cancel still deactivates |
| TC_CLIENT_API_13 | BUG-012 stock not reduced |
| TC_CLIENT_API_15 | BUG-013 other Clients' purchases returned |
| TC_CLIENT_UI_08 | BUG-014 out of stock shown as In Stock |
| TC_CLIENT_UI_15 | BUG-016 purchase time 5 h 30 min early |

## Bugs found by exploratory testing (not part of the 180)
`cypress/e2e/exploratory/` has one file for each member, with one scenario for each of the 9 bugs that have no Task 1 test case:
BUG-001, 002, 003, 005, 007, 010, 011, 015 and 017.
- `npm test` includes them. Run only these with `npm run test:bugs`.
- All 9 are expected to fail until the application is fixed.

## Notes
- TC_ACC_UI_15 does not wait 8 hours: it moves the saved expiry time in the browser into the past.
- TC_USER_UI_10 does the Admin action through the API instead of a second browser.
- TC_USER_API_14 uses the real field names `mainCategories` and `subCategories`.
