@echo off
setlocal
cd /d "%~dp0.."
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0homologar_dados_ldplayer.ps1" %*
if errorlevel 1 (
  echo.
  echo Homologacao reprovada. Consulte a mensagem e as evidencias acima.
  pause
  exit /b 1
)
echo.
echo Homologacao com dados controlados aprovada.
pause
