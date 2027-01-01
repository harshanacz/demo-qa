const BasePage = require('./BasePage');

// Parts that every form has: inputs, dropdowns and the error under each field.
class FormPage extends BasePage {
  typeInto(id, text) { cy.get(`#${id}`).clear().type(text, { parseSpecialCharSequences: false }); }
  choose(id, text) {
    cy.contains(`#${id} option`, text).then((o) => { cy.get(`#${id}`).select(o.val()); });
  }

  input(id) { return cy.get(`#${id}`); }
  options(id) { return cy.get(`#${id} option`); }
  selectedOption(id) { return cy.get(`#${id} option:selected`); }
  errorOf(id) { return cy.get(`#${id}-error`); }
}

module.exports = FormPage;
