# language: pt
Funcionalidade: Cadastro de usuário
  Como visitante
  Quero criar uma conta
  Para começar a usar o sistema

  Contexto:
    Dado que não estou autenticado

  Cenário: Solicitar cadastro informando o e-mail
    Quando acesso a página "/registration"
    E informo o e-mail de cadastro "novo@exemplo.com"
    E clico no botão "Enviar"
    Então a solicitação de cadastro deve ser enviada para "novo@exemplo.com"
    E devo ver a notificação "Email enviado com sucesso!"
    E o campo de e-mail de cadastro deve estar vazio

  Cenário: Solicitar cadastro sem informar o e-mail
    Quando acesso a página "/registration"
    E clico no botão "Enviar"
    Então devo ver o texto "Campo Obrigatório"
    E nenhuma solicitação de cadastro deve ser enviada

  Cenário: E-mail já cadastrado
    Dado que a API responde "POST /api/auth/register" com status 422 e corpo:
      """
      { "message": "E-mail já cadastrado." }
      """
    Quando acesso a página "/registration"
    E informo o e-mail de cadastro "maria@exemplo.com"
    E clico no botão "Enviar"
    Então devo ver o texto "E-mail já cadastrado."

  Cenário: Voltar para o login
    Quando acesso a página "/registration"
    E clico no link "Voltar para o Login"
    Então devo estar na página "/login"

  Cenário: Concluir o cadastro pelo link recebido
    Quando acesso a página "/register/token-abc"
    E preencho o cadastro com nome "Maria Silva" e senha "segredo123"
    E clico no botão "Registar"
    Então o cadastro deve ser enviado com nome "Maria Silva", senha "segredo123" e token "token-abc"
    E devo ver a notificação "Usuário registrado com sucesso!"
    E devo estar na página "/login"

  Cenário: Concluir o cadastro sem preencher os campos
    Quando acesso a página "/register/token-abc"
    E clico no botão "Registar"
    Então o formulário de cadastro deve indicar campos obrigatórios
    E o cadastro não deve ser enviado

  Cenário: Cadastro recusado pela API
    Dado que a API responde "POST /api/auth/signup" com status 422 e corpo:
      """
      { "message": "Token de cadastro expirado." }
      """
    Quando acesso a página "/register/token-abc"
    E preencho o cadastro com nome "Maria Silva" e senha "segredo123"
    E clico no botão "Registar"
    Então devo ver o texto "Token de cadastro expirado."
    E devo estar na página "/register/token-abc"

  Cenário: Falha inesperada no cadastro
    Dado que a API responde "POST /api/auth/signup" com status 400
    Quando acesso a página "/register/token-abc"
    E preencho o cadastro com nome "Maria Silva" e senha "segredo123"
    E clico no botão "Registar"
    Então devo ver a notificação "Falha no registro do usuário!"

  Cenário: Confirmar a inscrição estando autenticado
    Dado que estou autenticado como "Maria Silva"
    Quando acesso a página "/verify/token-abc"
    Então devo ver o texto "Parabéns! Sua inscrição foi confirmada com sucesso."

  Cenário: Falha na confirmação da inscrição
    Dado que estou autenticado como "Maria Silva"
    E que a API responde "GET /api/auth/verify/token-abc" com status 422
    Quando acesso a página "/verify/token-abc"
    Então devo ver o texto "Falha na verificação da inscrição!"

  # A rota "auth-verify" não está em PUBLIC_ROUTES_NAMES (router/index.js):
  # quem clica no link do e-mail sem estar logado é levado ao login.
  @bug
  Cenário: Confirmar a inscrição pelo link do e-mail sem estar logado
    Quando acesso a página "/verify/token-abc"
    Então devo ver o texto "Parabéns! Sua inscrição foi confirmada com sucesso."
