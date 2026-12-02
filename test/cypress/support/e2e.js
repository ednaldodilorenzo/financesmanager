import "./commands";

// Gráficos (Chart.js) podem disparar este aviso inofensivo do navegador.
Cypress.on("uncaught:exception", (err) => {
  if (/ResizeObserver loop/.test(err.message)) return false;
  return undefined;
});
