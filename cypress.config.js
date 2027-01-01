const { defineConfig } = require('cypress');
const createBundler = require('@bahmutov/cypress-esbuild-preprocessor');
const { addCucumberPreprocessorPlugin } = require('@badeball/cypress-cucumber-preprocessor');
const { createEsbuildPlugin } = require('@badeball/cypress-cucumber-preprocessor/esbuild');
const mysql = require('mysql2/promise');

const DB = { host: '127.0.0.1', port: 3306, user: 'qa_user', password: 'Qa@12345', database: 'qa_training_app' };

// Empties the test data. The default accounts (admin, user) are kept.
async function resetDb() {
  const c = await mysql.createConnection({ ...DB, multipleStatements: true });
  await c.query(`
    SET FOREIGN_KEY_CHECKS = 0;
    TRUNCATE TABLE sales;
    TRUNCATE TABLE plants;
    TRUNCATE TABLE categories;
    TRUNCATE TABLE revoked_tokens;
    DELETE FROM users WHERE username NOT IN ('admin', 'user');
    ALTER TABLE users AUTO_INCREMENT = 3;
    UPDATE users SET status = 'ACTIVE';
    SET FOREIGN_KEY_CHECKS = 1;`);
  await c.end();
  return null;
}

module.exports = defineConfig({
  e2e: {
    baseUrl: 'http://localhost:8080',
    specPattern: 'cypress/e2e/**/*.feature',
    video: false,
    viewportWidth: 1366,
    viewportHeight: 900,
    async setupNodeEvents(on, config) {
      await addCucumberPreprocessorPlugin(on, config);
      on('file:preprocessor', createBundler({ plugins: [createEsbuildPlugin(config)] }));
      on('task', { resetDb });
      return config;
    },
  },
});
