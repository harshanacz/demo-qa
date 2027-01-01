const { Then } = require('@badeball/cypress-cucumber-preprocessor');

Then('the catalog entry {string} has label {string}, can buy {string} and quantity {string}', (name, label, canBuy, qty) => {
  cy.get('@res').then((r) => {
    const p = r.body.data.content.find((x) => x.name === name);
    expect(p.stockLabel).to.eq(label);
    expect(String(p.canBuy)).to.eq(canBuy);
    expect(String(p.availableQuantity ?? 'null')).to.eq(qty);
  });
});
