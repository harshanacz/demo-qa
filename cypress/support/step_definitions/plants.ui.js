const { When, Then } = require('@badeball/cypress-cucumber-preprocessor');

When('I fill the plant form with {string}, {string}, {string}, {string}', (name, category, price, quantity) => {
  cy.get('#name').type(name);
  cy.contains('#categoryId option', category).then((o) => { cy.get('#categoryId').select(o.val()); });
  cy.get('#price').type(price);
  cy.get('#quantity').type(quantity);
  cy.get('#save-button').click();
});

// The list has 10 plants per page, so both pages are read.
Then('the Low badge is shown only for {string} across all pages', (list) => {
  const low = [];
  const collect = () => cy.get('#plants-body tr').then((rows) => {
    [...rows].filter((r) => r.querySelector('.badge-low'))
      .forEach((r) => low.push(r.cells[0].innerText.trim()));
  });
  collect();
  cy.get('#pagination').contains(/^2$/).click();
  cy.get('#list-summary').should('contain.text', '11');
  collect().then(() => expect(low.sort()).to.deep.eq(list.split(',').sort()));
});
