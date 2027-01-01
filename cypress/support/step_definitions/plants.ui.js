const { When, Then } = require('@badeball/cypress-cucumber-preprocessor');
const plantsPage = require('../pages/PlantsPage');
const plantForm = require('../pages/PlantFormPage');

When('I fill the plant form with {string}, {string}, {string}, {string}', (name, category, price, quantity) => {
  plantForm.fillAndSave(name, category, price, quantity);
});

// The list has 10 plants per page, so both pages are read.
Then('the Low badge is shown only for {string} across all pages', (list) => {
  const low = [];
  const collect = () => plantsPage.rows().then((rows) => {
    [...rows].filter((r) => r.querySelector('.badge-low'))
      .forEach((r) => low.push(r.cells[0].innerText.trim()));
  });
  collect();
  plantsPage.goToPage(2);
  plantsPage.summary().should('contain.text', '11');
  collect().then(() => expect(low.sort()).to.deep.eq(list.split(',').sort()));
});
