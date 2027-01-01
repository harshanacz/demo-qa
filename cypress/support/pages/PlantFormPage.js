const FormPage = require('./FormPage');

// /admin/plants/add and /admin/plants/edit/{id}
class PlantFormPage extends FormPage {
  fillAndSave(name, category, price, quantity) {
    cy.get('#name').type(name);
    this.choose('categoryId', category);
    cy.get('#price').type(price);
    cy.get('#quantity').type(quantity);
    cy.get('#save-button').click();
  }
}

module.exports = new PlantFormPage();
