import { Given, When, Then } from "@badeball/cypress-cucumber-preprocessor";
import { session } from "../session";

const sidebar = () => cy.get("aside.admin-sidebar");
const sidebarLink = (label) =>
  sidebar().contains(".nav-link", label);
const userMenu = () => cy.get(".admin-topbar .dropdown-menu");

// ---------- Menu lateral ----------

Then("o menu lateral deve conter os itens:", (dataTable) => {
  const expected = dataTable.raw().map(([label]) => label);
  sidebar()
    .find(".nav-link .menu-text")
    .then(($items) => [...$items].map((item) => item.innerText.trim()))
    .should("deep.equal", expected);
});

When("clico no item {string} do menu lateral", (label) => {
  sidebarLink(label).click();
});

Then("o item {string} do menu lateral deve estar ativo", (label) => {
  sidebarLink(label).should("have.class", "router-link-active");
});

Then("o topo deve indicar a página {string}", (label) => {
  cy.get(".admin-topbar").contains("strong", label).should("be.visible");
});

Given("que a preferência de menu recolhido está salva", () => {
  session.localStorage["sidebar-collapsed"] = "true";
});

Then("o menu lateral deve estar recolhido", () => {
  sidebar().should("have.class", "collapsed");
});

Then("o menu lateral deve estar expandido", () => {
  sidebar().should("not.have.class", "collapsed");
});

Then("a preferência de menu recolhido deve ser {string}", (value) => {
  cy.window().its("localStorage").invoke("getItem", "sidebar-collapsed").should("eq", value);
});

Given("que estou usando um celular", () => {
  cy.viewport("iphone-x");
});

Then("o menu lateral deve estar escondido", () => {
  sidebar().should("not.have.class", "mobile-open").and("have.attr", "aria-hidden", "true");
  cy.get(".sidebar-backdrop").should("not.exist");
});

Then("o menu lateral deve estar aberto sobre o conteúdo", () => {
  sidebar().should("have.class", "mobile-open");
  cy.get(".sidebar-backdrop").should("be.visible");
});

When("toco fora do menu lateral", () => {
  // O menu ocupa até 86% da largura: o fundo só fica exposto à direita.
  cy.get(".sidebar-backdrop").click("right");
});

// ---------- Topo / menu do usuário ----------

When("abro o menu do usuário", () => {
  cy.get('[aria-label="Menu do usuário"]').click();
});

When("clico fora do menu do usuário", () => {
  cy.get("main.admin-content").click("topLeft");
});

Then("o menu do usuário deve exibir {string}", (name) => {
  userMenu().should("have.class", "show").and("contain.text", name);
});

Then("o menu do usuário deve estar fechado", () => {
  userMenu().should("not.have.class", "show");
});

Then("o rodapé deve exibir a versão da aplicação", () => {
  cy.get(".admin-footer").invoke("text").should("match", /Versão \S+/);
});

Then("o logout deve ser enviado", () => {
  cy.wait("@logout");
});

// ---------- Alterar senha ----------

When(
  "preencho a senha atual {string}, a nova senha {string} e a confirmação {string}",
  (password, newPassword, confirmation) => {
    cy.openModal().within(() => {
      cy.get("input#iptPassword").type(password);
      cy.get("input#iptNewPassword").type(newPassword);
      cy.get("input#iptConfirmPassword").type(confirmation);
    });
  }
);

Then(
  "a alteração de senha deve ser enviada com a senha atual {string} e a nova senha {string}",
  (password, newPassword) => {
    cy.wait("@changePassword")
      .its("request.body")
      .should("deep.equal", { password, newPassword, confirmNewPassword: newPassword });
  }
);

Then("a alteração de senha não deve ser enviada", () => {
  cy.requestCount("changePassword").should("eq", 0);
});

Then("o formulário de alteração de senha deve indicar campos obrigatórios", () => {
  cy.get("#frmChangePassword")
    .should("have.class", "was-validated")
    .find("input:invalid")
    .should("have.length", 3);
});
