# language: pt
Funcionalidade: Contas
  Como usuário
  Quero cadastrar minhas contas bancárias, cartões, dinheiro e investimentos
  Para registrar em qual conta cada lançamento acontece

  Contexto:
    Dado que estou autenticado como "Maria Silva"

  Cenário: Listar as contas cadastradas
    Quando acesso a página "/accounts"
    Então devo ver 3 contas
    E o total de contas cadastradas deve ser 3
    E devo ver a conta "Banco do Brasil" do tipo "Conta corrente"
    E devo ver a conta "Cartão C6" do tipo "Cartão de crédito"
    E devo ver a conta "Carteira" do tipo "Dinheiro"

  Cenário: Dia de pagamento do cartão de crédito
    Quando acesso a página "/accounts"
    Então a conta "Cartão C6" deve exibir "Pagamento no dia 10"

  Cenário: Pesquisar conta pelo nome
    Quando acesso a página "/accounts"
    E pesquiso a conta "cart"
    Então devo ver 2 contas
    E devo ver a conta "Cartão C6" do tipo "Cartão de crédito"
    E devo ver a conta "Carteira" do tipo "Dinheiro"

  Cenário: Pesquisa de conta sem resultados
    Quando acesso a página "/accounts"
    E pesquiso a conta "Nubank"
    Então devo ver o texto "Nenhuma conta encontrada"

  Cenário: Nenhuma conta cadastrada
    Dado que a API responde "GET /api/accounts/" com uma lista vazia
    Quando acesso a página "/accounts"
    Então devo ver o texto "Nenhuma conta cadastrada"
    E o total de contas cadastradas deve ser 0

  Esquema do Cenário: Cadastrar uma nova conta
    Quando acesso a página "/accounts"
    E clico no botão "Nova conta"
    Então o modal "Nova conta" deve estar aberto
    Quando preencho a conta com nome "<nome>" e tipo "<tipo>"
    E salvo o modal
    Então a conta deve ser criada com nome "<nome>" e tipo "<codigo>"
    E devo ver a notificação "Conta criada com sucesso!"
    E nenhum modal deve estar aberto

    Exemplos:
      | nome        | tipo           | codigo |
      | Nubank      | Conta Corrente | A      |
      | Cofrinho    | Dinheiro       | D      |
      | Corretora X | Investimento   | I      |

  Cenário: Cadastrar conta pelo cartão "Adicionar conta"
    Quando acesso a página "/accounts"
    E clico no botão "Adicionar conta"
    Então o modal "Nova conta" deve estar aberto

  Cenário: Cadastrar um cartão de crédito com dia de pagamento
    Quando acesso a página "/accounts"
    E clico no botão "Nova conta"
    E preencho a conta com nome "Cartão Nubank" e tipo "Cartão de Crédito"
    E seleciono o dia de pagamento "05"
    E salvo o modal
    Então o cartão deve ser criado com nome "Cartão Nubank" e dia de pagamento 5
    E devo ver a notificação "Conta criada com sucesso!"

  Cenário: Dia de pagamento é obrigatório para cartão de crédito
    Quando acesso a página "/accounts"
    E clico no botão "Nova conta"
    E preencho a conta com nome "Cartão Nubank" e tipo "Cartão de Crédito"
    E salvo o modal
    Então nenhuma conta deve ser salva
    E o modal "Nova conta" deve estar aberto

  Cenário: Dia de pagamento só aparece para cartão de crédito
    Quando acesso a página "/accounts"
    E clico no botão "Nova conta"
    E preencho a conta com nome "Conta" e tipo "Cartão de Crédito"
    Então o campo dia de pagamento deve estar visível
    Quando preencho a conta com nome "Conta" e tipo "Conta Corrente"
    Então o campo dia de pagamento não deve existir

  Esquema do Cenário: Campos obrigatórios da conta
    Quando acesso a página "/accounts"
    E clico no botão "Nova conta"
    E preencho a conta com nome "<nome>" e tipo "<tipo>"
    E salvo o modal
    Então nenhuma conta deve ser salva

    Exemplos:
      | nome   | tipo           |
      |        | Conta Corrente |
      | Nubank |                |

  Cenário: Editar uma conta
    Quando acesso a página "/accounts"
    E edito a conta "Cartão C6"
    Então o modal "Alterar conta" deve estar aberto
    E a conta em edição deve ter nome "Cartão C6" e tipo "Cartão de Crédito"
    Quando preencho a conta com nome "Cartão C6 Black" e tipo "Cartão de Crédito"
    E salvo o modal
    Então a conta "a2" deve ser atualizada com nome "Cartão C6 Black", tipo "C" e dia de pagamento 10
    E devo ver a notificação "Conta atualizada com sucesso!"

  Cenário: Cancelar o cadastro de conta
    Quando acesso a página "/accounts"
    E clico no botão "Nova conta"
    E preencho a conta com nome "Nubank" e tipo "Conta Corrente"
    E fecho o modal
    Então nenhum modal deve estar aberto
    E nenhuma conta deve ser salva

  Cenário: Erro ao salvar a conta
    Dado que a API responde "POST /api/accounts/" com status 400
    Quando acesso a página "/accounts"
    E clico no botão "Nova conta"
    E preencho a conta com nome "Nubank" e tipo "Conta Corrente"
    E salvo o modal
    Então devo ver a notificação "Falha na execução da solicitação!"
    E o modal "Nova conta" deve estar aberto
