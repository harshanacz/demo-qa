// /client/plants/{id}/buy
class BuyPlantPage {
  confirmButton() { return cy.get('#confirm-purchase'); }
}

module.exports = new BuyPlantPage();
