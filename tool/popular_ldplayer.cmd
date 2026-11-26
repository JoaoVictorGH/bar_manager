@echo off
setlocal
cd /d "%~dp0.."
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0popular_ldplayer.ps1" %*
if errorlevel 1 (
  echo.
  echo Falha ao popular o LDPlayer. Consulte a mensagem acima.
  pause
  exit /b 1
)
echo.
echo LDPlayer populado com sucesso.
pause
