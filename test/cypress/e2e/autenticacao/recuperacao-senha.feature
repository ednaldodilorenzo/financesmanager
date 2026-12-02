# language: pt
Funcionalidade: Recuperação de senha
  Como usuário que esqueceu a senha
  Quero redefini-la pelo e-mail
  Para voltar a acessar minha conta

  Contexto:
    Dado que não estou autenticado

  Cenário: Solicitar a recuperação de senha
    Quando acesso a página "/recover"
    E informo o e-mail de cadastro "maria@exemplo.com"
    E clico no botão "Enviar"
    Então a recuperação de senha deve ser solicitada para "maria@exemplo.com"
    E devo ver a notificação "Email enviado com sucesso!"

  Cenário: Solicitar a recuperação sem informar o e-mail
    Quando acesso a página "/recover"
    E clico no botão "Enviar"
    Então devo ver o texto "Campo Obrigatório"
    E a recuperação de senha não deve ser solicitada

  Cenário: E-mail não encontrado
    Dado que a API responde "POST /api/auth/recoverPassword" com status 404 e corpo:
      """
      { "errors": ["Usuário não encontrado."] }
      """
    Quando acesso a página "/recover"
    E informo o e-mail de cadastro "naoexiste@exemplo.com"
    E clico no botão "Enviar"
    Então devo ver o texto "Usuário não encontrado."

  Cenário: Redefinir a senha pelo link recebido
    Quando acesso a página "/redefine/token-xyz"
    E informo a nova senha "novaSenha1" e a confirmação "novaSenha1"
    E clico no botão "Submeter"
    Então a redefinição de senha deve ser enviada com a senha "novaSenha1" e token "token-xyz"
    E devo ver a notificação "Senha recuperada com sucesso!"
    E devo estar na página "/login"

  Cenário: Redefinir a senha sem preencher os campos
    Quando acesso a página "/redefine/token-xyz"
    E clico no botão "Submeter"
    Então o formulário de cadastro deve indicar campos obrigatórios
    E a redefinição de senha não deve ser enviada

  Cenário: Redefinição recusada pela API
    Dado que a API responde "POST /api/auth/redefinePassword" com status 422 e corpo:
      """
      { "message": "Link de recuperação expirado." }
      """
    Quando acesso a página "/redefine/token-xyz"
    E informo a nova senha "novaSenha1" e a confirmação "novaSenha1"
    E clico no botão "Submeter"
    Então devo ver o texto "Link de recuperação expirado."
