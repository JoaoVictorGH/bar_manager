param(
  [switch]$Visual,
  [switch]$Completo
)

$ErrorActionPreference = 'Stop'
$projectDir = Split-Path $PSScriptRoot -Parent
Set-Location $projectDir

if ($Completo) {
  Write-Host '1/2 - Executando análise estática...'
  dart analyze
  Write-Host '2/2 - Executando toda a homologação automatizada...'
  flutter test --reporter compact
} elseif ($Visual) {
  Write-Host 'Executando robô operacional e validações visuais...'
  flutter test test/robot/homologacao_operacional_robot_test.dart test/widget/migrated_pages_test.dart test/widget/responsive_phone_test.dart --reporter expanded
} else {
  Write-Host 'Executando robô operacional rápido...'
  flutter test test/robot/homologacao_operacional_robot_test.dart --reporter expanded
}

Write-Host 'Homologação automatizada concluída.'
