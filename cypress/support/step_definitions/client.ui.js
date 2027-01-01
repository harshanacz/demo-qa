const { When, Then } = require('@badeball/cypress-cucumber-preprocessor');
const registerPage = require('../pages/RegisterPage');
const catalogPage = require('../pages/CatalogPage');
const buyPage = require('../pages/BuyPlantPage');
const purchasesPage = require('../pages/PurchasesPage');

const names = (links) => [...links].map((a) => a.innerText.trim());

Then('the registration form has all five fields with masked passwords', () => {
  registerPage.fields.forEach((f) => registerPage.input(f).should('be.visible'));
  registerPage.input('password').type('abc').should('have.attr', 'type', 'password');
  registerPage.input('confirmPassword').type('abc').should('have.attr', 'type', 'password');
});
When('I register with {string}, {string}, {string}, {string}, {string}', (...values) => { registerPage.register(values); });
Then('the catalog shows {int} plants from {string} to {string}', (n, first, last) => {
  catalogPage.plantNames().should((a) => {
    expect(names(a)).to.have.length(n);
    expect(names(a)[0]).to.eq(first);
    expect(names(a)[n - 1]).to.eq(last);
  });
});
Then('the first catalog plant is {string}', (name) => {
  catalogPage.plantNames().should((a) => expect(names(a)[0]).to.eq(name));
});
Then('the catalog does not include {string}', (name) => {
  catalogPage.plantNames().should((a) => {
    expect(names(a).length).to.be.greaterThan(0);
    expect(names(a)).not.to.include(name);
  });
});
Then('the card of {string} has badge {string} with class {string}', (name, text, css) => {
  catalogPage.badge(name).should('have.text', text).and('have.class', css);
});
Then('the Buy button of {string} is disabled', (name) => { catalogPage.buyButton(name).should('be.disabled'); });
When('I sort the catalog by {string}', (value) => { catalogPage.sortBy(value); });
Then('the Confirm Purchase button is disabled', () => { buyPage.confirmButton().should('be.disabled'); });

// The purchase time must be the current Sri Lanka time (a few minutes of tolerance).
Then('the newest purchase is {string}, {string}, {string}, {string}, made just now', (...expected) => {
  purchasesPage.newestPurchase().should((row) => {
    const text = row.text();
    expected.forEach((v) => expect(text).to.include(v));
    const recent = [-3, -2, -1, 0, 1].map((m) => new Date(Date.now() + m * 60000).toLocaleString('en-GB', {
      timeZone: 'Asia/Colombo', day: '2-digit', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit', hour12: false,
    }));
    expect(recent.some((d) => text.includes(d)), `one of ${recent.join(' | ')}`).to.eq(true);
  });
});
