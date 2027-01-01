const { Given, Then } = require('@badeball/cypress-cucumber-preprocessor');
const { adminToken, api } = require('../api');
const categoryForm = require('../pages/CategoryFormPage');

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

Then('the {string} list offers {string}', (id, list) => {
  categoryForm.options(id).should((o) => list.split(',').forEach((v) => expect(categoryForm.optionLabels(o)).to.include(v)));
});
Then('the {string} list does not offer {string}', (id, list) => {
  categoryForm.options(id).should((o) => list.split(',').forEach((v) => expect(categoryForm.optionLabels(o)).not.to.include(v)));
});
