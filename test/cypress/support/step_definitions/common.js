import { Before, Given, When, Then } from "@badeball/cypress-cucumber-preprocessor";
import { mockApi, REFERENCE } from "../api-mocks";
import { session, resetSession } from "../session";

// Data "atual" usada em todos os cenários: 15/11/2026 12:00 (horário local).
// Somente o objeto Date é congelado; timers (debounce, animações) seguem normais.
const NOW = new Date(REFERENCE.year, REFERENCE.month - 1, 15, 12, 0, 0);

/**
 * Os services (utils/service.js) usam throttle de 1s em findAll/findById:
 * uma nova consulta feita em menos de 1s devolve a resposta anterior sem ir à
 * API. Steps que trocam o período consultado aguardam esse intervalo.
 */
export const waitServiceThrottle = () => cy.wait(1100);

Before(() => {
  resetSession();
  mockApi();
  cy.clock(NOW.getTime(), ["Date"]);
});

// ---------- Sessão ----------

Given("que não estou autenticado", () => {
  session.user = null;
});

Given("que estou autenticado como {string}", (name) => {
  session.user = { id: "u1", name, token: "jwt-token" };
});

// ---------- Navegação ----------

When("acesso a página {string}", (path) => {
  cy.visitApp(path, { user: session.user, localStorage: session.localStorage });
});

Then("devo estar na página {string}", (path) => {
  cy.location("pathname").should("eq", path);
});

// ---------- Seletor de período (bootstrap-calendar) ----------

When("navego para o período seguinte", () => {
  waitServiceThrottle();
  cy.get(".date-picker").next("a").click();
});

When("navego para o período anterior", () => {
  waitServiceThrottle();
  cy.get(".date-picker").prev("a").click();
});

Then("o período exibido deve ser {string}", (label) => {
  cy.contains(label).should("be.visible");
});

// ---------- Cartões de resumo (summary-data) ----------

Then("o resumo deve exibir:", (dataTable) => {
  dataTable.hashes().forEach(({ indicador, valor }) => {
    cy.contains(".summary-card p", new RegExp(`^${indicador}$`))
      .closest(".summary-card")
      .find("h3")
      .normalizedText()
      .should("eq", valor);
  });
});

// ---------- Conteúdo ----------

Then("devo ver o texto {string}", (text) => {
  cy.contains(text).should("be.visible");
});

Then("não devo ver o texto {string}", (text) => {
  cy.contains(text).should("not.exist");
});

Then("devo ver a notificação {string}", (message) => {
  cy.toast(message).should("be.visible");
});

// ---------- Ações genéricas ----------

When("clico no botão {string}", (label) => {
  cy.contains("button:visible", label).click();
});

When("clico no link {string}", (label) => {
  cy.contains("a:visible", label).click();
});

// ---------- Modais e diálogos ----------

Then("o modal {string} deve estar aberto", (title) => {
  cy.openModal().find(".modal-title").should("have.text", title);
});

Then("nenhum modal deve estar aberto", () => {
  cy.get(".modal.show").should("not.exist");
});

When("salvo o modal", () => {
  cy.openModal().contains(".modal-footer button", "Salvar").click();
});

When("fecho o modal", () => {
  cy.openModal().contains(".modal-footer button", "Fechar").click();
});

When("confirmo a exclusão", () => {
  cy.openModal().contains("button", "Confirmar").click();
});

When("cancelo a exclusão", () => {
  cy.openModal().contains("button", "Cancelar").click();
});

// ---------- Respostas alternativas da API ----------

const overrideApi = (request, statusCode, body = {}) => {
  const [method, pathname] = request.trim().split(/\s+/);
  cy.intercept({ method, pathname }, { statusCode, body }).as("overridden");
};

Given("que a API responde {string} com status {int}", (request, status) => {
  overrideApi(request, status);
});

Given(
  "que a API responde {string} com status {int} e corpo:",
  (request, status, body) => {
    overrideApi(request, status, JSON.parse(body));
  }
);

Given("que a API responde {string} com uma lista vazia", (request) => {
  overrideApi(request, 200, []);
});
