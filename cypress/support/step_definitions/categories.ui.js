const { Given, Then } = require('@badeball/cypress-cucumber-preprocessor');
const { adminToken, api } = require('../api');

const EXTRA = ['Cat01', 'Cat02', 'Cat03', 'Cat04', 'Cat05'];

Given('5 extra main categories Cat01 to Cat05 exist', () => {
  adminToken().then((t) => EXTRA.forEach((name) => {
    api(t, 'POST', '/api/admin/categories', { name }).its('status').should('eq', 201);
  }));
});

// Removed again so the later scenarios see only the seed categories.
Then('the extra categories are removed', () => {
  adminToken().then((t) => {
    api(t, 'GET', '/api/admin/categories?size=100').then((r) => {
      r.body.data.content.filter((c) => EXTRA.includes(c.name))
        .forEach((c) => { api(t, 'DELETE', `/api/admin/categories/${c.id}`); });
    });
  });
});

const labels = (o) => [...o].map((x) => x.innerText.trim());
Then('the {string} list offers {string}', (id, list) => {
  cy.get(`#${id} option`).should((o) => list.split(',').forEach((v) => expect(labels(o)).to.include(v)));
});
Then('the {string} list does not offer {string}', (id, list) => {
  cy.get(`#${id} option`).should((o) => list.split(',').forEach((v) => expect(labels(o)).not.to.include(v)));
});
