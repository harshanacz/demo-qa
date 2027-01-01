const { Given, Then } = require('@badeball/cypress-cucumber-preprocessor');
const header = require('../pages/ClientHeader');
const adminMenu = require('../pages/AdminMenu');

Then('the header is for a Guest', () => {
  header.loginLink().should('be.visible');
  header.registerLink().should('be.visible');
  header.username().should('not.exist');
  header.myPurchasesLink().should('not.exist');
  header.logoutLink().should('not.exist');
});
Then('the header is for the Client {string}', (name) => {
  header.username().should('have.text', name);
  header.myPurchasesLink().should('be.visible');
  header.logoutLink().should('be.visible');
  header.loginLink().should('not.exist');
  header.registerLink().should('not.exist');
});
Then('these menu items open these pages', (table) => {
  table.raw().forEach(([label, path]) => {
    adminMenu.clickItem(label);
    cy.location('pathname').should('eq', path);
  });
});
// The token lasts 8 hours, so the expiry time saved by the page is moved into the past instead of waiting.
Given('the saved Admin session is past its expiry time', () => {
  cy.window().then((win) => {
    const s = JSON.parse(win.localStorage.getItem('qa.admin.session'));
    s.expiresAt = new Date(Date.now() - 60000).toISOString();
    win.localStorage.setItem('qa.admin.session', JSON.stringify(s));
  });
});
