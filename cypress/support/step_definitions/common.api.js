const { When, Then } = require('@badeball/cypress-cucumber-preprocessor');
const { adminToken, clientToken, api } = require('../api');

function withToken(role, fn) {
  if (role === 'Guest') return fn(null);
  if (role === 'Admin') return adminToken().then(fn);
  if (role === 'Client') return clientToken().then(fn);
  return clientToken('nimal_01', 'Nimal@123').then(fn); // role "nimal_01"
}

function request(token, method, url, body, contentType) {
  const headers = {};
  if (token) headers.Authorization = `Bearer ${token}`;
  if (contentType) headers['Content-Type'] = contentType;
  cy.request({ method, url, body, headers, failOnStatusCode: false }).as('res');
}

const res = () => cy.get('@res');
const field = (r, path) => path.split('.').reduce((o, k) => (o == null ? o : o[k]), r.body);

// The body text is sent exactly as written in the feature file.
const send = (role, method, url, body) =>
  withToken(role, (t) => request(t, method, url, body, body === undefined ? undefined : 'application/json'));

When('the {string} sends GET {string}', (role, url) => send(role, 'GET', url));
When('the {string} sends DELETE {string}', (role, url) => send(role, 'DELETE', url));
When('the {string} sends PATCH {string}', (role, url) => send(role, 'PATCH', url));
When('the {string} sends POST {string} with body {string}', (role, url, body) => send(role, 'POST', url, body));
When('the {string} sends PUT {string} with body {string}', (role, url, body) => send(role, 'PUT', url, body));
When('the {string} sends PATCH {string} with body {string}', (role, url, body) => send(role, 'PATCH', url, body));
When('the {string} sends POST {string} as plain text {string}', (role, url, body) =>
  withToken(role, (t) => request(t, 'POST', url, body, 'text/plain')));
When('a request with token {string} sends GET {string}', (token, url) => request(token, 'GET', url));

When('I keep the current token of {string}', (role) => withToken(role, (t) => { cy.wrap(t).as('kept'); }));
When('the kept token sends GET {string}', (url) => { cy.get('@kept').then((t) => request(t, 'GET', url)); });

Then('the status code is {int}', (code) => { res().its('status').should('eq', code); });
Then('the message is {string}', (msg) => { res().its('body.message').should('eq', msg); });
Then('the {string} error is {string}', (name, msg) => { res().its(`body.errors.${name}`).should('eq', msg); });
Then('the only error is for {string}', (name) => {
  res().then((r) => expect(Object.keys(r.body.errors)).to.deep.eq([name]));
});
Then('the field {string} is {string}', (path, value) => {
  res().then((r) => expect(String(field(r, path)), path).to.eq(value));
});
Then('the field {string} is empty', (path) => {
  res().then((r) => expect(field(r, path) == null, path).to.eq(true));
});
Then('the list has {int} items', (n) => { res().its('body.data.content').should('have.length', n); });
Then('the listed {string} values are {string}', (key, list) => {
  res().then((r) => expect(r.body.data.content.map((x) => String(x[key]))).to.deep.eq(list ? list.split(',') : []));
});
Then('every listed item has {string}', (keys) => {
  res().then((r) => r.body.data.content.forEach((x) =>
    keys.split(',').forEach((k) => expect(x).to.have.property(k))));
});
Then('plant {int} has stock {int}', (id, qty) => {
  adminToken().then((t) => {
    api(t, 'GET', `/api/admin/plants/${id}`).its('body.data.quantity').should('eq', qty);
  });
});
