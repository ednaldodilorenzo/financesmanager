import { When, Then } from "@badeball/cypress-cucumber-preprocessor";

/** Preenche um <bootstrap-input> e um <bootstrap-select> dentro do modal aberto. */
function fillNameAndType(name, type) {
  cy.openModal().within(() => {
    cy.get("input#iptNome").clear();
    if (name.trim()) cy.get("input#iptNome").type(name);
    if (type) cy.get("select#slcTipo").select(type);
  });
}

function expectNameAndType(name, type) {
  cy.openModal().within(() => {
    cy.get("input#iptNome").should("have.value", name);
    cy.get("select#slcTipo option:selected").should("have.text", type);
  });
}

// ---------- Categorias ----------

const categoryRows = () => cy.get(".categories-card tbody tr");

Then("a lista de categorias deve conter {int} categorias", (count) => {
  categoryRows().should("have.length", count);
});

Then("devo ver a categoria {string} do tipo {string}", (name, type) => {
  categoryRows().contains("tr", name).find(".badge").should("have.text", type);
});

Then("todas as categorias listadas devem ser do tipo {string}", (type) => {
  categoryRows().find(".badge").each(($badge) => {
    expect($badge.text().trim()).to.eq(type);
  });
});

Then("o resumo {string} deve indicar {int}", (label, count) => {
  cy.contains(".summary-card", label).find("strong").should("have.text", String(count));
});

When("filtro as categorias pelo tipo {string}", (label) => {
  cy.contains(".summary-card", label).click();
});

When("pesquiso a categoria {string}", (term) => {
  cy.get('[aria-label="Pesquisar categoria"]').type(term);
});

When("preencho a categoria com nome {string} e tipo {string}", fillNameAndType);

When("edito a categoria {string}", (name) => {
  categoryRows().contains("tr", name).find('[title="Editar categoria"]').click();
});

Then("a categoria em edição deve ter nome {string} e tipo {string}", expectNameAndType);

Then("a categoria deve ser criada com nome {string} e tipo {string}", (name, type) => {
  cy.wait("@createCategory").its("request.body").should("deep.equal", { name, type });
});

Then(
  "a categoria {string} deve ser atualizada com nome {string} e tipo {string}",
  (id, name, type) => {
    cy.wait("@updateCategory").then(({ request }) => {
      expect(new URL(request.url).pathname).to.eq(`/api/categories/${id}`);
      expect(request.body).to.deep.equal({ name, type });
    });
  }
);

Then("nenhuma categoria deve ser salva", () => {
  cy.requestCount("createCategory").should("eq", 0);
  cy.requestCount("updateCategory").should("eq", 0);
});

// ---------- Contas ----------

const accountCards = () => cy.get(".account-card");
const accountCard = (name) => cy.contains(".account-card", name);

Then("devo ver {int} contas", (count) => {
  accountCards().should("have.length", count);
});

Then("o total de contas cadastradas deve ser {int}", (count) => {
  cy.contains("Contas cadastradas").next("strong").should("have.text", String(count));
});

Then("devo ver a conta {string} do tipo {string}", (name, type) => {
  accountCard(name).should("contain.text", type);
});

Then("a conta {string} deve exibir {string}", (name, text) => {
  accountCard(name).invoke("text").then((content) => {
    expect(content.replace(/\s+/g, " ")).to.contain(text);
  });
});

When("pesquiso a conta {string}", (term) => {
  cy.get('[aria-label="Pesquisar conta"]').type(term);
});

When("preencho a conta com nome {string} e tipo {string}", fillNameAndType);

When("seleciono o dia de pagamento {string}", (day) => {
  cy.openModal().find("select#slcDueDay").select(day);
});

Then("o campo dia de pagamento deve estar visível", () => {
  cy.openModal().find("select#slcDueDay").should("be.visible");
});

Then("o campo dia de pagamento não deve existir", () => {
  cy.openModal().find("select#slcDueDay").should("not.exist");
});

When("edito a conta {string}", (name) => {
  accountCard(name).find('[aria-label="Ações da conta"]').click();
  accountCard(name).contains("button", "Editar conta").click();
});

Then("a conta em edição deve ter nome {string} e tipo {string}", expectNameAndType);

Then("a conta deve ser criada com nome {string} e tipo {string}", (name, type) => {
  cy.wait("@createAccount").its("request.body").should("deep.equal", { name, type });
});

Then(
  "o cartão deve ser criado com nome {string} e dia de pagamento {int}",
  (name, dueDay) => {
    cy.wait("@createAccount")
      .its("request.body")
      .should("deep.equal", { name, type: "C", dueDay });
  }
);

Then(
  "a conta {string} deve ser atualizada com nome {string}, tipo {string} e dia de pagamento {int}",
  (id, name, type, dueDay) => {
    cy.wait("@updateAccount").then(({ request }) => {
      expect(new URL(request.url).pathname).to.eq(`/api/accounts/${id}`);
      expect(request.body).to.deep.equal({ name, type, dueDay });
    });
  }
);

Then("nenhuma conta deve ser salva", () => {
  cy.requestCount("createAccount").should("eq", 0);
  cy.requestCount("updateAccount").should("eq", 0);
});
