/**
 * Estado compartilhado entre os steps de um mesmo cenário.
 * É reiniciado no hook Before de step_definitions/common.js.
 */
export const session = {
  /** Usuário injetado no Vuex persistido antes de cada cy.visit. */
  user: null,
  /** Entradas extras de localStorage aplicadas antes do carregamento. */
  localStorage: {},
};

export function resetSession() {
  session.user = null;
  session.localStorage = {};
}
