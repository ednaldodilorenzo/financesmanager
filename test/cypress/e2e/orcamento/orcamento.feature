# language: pt
Funcionalidade: Orçamento anual
  Como usuário
  Quero definir quanto planejo receber, gastar e investir por categoria no ano
  Para acompanhar meu planejamento financeiro

  Contexto:
    Dado que estou autenticado como "Maria Silva"
    E acesso a página "/budgets"

  Cenário: Orçamento do ano atual
    Então o orçamento deve ser consultado para o ano 2026
    E devo ver o texto "3 categorias no orçamento de 2026"
    E o orçamento deve conter as categorias:
      | categoria      | tipo         | valor     |
      | Salário        | Receita      | 60.000,00 |
      | Mercado        | Despesa      | 12.000,00 |
      | Tesouro Direto | Investimento | 6.000,00  |

  Cenário: Resumo do orçamento
    Então o resumo deve exibir:
      | indicador          | valor        |
      | Total de receitas  | R$ 60.000,00 |
      | Total de despesas  | R$ 12.000,00 |
      | Saldo planejado    | R$ 42.000,00 |
      | Investimento total | R$ 6.000,00  |

  Cenário: Incluir uma categoria no orçamento
    Quando clico no botão "Adicionar categoria"
    E escolho a categoria "Freelance" com valor "1200000" na nova linha do orçamento
    E salvo a linha do orçamento
    Então a categoria deve ser incluída no orçamento com categoria "c5", ano 2026 e valor 1200000
    E devo ver a notificação "Categoria incluída com sucesso!"
    E o orçamento deve conter as categorias:
      | categoria | tipo    | valor     |
      | Freelance | Receita | 12.000,00 |

  Cenário: Incluir categoria sem selecionar a categoria
    Quando clico no botão "Adicionar categoria"
    E salvo a linha do orçamento
    Então devo ver a notificação "Selecione uma categoria."
    E nenhuma alteração do orçamento deve ser enviada

  Cenário: Cancelar a inclusão de categoria
    Quando clico no botão "Adicionar categoria"
    Então o orçamento deve ter 4 linhas
    Quando cancelo a linha do orçamento
    Então o orçamento deve ter 3 linhas

  Cenário: Alterar o valor planejado
    Quando edito a categoria "Mercado" do orçamento
    E informo o valor planejado "1500000"
    E salvo a linha do orçamento
    Então o orçamento "b2" deve ser atualizado com categoria "c2", ano 2026 e valor 1500000
    E devo ver a notificação "Categoria atualizada com sucesso!"
    E o orçamento deve conter as categorias:
      | categoria | tipo    | valor     |
      | Mercado   | Despesa | 15.000,00 |

  Cenário: Desistir da alteração do valor planejado
    Quando edito a categoria "Mercado" do orçamento
    E informo o valor planejado "1500000"
    E cancelo a linha do orçamento
    Então nenhuma alteração do orçamento deve ser enviada
    E o orçamento deve conter as categorias:
      | categoria | tipo    | valor     |
      | Mercado   | Despesa | 12.000,00 |

  Cenário: Excluir uma categoria do orçamento
    Quando excluo a categoria "Mercado" do orçamento
    E confirmo a exclusão
    Então o orçamento "b2" deve ser excluído
    E devo ver a notificação "Categoria excluída com sucesso!"
    E o orçamento deve ter 2 linhas

  Cenário: Desistir da exclusão no orçamento
    Quando excluo a categoria "Mercado" do orçamento
    E cancelo a exclusão
    Então nenhuma alteração do orçamento deve ser enviada
    E o orçamento deve ter 3 linhas

  Cenário: Consultar o orçamento do próximo ano
    Quando navego para o período seguinte
    Então o orçamento deve ser consultado para o ano 2027
    E devo ver o texto "Seu orçamento está vazio"
    E devo ver o texto "0 categorias no orçamento de 2027"
