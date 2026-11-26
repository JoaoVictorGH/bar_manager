param(
  [int]$Index = 0,
  [string]$LdPlayerDir = 'C:\LDPlayer\LDPlayer9',
  [switch]$NaoPopular
)

$ErrorActionPreference = 'Stop'
$projectDir = Split-Path $PSScriptRoot -Parent
Set-Location $projectDir
$ldconsole = Join-Path $LdPlayerDir 'ldconsole.exe'
$adb = Join-Path $LdPlayerDir 'adb.exe'

function Get-Profile {
  $line = (& $ldconsole list2 | Where-Object { $_ -match "^$Index," } | Select-Object -First 1)
  if (-not $line) { throw "Instância $Index do LDPlayer não encontrada." }
  $parts = $line -split ','
  return [PSCustomObject]@{
    Width = [int]$parts[7]
    Height = [int]$parts[8]
    Dpi = [int]$parts[9]
  }
}

function Set-Profile([int]$Width, [int]$Height, [int]$Dpi) {
  & $ldconsole quit --index $Index | Out-Null
  Start-Sleep -Seconds 3
  & $ldconsole modify --index $Index --resolution "$Width,$Height,$Dpi" | Out-Null
  & $ldconsole launch --index $Index | Out-Null
}

function Wait-Android {
  for ($attempt = 0; $attempt -lt 60; $attempt++) {
    $device = & $adb devices | Where-Object { $_ -match '\sdevice\s*$' } | Select-Object -First 1
    if ($device) {
      $bootCompleted = (& $adb -s emulator-5554 shell getprop sys.boot_completed 2>$null) -join ''
      if ($bootCompleted.Trim() -eq '1') {
        Start-Sleep -Seconds 12
        return
      }
    }
    Start-Sleep -Seconds 2
  }
  throw 'O Android do LDPlayer não ficou disponível.'
}

$original = Get-Profile
Write-Host "Perfil salvo: $($original.Width)x$($original.Height), $($original.Dpi) dpi."

try {
  Write-Host 'Ativando temporariamente o perfil Redmi 10...'
  Set-Profile -Width 1080 -Height 2400 -Dpi 400
  Wait-Android
  & $adb -s emulator-5554 shell setprop persist.sys.timezone America/Sao_Paulo

  if (-not $NaoPopular) {
    & (Join-Path $PSScriptRoot 'popular_ldplayer.ps1') -NaoRecompilar
    if ($LASTEXITCODE -ne 0) { throw 'Falha ao instalar/popular o aplicativo.' }
  }

  Write-Host ''
  Write-Host 'O Gestor Cezinha está aberto no perfil Redmi 10.' -ForegroundColor Green
  Read-Host 'Quando terminar os testes, pressione ENTER para restaurar o LDPlayer'
} finally {
  Write-Host "Restaurando $($original.Width)x$($original.Height), $($original.Dpi) dpi..."
  Set-Profile -Width $original.Width -Height $original.Height -Dpi $original.Dpi
  Write-Host 'Perfil anterior restaurado.' -ForegroundColor Green
}
