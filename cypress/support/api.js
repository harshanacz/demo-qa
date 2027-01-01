const login = (path, username, password) =>
  cy.request('POST', path, { username, password }).its('body.data.token');

const adminToken = () => login('/api/admin/auth/login', 'admin', 'Admin@123');
const clientToken = (u = 'user', p = 'User@123') => login('/api/client/public/auth/login', u, p);

// Never fails on 4xx/5xx, so the test itself checks the status code.
const api = (token, method, url, body) =>
  cy.request({ method, url, body, failOnStatusCode: false, headers: { Authorization: `Bearer ${token}` } });

module.exports = { adminToken, clientToken, api };
