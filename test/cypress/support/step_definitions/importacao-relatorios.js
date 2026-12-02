import { When, Then } from "@badeball/cypress-cucumber-preprocessor";
import { waitServiceThrottle } from "./common";

// ---------- Botões ----------

Then("o botão {string} deve estar desabilitado", (label) => {
  cy.contains("button", label).should("be.disabled");
});

Then("o botão {string} deve estar habilitado", (label) => {
  cy.contains("button", label).should("be.enabled");
});

When("aguardo o intervalo entre consultas", () => {
  waitServiceThrottle();
});

// ---------- Importação ----------

const importRow = (description) =>
  cy.get(".import-row").filter((_, row) =>
    [...row.querySelectorAll('input[type="text"]')].some((input) => input.value === description)
  );

/** Lê o corpo multipart enviado no upload e devolve os campos de texto. */
const multipartFields = (body) => {
  const text = typeof body === "string" ? body : new TextDecoder().decode(body);
  const fields = {};
  const regex = /name="([^"]+)"\r\n\r\n([^\r]*)\r\n/g;
  let match;
  while ((match = regex.exec(text))) fields[match[1]] = match[2];
  return fields;
};

When("seleciono o formato {string}", (format) => {
  cy.get("#fileType").select(format);
});

When("seleciono a conta de destino {string}", (account) => {
  cy.get("#accountId").select(account);
});

Then("não devo ver o campo de conta de destino", () => {
  cy.get("#accountId").should("not.exist");
});

When("anexo o arquivo de extrato {string}", (fileName) => {
  cy.get("#transactionFile").selectFile(`cypress/fixtures/${fileName}`, { force: true });
  cy.get(".upload-zone").should("contain.text", fileName);
});

When("informo o mês da fatura {string}", (month) => {
  cy.get("#paymentDate").type(month);
});

When(
  "preparo a importação do arquivo {string} na conta {string}",
  (fileName, account) => {
    cy.get("#fileType").select("Conta Corrente BB");
    cy.get("#accountId").select(account);
    cy.get("#transactionFile").selectFile(`cypress/fixtures/${fileName}`, { force: true });
    cy.contains("button", "Preparar importação").click();
  }
);

Then(
  "o arquivo deve ser enviado com o formato {string} e a conta {string}",
  (fileType, accountId) => {
    cy.wait("@uploadFile").then(({ request }) => {
      expect(multipartFields(request.body)).to.include({ fileType, accountId });
    });
  }
);

Then(
  "o arquivo deve ser enviado com o formato {string}, a conta {string}, o mês {string} e o ano {string}",
  (fileType, accountId, paymentMonth, paymentYear) => {
    cy.wait("@uploadFile").then(({ request }) => {
      expect(multipartFields(request.body)).to.include({
        fileType,
        accountId,
        paymentMonth,
        paymentYear,
      });
    });
  }
);

Then("devo ver {int} lançamentos para revisar", (count) => {
  cy.get(".import-row").should("have.length", count);
});

Then("devo ver o indicador {string}", (text) => {
  cy.contains(".badge", text).normalizedText().should("eq", text);
});

Then("o lançamento {string} deve estar marcado como possível duplicidade", (description) => {
  importRow(description).should("have.class", "is-duplicated").and("contain.text", "Possível duplicidade");
});

Then("o lançamento {string} deve ter a categoria {string}", (description, category) => {
  importRow(description).find("select option:selected").should("have.text", category);
});

Then("o lançamento {string} deve estar sem categoria", (description) => {
  importRow(description).find("select").should("have.value", null);
});

When("escolho a categoria {string} para o lançamento {string}", (category, description) => {
  importRow(description).find("select").select(category);
});

When("seleciono o lançamento {string}", (description) => {
  importRow(description).find('input[type="checkbox"]').check();
});

When("descarto o lançamento {string}", (description) => {
  importRow(description).find('[title="Descartar"]').click();
});

When("importo o lançamento {string}", (description) => {
  importRow(description).contains("button", "Importar").click();
});

When(
  "altero a descrição do lançamento {string} para {string}",
  (description, newDescription) => {
    importRow(description).find('input[type="text"]').first().clear().type(newDescription);
  }
);

When("informo a anotação {string} no lançamento {string}", (detail, description) => {
  importRow(description).find('input[placeholder="Opcional"]').type(detail);
});

When("digito {string} nas tags do lançamento {string}", (text, description) => {
  importRow(description).find('input[placeholder="Insira a tag"]').type(text);
});

Then("devo ver a sugestão de tag {string} no lançamento {string}", (tag, description) => {
  importRow(description).contains(".dropdown-item", tag).should("be.visible");
});

Then("o lançamento {string} deve indicar categoria obrigatória", (description) => {
  importRow(description).find("select").should("have.class", "is-invalid");
});

Then(
  "o lançamento importado deve ter descrição {string}, categoria {string}, conta {string} e valor {int}",
  (description, categoryId, accountId, value) => {
    cy.wait("@createTransaction")
      .its("request.body")
      .as("importedTransaction")
      .should("include", { description, categoryId, accountId, value });
  }
);

Then("o lançamento importado deve ter a anotação {string}", (detail) => {
  cy.get("@importedTransaction").its("detail").should("eq", detail);
});

Then("devem ser importados em lote os lançamentos {string}", (descriptions) => {
  cy.wait("@importBatch")
    .its("request.body")
    .then((items) => {
      expect(items.map(({ description }) => description)).to.deep.equal(descriptions.split(","));
      items.forEach((item) => {
        expect(item.accountId).to.eq("a1");
        expect(item.categoryId, `categoria de ${item.description}`).to.be.a("string").and.not.be.empty;
      });
    });
});

Then("nenhum lançamento deve ser importado", () => {
  cy.requestCount("createTransaction").should("eq", 0);
  cy.requestCount("importBatch").should("eq", 0);
});

// ---------- Relatórios ----------

Then("o saldo final do relatório deve ser {string}", (value) => {
  cy.get(".report-footer .h5").normalizedText().should("eq", value);
});

When("escolho o período por intervalo", () => {
  cy.contains("label", "Intervalo").click();
});

When("informo o intervalo de {string} a {string}", (start, end) => {
  cy.get("#iptStartDate").type(start);
  cy.get("#iptEndDate").type(end);
});

Then(
  "as transações devem ser consultadas de {string} a {string}",
  (startDate, endDate) => {
    cy.waitForRequest(
      "getTransactions",
      ({ query }) => query.startDate === startDate && query.endDate === endDate
    );
  }
);

Then("o campo data final deve estar inválido", () => {
  cy.get("#iptEndDate").then(($input) => {
    expect($input[0].validity.rangeUnderflow).to.eq(true);
  });
});

Then("nenhuma nova consulta de relatório deve ser feita", () => {
  // Somente a consulta feita ao abrir a página.
  cy.requestCount("getTransactions").should("eq", 1);
});

When("informo a descrição {string} no filtro", (description) => {
  cy.get("#iptDescription").type(description);
});

When("escolho as categorias {string} no filtro", (names) => {
  names.split(",").forEach((name) => {
    cy.get("input#iptCategories").click();
    cy.contains(".category-filter .dropdown-item", name).trigger("mousedown");
  });
});

When("removo a categoria {string} do filtro", (name) => {
  cy.contains(".category-filter .badge", name).find(".btn-close").click();
});

Then("o filtro de categorias deve conter somente {string}", (name) => {
  cy.get(".category-filter .badge").should("have.length", 1).normalizedText().should("eq", name);
});

When(
  "adiciono a tag {string} ao filtro pela sugestão ao digitar {string}",
  (tag, typed) => {
    cy.get('div#iptTags input[placeholder="Insira a tag"]').type(typed);
    cy.wait("@getTags");
    cy.contains("div#iptTags .dropdown-item", tag).click();
    cy.contains("div#iptTags .badge", tag).should("be.visible");
  }
);

Then(
  "a consulta do relatório deve conter o filtro {string} igual a {string}",
  (param, value) => {
    cy.waitForRequest("getTransactions", ({ query }) => query[param] === value);
  }
);
