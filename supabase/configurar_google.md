# Configurar a entrada com o Google (#61)

O botão "Continuar com o Google" só aparece no app quando esta configuração está ligada no Supabase. Ela vale na hora para o site e para o app instalado, sem publicar de novo.

O Google fornece duas chaves: o **Client ID**, que é público, e o **Client Secret**, que é uma senha. O segredo fica só no painel do Supabase. Não o coloque no projeto, no `.env` nem em issues.

1. **Supabase, Authentication > Sign In / Providers > Google:** copie a **Callback URL (for OAuth)**. É para lá que o Google devolve a pessoa.
2. **[Google Auth Platform, Branding](https://console.cloud.google.com/auth/branding):** crie o projeto e preencha o nome do app (`FitTrilha`) e os e-mails de contato. Em **App domain**, use as páginas públicas do site, que cada publicação gera a partir do app (#62):

   | Campo | Valor |
   | --- | --- |
   | Application home page | `https://erikmazzuco.github.io/TCC-2027-UTFPR/sobre.html` |
   | Application privacy policy link | `https://erikmazzuco.github.io/TCC-2027-UTFPR/privacidade.html` |
   | Authorized domains | `erikmazzuco.github.io` |

3. **[Google Auth Platform, Clients](https://console.cloud.google.com/auth/clients) > Create client:**
   - Application type: **Web application**. Este tipo serve também para o iPhone e para o APK, porque quem conversa com o Google é o Supabase.
   - Authorized redirect URIs: a Callback URL do passo 1.
   - Guarde o Client ID e o Client Secret. O segredo só aparece inteiro uma vez; se perder, use **Add secret** na página do cliente.
4. **Supabase, de volta ao Google em Sign In / Providers:** cole o Client ID e o Client Secret, ligue **Enable Sign in with Google** e salve.
5. **Supabase, Authentication > URL Configuration:** diga para onde a pessoa pode voltar depois do Google.

   | Campo | Valor | Para quê |
   | --- | --- | --- |
   | Site URL | `https://erikmazzuco.github.io/TCC-2027-UTFPR/` | Site e app instalado no iPhone |
   | Redirect URLs | `http://localhost:5050/**` | App rodando no computador, pelo `rodar.bat` |
   | Redirect URLs | `br.edu.utfpr.fittrilha://entrar` | APK do Android |

6. **[Google Auth Platform, Audience](https://console.cloud.google.com/auth/audience) > Publish app:** sem isso, só entram os e-mails da lista de teste. Vale na hora: o status passa a **In production**, e qualquer conta do Google pode entrar.
7. **Teste** no site, no app instalado e no Android.

## Verificação da marca (opcional)

Ela só serve para a página do Google mostrar "FitTrilha" e o logo, em vez do endereço do Supabase. O login funciona sem ela.

1. **[Search Console](https://search.google.com/search-console) > Prefixo do URL:** informe `https://erikmazzuco.github.io/TCC-2027-UTFPR/`, escolha **Tag HTML** e clique em **Verificar**. O código já está em `web/index.html`. Não o apague, porque o Google volta a conferir.
2. **Branding:** confira os endereços do passo 2 acima e salve.
3. **No dia seguinte, em Branding:** peça a verificação de novo.

**O Google pode recusar mesmo com tudo certo.** Ele [pede a prova de posse de todos os domínios da configuração](https://developers.google.com/identity/protocols/oauth2/production-readiness/brand-verification), e o do Supabase não é nosso. Se isso acontecer, deixe como está. A saída seria um domínio próprio, usado também no Supabase, e os dois são pagos.

## Cuidados

- **Endereço na página do Google:** no plano gratuito, ela mostra o endereço do projeto no Supabase, e não "FitTrilha". Avise os alunos de que é assim mesmo.
- **Aviso de verificação ou aprovação no Google:** não impede ninguém de entrar. A verificação [não é obrigatória para quem pede só nome, e-mail e foto](https://support.google.com/cloud/answer/13463073). O que todo app publicado precisa ter é [uma página pública com a descrição e a política de privacidade](https://developers.google.com/identity/protocols/oauth2/policies), que são as do passo 2.
- **Mesmo e-mail, mesma conta:** quem já tinha conta com senha e entra com o Google continua na mesma conta, e a senha segue valendo.
- **APK antigo:** a v0.7.0 e as anteriores não têm o botão.
- **Voltou para `localhost:3000` ou para o site em vez do app:** falta um endereço na tabela do passo 5.
- **"Acesso bloqueado" na página do Google:** falta o passo 6.
- **`redirect_uri_mismatch` na página do Google:** a Callback URL do passo 3 está diferente da do passo 1.
