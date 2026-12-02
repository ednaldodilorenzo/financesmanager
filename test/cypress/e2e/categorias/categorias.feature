# language: pt
Funcionalidade: Categorias
  Como usuário
  Quero cadastrar categorias de receitas, despesas e investimentos
  Para organizar meus lançamentos e relatórios

  Contexto:
    Dado que estou autenticado como "Maria Silva"

  Cenário: Listar as categorias cadastradas
    Quando acesso a página "/categories"
    Então a lista de categorias deve conter 5 categorias
    E devo ver a categoria "Salário" do tipo "Receita"
    E devo ver a categoria "Mercado" do tipo "Despesa"
    E devo ver a categoria "Tesouro Direto" do tipo "Investimento"
    E devo ver o texto "5 resultados"

  Cenário: Resumo por tipo de categoria
    Quando acesso a página "/categories"
    Então o resumo "Receitas" deve indicar 2
    E o resumo "Despesas" deve indicar 2
    E o resumo "Investimentos" deve indicar 1

  Esquema do Cenário: Filtrar categorias pelo tipo
    Quando acesso a página "/categories"
    E filtro as categorias pelo tipo "<tipo>"
    Então a lista de categorias deve conter <quantidade> categorias
    E todas as categorias listadas devem ser do tipo "<rotulo>"

    Exemplos:
      | tipo          | rotulo       | quantidade |
      | Receitas      | Receita      | 2          |
      | Despesas      | Despesa      | 2          |
      | Investimentos | Investimento | 1          |

  Cenário: Remover o filtro de tipo clicando novamente
    Quando acesso a página "/categories"
    E filtro as categorias pelo tipo "Despesas"
    E filtro as categorias pelo tipo "Despesas"
    Então a lista de categorias deve conter 5 categorias

  Cenário: Pesquisar categoria pelo nome
    Quando acesso a página "/categories"
    E pesquiso a categoria "merc"
    Então a lista de categorias deve conter 1 categorias
    E devo ver a categoria "Mercado" do tipo "Despesa"

  Cenário: Pesquisa sem resultados
    Quando acesso a página "/categories"
    E pesquiso a categoria "inexistente"
    Então devo ver o texto "Nenhuma categoria encontrada"

  Cenário: Nenhuma categoria cadastrada
    Dado que a API responde "GET /api/categories/" com uma lista vazia
    Quando acesso a página "/categories"
    Então devo ver o texto "Nenhuma categoria encontrada"
    E o resumo "Receitas" deve indicar 0

  Cenário: Cadastrar uma nova categoria
    Quando acesso a página "/categories"
    E clico no botão "Nova categoria"
    Então o modal "Nova categoria" deve estar aberto
    Quando preencho a categoria com nome "Educação" e tipo "Despesa"
    E salvo o modal
    Então a categoria deve ser criada com nome "Educação" e tipo "D"
    E devo ver a notificação "Categoria criada com sucesso!"
    E nenhum modal deve estar aberto

  Cenário: Cadastrar categoria pelo cartão "Adicionar"
    Quando acesso a página "/categories"
    E clico no botão "Adicionar"
    Então o modal "Nova categoria" deve estar aberto

  Cenário: Espaços extras no nome são removidos
    Quando acesso a página "/categories"
    E clico no botão "Nova categoria"
    E preencho a categoria com nome "  Lazer  " e tipo "Despesa"
    E salvo o modal
    Então a categoria deve ser criada com nome "Lazer" e tipo "D"

  Esquema do Cenário: Campos obrigatórios da categoria
    Quando acesso a página "/categories"
    E clico no botão "Nova categoria"
    E preencho a categoria com nome "<nome>" e tipo "<tipo>"
    E salvo o modal
    Então nenhuma categoria deve ser salva
    E o modal "Nova categoria" deve estar aberto

    Exemplos:
      | nome     | tipo    |
      |          | Despesa |
      | Educação |         |

  Cenário: Editar uma categoria
    Quando acesso a página "/categories"
    E edito a categoria "Mercado"
    Então o modal "Alterar categoria" deve estar aberto
    E a categoria em edição deve ter nome "Mercado" e tipo "Despesa"
    Quando preencho a categoria com nome "Supermercado" e tipo "Despesa"
    E salvo o modal
    Então a categoria "c2" deve ser atualizada com nome "Supermercado" e tipo "D"
    E devo ver a notificação "Categoria atualizada com sucesso!"

  Cenário: Cancelar o cadastro de categoria
    Quando acesso a página "/categories"
    E clico no botão "Nova categoria"
    E preencho a categoria com nome "Educação" e tipo "Despesa"
    E fecho o modal
    Então nenhum modal deve estar aberto
    E nenhuma categoria deve ser salva

  Cenário: Erro ao salvar a categoria
    Dado que a API responde "POST /api/categories/" com status 400
    Quando acesso a página "/categories"
    E clico no botão "Nova categoria"
    E preencho a categoria com nome "Educação" e tipo "Despesa"
    E salvo o modal
    Então devo ver a notificação "Não foi possível salvar a categoria."
    E o modal "Nova categoria" deve estar aberto
