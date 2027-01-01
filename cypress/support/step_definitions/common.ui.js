const { Given, When, Then } = require('@badeball/cypress-cucumber-preprocessor');
const { adminToken, api } = require('../api');
const BasePage = require('../pages/BasePage');
const ListPage = require('../pages/ListPage');
const FormPage = require('../pages/FormPage');
const loginPage = require('../pages/LoginPage');
const confirmDialog = require('../pages/ConfirmDialog');

// These steps work on any page, so they use the shared page classes.
const basePage = new BasePage();
const listPage = new ListPage();
const formPage = new FormPage();
const PASSWORDS = { user: 'User@123', nimal_01: 'Nimal@123' };

Given('I am logged in to the Admin app', () => loginPage.login('admin', 'admin', 'Admin@123'));
Given('I am logged in to the Client app as {string}', (u) => loginPage.login('client', u, PASSWORDS[u]));
Given('the account nimal_01 is {string}', (state) => {
  const action = state === 'Active' ? 'activate' : 'deactivate';
  // 409 (already in that state) is fine here.
  adminToken().then((t) => { api(t, 'PATCH', `/api/admin/users/3/${action}`); });
});

When('I open {string}', (path) => basePage.open(path));
When('I visit {string} directly', (path) => { cy.visit(path); });
When('I go to page {int}', (n) => { listPage.goToPage(n); });
When('I reload the page', () => { cy.reload(); });
When('I click the {string} column header', (label) => { listPage.sortByColumn(label); });
When('I search the {word} list for {string}', (module, text) => { listPage.searchList(module, text); });
When('I type {string} into {string}', (text, id) => { formPage.typeInto(id, text); });
When('I click the element {string}', (selector) => { cy.get(selector).click(); });
When('I click the {string} button', (id) => { basePage.byTestId(id).click(); });
When('I choose {string} in the {string} list', (text, id) => { formPage.choose(id, text); });
When('I click {string} on the row of {string}', (action, name) => { listPage.clickRowButton(name, action); });
When('I click OK in the confirmation prompt', () => { confirmDialog.clickOk(); });
When('I click Cancel in the confirmation prompt', () => { confirmDialog.clickCancel(); });

Then('I am on {string}', (path) => { cy.location('pathname').should('eq', path); });
Then('the page shows {string}', (text) => { cy.contains(text).should('be.visible'); });
Then('the {string} field shows {string}', (field, msg) => { formPage.errorOf(field).should('have.text', msg); });
Then('the element {string} contains {string}', (sel, text) => { cy.get(sel).should('contain.text', text); });
Then('the element {string} is shown', (sel) => { cy.get(sel).should('be.visible'); });
Then('the element {string} is not shown', (sel) => { cy.get(sel).should('not.be.visible'); });
Then('the element {string} does not exist', (sel) => { cy.get(sel).should('not.exist'); });
Then('the input {string} has value {string}', (id, v) => { formPage.input(id).should('have.value', v); });
Then('the {string} list has the options {string}', (id, list) => {
  const want = list.split(',').sort();
  formPage.options(id).should((o) => {
    const got = [...o].filter((x) => x.value !== '').map((x) => x.innerText.trim()).sort();
    expect(got).to.deep.eq(want);
  });
});
Then('the {string} list shows {string}', (id, label) => { formPage.selectedOption(id).should('contain.text', label); });

// column: 1 = first column. Badges such as "Low" are removed from the text.
const column = (rows, n) => [...rows]
  .filter((r) => r.cells.length >= n)
  .map((r) => r.cells[n - 1].innerText.replace(/\s*Low$/, '').trim());

Then('column {int} of the {word} table is {string} in order', (n, table, list) => {
  listPage.tableRows(table).should((r) => expect(column(r, n)).to.deep.eq(list.split(',')));
});
Then('column {int} of the {word} table is {string} in any order', (n, table, list) => {
  listPage.tableRows(table).should((r) => expect(column(r, n).sort()).to.deep.eq(list.split(',').sort()));
});
Then('column {int} of the {word} table starts with {string}', (n, table, list) => {
  const want = list.split(',');
  listPage.tableRows(table).should((r) => expect(column(r, n).slice(0, want.length)).to.deep.eq(want));
});
Then('column {int} of the {word} table does not include {string}', (n, table, value) => {
  listPage.tableRows(table).should((r) => {
    expect(column(r, n).length).to.be.greaterThan(0);
    expect(column(r, n)).not.to.include(value);
  });
});
Then('the {word} table shows {string}', (table, text) => { listPage.tableBody(table).should('contain.text', text); });
Then('the {word} table has the headers {string}', (table, list) => {
  listPage.tableHeaders(table).should((th) => {
    const text = [...th].map((h) => h.innerText.toLowerCase()).join(' ');
    list.split(',').forEach((w) => expect(text).to.include(w.toLowerCase()));
  });
});
Then('the row of {string} contains {string}', (name, text) => { listPage.rowOf(name).should('contain.text', text); });
