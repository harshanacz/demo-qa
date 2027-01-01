const BasePage = require('./BasePage');

// Parts that every list page has: search box, sortable headers, table and page numbers.
class ListPage extends BasePage {
  searchList(module, text) {
    cy.get('#search').clear().type(text);
    this.byTestId(`${module}-search-button`).click();
  }
  sortByColumn(label) { cy.contains('th button.sort-link', label).click(); }
  goToPage(n) { cy.get('#pagination').contains(new RegExp(`^${n}$`)).click(); }
  clickRowButton(name, action) { this.rowOf(name).contains('button', action).click(); }

  rowOf(name) { return cy.contains('tbody tr', name); }
  tableRows(table) { return cy.get(`#${table}-body tr`); }
  tableBody(table) { return cy.get(`#${table}-body`); }
  tableHeaders(table) { return cy.get(`#${table}-table thead th`); }
}

module.exports = ListPage;
