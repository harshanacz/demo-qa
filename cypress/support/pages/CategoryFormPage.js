const FormPage = require('./FormPage');

// /admin/categories/add and /admin/categories/edit/{id}
// The inputs, the parent dropdown and the errors come from FormPage.
class CategoryFormPage extends FormPage {
  optionLabels(options) { return [...options].map((x) => x.innerText.trim()); }
}

module.exports = new CategoryFormPage();
