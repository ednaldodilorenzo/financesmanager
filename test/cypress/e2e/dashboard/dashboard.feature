# language: pt
Funcionalidade: Dashboard
  Como usuário
  Quero uma visão geral do mês
  Para entender rapidamente minha situação financeira

  Contexto:
    Dado que estou autenticado como "Maria Silva"

  Cenário: Indicadores do mês atual
    Quando acesso a página "/dashboard"
    Então as transações devem ser consultadas para o mês 11 de 2026
    E o planejamento deve ser consultado para o mês 11 de 2026
    E o resumo anual deve ser consultado para o ano 2026
    E o período exibido deve ser "novembro de 2026"
    E os indicadores do dashboard devem ser:
      | indicador        | valor       |
      | Receitas         | R$ 5.000,00 |
      | Despesas         | R$ 340,40   |
      | Saldo do mês     | R$ 4.659,60 |
      | Valor investido  | R$ 1.000,00 |
      | Saldo disponível | R$ 3.659,60 |

  Cenário: Gráficos do mês
    Quando acesso a página "/dashboard"
    Então devo ver os gráficos:
      | Distribuição do mês    |
      | Evolução diária        |
      | Despesas por categoria |
      | Receitas por categoria |
      | Evolução no ano        |
      | Planejado x realizado  |

  Cenário: Mês sem lançamentos
    Quando acesso a página "/dashboard"
    E navego para o período seguinte
    Então as transações devem ser consultadas para o mês 12 de 2026
    E o período exibido deve ser "dezembro de 2026"
    E o indicador "Receitas" deve ser "R$ 0,00"
    E o gráfico "Distribuição do mês" deve indicar "Sem dados para este período"
    E o gráfico "Evolução diária" deve indicar "Sem dados para este período"
    E o gráfico "Planejado x realizado" deve indicar "Sem planejamento para este mês"

  Cenário: Saldo negativo é destacado
    Dado que a API responde "GET /api/transactions/" com status 200 e corpo:
      """
      [{
        "id": "tx9", "transactionId": "tx9", "description": "Aluguel", "value": -300000,
        "paymentDate": "2026-11-05T00:00:00Z", "transactionDate": "2026-11-05T00:00:00Z",
        "category": { "id": "c2", "name": "Mercado", "type": "D" },
        "account": { "id": "a1", "name": "Banco do Brasil", "type": "A", "dueDay": null }
      }]
      """
    Quando acesso a página "/dashboard"
    Então o indicador "Saldo do mês" deve ser "-R$ 3.000,00"
    E o indicador "Saldo do mês" deve estar destacado como negativo

  Cenário: Falha ao carregar o dashboard
    Dado que a API responde "GET /api/v1/plannings/" com status 403
    Quando acesso a página "/dashboard"
    Então devo estar na página "/denied"
