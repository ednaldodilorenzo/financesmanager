# language: pt
Funcionalidade: Login
  Como usuário cadastrado
  Quero entrar na minha conta
  Para acompanhar minhas finanças

  Contexto:
    Dado que não estou autenticado

  Cenário: Login com credenciais válidas
    Quando acesso a página "/login"
    E informo o e-mail "maria@exemplo.com" e a senha "segredo123"
    E clico no botão "Entrar"
    Então o login deve ser enviado com o e-mail "maria@exemplo.com" e a senha "segredo123"
    E devo estar na página "/dashboard"
    E a sessão do usuário deve estar ativa

  # auth.service.js lê "id_usuario"/"nome_usuario", mas a API (LoginDto.Response)
  # devolve "id"/"name": o nome nunca aparece no menu após o login.
  @bug
  Cenário: Nome do usuário exibido após o login
    Quando acesso a página "/login"
    E informo o e-mail "maria@exemplo.com" e a senha "segredo123"
    E clico no botão "Entrar"
    Então devo ver "Maria Silva" no painel do usuário

  Cenário: Credenciais inválidas
    Dado que a API responde "POST /api/auth/login" com status 401 e corpo:
      """
      { "code": "INVALID_CREDENTIALS" }
      """
    Quando acesso a página "/login"
    E informo o e-mail "maria@exemplo.com" e a senha "senhaerrada"
    E clico no botão "Entrar"
    Então devo ver o alerta de login inválido
    E devo estar na página "/login"
    E a sessão do usuário não deve existir

  Cenário: Fechar o alerta de credenciais inválidas
    Dado que a API responde "POST /api/auth/login" com status 401 e corpo:
      """
      { "code": "INVALID_CREDENTIALS" }
      """
    Quando acesso a página "/login"
    E informo o e-mail "maria@exemplo.com" e a senha "senhaerrada"
    E clico no botão "Entrar"
    E fecho o alerta de login inválido
    Então não devo ver o alerta de login inválido

  Cenário: Alerta de login inválido some ao editar os campos
    Dado que a API responde "POST /api/auth/login" com status 401 e corpo:
      """
      { "code": "INVALID_CREDENTIALS" }
      """
    Quando acesso a página "/login"
    E informo o e-mail "maria@exemplo.com" e a senha "senhaerrada"
    E clico no botão "Entrar"
    E informo a senha "outrasenha"
    Então não devo ver o alerta de login inválido

  Cenário: Campos obrigatórios
    Quando acesso a página "/login"
    E clico no botão "Entrar"
    Então devo ver o texto "Informe um e-mail válido."
    E devo ver o texto "A senha deve possuir pelo menos 3 caracteres."
    E o login não deve ser enviado

  Esquema do Cenário: Validação dos dados de acesso
    Quando acesso a página "/login"
    E informo o e-mail "<email>" e a senha "<senha>"
    E clico no botão "Entrar"
    Então devo ver o texto "<mensagem>"
    E o login não deve ser enviado

    Exemplos:
      | email             | senha    | mensagem                                      |
      | maria-exemplo.com | segredo  | Informe um e-mail válido.                     |
      | maria@exemplo     | segredo  | Informe um e-mail válido.                     |
      | maria@exemplo.com | 12       | A senha deve possuir pelo menos 3 caracteres. |

  Cenário: Lembrar o e-mail neste dispositivo
    Quando acesso a página "/login"
    E informo o e-mail "maria@exemplo.com" e a senha "segredo123"
    E marco a opção para lembrar meu e-mail
    E clico no botão "Entrar"
    E devo estar na página "/dashboard"
    E acesso a página "/login"
    Então o campo de e-mail deve conter "maria@exemplo.com"
    E a opção para lembrar meu e-mail deve estar marcada

  Cenário: Deixar de lembrar o e-mail
    Dado que o e-mail "antigo@exemplo.com" está lembrado neste dispositivo
    Quando acesso a página "/login"
    Então o campo de e-mail deve conter "antigo@exemplo.com"
    Quando desmarco a opção para lembrar meu e-mail
    E informo a senha "segredo123"
    E clico no botão "Entrar"
    Então devo estar na página "/dashboard"
    E nenhum e-mail deve estar lembrado neste dispositivo

  Cenário: Mostrar e ocultar a senha
    Quando acesso a página "/login"
    E informo a senha "segredo123"
    Então a senha deve estar oculta
    Quando clico em "Mostrar senha"
    Então a senha deve estar visível
    Quando clico em "Ocultar senha"
    Então a senha deve estar oculta

  Cenário: Acessar a recuperação de senha
    Quando acesso a página "/login"
    E clico no link "Esqueceu a senha?"
    Então devo estar na página "/recover"
    E devo ver o texto "Esqueceu a Senha?"

  Cenário: Acessar o cadastro
    Quando acesso a página "/login"
    E clico no link "Cadastre-se agora"
    Então devo estar na página "/registration"
