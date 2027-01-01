// The navigation menu on the left side of the Admin App.
class AdminMenu {
  clickItem(label) { cy.contains('#admin-menu a', label).click(); }
  activeItem() { return cy.get('#admin-menu a.nav-link.active'); }
}

module.exports = new AdminMenu();
