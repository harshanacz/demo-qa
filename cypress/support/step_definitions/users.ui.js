const { When, Then } = require('@badeball/cypress-cucumber-preprocessor');
const { adminToken, api } = require('../api');

Then('the account nimal_01 has status {string}', (status) => {
  adminToken().then((t) => {
    api(t, 'GET', '/api/admin/users?search=nimal_01').its('body.data.content.0.status').should('eq', status);
  });
});
// Gives a wrongly sent request time to reach the server before the page is reloaded.
When('I wait for the page to settle', () => { cy.wait(1500); });
Then('the element {string} does not exist or is hidden', (sel) => {
  cy.get('body').should((b) => expect(b.find(`${sel}:visible`)).to.have.length(0));
});
Then('the dashboard shows these counts', (table) => {
  table.raw().forEach(([id, value]) => { cy.get(`[data-testid="${id}"]`).should('have.text', value); });
});
Then('only the menu item {string} is highlighted', (label) => {
  cy.get('#admin-menu a.nav-link.active').should('have.length', 1).and('contain.text', label);
});
When('I click {string} in the menu', (label) => { cy.contains('#admin-menu a', label).click(); });
