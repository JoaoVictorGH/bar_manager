param(
  [string]$LdPlayerDir = 'C:\LDPlayer\LDPlayer9',
  [string]$Serial = 'emulator-5554',
  [switch]$NaoRecompilar
)

$ErrorActionPreference = 'Stop'
$projectDir = Split-Path $PSScriptRoot -Parent
Set-Location $projectDir
$adb = Join-Path $LdPlayerDir 'adb.exe'
$package = 'com.gestorcezinha.gestor_cezinha'
$apk = 'build\app\outputs\flutter-apk\app-debug.apk'
$database = 'build\homologacao_dados\gestor_cezinha_v1.db'

if (-not (Test-Path -LiteralPath $adb)) {
  throw "ADB do LDPlayer não encontrado em $adb."
}

Write-Host '1/4 - Gerando 42 dias de dados operacionais...'
flutter test test\robot\gerar_banco_homologacao_test.dart --reporter compact
if ($LASTEXITCODE -ne 0) { throw 'Falha ao gerar o banco de homologação.' }

if (-not $NaoRecompilar -or -not (Test-Path -LiteralPath $apk)) {
  Write-Host '2/4 - Gerando APK debug exclusiva para homologação...'
  flutter build apk --debug
  if ($LASTEXITCODE -ne 0) { throw 'Falha ao gerar a APK debug.' }
} else {
  Write-Host '2/4 - Reutilizando a APK debug existente...'
}

Write-Host '3/4 - Instalando e carregando o banco descartável...'
& $adb -s $Serial shell setprop persist.sys.timezone America/Sao_Paulo
& $adb -s $Serial install -r -d $apk | Out-Host
if ($LASTEXITCODE -ne 0) { throw 'Falha ao instalar a APK debug.' }
& $adb -s $Serial shell monkey -p $package -c android.intent.category.LAUNCHER 1 | Out-Null
Start-Sleep -Seconds 5
& $adb -s $Serial shell am force-stop $package
& $adb -s $Serial push $database /data/local/tmp/gestor_cezinha_v1.db | Out-Null
& $adb -s $Serial shell run-as $package cp /data/local/tmp/gestor_cezinha_v1.db "/data/user/0/$package/app_flutter/gestor_cezinha_v1.db"
& $adb -s $Serial shell run-as $package rm -f "/data/user/0/$package/app_flutter/gestor_cezinha_v1.db-wal" "/data/user/0/$package/app_flutter/gestor_cezinha_v1.db-shm"

Write-Host '4/4 - Abrindo o Gestor Cezinha populado...'
& $adb -s $Serial shell monkey -p $package -c android.intent.category.LAUNCHER 1 | Out-Null
Write-Host 'Pronto: 42 dias, mais de 400 pedidos históricos e o dia operacional atual aberto no LDPlayer.'
