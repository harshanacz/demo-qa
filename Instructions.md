# How to run the tests

## Install
Git, Java 21, MySQL 8.0, Node.js 22.

## 1. Create the database (only once)
Run `mysql -u root -p`, then:
```sql
CREATE DATABASE qa_training_app;
CREATE USER 'qa_user'@'%' IDENTIFIED BY 'Qa@12345';
GRANT ALL PRIVILEGES ON qa_training_app.* TO 'qa_user'@'%';
```

## 2. Get the code and start the application
The application is in the `resources` folder. Keep this terminal open.
```
git clone https://github.com/harshanacz/demo-qa
cd demo-qa
npm run app
```

## 3. Run the tests
In a new terminal, in the `demo-qa` folder:
```
npm install
npm test
```
- One module: `npm run test:sales` (or `access`, `categories`, `plants`, `users`, `client`)
- Only the 180 test cases: `npm run test:cases`
- Only the 9 exploratory bugs: `npm run test:bugs`
- Watch in the browser: `npm run open`

## Result
189 tests: 172 pass, 17 fail. The 17 failures are the 17 bugs in our bug report.
- 180 test cases: 172 pass, 8 fail
- 9 exploratory bugs: all 9 fail

**Warning:** a test run deletes the data in the `qa_training_app` database.
