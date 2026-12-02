# language: pt
Funcionalidade: Listagem de transações
  Como usuário
  Quero ver os lançamentos do mês
  Para acompanhar receitas, despesas e investimentos

  Contexto:
    Dado que estou autenticado como "Maria Silva"
    E acesso a página "/transactions"

  Cenário: Lançamentos do mês atual
    Então as transações devem ser consultadas para o mês 11 de 2026
    E o período exibido deve ser "novembro de 2026"
    E devo ver 4 lançamentos
    E devo ver os lançamentos:
      | descricao                  | categoria      | conta           | valor        |
      | Salário Novembro           | Salário        | Banco do Brasil | R$ 5.000,00  |
      | Supermercado               | Mercado        | Banco do Brasil | -R$ 250,50   |
      | Restaurante - (28/10/2026) | Alimentação    | Cartão C6       | -R$ 89,90    |
      | Aporte Tesouro             | Tesouro Direto | Banco do Brasil | -R$ 1.000,00 |

  Cenário: Lançamentos agrupados por dia de pagamento
    Então devo ver 3 grupos de dias
    E o grupo do dia "10" deve totalizar "-R$ 340,40"
    E os grupos de dias devem estar em ordem decrescente

  Cenário: Resumo financeiro do mês
    Então o resumo deve exibir:
      | indicador               | valor       |
      | Saldo do período        | R$ 3.659,60 |
      | Saldo sem investimentos | R$ 4.659,60 |
      | Receitas                | R$ 5.000,00 |
      | Despesas                | R$ 340,40   |
      | Investimentos           | R$ 1.000,00 |

  Esquema do Cenário: Filtrar pelo tipo de lançamento
    Quando filtro as transações pelo tipo "<tipo>"
    Então devo ver <quantidade> lançamentos

    Exemplos:
      | tipo          | quantidade |
      | Receitas      | 1          |
      | Despesas      | 2          |
      | Investimentos | 1          |
      | Todos os tipos| 4          |

  Cenário: Filtrar pela conta
    Quando filtro as transações pela conta "Cartão C6"
    Então devo ver 1 lançamentos
    E devo ver o texto "Restaurante - (28/10/2026)"

  Cenário: Filtrar pela categoria
    Quando filtro as transações pela categoria "Mercado"
    Então devo ver 1 lançamentos
    E devo ver o texto "Supermercado"

  Cenário: Combinar filtros
    Quando filtro as transações pelo tipo "Despesas"
    E filtro as transações pela conta "Banco do Brasil"
    Então devo ver 1 lançamentos
    E devo ver o texto "Supermercado"

  Cenário: Resumo considera os filtros aplicados
    Quando filtro as transações pelo tipo "Despesas"
    Então o resumo deve exibir:
      | indicador | valor     |
      | Receitas  | R$ 0,00   |
      | Despesas  | R$ 340,40 |

  Cenário: Navegar para o mês seguinte
    Quando navego para o período seguinte
    Então as transações devem ser consultadas para o mês 12 de 2026
    E o período exibido deve ser "dezembro de 2026"
    E devo ver o texto "Nenhum lançamento encontrado"

  Cenário: Navegar para o mês anterior
    Quando navego para o período anterior
    Então as transações devem ser consultadas para o mês 10 de 2026
    E o período exibido deve ser "outubro de 2026"

  Cenário: Excluir um lançamento
    Quando escolho "Excluir" no lançamento "Supermercado"
    E confirmo a exclusão
    Então a transação "tx2" deve ser excluída
    E devo ver a notificação "Transação excluída com sucesso!"
    E devo ver 3 lançamentos
    E não devo ver o texto "Supermercado"

  Cenário: Desistir da exclusão
    Quando escolho "Excluir" no lançamento "Supermercado"
    E cancelo a exclusão
    Então nenhuma transação deve ser excluída
    E devo ver 4 lançamentos

  Cenário: Exportar os lançamentos para CSV
    Quando clico no botão "CSV"
    Então o arquivo "transacoes.csv" deve ser baixado com as linhas:
      | Data;Descrição;Valor;Categoria;Conta                                              |
      | "05/11/2026";"Salário Novembro";"500000";"Salário";"Banco do Brasil"              |
      | "10/11/2026";"Supermercado";"-25050";"Mercado";"Banco do Brasil"                  |
      | "10/11/2026";"Restaurante - (28/10/2026)";"-8990";"Alimentação";"Cartão C6"       |
      | "12/11/2026";"Aporte Tesouro";"-100000";"Tesouro Direto";"Banco do Brasil"        |
