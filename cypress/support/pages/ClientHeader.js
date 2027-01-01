const BasePage = require('./BasePage');

// The header on every Client App page.
class ClientHeader extends BasePage {
  loginLink() { return this.byTestId('header-login'); }
  registerLink() { return this.byTestId('header-register'); }
  username() { return this.byTestId('header-username'); }
  myPurchasesLink() { return this.byTestId('header-my-purchases'); }
  logoutLink() { return this.byTestId('header-logout'); }
}

module.exports = new ClientHeader();
