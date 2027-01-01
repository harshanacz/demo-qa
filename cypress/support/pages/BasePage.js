// Shared by every page: opening a page and finding an element by its data-testid.
const LISTS = ['/admin/categories', '/admin/plants', '/admin/sales', '/admin/users', '/client/plants', '/client/purchases'];

class BasePage {
  byTestId(id) { return cy.get(`[data-testid="${id}"]`); }

  // Opens a page and waits until its data has been loaded.
  open(path) {
    cy.visit(path);
    cy.get('body').should('not.have.class', 'd-none');
    cy.location('pathname').then((p) => {
      if (LISTS.includes(p)) cy.get('#list-summary').should('not.be.empty');
      if (p.startsWith('/admin/categories/')) cy.get('#parentId option').should('have.length.greaterThan', 1);
      if (p === '/admin/plants/add') cy.get('#categoryId option').should('have.length.greaterThan', 1);
      if (p === '/admin/sales/new') cy.get('#plantId option').should('have.length.greaterThan', 1);
    });
  }
}

module.exports = BasePage;
