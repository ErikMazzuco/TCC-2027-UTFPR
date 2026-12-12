@echo off
rem Chamado pelo Flutter no lugar do Chrome (veja rodar.bat).
rem O Chrome usa a primeira pasta de perfil que recebe, entao a nossa vem antes
rem da temporaria que o Flutter manda em %*.
setlocal
set "CHROME=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if not exist "%CHROME%" set "CHROME=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
if not exist "%CHROME%" set "CHROME=%LocalAppData%\Google\Chrome\Application\chrome.exe"
"%CHROME%" "--user-data-dir=%PERFIL_CHROME%" %*
