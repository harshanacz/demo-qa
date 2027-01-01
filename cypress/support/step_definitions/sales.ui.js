const { When, Then } = require('@badeball/cypress-cucumber-preprocessor');

const tid = (id) => cy.get(`[data-testid="${id}"]`);
const { sriLankaDay: day } = require('../dates');
const names = (c) => [...c].map((tr) => tr.cells[0].innerText.trim());
const rows = () => cy.get('#sales-body tr');
const saleRow = (plant) => cy.contains('#sales-body tr', plant);

When('I search sales for {string}', (text) => {
  cy.get('#search').clear().type(text);
  tid('sale-search-button').click();
});

When('I filter sales by customer type {string}', (label) => {
  cy.contains('#customerType option', new RegExp(`^${label}`, 'i'))
    .then((o) => cy.get('#customerType').select(o.val()));
  tid('sale-search-button').click();
});

function filterDates(from, to) {
  cy.get('#soldFrom').invoke('val', from);
  cy.get('#soldTo').invoke('val', to);
  tid('sale-search-button').click();
}
When('I filter sales from today to today', () => filterDates(day(0), day(0)));
When('I filter sales from tomorrow to tomorrow', () => filterDates(day(1), day(1)));
When('I filter sales from {string} to {string}', filterDates);

When('I click Sell Plant', () => tid('sell-plant').click());

const choose = (plant) => cy.contains('#plantId option', plant).then((o) => cy.get('#plantId').select(o.val()));

When('I sell {int} of {string}', (qty, plant) => {
  choose(plant);
  cy.get('#quantity').clear().type(String(qty));
  cy.get('#sell-button').click();
});
When('I submit a sale of {int} without choosing a plant', (qty) => {
  cy.get('#quantity').clear().type(String(qty));
  cy.get('#sell-button').click();
});
When('I fill a sale of {int} {string} and click Cancel', (qty, plant) => {
  choose(plant);
  cy.get('#quantity').clear().type(String(qty));
  tid('sell-cancel').click();
});
When('I delete the sale of {string} and confirm', (plant) => {
  saleRow(plant).contains('button', 'Delete').click();
  cy.get('#confirm-dialog').should('have.focus');
  tid('confirm-ok').click();
});

Then('the table headers include {string}', (list) =>
  cy.get('#sales-table thead th').should((th) => {
    const text = [...th].map((h) => h.innerText).join(' ');
    list.split(',').forEach((w) => expect(text).to.include(w));
  }));

// "should" retries until the table has finished loading.
Then('the plants listed are {string} in order', (list) =>
  rows().should((r) => expect(names(r)).to.deep.eq(list.split(','))));
Then('the plants listed are {string} in any order', (list) =>
  rows().should((r) => expect(names(r).sort()).to.deep.eq(list.split(',').sort())));
Then('the first plant listed is {string}', (name) =>
  rows().should((r) => expect(names(r)[0]).to.eq(name)));

Then('the sale of {string} shows customer {string}', (plant, customer) =>
  saleRow(plant).find('td').should((td) =>
    expect([...td].map((c) => c.innerText.trim())).to.include(customer)));
Then('there is no sale of {string}', (plant) => {
  rows().should('have.length.greaterThan', 0);
  cy.contains('#sales-body tr', plant).should('not.exist');
});

Then('the customer type filter shows {string}', (label) =>
  cy.get('#customerType option:selected').should('contain.text', label));
Then('the table shows {string}', (text) => cy.get('#sales-body').should('contain.text', text));
Then('the plant dropdown has only in-stock plants sorted by name', () =>
  cy.get('#plantId option[value!=""]').should('have.length.greaterThan', 0).should((o) => {
    const labels = [...o].map((x) => x.innerText.trim());
    expect(labels).to.include('Aloe Vera (Stock: 10)');
    expect(labels.join('|')).not.to.include('Cactus Mini');
    const byName = (a, b) => a.toLowerCase().localeCompare(b.toLowerCase());
    expect(labels).to.deep.eq([...labels].sort(byName));
  }));
