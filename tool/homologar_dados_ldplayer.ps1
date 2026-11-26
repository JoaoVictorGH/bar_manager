param(
  [string]$LdPlayerDir = 'C:\LDPlayer\LDPlayer9',
  [int]$Index = 0,
  [switch]$NaoRecompilar
)

$ErrorActionPreference = 'Stop'
$projectDir = Split-Path $PSScriptRoot -Parent
Set-Location $projectDir

Write-Host 'Etapa 1/2 - Preparando banco descartável e APK debug...'
& (Join-Path $PSScriptRoot 'popular_ldplayer.ps1') `
  -LdPlayerDir $LdPlayerDir `
  -NaoRecompilar:$NaoRecompilar
if ($LASTEXITCODE -ne 0) {
  throw 'Falha ao preparar os dados controlados no LDPlayer.'
}

Write-Host 'Etapa 2/2 - Validando telas e relações de negócio...'
& (Join-Path $PSScriptRoot 'homologar_ldplayer.ps1') `
  -LdPlayerDir $LdPlayerDir `
  -Index $Index `
  -ApkPath 'build\app\outputs\flutter-apk\app-debug.apk' `
  -ManterDados `
  -NaoInstalar `
  -ValidarDadosPopulados `
  -ExecutarVendaPixPopulada `
  -ExecutarCancelamentoPopulado
if ($LASTEXITCODE -ne 0) {
  throw 'A homologação dos dados controlados foi reprovada.'
}

Write-Host 'Homologação com dados controlados concluída e aprovada.'
