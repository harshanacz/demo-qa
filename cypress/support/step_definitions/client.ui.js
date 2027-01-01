const { When, Then } = require('@badeball/cypress-cucumber-preprocessor');

const FIELDS = ['fullName', 'email', 'username', 'password', 'confirmPassword'];
const card = (name) => cy.contains('#plant-grid .plant-name', new RegExp(`^${name}$`)).closest('.plant-card');
const names = (links) => [...links].map((a) => a.innerText.trim());

Then('the registration form has all five fields with masked passwords', () => {
  FIELDS.forEach((f) => cy.get(`#${f}`).should('be.visible'));
  cy.get('#password').type('abc').should('have.attr', 'type', 'password');
  cy.get('#confirmPassword').type('abc').should('have.attr', 'type', 'password');
});
When('I register with {string}, {string}, {string}, {string}, {string}', (...values) => {
  FIELDS.forEach((f, i) => cy.get(`#${f}`).type(values[i]));
  cy.get('#register-submit').click();
});
Then('the catalog shows {int} plants from {string} to {string}', (n, first, last) => {
  cy.get('#plant-grid .plant-name').should((a) => {
    expect(names(a)).to.have.length(n);
    expect(names(a)[0]).to.eq(first);
    expect(names(a)[n - 1]).to.eq(last);
  });
});
Then('the first catalog plant is {string}', (name) => {
  cy.get('#plant-grid .plant-name').should((a) => expect(names(a)[0]).to.eq(name));
});
Then('the catalog does not include {string}', (name) => {
  cy.get('#plant-grid .plant-name').should((a) => {
    expect(names(a).length).to.be.greaterThan(0);
    expect(names(a)).not.to.include(name);
  });
});
Then('the card of {string} has badge {string} with class {string}', (name, text, css) => {
  card(name).find('.stock-badge').should('have.text', text).and('have.class', css);
});
Then('the Buy button of {string} is disabled', (name) => { card(name).find('.btn-buy').should('be.disabled'); });
When('I sort the catalog by {string}', (value) => {
  cy.get('#sort').select(value);
  cy.get('[data-testid="catalog-search-button"]').click();
});
Then('the Confirm Purchase button is disabled', () => { cy.get('#confirm-purchase').should('be.disabled'); });

// The purchase time must be the current Sri Lanka time (a few minutes of tolerance).
Then('the newest purchase is {string}, {string}, {string}, {string}, made just now', (...expected) => {
  cy.get('#purchases-body tr').first().should((row) => {
    const text = row.text();
    expected.forEach((v) => expect(text).to.include(v));
    const recent = [-3, -2, -1, 0, 1].map((m) => new Date(Date.now() + m * 60000).toLocaleString('en-GB', {
      timeZone: 'Asia/Colombo', day: '2-digit', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit', hour12: false,
    }));
    expect(recent.some((d) => text.includes(d)), `one of ${recent.join(' | ')}`).to.eq(true);
  });
});
