# language: pt
Funcionalidade: Importação de transações
  Como usuário
  Quero importar o extrato do banco ou a fatura do cartão
  Para não precisar digitar cada lançamento

  Contexto:
    Dado que estou autenticado como "Maria Silva"
    E acesso a página "/import-transactions"

  Cenário: Estado inicial da importação
    Então devo ver o texto "Nenhum lançamento para revisar"
    E o botão "Preparar importação" deve estar desabilitado

  Cenário: Preparar importação exige conta e arquivo
    Quando seleciono o formato "Conta Corrente BB"
    E anexo o arquivo de extrato "extrato.csv"
    Então o botão "Preparar importação" deve estar desabilitado
    Quando seleciono a conta de destino "Banco do Brasil"
    Então o botão "Preparar importação" deve estar habilitado

  Cenário: Arquivo customizado não exige conta de destino
    Quando seleciono o formato "Arquivo customizado"
    Então não devo ver o campo de conta de destino
    Quando anexo o arquivo de extrato "extrato.csv"
    Então o botão "Preparar importação" deve estar habilitado

  Cenário: Fatura de cartão exige o mês da fatura
    Quando seleciono o formato "Cartão de Crédito C6"
    E seleciono a conta de destino "Cartão C6"
    E anexo o arquivo de extrato "extrato.csv"
    Então o botão "Preparar importação" deve estar desabilitado
    Quando informo o mês da fatura "2026-12"
    E clico no botão "Preparar importação"
    Então o arquivo deve ser enviado com o formato "C6CC", a conta "a2", o mês "12" e o ano "2026"

  Cenário: Revisar os lançamentos do arquivo
    Quando preparo a importação do arquivo "extrato.csv" na conta "Banco do Brasil"
    Então o arquivo deve ser enviado com o formato "BBCA" e a conta "a1"
    E devo ver 3 lançamentos para revisar
    E devo ver o indicador "3 pendentes"
    E devo ver o indicador "1 duplicados"
    E o lançamento "Supermercado" deve estar marcado como possível duplicidade
    E o lançamento "Salário Novembro" deve ter a categoria "Salário"
    E o lançamento "Padaria Pão Quente" deve estar sem categoria

  Cenário: Descartar os lançamentos duplicados
    Quando preparo a importação do arquivo "extrato.csv" na conta "Banco do Brasil"
    E clico no botão "Descartar duplicados"
    Então devo ver 2 lançamentos para revisar
    E não devo ver o texto "Possível duplicidade"

  Cenário: Descartar um lançamento
    Quando preparo a importação do arquivo "extrato.csv" na conta "Banco do Brasil"
    E descarto o lançamento "Padaria Pão Quente"
    Então devo ver 2 lançamentos para revisar

  Cenário: Importar um lançamento individualmente
    Quando preparo a importação do arquivo "extrato.csv" na conta "Banco do Brasil"
    E importo o lançamento "Salário Novembro"
    Então o lançamento importado deve ter descrição "Salário Novembro", categoria "c1", conta "a1" e valor 500000
    E devo ver a notificação "Transação criada com sucesso!"
    E devo ver 2 lançamentos para revisar

  Cenário: Lançamento sem categoria não é importado
    Quando preparo a importação do arquivo "extrato.csv" na conta "Banco do Brasil"
    E importo o lançamento "Padaria Pão Quente"
    Então o lançamento "Padaria Pão Quente" deve indicar categoria obrigatória
    E nenhum lançamento deve ser importado

  Cenário: Importar os lançamentos não duplicados
    Quando preparo a importação do arquivo "extrato.csv" na conta "Banco do Brasil"
    E escolho a categoria "Alimentação" para o lançamento "Padaria Pão Quente"
    E clico no botão "Importar não duplicados"
    Então devem ser importados em lote os lançamentos "Padaria Pão Quente,Salário Novembro"
    E devo ver a notificação "2 transações importadas com sucesso!"
    E devo ver 1 lançamentos para revisar

  Cenário: Importação em lote exige categoria em todos os lançamentos
    Quando preparo a importação do arquivo "extrato.csv" na conta "Banco do Brasil"
    E clico no botão "Importar não duplicados"
    Então nenhum lançamento deve ser importado
    E o lançamento "Padaria Pão Quente" deve indicar categoria obrigatória

  Cenário: Importar somente os lançamentos selecionados
    Quando preparo a importação do arquivo "extrato.csv" na conta "Banco do Brasil"
    E escolho a categoria "Alimentação" para o lançamento "Padaria Pão Quente"
    E seleciono o lançamento "Salário Novembro"
    Então devo ver o indicador "1 selecionados"
    Quando clico no botão "Importar selecionados"
    Então devem ser importados em lote os lançamentos "Salário Novembro"
    E devo ver 2 lançamentos para revisar

  Cenário: Editar o lançamento antes de importar
    Quando preparo a importação do arquivo "extrato.csv" na conta "Banco do Brasil"
    E altero a descrição do lançamento "Salário Novembro" para "Salário Empresa X"
    E informo a anotação "Inclui bônus" no lançamento "Salário Empresa X"
    E importo o lançamento "Salário Empresa X"
    Então o lançamento importado deve ter descrição "Salário Empresa X", categoria "c1", conta "a1" e valor 500000
    E o lançamento importado deve ter a anotação "Inclui bônus"

  # transaction-import.vue usa response.items na busca de tags, mas a API
  # (TagController) devolve uma lista simples: a sugestão de tags quebra.
  @bug
  Cenário: Sugestão de tags na importação
    Quando preparo a importação do arquivo "extrato.csv" na conta "Banco do Brasil"
    E digito "merc" nas tags do lançamento "Salário Novembro"
    Então devo ver a sugestão de tag "mercado" no lançamento "Salário Novembro"
