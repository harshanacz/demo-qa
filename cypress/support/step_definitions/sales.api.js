const { When, Then } = require('@badeball/cypress-cucumber-preprocessor');
const { adminToken, api } = require('../api');
const { sriLankaDay } = require('../dates');

const res = () => cy.get('@res');

When('the {string} asks for the sales sold today', () => {
  const d = sriLankaDay();
  adminToken().then((t) => { api(t, 'GET', `/api/admin/sales?soldFrom=${d}&soldTo=${d}`).as('res'); });
});

Then('the sale has customer {string}, unit price {float} and total price {float}', (customer, unit, total) => {
  res().its('body.data').should((d) => {
    expect(d.customer).to.eq(customer);
    expect(d.unitPrice).to.eq(unit);
    expect(d.totalPrice).to.eq(total);
  });
});

Then('{int} sales are returned, newest first, with page size {int}', (n, size) => {
  res().its('body.data').should((d) => {
    expect(d.content).to.have.length(n);
    expect(d.size).to.eq(size);
    const times = d.content.map((s) => Date.parse(s.soldDate));
    expect(times).to.deep.eq([...times].sort((a, b) => b - a));
  });
});

Then('the customers returned are {string}', (list) => {
  res().its('body.data.content').should((c) =>
    expect([...new Set(c.map((s) => s.customer))].sort()).to.deep.eq(list.split(',').sort()));
});

Then('{int} sales are returned with UTC sold dates', (n) => {
  res().its('body.data.content').should((c) => {
    expect(c).to.have.length(n);
    c.forEach((s) => expect(s.soldDate).to.match(/Z$/));
  });
});
