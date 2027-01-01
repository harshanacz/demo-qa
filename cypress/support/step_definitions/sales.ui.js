const { When, Then } = require('@badeball/cypress-cucumber-preprocessor');
const { sriLankaDay: day } = require('../dates');
const salesPage = require('../pages/SalesPage');
const sellPlantPage = require('../pages/SellPlantPage');

const names = (c) => [...c].map((tr) => tr.cells[0].innerText.trim());

When('I search sales for {string}', (text) => salesPage.search(text));
When('I filter sales by customer type {string}', (label) => salesPage.filterByCustomerType(label));
When('I filter sales from today to today', () => salesPage.filterByDates(day(0), day(0)));
When('I filter sales from tomorrow to tomorrow', () => salesPage.filterByDates(day(1), day(1)));
When('I filter sales from {string} to {string}', (from, to) => salesPage.filterByDates(from, to));
When('I click Sell Plant', () => salesPage.clickSellPlant());
When('I delete the sale of {string} and confirm', (plant) => salesPage.deleteSale(plant));

When('I sell {int} of {string}', (qty, plant) => {
  sellPlantPage.choosePlant(plant);
  sellPlantPage.enterQuantity(qty);
  sellPlantPage.submit();
});
When('I submit a sale of {int} without choosing a plant', (qty) => {
  sellPlantPage.enterQuantity(qty);
  sellPlantPage.submit();
});
When('I fill a sale of {int} {string} and click Cancel', (qty, plant) => {
  sellPlantPage.choosePlant(plant);
  sellPlantPage.enterQuantity(qty);
  sellPlantPage.cancel();
});

Then('the table headers include {string}', (list) =>
  salesPage.headers().should((th) => {
    const text = [...th].map((h) => h.innerText).join(' ');
    list.split(',').forEach((w) => expect(text).to.include(w));
  }));

// "should" retries until the table has finished loading.
Then('the plants listed are {string} in order', (list) =>
  salesPage.rows().should((r) => expect(names(r)).to.deep.eq(list.split(','))));
Then('the plants listed are {string} in any order', (list) =>
  salesPage.rows().should((r) => expect(names(r).sort()).to.deep.eq(list.split(',').sort())));
Then('the first plant listed is {string}', (name) =>
  salesPage.rows().should((r) => expect(names(r)[0]).to.eq(name)));

Then('the sale of {string} shows customer {string}', (plant, customer) =>
  salesPage.saleOf(plant).find('td').should((td) =>
    expect([...td].map((c) => c.innerText.trim())).to.include(customer)));
Then('there is no sale of {string}', (plant) => {
  salesPage.rows().should('have.length.greaterThan', 0);
  salesPage.saleOf(plant).should('not.exist');
});

Then('the customer type filter shows {string}', (label) =>
  salesPage.selectedCustomerType().should('contain.text', label));
Then('the table shows {string}', (text) => salesPage.body().should('contain.text', text));
Then('the plant dropdown has only in-stock plants sorted by name', () =>
  sellPlantPage.plantOptions().should('have.length.greaterThan', 0).should((o) => {
    const labels = [...o].map((x) => x.innerText.trim());
    expect(labels).to.include('Aloe Vera (Stock: 10)');
    expect(labels.join('|')).not.to.include('Cactus Mini');
    const byName = (a, b) => a.toLowerCase().localeCompare(b.toLowerCase());
    expect(labels).to.deep.eq([...labels].sort(byName));
  }));
