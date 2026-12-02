import { Given, When, Then } from "@badeball/cypress-cucumber-preprocessor";
import { session } from "../session";

const REMEMBERED_EMAIL_KEY = "finance-cockpit-email";

const loginEmail = () => cy.get('[data-test="input-email"]');
const loginPassword = () => cy.get("#inputPassword");
const rememberCheckbox = () => cy.get("#rememberUser");
const invalidLoginAlert = () => cy.get('[data-test="msg-invalid-login"]');

// ---------- Login ----------

When("informo o e-mail {string} e a senha {string}", (email, password) => {
  loginEmail().clear().type(email);
  loginPassword().clear().type(password);
});

When("informo a senha {string}", (password) => {
  loginPassword().clear().type(password);
});

When("marco a opção para lembrar meu e-mail", () => {
  rememberCheckbox().check();
});

When("desmarco a opção para lembrar meu e-mail", () => {
  rememberCheckbox().uncheck();
});

When("clico em {string}", (ariaLabel) => {
  cy.get(`[aria-label="${ariaLabel}"]`).click();
});

When("fecho o alerta de login inválido", () => {
  invalidLoginAlert().find(".btn-close").click();
});

Given("que o e-mail {string} está lembrado neste dispositivo", (email) => {
  session.localStorage[REMEMBERED_EMAIL_KEY] = email;
});

Then(
  "o login deve ser enviado com o e-mail {string} e a senha {string}",
  (email, password) => {
    cy.wait("@login").its("request.body").should("deep.equal", { email, password });
  }
);

Then("o login não deve ser enviado", () => {
  cy.requestCount("login").should("eq", 0);
});

Then("devo ver o alerta de login inválido", () => {
  invalidLoginAlert()
    .should("be.visible")
    .and("contain.text", "Não foi possível entrar");
});

Then("não devo ver o alerta de login inválido", () => {
  invalidLoginAlert().should("not.exist");
});

Then("a sessão do usuário deve estar ativa", () => {
  cy.storedUser().its("token").should("be.a", "string").and("not.be.empty");
});

Then("a sessão do usuário não deve existir", () => {
  cy.storedUser().should("be.null");
});

Then("devo ver {string} no painel do usuário", (name) => {
  cy.get(".user-panel").should("contain.text", name);
});

Then("o campo de e-mail deve conter {string}", (email) => {
  loginEmail().should("have.value", email);
});

Then("a opção para lembrar meu e-mail deve estar marcada", () => {
  rememberCheckbox().should("be.checked");
});

Then("nenhum e-mail deve estar lembrado neste dispositivo", () => {
  cy.window().then((win) => {
    expect(win.localStorage.getItem(REMEMBERED_EMAIL_KEY)).to.be.null;
  });
});

Then("a senha deve estar oculta", () => {
  loginPassword().should("have.attr", "type", "password");
});

Then("a senha deve estar visível", () => {
  loginPassword().should("have.attr", "type", "text");
});

Then("devo ver a imagem de acesso negado", () => {
  cy.get('img[src*="access_denied"]').should("be.visible");
});

// ---------- Cadastro / recuperação (envio de e-mail) ----------

When("informo o e-mail de cadastro {string}", (email) => {
  cy.get("#inputEmailid").clear().type(email);
});

Then("o campo de e-mail de cadastro deve estar vazio", () => {
  cy.get("#inputEmailid").should("have.value", "");
});

Then("a solicitação de cadastro deve ser enviada para {string}", (email) => {
  cy.wait("@startRegistration").its("request.body").should("deep.equal", { email });
});

Then("nenhuma solicitação de cadastro deve ser enviada", () => {
  cy.requestCount("startRegistration").should("eq", 0);
});

Then("a recuperação de senha deve ser solicitada para {string}", (email) => {
  cy.wait("@recoverPassword").its("request.body").should("deep.equal", { email });
});

Then("a recuperação de senha não deve ser solicitada", () => {
  cy.requestCount("recoverPassword").should("eq", 0);
});

// ---------- Cadastro com token ----------

When(
  "preencho o cadastro com nome {string} e senha {string}",
  (name, password) => {
    cy.get('[data-test="input-name"]').type(name);
    cy.get('[data-test="input-password"]').type(password);
    cy.get('[data-test="input-confirm"]').type(password);
  }
);

Then(
  "o cadastro deve ser enviado com nome {string}, senha {string} e token {string}",
  (name, password, token) => {
    cy.wait("@signup")
      .its("request.body")
      .should("include", { name, password, confirmPassword: password, token });
  }
);

Then("o cadastro não deve ser enviado", () => {
  cy.requestCount("signup").should("eq", 0);
});

Then("o formulário de cadastro deve indicar campos obrigatórios", () => {
  cy.get("form").should("have.class", "was-validated");
  cy.get("input:invalid").should("have.length.greaterThan", 0);
});

// ---------- Redefinição de senha ----------

When(
  "informo a nova senha {string} e a confirmação {string}",
  (password, confirmation) => {
    cy.get('[data-test="input-password"]').type(password);
    cy.get('[data-test="input-confirm"]').type(confirmation);
  }
);

Then(
  "a redefinição de senha deve ser enviada com a senha {string} e token {string}",
  (password, token) => {
    cy.wait("@redefinePassword")
      .its("request.body")
      .should("include", { password, token });
  }
);

Then("a redefinição de senha não deve ser enviada", () => {
  cy.requestCount("redefinePassword").should("eq", 0);
});
