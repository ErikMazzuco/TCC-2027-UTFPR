@echo off
rem Roda o app no Chrome sem perder as contas criadas nos testes.
rem
rem O "flutter run -d chrome" sozinho usa um perfil temporario, que some se o
rem terminal for fechado. Aqui o Chrome usa sempre a pasta .perfil-chrome.
setlocal
cd /d "%~dp0"
set "PERFIL_CHROME=%~dp0.perfil-chrome"

rem O Chrome mantem este arquivo enquanto esta aberto com a nossa pasta.
if exist "%PERFIL_CHROME%\lockfile" (
  echo O Chrome do app ainda esta aberto. Feche aquela janela e rode de novo.
  pause
  exit /b 1
)

rem Endereco e chave do Supabase ficam no .env, fora do Git (veja .env.exemplo).
rem Sem ele, o app roda so com o banco do aparelho.
set "CONFIG_NUVEM="
if exist "%~dp0.env" set "CONFIG_NUVEM=--dart-define-from-file=.env"

set "CHROME_EXECUTABLE=%~dp0ferramentas\chrome_permanente.cmd"
flutter run -d chrome %CONFIG_NUVEM% %*
