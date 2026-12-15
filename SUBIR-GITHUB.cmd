@echo off
setlocal
cd /d "%~dp0"
set "BASHBIN=%ProgramFiles%\Git\bin\bash.exe"
if not exist "%BASHBIN%" set "BASHBIN=%LocalAppData%\Programs\Git\bin\bash.exe"
if not exist "%BASHBIN%" (
 echo Instala Git para Windows o abre Git Bash en esta carpeta y ejecuta bash publicar.sh
 pause
 exit /b 1
)
"%BASHBIN%" publicar.sh
set "RESULT=%ERRORLEVEL%"
pause
exit /b %RESULT%
