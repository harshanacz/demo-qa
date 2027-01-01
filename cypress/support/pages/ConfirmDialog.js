const BasePage = require('./BasePage');

// The "Are you sure?" box. It ignores clicks until its fade-in has finished, so wait for the focus first.
class ConfirmDialog extends BasePage {
  waitUntilReady() { cy.get('#confirm-dialog').should('have.focus'); }
  clickOk() {
    this.waitUntilReady();
    this.byTestId('confirm-ok').click();
  }
  clickCancel() {
    this.waitUntilReady();
    this.byTestId('confirm-cancel').click();
  }
}

module.exports = new ConfirmDialog();
