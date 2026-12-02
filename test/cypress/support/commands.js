/**
 * Comandos reutilizados pelos step definitions.
 */

// Chave usada pelo vuex-persistedstate para guardar a sessão do usuário.
const STORE_KEY = "vuex";

/**
 * Visita uma rota da aplicação. Quando `user` é informado a sessão é injetada
 * no localStorage antes do carregamento, como faria um login bem-sucedido.
 */
Cypress.Commands.add("visitApp", (path, { user, localStorage = {} } = {}) => {
  cy.visit(path, {
    onBeforeLoad(win) {
      if (user) {
        win.localStorage.setItem(
          STORE_KEY,
          JSON.stringify({ currentUser: { user } })
        );
      }
      Object.entries(localStorage).forEach(([key, value]) =>
        win.localStorage.setItem(key, value)
      );
    },
  });
});

/** Lê a sessão persistida pelo Vuex. */
Cypress.Commands.add("storedUser", () =>
  cy.window().then((win) => {
    const raw = win.localStorage.getItem(STORE_KEY);
    return raw ? JSON.parse(raw).currentUser?.user ?? null : null;
  })
);

/** Notificação (vue-toastification) contendo o texto informado. */
Cypress.Commands.add("toast", (message) =>
  cy.contains(".Vue-Toastification__toast", message)
);

/** Modal Bootstrap atualmente aberto. */
Cypress.Commands.add("openModal", () => cy.get(".modal.show").last());

/**
 * Seleciona uma opção em um <bootstrap-searcheable-select> (input com busca
 * e lista suspensa). O componente aplica debounce de 1s antes de filtrar.
 */
Cypress.Commands.add(
  "chooseSearchable",
  { prevSubject: "element" },
  (subject, text) => {
    cy.wrap(subject).find('input[type="search"]').clear().type(text);
    cy.wrap(subject).contains(".dropdown-item", text).click();
    cy.wrap(subject)
      .find('input[type="search"]')
      .should("have.value", text);
  }
);

/** Conta quantas requisições um alias interceptou até agora. */
Cypress.Commands.add("requestCount", (alias) =>
  cy.get(`@${alias}.all`).then((calls) => calls.length)
);

/**
 * Aguarda até que o alias tenha recebido uma requisição que satisfaça o
 * predicado (útil quando a mesma rota é chamada várias vezes no cenário).
 */
Cypress.Commands.add("waitForRequest", (alias, predicate, timeout = 8000) => {
  const started = Date.now();
  const poll = () =>
    cy.get(`@${alias}.all`, { log: false }).then((calls) => {
      const match = calls.find((call) => predicate(call.request));
      if (match) return match;
      if (Date.now() - started > timeout) {
        throw new Error(`Nenhuma requisição em @${alias} atendeu ao critério esperado.`);
      }
      return cy.wait(200, { log: false }).then(poll);
    });
  return poll();
});

/** Texto com espaços (inclusive o espaço não separável do R$) normalizados. */
Cypress.Commands.add("normalizedText", { prevSubject: "element" }, (subject) =>
  cy.wrap(subject).invoke("text").then((text) => text.replace(/\s+/g, " ").trim())
);
