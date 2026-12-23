# Configurar o envio de e-mails (#47)

O app usa **códigos digitados na tela**, e não links: o link abriria no navegador, fora do app instalado.

A senha de app do Gmail fica só no painel do Supabase. Não a coloque no projeto, no `.env` nem em issues.

1. **Gmail do app:** crie uma conta só para o FitTrilha, ative a verificação em duas etapas e gere uma [senha de app](https://myaccount.google.com/apppasswords).
2. **Authentication > Emails > SMTP Settings:** ligue o Custom SMTP.
   - Sender email e Username: o Gmail do app
   - Sender name: `FitTrilha`
   - Host: `smtp.gmail.com`
   - Port: `465`
   - Password: a senha de app, sem espaços
3. **Authentication > Emails > Templates:** troque o assunto e o corpo destes dois modelos.

   | Modelo | Assunto | Corpo |
   | --- | --- | --- |
   | Confirm signup | `Seu código do FitTrilha` | [confirmar_cadastro.html](modelos_email/confirmar_cadastro.html) |
   | Reset password | `Código para criar uma senha nova` | [nova_senha.html](modelos_email/nova_senha.html) |

4. **SQL Editor:** rode [20261223120000_painel_so_confirmados.sql](migrations/20261223120000_painel_so_confirmados.sql), para o painel do administrador mostrar só contas confirmadas.
5. **Teste a senha primeiro:** no app publicado, use "Esqueci minha senha" e veja se o código chega. Se não chegar, reveja o passo 2.
6. **Authentication > Sign In / Providers > Email:** ligue **Confirm email**. A partir daí, criar conta exige o código, que tem de 6 a 10 números.

## Cuidados

- **APK antigo:** a v0.6.0 e as anteriores não têm a tela do código. Quem usa o APK consegue entrar, mas só cria conta nova depois de atualizar.
- **Turma inteira de uma vez:** com SMTP próprio, o Supabase começa limitado a 30 e-mails por hora. Antes de usar com uma turma, aumente o limite em **Authentication > Rate Limits**.

Quem criou a conta com a confirmação desligada já conta como confirmado e continua entrando normalmente.
