@echo off
setlocal
cd /d "%~dp0.."
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0testar_apk_redmi_temporario.ps1" %*
if errorlevel 1 (
  echo.
  echo O teste temporario falhou. Leia a mensagem acima.
  pause
  exit /b 1
)
pause

