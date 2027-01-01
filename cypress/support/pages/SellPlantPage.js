const BasePage = require('./BasePage');

// /admin/sales/new
class SellPlantPage extends BasePage {
  // Actions
  choosePlant(plant) {
    cy.contains('#plantId option', plant).then((o) => cy.get('#plantId').select(o.val()));
  }
  enterQuantity(qty) { cy.get('#quantity').clear().type(String(qty)); }
  submit() { cy.get('#sell-button').click(); }
  cancel() { this.byTestId('sell-cancel').click(); }

  // Elements
  plantOptions() { return cy.get('#plantId option[value!=""]'); }
}

module.exports = new SellPlantPage();
