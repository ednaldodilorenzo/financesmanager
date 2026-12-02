# language: pt
Funcionalidade: Cadastro e edição de transações
  Como usuário
  Quero registrar e corrigir lançamentos
  Para manter meu controle financeiro atualizado

  Contexto:
    Dado que estou autenticado como "Maria Silva"
    E acesso a página "/transactions"

  Cenário: Abrir o formulário de novo lançamento
    Quando clico no botão "Adicionar lançamento"
    Então o modal "Nova Transação" deve estar aberto
    E a data da transação deve ser "2026-11-15"
    E a transação deve estar marcada como "Despesa"

  Cenário: Cadastrar uma despesa
    Quando clico no botão "Adicionar lançamento"
    E seleciono a conta "Banco do Brasil" na transação
    E preencho a parte 1 com descrição "Farmácia", categoria "Mercado" e valor "4590"
    E salvo o modal
    Então a transação deve ser enviada para criação
    E a transação enviada deve ter conta "a1", data "2026-11-15T00:00:00.000Z" e valor -4590
    E a transação enviada não deve ter data de pagamento
    E a parte 1 enviada deve ter descrição "Farmácia", categoria "c2" e valor -4590
    E devo ver a notificação "Transação criada com sucesso!"
    E nenhum modal deve estar aberto

  Cenário: Cadastrar uma receita
    Quando clico no botão "Adicionar lançamento"
    E marco a transação como "Receita"
    E seleciono a conta "Banco do Brasil" na transação
    E preencho a parte 1 com descrição "Projeto extra", categoria "Freelance" e valor "120000"
    E salvo o modal
    Então a transação deve ser enviada para criação
    E a transação enviada deve ter conta "a1", data "2026-11-15T00:00:00.000Z" e valor 120000
    E a parte 1 enviada deve ter descrição "Projeto extra", categoria "c5" e valor 120000

  Cenário: Alterar a data da transação
    Quando clico no botão "Adicionar lançamento"
    E informo a data da transação "2026-11-02"
    E seleciono a conta "Carteira" na transação
    E preencho a parte 1 com descrição "Feira", categoria "Mercado" e valor "3000"
    E salvo o modal
    Então a transação deve ser enviada para criação
    E a transação enviada deve ter conta "a3", data "2026-11-02T00:00:00.000Z" e valor -3000

  Cenário: Valor é formatado como moeda durante a digitação
    Quando clico no botão "Adicionar lançamento"
    E informo o valor "123456" na parte 1
    Então o valor da parte 1 deve ser "1.234,56"
    E o total da transação deve ser "R$ 1.234,56"

  Cenário: Lançamento no cartão de crédito informa a fatura
    Quando clico no botão "Adicionar lançamento"
    E seleciono a conta "Cartão C6" na transação
    Então devo ver o campo de fatura do pagamento
    Quando informo a fatura "2026-12"
    E preencho a parte 1 com descrição "Passagem", categoria "Alimentação" e valor "50000"
    E salvo o modal
    Então a transação deve ser enviada para criação
    E a transação enviada deve ter data de pagamento "2026-12-01T00:00:00.000Z"

  Cenário: Conta que não é cartão não pede fatura
    Quando clico no botão "Adicionar lançamento"
    E seleciono a conta "Banco do Brasil" na transação
    Então não devo ver o campo de fatura do pagamento

  Cenário: Campos obrigatórios
    Quando clico no botão "Adicionar lançamento"
    E salvo o modal
    Então o formulário da transação deve indicar campos obrigatórios
    E nenhuma transação deve ser salva
    E o modal "Nova Transação" deve estar aberto

  Cenário: Valor zerado não é aceito
    Quando clico no botão "Adicionar lançamento"
    E seleciono a conta "Banco do Brasil" na transação
    E preencho a parte 1 com descrição "Teste", categoria "Mercado" e valor "000"
    E salvo o modal
    Então nenhuma transação deve ser salva

  Cenário: Dividir a transação em partes
    Quando clico no botão "Adicionar lançamento"
    E seleciono a conta "Banco do Brasil" na transação
    E preencho a parte 1 com descrição "Mercado do mês", categoria "Mercado" e valor "30000"
    E clico no botão "Dividir transação"
    E preencho a parte 2 com descrição "Lanche", categoria "Alimentação" e valor "2550"
    Então devo ver as partes "Parte 1" e "Parte 2"
    E o total da transação deve ser "R$ 325,50"
    Quando salvo o modal
    Então a transação deve ser enviada para criação
    E a transação enviada deve ter conta "a1", data "2026-11-15T00:00:00.000Z" e valor -32550
    E a transação enviada deve ter 2 partes
    E a parte 1 enviada deve ter descrição "Mercado do mês", categoria "c2" e valor -30000
    E a parte 2 enviada deve ter descrição "Lanche", categoria "c3" e valor -2550

  Cenário: Remover uma parte da transação
    Quando clico no botão "Adicionar lançamento"
    E clico no botão "Dividir transação"
    E clico no botão "Dividir transação"
    Então devo ver 3 partes na transação
    Quando removo a parte 2 da transação
    Então devo ver 2 partes na transação

  Cenário: Adicionar tags e anotação
    Quando clico no botão "Adicionar lançamento"
    E seleciono a conta "Banco do Brasil" na transação
    E preencho a parte 1 com descrição "Supermercado", categoria "Mercado" e valor "15000"
    E adiciono a tag "mercado" pela sugestão ao digitar "merc" na parte 1
    E adiciono a tag "promoção" digitando na parte 1
    E informo a anotação "Compra quinzenal" na parte 1
    E salvo o modal
    Então a transação deve ser enviada para criação
    E a parte 1 enviada deve ter as tags "mercado,promoção"
    E a parte 1 enviada deve ter a anotação "Compra quinzenal"

  Cenário: Remover uma tag
    Quando clico no botão "Adicionar lançamento"
    E adiciono a tag "promoção" digitando na parte 1
    E removo a tag "promoção" da parte 1
    Então a parte 1 não deve ter tags

  Cenário: Fechar o formulário sem salvar
    Quando clico no botão "Adicionar lançamento"
    E seleciono a conta "Banco do Brasil" na transação
    E fecho o modal
    Então nenhum modal deve estar aberto
    E nenhuma transação deve ser salva

  Cenário: Editar um lançamento
    Quando escolho "Editar" no lançamento "Supermercado"
    Então a transação "tx2" deve ser carregada para edição
    E o modal "Alterar Transação" deve estar aberto
    E a conta da transação deve ser "Banco do Brasil"
    E a parte 1 deve ter descrição "Supermercado", categoria "Mercado" e valor "250,50"
    E a parte 1 deve ter a tag "mercado"
    Quando preencho a descrição "Supermercado Extra" na parte 1
    E salvo o modal
    Então a transação "tx2" deve ser enviada para atualização
    E a transação enviada deve ter conta "a1", data "2026-11-10T00:00:00.000Z" e valor -25050
    E a parte 1 enviada deve ter descrição "Supermercado Extra", categoria "c2" e valor -25050
    E a parte 1 enviada deve ter o identificador "s1"
    E a parte 1 enviada deve ter as tags "mercado"
    E devo ver a notificação "Transação atualizada com sucesso!"
