import { When, Then } from "@badeball/cypress-cucumber-preprocessor";

// ---------- Orçamento ----------

const budgetRows = () => cy.get(".budget-table-card tbody tr");
const budgetRow = (category) => cy.contains(".budget-table-card tbody tr", category);
const editingRow = () => cy.get(".budget-table-card tbody tr.editing-row");

Then("o orçamento deve ser consultado para o ano {int}", (year) => {
  cy.waitForRequest("getBudgets", ({ query }) => Number(query.year) === year);
});

Then("o orçamento deve conter as categorias:", (dataTable) => {
  dataTable.hashes().forEach(({ categoria, tipo, valor }) => {
    budgetRow(categoria).within(() => {
      cy.get(".small").should("have.text", tipo);
      cy.get("td.value-column strong").should("have.text", valor);
    });
  });
});

Then("o orçamento deve ter {int} linhas", (count) => {
  budgetRows().should("have.length", count);
});

When(
  "escolho a categoria {string} com valor {string} na nova linha do orçamento",
  (category, value) => {
    editingRow().find(".container").chooseSearchable(category);
    editingRow().find('[aria-label="Valor planejado"]').clear().type(value);
  }
);

When("edito a categoria {string} do orçamento", (category) => {
  budgetRow(category).find('[title="Editar"]').click();
});

When("excluo a categoria {string} do orçamento", (category) => {
  budgetRow(category).find('[title="Excluir"]').click();
});

When("informo o valor planejado {string}", (value) => {
  editingRow().find('[aria-label="Valor planejado"]').clear().type(value);
});

When("salvo a linha do orçamento", () => {
  editingRow().contains("button", "Salvar").click();
});

When("cancelo a linha do orçamento", () => {
  editingRow().find('[aria-label="Cancelar"]').click();
});

Then(
  "a categoria deve ser incluída no orçamento com categoria {string}, ano {int} e valor {int}",
  (categoryId, year, value) => {
    cy.wait("@createBudget").its("request.body").should("deep.equal", { categoryId, year, value });
  }
);

Then(
  "o orçamento {string} deve ser atualizado com categoria {string}, ano {int} e valor {int}",
  (id, categoryId, year, value) => {
    cy.wait("@updateBudget").then(({ request }) => {
      expect(new URL(request.url).pathname).to.eq(`/api/v1/budgets/${id}`);
      expect(request.body).to.deep.equal({ id, categoryId, year, value });
    });
  }
);

Then("o orçamento {string} deve ser excluído", (id) => {
  cy.wait("@deleteBudget")
    .its("request.url")
    .then((url) => expect(new URL(url).pathname).to.eq(`/api/v1/budgets/${id}`));
});

Then("nenhuma alteração do orçamento deve ser enviada", () => {
  ["createBudget", "updateBudget", "deleteBudget"].forEach((alias) =>
    cy.requestCount(alias).should("eq", 0)
  );
});

// ---------- Planejamento ----------

Then("o planejamento deve ser consultado para o mês {int} de {int}", (month, year) => {
  cy.waitForRequest(
    "getPlannings",
    ({ query }) => Number(query.month) === month && Number(query.year) === year
  );
});

Then("a visão {string} deve estar selecionada", (label) => {
  cy.contains("label", label).prev("input").should("be.checked");
});

When("seleciono a visão {string}", (label) => {
  cy.contains("label", label).click();
});

Then("os indicadores do planejamento devem ser:", (dataTable) => {
  dataTable.hashes().forEach(({ tipo, realizado, planejado }) => {
    cy.contains(".overview-card p", tipo)
      .closest(".overview-card")
      .within(() => {
        cy.get("h2").normalizedText().should("eq", realizado);
        cy.get("h2").next("span").normalizedText().should("eq", planejado);
      });
  });
});

const planningSection = (title) => cy.contains(".planning-card h2", title).closest(".planning-card");
const planningRow = (name) => cy.contains(".planning-row", name);

Then("a seção {string} deve conter a categoria {string}", (title, name) => {
  planningSection(title).find(".planning-row").should("contain.text", name);
});

Then("a categoria {string} deve indicar {string}", (name, text) => {
  planningRow(name).normalizedText().should("contain", text);
});

Then("a categoria {string} deve estar destacada como acima do planejado", (name) => {
  planningRow(name).find(".progress-bar").should("have.class", "bg-danger");
});

Then("as barras devem mostrar a proporção esperada até o mês atual", () => {
  cy.get(".planning-row .divider").should("have.length", 3);
});

Then("devo ver {int} seções sem categorias", (count) => {
  cy.get(".planning-card").filter(":contains('Nenhuma categoria neste período.')").should("have.length", count);
});

// ---------- Dashboard ----------

const metric = (title) => cy.contains(".metric-card p", new RegExp(`^${title}$`)).closest(".metric-card");
const chartCard = (title) => cy.contains(".chart-card h2", title).closest(".chart-card");

Then("o resumo anual deve ser consultado para o ano {int}", (year) => {
  cy.waitForRequest("getYearSummary", ({ url }) => new URL(url).pathname.endsWith(`/${year}`));
});

Then("os indicadores do dashboard devem ser:", (dataTable) => {
  dataTable.hashes().forEach(({ indicador, valor }) => {
    metric(indicador).find("h2").normalizedText().should("eq", valor);
  });
});

Then("o indicador {string} deve ser {string}", (title, value) => {
  metric(title).find("h2").normalizedText().should("eq", value);
});

Then("o indicador {string} deve estar destacado como negativo", (title) => {
  metric(title).find("h2").should("have.class", "text-danger");
});

Then("devo ver os gráficos:", (dataTable) => {
  dataTable.raw().forEach(([title]) => {
    chartCard(title).find("canvas").should("exist");
  });
});

Then("o gráfico {string} deve indicar {string}", (title, message) => {
  chartCard(title).should("contain.text", message).find("canvas").should("not.exist");
});
