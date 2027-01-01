const ListPage = require('./ListPage');

// /client/purchases
class PurchasesPage extends ListPage {
  newestPurchase() { return this.tableRows('purchases').first(); }
}

module.exports = new PurchasesPage();
