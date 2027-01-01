const ListPage = require('./ListPage');
const confirmDialog = require('./ConfirmDialog');

// /admin/sales
class SalesPage extends ListPage {
  // Actions
  search(text) { this.searchList('sale', text); }
  filterByCustomerType(label) {
    cy.contains('#customerType option', new RegExp(`^${label}`, 'i'))
      .then((o) => cy.get('#customerType').select(o.val()));
    this.byTestId('sale-search-button').click();
  }
  filterByDates(from, to) {
    cy.get('#soldFrom').invoke('val', from);
    cy.get('#soldTo').invoke('val', to);
    this.byTestId('sale-search-button').click();
  }
  clickSellPlant() { this.byTestId('sell-plant').click(); }
  deleteSale(plant) {
    this.saleOf(plant).contains('button', 'Delete').click();
    confirmDialog.clickOk();
  }

  // Elements
  headers() { return this.tableHeaders('sales'); }
  rows() { return this.tableRows('sales'); }
  body() { return this.tableBody('sales'); }
  saleOf(plant) { return cy.contains('#sales-body tr', plant); }
  selectedCustomerType() { return cy.get('#customerType option:selected'); }
}

module.exports = new SalesPage();
