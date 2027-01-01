const { Given, When, Then } = require('@badeball/cypress-cucumber-preprocessor');
const { adminToken, api } = require('../api');

const tid = (id) => cy.get(`[data-testid="${id}"]`);
const PASSWORDS = { user: 'User@123', nimal_01: 'Nimal@123' };
const LISTS = ['/admin/categories', '/admin/plants', '/admin/sales', '/admin/users', '/client/plants', '/client/purchases'];

// Opens a page and waits until its data has been loaded.
function open(path) {
  cy.visit(path);
  cy.get('body').should('not.have.class', 'd-none');
  cy.location('pathname').then((p) => {
    if (LISTS.includes(p)) cy.get('#list-summary').should('not.be.empty');
    if (p.startsWith('/admin/categories/')) cy.get('#parentId option').should('have.length.greaterThan', 1);
    if (p === '/admin/plants/add') cy.get('#categoryId option').should('have.length.greaterThan', 1);
    if (p === '/admin/sales/new') cy.get('#plantId option').should('have.length.greaterThan', 1);
  });
}

function login(app, username, password) {
  cy.visit(`/${app}/login`);
  cy.get('#username').type(username);
  cy.get('#password').type(password);
  cy.get('#login-submit').click();
  cy.location('pathname').should('not.eq', `/${app}/login`);
}

Given('I am logged in to the Admin app', () => login('admin', 'admin', 'Admin@123'));
Given('I am logged in to the Client app as {string}', (u) => login('client', u, PASSWORDS[u]));
Given('the account nimal_01 is {string}', (state) => {
  const action = state === 'Active' ? 'activate' : 'deactivate';
  // 409 (already in that state) is fine here.
  adminToken().then((t) => { api(t, 'PATCH', `/api/admin/users/3/${action}`); });
});

When('I open {string}', open);
When('I visit {string} directly', (path) => { cy.visit(path); });
When('I go to page {int}', (n) => { cy.get('#pagination').contains(new RegExp(`^${n}$`)).click(); });
When('I reload the page', () => { cy.reload(); });
When('I click the {string} column header', (label) => { cy.contains('th button.sort-link', label).click(); });
When('I search the {word} list for {string}', (module, text) => {
  cy.get('#search').clear().type(text);
  tid(`${module}-search-button`).click();
});
When('I type {string} into {string}', (text, id) => { cy.get(`#${id}`).clear().type(text, { parseSpecialCharSequences: false }); });
When('I click the element {string}', (selector) => { cy.get(selector).click(); });
When('I click the {string} button', (id) => { tid(id).click(); });
When('I choose {string} in the {string} list', (text, id) => {
  cy.contains(`#${id} option`, text).then((o) => { cy.get(`#${id}`).select(o.val()); });
});
When('I click {string} on the row of {string}', (action, name) => {
  cy.contains('tbody tr', name).contains('button', action).click();
});
When('I click OK in the confirmation prompt', () => {
  cy.get('#confirm-dialog').should('have.focus'); // wait for the fade-in to finish
  tid('confirm-ok').click();
});
When('I click Cancel in the confirmation prompt', () => {
  cy.get('#confirm-dialog').should('have.focus'); // wait for the fade-in to finish
  tid('confirm-cancel').click();
});

Then('I am on {string}', (path) => { cy.location('pathname').should('eq', path); });
Then('the page shows {string}', (text) => { cy.contains(text).should('be.visible'); });
Then('the {string} field shows {string}', (field, msg) => { cy.get(`#${field}-error`).should('have.text', msg); });
Then('the element {string} contains {string}', (sel, text) => { cy.get(sel).should('contain.text', text); });
Then('the element {string} is shown', (sel) => { cy.get(sel).should('be.visible'); });
Then('the element {string} is not shown', (sel) => { cy.get(sel).should('not.be.visible'); });
Then('the element {string} does not exist', (sel) => { cy.get(sel).should('not.exist'); });
Then('the input {string} has value {string}', (id, v) => { cy.get(`#${id}`).should('have.value', v); });
Then('the {string} list has the options {string}', (id, list) => {
  const want = list.split(',').sort();
  cy.get(`#${id} option`).should((o) => {
    const got = [...o].filter((x) => x.value !== '').map((x) => x.innerText.trim()).sort();
    expect(got).to.deep.eq(want);
  });
});
Then('the {string} list shows {string}', (id, label) => { cy.get(`#${id} option:selected`).should('contain.text', label); });

// column: 1 = first column. Badges such as "Low" are removed from the text.
const column = (rows, n) => [...rows]
  .filter((r) => r.cells.length >= n)
  .map((r) => r.cells[n - 1].innerText.replace(/\s*Low$/, '').trim());

Then('column {int} of the {word} table is {string} in order', (n, table, list) => {
  cy.get(`#${table}-body tr`).should((r) => expect(column(r, n)).to.deep.eq(list.split(',')));
});
Then('column {int} of the {word} table is {string} in any order', (n, table, list) => {
  cy.get(`#${table}-body tr`).should((r) => expect(column(r, n).sort()).to.deep.eq(list.split(',').sort()));
});
Then('column {int} of the {word} table starts with {string}', (n, table, list) => {
  const want = list.split(',');
  cy.get(`#${table}-body tr`).should((r) => expect(column(r, n).slice(0, want.length)).to.deep.eq(want));
});
Then('column {int} of the {word} table does not include {string}', (n, table, value) => {
  cy.get(`#${table}-body tr`).should((r) => {
    expect(column(r, n).length).to.be.greaterThan(0);
    expect(column(r, n)).not.to.include(value);
  });
});
Then('the {word} table shows {string}', (table, text) => { cy.get(`#${table}-body`).should('contain.text', text); });
Then('the {word} table has the headers {string}', (table, list) => {
  cy.get(`#${table}-table thead th`).should((th) => {
    const text = [...th].map((h) => h.innerText.toLowerCase()).join(' ');
    list.split(',').forEach((w) => expect(text).to.include(w.toLowerCase()));
  });
});
Then('the row of {string} contains {string}', (name, text) => { cy.contains('tbody tr', name).should('contain.text', text); });
