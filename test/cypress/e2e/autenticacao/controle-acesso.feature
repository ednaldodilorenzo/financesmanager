# language: pt
Funcionalidade: Controle de acesso
  Páginas internas só podem ser acessadas por usuários autenticados

  Esquema do Cenário: Página protegida redireciona para o login
    Dado que não estou autenticado
    Quando acesso a página "<pagina>"
    Então devo estar na página "/login"

    Exemplos:
      | pagina               |
      | /                    |
      | /dashboard           |
      | /categories          |
      | /accounts            |
      | /transactions        |
      | /import-transactions |
      | /transaction-reports |
      | /budgets             |
      | /plannings           |

  Esquema do Cenário: Página pública acessível sem login
    Dado que não estou autenticado
    Quando acesso a página "<pagina>"
    Então devo estar na página "<pagina>"

    Exemplos:
      | pagina               |
      | /login               |
      | /recover             |
      | /registration        |
      | /register/token-abc  |
      | /redefine/token-abc  |

  Cenário: Usuário autenticado acessa página interna
    Dado que estou autenticado como "Maria Silva"
    Quando acesso a página "/categories"
    Então devo estar na página "/categories"
    E devo ver o texto "Organize receitas, despesas e investimentos"

  # O interceptor de utils/request.js trata o 401 com router.push("/login"),
  # mas resolve a promise com undefined: o service quebra em resp.data, a tela
  # cai no catch e redireciona para /denied em vez de manter o login.
  @bug
  Cenário: Sessão expirada redireciona para o login
    Dado que estou autenticado como "Maria Silva"
    E que a API responde "GET /api/categories/" com status 401
    Quando acesso a página "/categories"
    Então devo estar na página "/login"

  Cenário: Acesso negado pela API
    Dado que estou autenticado como "Maria Silva"
    E que a API responde "GET /api/categories/" com status 403
    Quando acesso a página "/categories"
    Então devo estar na página "/denied"
    E devo ver a imagem de acesso negado

  Cenário: Login via OAuth redireciona para o dashboard
    Dado que não estou autenticado
    Quando acesso a página "/oauth-login"
    Então devo estar na página "/dashboard"
    E a sessão do usuário deve estar ativa

  # oauth-login.vue lê route.params.userId/name, mas a rota "/oauth-login"
  # não declara parâmetros: os dados do usuário recebidos nunca são gravados.
  @bug
  Cenário: Login via OAuth registra o nome do usuário
    Dado que não estou autenticado
    Quando acesso a página "/oauth-login?userId=u1&name=Maria%20Silva"
    Então devo estar na página "/dashboard"
    E devo ver "Maria Silva" no painel do usuário
