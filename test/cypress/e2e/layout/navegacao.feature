# language: pt
Funcionalidade: Layout e navegação
  Como usuário autenticado
  Quero navegar pelo menu lateral
  Para acessar as funcionalidades do sistema

  Contexto:
    Dado que estou autenticado como "Maria Silva"

  Cenário: Itens do menu lateral
    Quando acesso a página "/dashboard"
    Então o menu lateral deve conter os itens:
      | Dashboard     |
      | Categorias    |
      | Contas        |
      | Transações    |
      | Orçamento     |
      | Planejamento  |
      | Relatórios    |
      | Importação    |

  Esquema do Cenário: Navegar pelo menu lateral
    Quando acesso a página "/dashboard"
    E clico no item "<item>" do menu lateral
    Então devo estar na página "<pagina>"
    E o item "<item>" do menu lateral deve estar ativo
    E o topo deve indicar a página "<item>"

    Exemplos:
      | item         | pagina               |
      | Categorias   | /categories          |
      | Contas       | /accounts            |
      | Transações   | /transactions        |
      | Orçamento    | /budgets             |
      | Planejamento | /plannings           |
      | Relatórios   | /transaction-reports |
      | Importação   | /import-transactions |
      | Dashboard    | /dashboard           |

  Cenário: Nome do usuário no menu lateral e no menu do usuário
    Quando acesso a página "/dashboard"
    Então devo ver "Maria Silva" no painel do usuário
    Quando abro o menu do usuário
    Então o menu do usuário deve exibir "Maria Silva"

  Cenário: Fechar o menu do usuário clicando fora
    Quando acesso a página "/dashboard"
    E abro o menu do usuário
    E clico fora do menu do usuário
    Então o menu do usuário deve estar fechado

  Cenário: Recolher e expandir o menu lateral
    Quando acesso a página "/dashboard"
    E clico em "Alternar menu lateral"
    Então o menu lateral deve estar recolhido
    E a preferência de menu recolhido deve ser "true"
    Quando clico em "Alternar menu lateral"
    Então o menu lateral deve estar expandido
    E a preferência de menu recolhido deve ser "false"

  Cenário: Preferência de menu recolhido é mantida
    Dado que a preferência de menu recolhido está salva
    Quando acesso a página "/dashboard"
    Então o menu lateral deve estar recolhido

  Cenário: Menu lateral em telas pequenas
    Dado que estou usando um celular
    Quando acesso a página "/dashboard"
    Então o menu lateral deve estar escondido
    Quando clico em "Alternar menu lateral"
    Então o menu lateral deve estar aberto sobre o conteúdo
    Quando toco fora do menu lateral
    Então o menu lateral deve estar escondido

  Cenário: Menu lateral fecha após navegar em telas pequenas
    Dado que estou usando um celular
    Quando acesso a página "/dashboard"
    E clico em "Alternar menu lateral"
    E clico no item "Contas" do menu lateral
    Então devo estar na página "/accounts"
    E o menu lateral deve estar escondido

  Cenário: Versão da aplicação no rodapé
    Quando acesso a página "/dashboard"
    Então o rodapé deve exibir a versão da aplicação

  Cenário: Sair do sistema
    Quando acesso a página "/dashboard"
    E clico em "Sair"
    Então o logout deve ser enviado
    E devo estar na página "/login"
    E a sessão do usuário não deve existir
