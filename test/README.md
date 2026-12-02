# Testes E2E — Finance Manager

Testes end-to-end do front-end (`client/`) com **Cypress 16** e
**Cucumber** (`@badeball/cypress-cucumber-preprocessor`), escritos em Gherkin
em português (`# language: pt`).

## Como executar

1. Suba o front-end (por padrão, o serviço `client` do `docker-compose-dev.yml`,
   em `http://localhost:8180`). O back-end **não** é necessário: todas as
   chamadas `/api` são interceptadas e respondidas com os fixtures.
2. Instale e rode:

```bash
cd test
npm install
npm test              # roda a suíte inteira no Chrome (headless)
npm run cy:open       # modo interativo
npm run test:bugs     # roda apenas os cenários @bug (defeitos conhecidos)
```

Para usar outro endereço: `CYPRESS_BASE_URL=http://localhost:8081 npm test`.

Os scripts usam o Chrome porque o Electron embutido trava ao capturar
screenshots em alguns ambientes Linux.

## Estrutura

```
cypress/
  e2e/                      # features (.feature) por área funcional
  fixtures/                 # respostas da API (seguem os DTOs da API Java)
  support/
    api-mocks.js            # intercepts padrão de todas as rotas /api
    commands.js             # comandos customizados (visitApp, toast, ...)
    session.js              # estado compartilhado entre steps
    step_definitions/       # steps globais, reutilizados entre features
```

- A data atual é congelada em **15/11/2026** (só o `Date`; timers seguem
  normais), por isso os fixtures usam novembro/2026.
- Para simular erros ou outros dados use o step
  `Dado que a API responde "<MÉTODO> <caminho>" com status <n> e corpo:`.

## Cenários `@bug`

Documentam defeitos conhecidos da aplicação e ficam fora da execução padrão
(filtro `tags: "not @bug"` em `cypress.config.js`). Cada um tem um comentário
explicando a causa. Quando o defeito for corrigido, remova a tag.
