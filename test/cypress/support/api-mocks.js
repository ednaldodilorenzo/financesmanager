/**
 * Mocks da API REST consumida pelo front-end (axios com baseURL "/api").
 *
 * Os contratos seguem os DTOs da API Java (api/src/main/java/.../dto).
 * Cada rota recebe um alias para ser usada com cy.wait("@alias") nos steps.
 * Intercepts registrados depois têm precedência, então um step pode
 * sobrescrever qualquer resposta chamando cy.intercept novamente.
 */

// Mês/ano de referência dos dados mockados (ver support/e2e.js: relógio congelado).
export const REFERENCE = { month: 11, year: 2026 };

const isReferencePeriod = (query) =>
  Number(query.month) === REFERENCE.month &&
  Number(query.year) === REFERENCE.year;

export function mockApi() {
  // Qualquer chamada não mapeada falha de forma previsível, sem depender do back-end.
  cy.intercept({ pathname: "/api/**" }, { statusCode: 404, body: {} }).as(
    "unmappedApi"
  );

  // ---------- Autenticação ----------
  cy.fixture("user.json").then((user) => {
    cy.intercept("POST", "/api/auth/login", { statusCode: 200, body: user }).as(
      "login"
    );
  });
  cy.intercept("POST", "/api/auth/logout", { statusCode: 200, body: {} }).as(
    "logout"
  );
  cy.intercept("POST", "/api/auth/register", { statusCode: 200, body: {} }).as(
    "startRegistration"
  );
  cy.intercept("POST", "/api/auth/recoverPassword", {
    statusCode: 200,
    body: {},
  }).as("recoverPassword");
  cy.intercept("POST", "/api/auth/signup", { statusCode: 201, body: {} }).as(
    "signup"
  );
  cy.intercept("POST", "/api/auth/redefinePassword", {
    statusCode: 200,
    body: {},
  }).as("redefinePassword");
  cy.intercept("POST", "/api/auth/changePassword", {
    statusCode: 200,
    body: {},
  }).as("changePassword");
  cy.intercept(
    { method: "GET", pathname: "/api/auth/verify/*" },
    { statusCode: 200, body: {} }
  ).as("verifyAccount");

  // ---------- Categorias ----------
  cy.intercept(
    { method: "GET", pathname: "/api/categories/" },
    { fixture: "categories.json" }
  ).as("getCategories");
  cy.intercept("POST", "/api/categories/", (req) => {
    req.reply({ statusCode: 201, body: { id: "c99", ...req.body } });
  }).as("createCategory");
  cy.intercept({ method: "PATCH", pathname: "/api/categories/*" }, (req) => {
    req.reply({ statusCode: 200, body: req.body });
  }).as("updateCategory");

  // ---------- Contas ----------
  cy.intercept(
    { method: "GET", pathname: "/api/accounts/" },
    { fixture: "accounts.json" }
  ).as("getAccounts");
  cy.intercept("POST", "/api/accounts/", (req) => {
    req.reply({ statusCode: 201, body: { id: "a99", ...req.body } });
  }).as("createAccount");
  cy.intercept({ method: "PATCH", pathname: "/api/accounts/*" }, (req) => {
    req.reply({ statusCode: 200, body: req.body });
  }).as("updateAccount");

  // ---------- Transações ----------
  cy.fixture("transactions.json").then((transactions) => {
    cy.intercept({ method: "GET", pathname: "/api/transactions/" }, (req) => {
      const byPeriod = req.query.startDate || isReferencePeriod(req.query);
      req.reply({ statusCode: 200, body: byPeriod ? transactions : [] });
    }).as("getTransactions");
  });
  cy.intercept(
    { method: "GET", pathname: "/api/transactions/*/split" },
    { fixture: "transaction-split.json" }
  ).as("getTransactionSplit");
  cy.intercept(
    { method: "GET", pathname: "/api/transactions/summary/*" },
    { fixture: "transactions-year-summary.json" }
  ).as("getYearSummary");
  cy.intercept("POST", "/api/transactions/split", {
    statusCode: 201,
    body: {},
  }).as("createSplit");
  cy.intercept(
    { method: "PUT", pathname: "/api/transactions/*/split" },
    { statusCode: 200, body: {} }
  ).as("updateSplit");
  cy.intercept(
    { method: "DELETE", pathname: "/api/transactions/*" },
    { statusCode: 204 }
  ).as("deleteTransaction");
  cy.intercept("POST", "/api/transactions/", {
    statusCode: 201,
    body: {},
  }).as("createTransaction");
  cy.intercept("POST", "/api/transactions/upload", {
    fixture: "transactions-upload.json",
  }).as("uploadFile");
  cy.intercept("POST", "/api/transactions/list", {
    statusCode: 201,
    body: [],
  }).as("importBatch");

  // ---------- Tags ----------
  cy.fixture("tags.json").then((tags) => {
    cy.intercept({ method: "GET", pathname: "/api/v1/tags/" }, (req) => {
      const filter = String(req.query.filter || "").toLowerCase();
      req.reply(tags.filter(({ tag }) => tag.includes(filter)));
    }).as("getTags");
  });

  // ---------- Orçamento ----------
  cy.fixture("budgets.json").then((budgets) => {
    cy.intercept({ method: "GET", pathname: "/api/v1/budgets/" }, (req) => {
      const sameYear = Number(req.query.year) === REFERENCE.year;
      req.reply(sameYear ? budgets : []);
    }).as("getBudgets");
  });
  cy.intercept("POST", "/api/v1/budgets/", (req) => {
    req.reply({ statusCode: 201, body: { ...req.body, id: "b99" } });
  }).as("createBudget");
  cy.intercept({ method: "PATCH", pathname: "/api/v1/budgets/*" }, (req) => {
    req.reply({ statusCode: 200, body: req.body });
  }).as("updateBudget");
  cy.intercept(
    { method: "DELETE", pathname: "/api/v1/budgets/*" },
    { statusCode: 204 }
  ).as("deleteBudget");

  // ---------- Planejamento ----------
  cy.fixture("plannings.json").then((plannings) => {
    cy.intercept({ method: "GET", pathname: "/api/v1/plannings/" }, (req) => {
      req.reply(isReferencePeriod(req.query) ? plannings : []);
    }).as("getPlannings");
  });
}
