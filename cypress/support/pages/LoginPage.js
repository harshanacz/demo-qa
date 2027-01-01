// The login pages of the Admin App and the Client App have the same fields.
class LoginPage {
  login(app, username, password) {
    cy.visit(`/${app}/login`);
    cy.get('#username').type(username);
    cy.get('#password').type(password);
    cy.get('#login-submit').click();
    cy.location('pathname').should('not.eq', `/${app}/login`);
  }
}

module.exports = new LoginPage();
