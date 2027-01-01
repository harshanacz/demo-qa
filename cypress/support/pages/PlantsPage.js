const ListPage = require('./ListPage');

// /admin/plants
class PlantsPage extends ListPage {
  rows() { return this.tableRows('plants'); }
  summary() { return cy.get('#list-summary'); }
}

module.exports = new PlantsPage();
