import { When, Then } from "@badeball/cypress-cucumber-preprocessor";

// ---------- Listagem ----------

const transactionRow = (description) => cy.contains(".transaction-row", description);

Then("as transações devem ser consultadas para o mês {int} de {int}", (month, year) => {
  cy.waitForRequest(
    "getTransactions",
    ({ query }) => Number(query.month) === month && Number(query.year) === year
  );
});

Then("devo ver {int} lançamentos", (count) => {
  cy.contains(".badge", "lançamentos").should("have.text", `${count} lançamentos`);
  if (count) cy.get(".transaction-row").should("have.length", count);
  else cy.get(".transaction-row").should("not.exist");
});

Then("devo ver os lançamentos:", (dataTable) => {
  dataTable.hashes().forEach(({ descricao, categoria, conta, valor }) => {
    transactionRow(descricao).within(() => {
      cy.get(".text-body-secondary").normalizedText().should("eq", `${categoria} • ${conta}`);
      cy.get(".transaction-value").normalizedText().should("eq", valor);
    });
  });
});

Then("devo ver {int} grupos de dias", (count) => {
  cy.get(".day-header").should("have.length", count);
});

Then("o grupo do dia {string} deve totalizar {string}", (day, total) => {
  cy.get(".day-header")
    .filter((_, el) => el.querySelector("strong").innerText.includes(day))
    .find("strong")
    .last()
    .normalizedText()
    .should("eq", total);
});

Then("os grupos de dias devem estar em ordem decrescente", () => {
  cy.get(".day-header strong:first-child").then(($labels) => {
    const days = [...$labels].map((el) => Number(el.innerText.match(/\d+/)[0]));
    expect(days).to.deep.equal([...days].sort((a, b) => b - a));
  });
});

When("filtro as transações pelo tipo {string}", (type) => {
  cy.get('select[aria-label="Tipo"]').select(type);
});

When("filtro as transações pela conta {string}", (account) => {
  cy.get('select[aria-label="Conta"]').select(account);
});

When("filtro as transações pela categoria {string}", (category) => {
  cy.get(".category-filter .container").chooseSearchable(category);
});

When("escolho {string} no lançamento {string}", (action, description) => {
  transactionRow(description).find('[aria-label="Ações"]').click();
  transactionRow(description).contains(".dropdown-item", action).click();
});

Then("a transação {string} deve ser excluída", (id) => {
  cy.wait("@deleteTransaction")
    .its("request.url")
    .then((url) => expect(new URL(url).pathname).to.eq(`/api/transactions/${id}`));
});

Then("nenhuma transação deve ser excluída", () => {
  cy.requestCount("deleteTransaction").should("eq", 0);
});

Then("o arquivo {string} deve ser baixado com as linhas:", (fileName, dataTable) => {
  const expected = dataTable.raw().map(([line]) => line);
  cy.readFile(`${Cypress.config("downloadsFolder")}/${fileName}`).then((content) => {
    const lines = content.replace(/^﻿/, "").split("\n").filter(Boolean);
    expect(lines).to.deep.equal(expected);
  });
});

// ---------- Modal de transação ----------

const part = (number) => number - 1;
const modal = () => cy.openModal();

When("marco a transação como {string}", (type) => {
  modal().contains("label", type).click();
});

Then("a transação deve estar marcada como {string}", (type) => {
  const id = type === "Receita" ? "#success-outlined" : "#danger-outlined";
  modal().find(id).should("be.checked");
});

Then("a data da transação deve ser {string}", (date) => {
  modal().find("input#iptDate").should("have.value", date);
});

When("informo a data da transação {string}", (date) => {
  modal().find("input#iptDate").clear().type(date);
});

When("seleciono a conta {string} na transação", (account) => {
  modal().find("div#iptConta").chooseSearchable(account);
});

Then("a conta da transação deve ser {string}", (account) => {
  modal().find('div#iptConta input[type="search"]').should("have.value", account);
});

When(
  "preencho a parte {int} com descrição {string}, categoria {string} e valor {string}",
  (number, description, category, value) => {
    const index = part(number);
    modal().find(`input#iptDescription${index}`).clear().type(description);
    modal().find(`div#iptCategoria${index}`).chooseSearchable(category);
    modal().find(`input#iptValue${index}`).clear().type(value);
  }
);

When("preencho a descrição {string} na parte {int}", (description, number) => {
  modal().find(`input#iptDescription${part(number)}`).clear().type(description);
});

When("informo o valor {string} na parte {int}", (value, number) => {
  modal().find(`input#iptValue${part(number)}`).clear().type(value);
});

Then("o valor da parte {int} deve ser {string}", (number, value) => {
  modal().find(`input#iptValue${part(number)}`).should("have.value", value);
});

Then(
  "a parte {int} deve ter descrição {string}, categoria {string} e valor {string}",
  (number, description, category, value) => {
    const index = part(number);
    modal().find(`input#iptDescription${index}`).should("have.value", description);
    modal().find(`div#iptCategoria${index} input[type="search"]`).should("have.value", category);
    modal().find(`input#iptValue${index}`).should("have.value", value);
  }
);

Then("o total da transação deve ser {string}", (total) => {
  modal().contains("span", "Total:").normalizedText().should("eq", `Total: ${total}`);
});

Then("devo ver o campo de fatura do pagamento", () => {
  modal().find("input#paymentDate").should("be.visible");
});

Then("não devo ver o campo de fatura do pagamento", () => {
  modal().find("input#paymentDate").should("not.exist");
});

When("informo a fatura {string}", (month) => {
  modal().find("input#paymentDate").type(month);
});

Then("o formulário da transação deve indicar campos obrigatórios", () => {
  cy.get("#frmTransaction").should("have.class", "was-validated");
});

Then("devo ver as partes {string} e {string}", (first, second) => {
  modal().should("contain.text", first).and("contain.text", second);
});

Then("devo ver {int} partes na transação", (count) => {
  modal().find('input[id^="iptDescription"]').should("have.length", count);
});

When("removo a parte {int} da transação", (number) => {
  modal().find('[title="Remover parte"]').eq(part(number)).click();
});

const tagsField = (number) => modal().find(`div#iptTags${part(number)}`);

When(
  "adiciono a tag {string} pela sugestão ao digitar {string} na parte {int}",
  (tag, typed, number) => {
    tagsField(number).find('input[placeholder="Insira a tag"]').type(typed);
    cy.wait("@getTags");
    tagsField(number).contains(".dropdown-item", tag).click();
    tagsField(number).contains(".badge", tag).should("be.visible");
  }
);

When("adiciono a tag {string} digitando na parte {int}", (tag, number) => {
  tagsField(number).find('input[placeholder="Insira a tag"]').type(`${tag}{enter}`);
  tagsField(number).contains(".badge", tag).should("be.visible");
});

When("removo a tag {string} da parte {int}", (tag, number) => {
  tagsField(number).contains(".badge", tag).find(".btn-close").click();
});

Then("a parte {int} deve ter a tag {string}", (number, tag) => {
  tagsField(number).contains(".badge", tag).should("be.visible");
});

Then("a parte {int} não deve ter tags", (number) => {
  tagsField(number).find(".badge").should("not.exist");
});

When("informo a anotação {string} na parte {int}", (detail, number) => {
  modal().find(`textarea[name="detail${part(number)}"]`).type(detail);
});

// ---------- Requisições de transação ----------

Then("a transação deve ser enviada para criação", () => {
  cy.wait("@createSplit").its("request.body").as("sentTransaction");
});

Then("a transação {string} deve ser carregada para edição", (id) => {
  cy.wait("@getTransactionSplit")
    .its("request.url")
    .then((url) => expect(new URL(url).pathname).to.eq(`/api/transactions/${id}/split`));
});

Then("a transação {string} deve ser enviada para atualização", (id) => {
  cy.wait("@updateSplit").then(({ request }) => {
    expect(new URL(request.url).pathname).to.eq(`/api/transactions/${id}/split`);
    expect(request.body.id).to.eq(id);
    cy.wrap(request.body).as("sentTransaction");
  });
});

Then("nenhuma transação deve ser salva", () => {
  cy.requestCount("createSplit").should("eq", 0);
  cy.requestCount("updateSplit").should("eq", 0);
});

const sent = () => cy.get("@sentTransaction");
const sentPart = (number) => sent().its(`splits.${part(number)}`);

Then(
  "a transação enviada deve ter conta {string}, data {string} e valor {int}",
  (accountId, transactionDate, value) => {
    sent().should("include", { accountId, transactionDate, value });
  }
);

Then("a transação enviada não deve ter data de pagamento", () => {
  sent().should("not.have.property", "paymentDate");
});

Then("a transação enviada deve ter data de pagamento {string}", (paymentDate) => {
  sent().its("paymentDate").should("eq", paymentDate);
});

Then("a transação enviada deve ter {int} partes", (count) => {
  sent().its("splits").should("have.length", count);
});

Then(
  "a parte {int} enviada deve ter descrição {string}, categoria {string} e valor {int}",
  (number, description, categoryId, value) => {
    sentPart(number).should("include", { description, categoryId, value });
  }
);

Then("a parte {int} enviada deve ter as tags {string}", (number, tags) => {
  sentPart(number)
    .its("tags")
    .should("deep.equal", tags.split(",").map((tag) => ({ tag })));
});

Then("a parte {int} enviada deve ter a anotação {string}", (number, detail) => {
  sentPart(number).its("detail").should("eq", detail);
});

Then("a parte {int} enviada deve ter o identificador {string}", (number, id) => {
  sentPart(number).its("id").should("eq", id);
});
