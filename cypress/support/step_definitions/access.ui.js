const { Given, Then } = require('@badeball/cypress-cucumber-preprocessor');

const tid = (id) => cy.get(`[data-testid="${id}"]`);

Then('the header is for a Guest', () => {
  tid('header-login').should('be.visible');
  tid('header-register').should('be.visible');
  tid('header-username').should('not.exist');
  tid('header-my-purchases').should('not.exist');
  tid('header-logout').should('not.exist');
});
Then('the header is for the Client {string}', (name) => {
  tid('header-username').should('have.text', name);
  tid('header-my-purchases').should('be.visible');
  tid('header-logout').should('be.visible');
  tid('header-login').should('not.exist');
  tid('header-register').should('not.exist');
});
Then('these menu items open these pages', (table) => {
  table.raw().forEach(([label, path]) => {
    cy.contains('#admin-menu a', label).click();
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
