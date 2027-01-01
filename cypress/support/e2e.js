// Runs once before each feature file: empty database, then the seed data
// from the Task 1 "Test Data" sheet (same order, so the IDs match).
const { seed } = require('./seed');

before(() => {
  cy.task('resetDb');
  seed();
});
