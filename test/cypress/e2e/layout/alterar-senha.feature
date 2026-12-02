# language: pt
Funcionalidade: Alterar senha
  Como usuário autenticado
  Quero alterar minha senha
  Para manter minha conta segura

  Contexto:
    Dado que estou autenticado como "Maria Silva"
    E acesso a página "/dashboard"
    E abro o menu do usuário
    E clico no botão "Alterar senha"

  Cenário: Abrir o formulário de alteração de senha
    Então o modal "Alterar Senha" deve estar aberto

  # change-password.vue usa sameAs("newPassword"): no Vuelidate 2 isso compara a
  # confirmação com o texto literal "newPassword" (e não com o campo), então a
  # validação sempre falha e a alteração nunca é enviada.
  @bug
  Cenário: Alterar a senha com sucesso
    Quando preencho a senha atual "antiga123", a nova senha "nova456" e a confirmação "nova456"
    E salvo o modal
    Então a alteração de senha deve ser enviada com a senha atual "antiga123" e a nova senha "nova456"
    E devo ver a notificação "Senha alterada com sucesso!"
    E nenhum modal deve estar aberto

  Cenário: Campos obrigatórios
    Quando salvo o modal
    Então o formulário de alteração de senha deve indicar campos obrigatórios
    E a alteração de senha não deve ser enviada

  Cenário: Confirmação diferente da nova senha
    Quando preencho a senha atual "antiga123", a nova senha "nova456" e a confirmação "outra789"
    E salvo o modal
    Então a alteração de senha não deve ser enviada
    E o modal "Alterar Senha" deve estar aberto

  # change-password.vue usa sameAs("newPassword"): no Vuelidate 2 isso compara a
  # confirmação com o texto literal "newPassword" (e não com o campo), então a
  # validação sempre falha e a alteração nunca é enviada.
  @bug
  Cenário: Senha atual incorreta
    Dado que a API responde "POST /api/auth/changePassword" com status 422 e corpo:
      """
      { "errors": "Senha atual inválida." }
      """
    Quando preencho a senha atual "errada", a nova senha "nova456" e a confirmação "nova456"
    E salvo o modal
    Então devo ver o texto "Senha atual inválida."
    E o modal "Alterar Senha" deve estar aberto

  Cenário: Cancelar a alteração de senha
    Quando preencho a senha atual "antiga123", a nova senha "nova456" e a confirmação "nova456"
    E fecho o modal
    Então nenhum modal deve estar aberto
    E a alteração de senha não deve ser enviada
