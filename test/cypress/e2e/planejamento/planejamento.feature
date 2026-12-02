# language: pt
Funcionalidade: Planejamento
  Como usuário
  Quero comparar o planejado com o realizado
  Para saber se estou dentro do orçamento

  Contexto:
    Dado que estou autenticado como "Maria Silva"
    E acesso a página "/plannings"

  Cenário: Visão mensal do planejamento
    Então o planejamento deve ser consultado para o mês 11 de 2026
    E o período exibido deve ser "novembro de 2026"
    E a visão "Mensal" deve estar selecionada
    E os indicadores do planejamento devem ser:
      | tipo          | realizado   | planejado      |
      | Investimentos | R$ 1.000,00 | de R$ 1.000,00 |
      | Receitas      | R$ 5.000,00 | de R$ 5.000,00 |
      | Despesas      | R$ 250,50   | de R$ 1.000,00 |

  Cenário: Categorias por tipo
    Então a seção "Receitas" deve conter a categoria "Salário"
    E a seção "Despesas" deve conter a categoria "Mercado"
    E a seção "Investimentos" deve conter a categoria "Tesouro Direto"
    E a categoria "Mercado" deve indicar "R$ 749,50 disponível"
    E a categoria "Salário" deve indicar "Planejamento atingido"

  Cenário: Visão anual do planejamento
    Quando seleciono a visão "Anual"
    Então o período exibido deve ser "2026"
    E os indicadores do planejamento devem ser:
      | tipo          | realizado    | planejado       |
      | Investimentos | R$ 10.000,00 | de R$ 12.000,00 |
      | Receitas      | R$ 55.000,00 | de R$ 60.000,00 |
      | Despesas      | R$ 11.000,00 | de R$ 12.000,00 |
    E as barras devem mostrar a proporção esperada até o mês atual

  Cenário: Categoria acima do planejado
    Dado que a API responde "GET /api/v1/plannings/" com status 200 e corpo:
      """
      [{ "name": "Mercado", "type": "D", "total": -150000, "planned": -1200000, "accumulated": -150000 }]
      """
    Quando acesso a página "/plannings"
    Então a categoria "Mercado" deve indicar "R$ 500,00 acima do planejado"
    E a categoria "Mercado" deve estar destacada como acima do planejado

  Cenário: Período sem planejamento
    Quando navego para o período seguinte
    Então o planejamento deve ser consultado para o mês 12 de 2026
    E o período exibido deve ser "dezembro de 2026"
    E devo ver 3 seções sem categorias
