param(
  [int]$Index = 0,
  [int]$Width = 1920,
  [int]$Height = 1080,
  [int]$Dpi = 280,
  [string]$LdPlayerDir = 'C:\LDPlayer\LDPlayer9'
)

$ErrorActionPreference = 'Stop'
$ldconsole = Join-Path $LdPlayerDir 'ldconsole.exe'
Write-Host "Restaurando o LDPlayer para $Width x $Height, $Dpi dpi..."
& $ldconsole quit --index $Index | Out-Null
Start-Sleep -Seconds 3
& $ldconsole modify --index $Index --resolution "$Width,$Height,$Dpi" | Out-Null
& $ldconsole launch --index $Index | Out-Null
Write-Host 'LDPlayer restaurado.' -ForegroundColor Green
