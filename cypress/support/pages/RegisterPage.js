const FormPage = require('./FormPage');

// /client/register
class RegisterPage extends FormPage {
  get fields() { return ['fullName', 'email', 'username', 'password', 'confirmPassword']; }
  register(values) {
    this.fields.forEach((f, i) => cy.get(`#${f}`).type(values[i]));
    cy.get('#register-submit').click();
  }
}

module.exports = new RegisterPage();
