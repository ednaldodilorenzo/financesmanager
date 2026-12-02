const { defineConfig } = require("cypress");
const createBundler = require("@bahmutov/cypress-esbuild-preprocessor");
const {
  addCucumberPreprocessorPlugin,
} = require("@badeball/cypress-cucumber-preprocessor");
const {
  createEsbuildPlugin,
} = require("@badeball/cypress-cucumber-preprocessor/esbuild");

module.exports = defineConfig({
  e2e: {
    // Front-end em execução (serviço "client" do docker-compose-dev, porta 8180).
    // Pode ser sobrescrito, ex.: CYPRESS_BASE_URL=http://localhost:8081 npm test
    // Todas as chamadas /api são interceptadas: o back-end não é necessário.
    baseUrl: process.env.FRONTEND_URL ?? 'http://localhost:3000',
    specPattern: "cypress/e2e/**/*.feature",
    supportFile: "cypress/support/e2e.js",
    // A partir de 992px o layout administrativo deixa de ser "mobile".
    viewportWidth: 1366,
    viewportHeight: 900,
    defaultCommandTimeout: 8000,
    video: false,
    screenshotOnRunFailure: true,
    // No Cypress 16 as variáveis públicas usam "expose" (antes "env").
    expose: {
      // Cenários marcados com @bug documentam defeitos conhecidos da aplicação
      // e ficam fora da execução padrão (rode com: npm run test:bugs).
      tags: "not @bug",
    },
    async setupNodeEvents(on, config) {
      await addCucumberPreprocessorPlugin(on, config);
      on(
        "file:preprocessor",
        createBundler({ plugins: [createEsbuildPlugin(config)] })
      );
      return config;
    },
  },
});
