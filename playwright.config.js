const { defineConfig } = require("@playwright/test");

module.exports = defineConfig({
  testDir: "./e2e",
  fullyParallel: true,
  reporter: "list",
  use: {
    baseURL: "http://127.0.0.1:8000",
    trace: "retain-on-failure",
  },
  // Complete the isolated-database setup as part of the E2E milestone.
  // Do not point browser tests at a developer's ordinary db.sqlite3.
});
