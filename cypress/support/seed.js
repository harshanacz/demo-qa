const { adminToken, clientToken, api } = require('./api');

const categories = [['Indoor'], ['Outdoor'], ['Herbs', 1], ['Succulents', 1], ['Flowers', 2], ['Seasonal']];

// name, categoryId, price, quantity
const plants = [
  ['Aloe Vera', 4, 12.5, 10], ['Basil', 3, 5, 3], ['Cactus Mini', 4, 8, 0], ['Rose Red', 5, 20, 5],
  ['Mint', 3, 4, 4], ['Snake Plant', 4, 20, 10], ['Thyme', 3, 6, 8], ['Rosemary', 3, 6, 8],
  ['Sage', 3, 6, 8], ['Parsley', 3, 3, 8], ['Oregano', 3, 3, 8], ['Jade Plant', 4, 15, 8],
  ['Echeveria', 4, 9, 8], ['Haworthia', 4, 9, 8], ['Lavender', 3, 7, 8], ['Peace Lily', 4, 15, 9],
];

const created = (res) => expect(res.status, JSON.stringify(res.body)).to.be.oneOf([200, 201]);

function seed() {
  adminToken().then((admin) => {
    categories.forEach(([name, parentId]) =>
      api(admin, 'POST', '/api/admin/categories', { name, parentId: parentId || null }).then(created));
    plants.forEach(([name, categoryId, price, quantity]) =>
      api(admin, 'POST', '/api/admin/plants', { name, categoryId, price, quantity }).then(created));

    // Without this header the account cannot log in afterwards (BUG-011).
    cy.request({
      method: 'POST',
      url: '/api/client/public/auth/register',
      headers: { 'X-Requested-With': 'XMLHttpRequest' },
      body: { fullName: 'Nimal Perera', email: 'nimal01@example.com', username: 'nimal_01', password: 'Nimal@123', confirmPassword: 'Nimal@123' },
    }).then(created);

    api(admin, 'POST', '/api/admin/sales', { plantId: 16, quantity: 1 }).then(created);
  });
  clientToken().then((t) => api(t, 'POST', '/api/client/purchases', { plantId: 15, quantity: 1 }).then(created));
  clientToken('nimal_01', 'Nimal@123').then((t) => api(t, 'POST', '/api/client/purchases', { plantId: 5, quantity: 1 }).then(created));
}

module.exports = { seed };
