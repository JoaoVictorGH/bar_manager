@echo off
setlocal
cd /d "%~dp0.."
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0restaurar_ldplayer_normal.ps1" %*
if errorlevel 1 (
  echo Falha ao restaurar o LDPlayer.
  pause
  exit /b 1
)
pause
