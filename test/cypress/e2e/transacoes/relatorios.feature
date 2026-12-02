# language: pt
Funcionalidade: Relatórios de transações
  Como usuário
  Quero pesquisar lançamentos por período, descrição, tags e categorias
  Para analisar meus gastos

  Contexto:
    Dado que estou autenticado como "Maria Silva"
    E acesso a página "/transaction-reports"

  Cenário: Relatório do mês atual ao abrir a página
    Então as transações devem ser consultadas para o mês 11 de 2026
    E o período exibido deve ser "novembro de 2026"
    E devo ver 4 lançamentos
    E o saldo final do relatório deve ser "R$ 3.659,60"

  Cenário: Resumo do relatório
    Então o resumo deve exibir:
      | indicador               | valor       |
      | Saldo final             | R$ 3.659,60 |
      | Saldo sem investimentos | R$ 4.659,60 |
      | Receitas                | R$ 5.000,00 |
      | Despesas                | R$ 340,40   |
      | Investimentos           | R$ 1.000,00 |

  Cenário: Filtrar outro mês
    Quando navego para o período seguinte
    E aguardo o intervalo entre consultas
    E clico no botão "Filtrar"
    Então as transações devem ser consultadas para o mês 12 de 2026
    E o período exibido deve ser "dezembro de 2026"
    E devo ver o texto "Nenhum lançamento encontrado"
    E o botão "CSV" deve estar desabilitado

  Cenário: Filtrar por intervalo de datas
    Quando escolho o período por intervalo
    E informo o intervalo de "2026-11-01" a "2026-11-15"
    E aguardo o intervalo entre consultas
    E clico no botão "Filtrar"
    Então as transações devem ser consultadas de "2026-11-01T00:00:00Z" a "2026-11-15T23:59:59Z"
    E o período exibido deve ser "01/11/2026 a 15/11/2026"

  Cenário: Intervalo sem datas
    Quando escolho o período por intervalo
    E clico no botão "Filtrar"
    Então devo ver a notificação "Informe a data inicial e a data final."

  # Os campos usam min/max: o próprio navegador bloqueia o envio do formulário.
  Cenário: Data final anterior à data inicial
    Quando escolho o período por intervalo
    E informo o intervalo de "2026-11-20" a "2026-11-01"
    E clico no botão "Filtrar"
    Então o campo data final deve estar inválido
    E nenhuma nova consulta de relatório deve ser feita

  Cenário: Filtrar pela descrição
    Quando informo a descrição "Super Mercado" no filtro
    E aguardo o intervalo entre consultas
    E clico no botão "Filtrar"
    Então a consulta do relatório deve conter o filtro "description" igual a "Super Mercado"

  Cenário: Filtrar por categorias
    Quando escolho as categorias "Mercado,Alimentação" no filtro
    E aguardo o intervalo entre consultas
    E clico no botão "Filtrar"
    Então a consulta do relatório deve conter o filtro "categoryIds" igual a "c2,c3"

  Cenário: Remover uma categoria escolhida
    Quando escolho as categorias "Mercado,Alimentação" no filtro
    E removo a categoria "Mercado" do filtro
    Então o filtro de categorias deve conter somente "Alimentação"

  Cenário: Filtrar por tags
    Quando adiciono a tag "mercado" ao filtro pela sugestão ao digitar "merc"
    E aguardo o intervalo entre consultas
    E clico no botão "Filtrar"
    Então a consulta do relatório deve conter o filtro "tags" igual a "mercado"

  Cenário: Exportar o relatório para CSV
    Quando clico no botão "CSV"
    Então o arquivo "relatorio-transacoes.csv" deve ser baixado com as linhas:
      | Data;Descrição;Valor;Categoria;Conta                                              |
      | "05/11/2026";"Salário Novembro";"500000";"Salário";"Banco do Brasil"              |
      | "10/11/2026";"Supermercado";"-25050";"Mercado";"Banco do Brasil"                  |
      | "10/11/2026";"Restaurante - (28/10/2026)";"-8990";"Alimentação";"Cartão C6"       |
      | "12/11/2026";"Aporte Tesouro";"-100000";"Tesouro Direto";"Banco do Brasil"        |
      | "Saldo final";;"365960";;                                                         |
