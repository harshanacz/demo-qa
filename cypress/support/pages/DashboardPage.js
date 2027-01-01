const BasePage = require('./BasePage');

// /admin/dashboard
class DashboardPage extends BasePage {
  count(id) { return this.byTestId(id); }
}

module.exports = new DashboardPage();
