const ListPage = require('./ListPage');

// /client/plants
class CatalogPage extends ListPage {
  sortBy(value) {
    cy.get('#sort').select(value);
    this.byTestId('catalog-search-button').click();
  }

  plantNames() { return cy.get('#plant-grid .plant-name'); }
  card(name) { return cy.contains('#plant-grid .plant-name', new RegExp(`^${name}$`)).closest('.plant-card'); }
  badge(name) { return this.card(name).find('.stock-badge'); }
  buyButton(name) { return this.card(name).find('.btn-buy'); }
}

module.exports = new CatalogPage();
