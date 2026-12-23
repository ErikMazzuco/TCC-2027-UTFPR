# Configurar a entrada com o Google (#61)

O botão "Continuar com o Google" só aparece no app quando esta configuração está ligada no Supabase. Ela vale na hora para o site e para o app instalado, sem publicar de novo.

O Google fornece duas chaves: o **Client ID**, que é público, e o **Client Secret**, que é uma senha. O segredo fica só no painel do Supabase. Não o coloque no projeto, no `.env` nem em issues.

1. **Supabase, Authentication > Sign In / Providers > Google:** copie a **Callback URL (for OAuth)**. É para lá que o Google devolve a pessoa.
2. **[Google Auth Platform, Branding](https://console.cloud.google.com/auth/branding):** crie o projeto e preencha o nome do app (`FitTrilha`) e os e-mails de contato.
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

## Cuidados

- **Endereço na página do Google:** no plano gratuito, ela mostra o endereço do projeto no Supabase, e não "FitTrilha". Avise os alunos de que é assim mesmo.
- **Aviso de verificação ou aprovação no Google:** pode ignorar. Ela só serve para mostrar o nome e o logo do app na página do Google e [não é obrigatória para quem pede só nome, e-mail e foto](https://support.google.com/cloud/answer/13463073). O login funciona sem ela.
- **Mesmo e-mail, mesma conta:** quem já tinha conta com senha e entra com o Google continua na mesma conta, e a senha segue valendo.
- **APK antigo:** a v0.7.0 e as anteriores não têm o botão.
- **Voltou para `localhost:3000` ou para o site em vez do app:** falta um endereço na tabela do passo 5.
- **"Acesso bloqueado" na página do Google:** falta o passo 6.
- **`redirect_uri_mismatch` na página do Google:** a Callback URL do passo 3 está diferente da do passo 1.
