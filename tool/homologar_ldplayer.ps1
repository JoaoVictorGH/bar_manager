param(
  [int]$Index = 0,
  [string]$LdPlayerDir = 'C:\LDPlayer\LDPlayer9',
  [string]$ApkPath = 'build\app\outputs\flutter-apk\app-release.apk',
  [switch]$ManterDados,
  [switch]$NaoInstalar,
  [switch]$ValidarDadosPopulados,
  [switch]$ExecutarVendaPixPopulada,
  [switch]$ExecutarCancelamentoPopulado
)

$ErrorActionPreference = 'Stop'
$projectDir = Split-Path $PSScriptRoot -Parent
Set-Location $projectDir

$ldconsole = Join-Path $LdPlayerDir 'ldconsole.exe'
$adb = Join-Path $LdPlayerDir 'adb.exe'
$config = Join-Path $LdPlayerDir "vms\config\leidian$Index.config"
$packageName = 'com.gestorcezinha.gestor_cezinha'
$remoteXml = '/sdcard/gestor_cezinha_ui.xml'
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$evidenceDir = Join-Path $projectDir "build\homologacao_ldplayer\$stamp"

if (-not (Test-Path -LiteralPath $ldconsole)) {
  throw "LDPlayer não encontrado em $LdPlayerDir."
}
if (-not (Test-Path -LiteralPath $adb)) {
  throw "ADB do LDPlayer não encontrado em $adb."
}
if (-not (Test-Path -LiteralPath $ApkPath)) {
  throw "APK não encontrada em $ApkPath. Execute flutter build apk --release."
}
if (Test-Path -LiteralPath $config) {
  $configText = Get-Content -Raw -LiteralPath $config
  if ($configText -match '"basicSettings\.adbDebug"\s*:\s*0') {
    throw @'
O ADB local do LDPlayer está desativado.
Abra Configurações do LDPlayer > Outros > Depuração ADB,
escolha "Abrir conexão local", salve e reinicie o emulador.
Depois execute novamente .\tool\homologar_ldplayer.cmd.
'@
  }
}

New-Item -ItemType Directory -Path $evidenceDir -Force | Out-Null
$transcriptPath = Join-Path $evidenceDir 'execucao.log'
Start-Transcript -LiteralPath $transcriptPath -Force | Out-Null

function Invoke-LdConsole {
  param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Arguments)
  $output = & $ldconsole @Arguments 2>&1
  if ($LASTEXITCODE -ne 0) {
    throw "LDPlayer falhou: $($Arguments -join ' ')`n$output"
  }
  return $output
}

function Invoke-LdAdb {
  param([Parameter(Mandatory = $true)][string]$Command)
  if ([string]::IsNullOrWhiteSpace($script:androidSerial)) {
    $deviceLines = & $adb devices 2>&1
    $device = $deviceLines | Where-Object { $_ -match "\sdevice\s*$" } |
      Select-Object -First 1
    if ($null -eq $device) {
      throw "Nenhum dispositivo ADB online. Saída:`n$deviceLines"
    }
    $script:androidSerial = ($device -split '\s+')[0]
  }
  $shellCommand = $Command -replace '^shell\s+', ''
  $previousErrorAction = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    $output = & $adb -s $script:androidSerial shell $shellCommand 2>&1
    $exitCode = $LASTEXITCODE
  } finally {
    $ErrorActionPreference = $previousErrorAction
  }
  if ($exitCode -ne 0) {
    throw "ADB falhou em '$Command':`n$output"
  }
  return $output
}

function Pull-AndroidFile {
  param(
    [Parameter(Mandatory = $true)][string]$Remote,
    [Parameter(Mandatory = $true)][string]$Local
  )
  $output = & $adb -s $script:androidSerial pull $Remote $Local 2>&1
  if ($LASTEXITCODE -ne 0) {
    throw "ADB pull falhou ($Remote):`n$output"
  }
}

function Wait-Android {
  $deadline = (Get-Date).AddMinutes(2)
  do {
    try {
      $state = (Invoke-LdAdb -Command 'shell getprop sys.boot_completed') -join ''
      if ($state.Trim() -eq '1') { return }
    } catch {}
    Start-Sleep -Seconds 3
  } while ((Get-Date) -lt $deadline)
  throw 'O Android não ficou disponível pelo ADB em dois minutos.'
}

function Wait-AppForeground {
  $deadline = (Get-Date).AddSeconds(40)
  do {
    $windows = (Invoke-LdAdb -Command 'shell dumpsys window windows') -join "`n"
    if ($windows -match [regex]::Escape($packageName)) { return }
    Start-Sleep -Seconds 2
  } while ((Get-Date) -lt $deadline)
  throw "O pacote $packageName não permaneceu em primeiro plano após a abertura."
}

function Export-Ui {
  param([Parameter(Mandatory = $true)][string]$Name)
  $dumpSucceeded = $false
  $dumpOutput = @()
  for ($attempt = 1; $attempt -le 5; $attempt++) {
    $previousErrorAction = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
      $dumpOutput = & $adb -s $script:androidSerial shell uiautomator dump $remoteXml 2>&1
      $dumpExitCode = $LASTEXITCODE
    } finally {
      $ErrorActionPreference = $previousErrorAction
    }
    if ($dumpExitCode -eq 0 -and ($dumpOutput -join ' ') -match 'dumped to') {
      $probeXml = Join-Path $evidenceDir '_probe.xml'
      Pull-AndroidFile -Remote $remoteXml -Local $probeXml
      [xml]$probeTree = Get-Content -Raw -Encoding UTF8 -LiteralPath $probeXml
      $appNodes = $probeTree.SelectNodes('//node') | Where-Object {
        $_.package -eq $packageName
      }
      if ($appNodes.Count -gt 4) {
        $dumpSucceeded = $true
        break
      }
    }
    Invoke-LdAdb -Command "shell monkey -p $packageName -c android.intent.category.LAUNCHER 1" |
      Out-Null
    Start-Sleep -Seconds 2
  }
  if (-not $dumpSucceeded) {
    throw "Não foi possível capturar a árvore visual de '$Name': $dumpOutput"
  }
  $localXml = Join-Path $evidenceDir "$Name.xml"
  Pull-AndroidFile -Remote $remoteXml -Local $localXml
  if (-not (Test-Path -LiteralPath $localXml)) {
    throw "Não foi possível obter a árvore visual de $Name."
  }
  return $localXml
}

function Assert-NoTechnicalError {
  param([Parameter(Mandatory = $true)][string]$XmlPath)
  $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $XmlPath
  $forbidden = @(
    'Ocorreu um erro inesperado',
    'Erro ao buscar métricas',
    'Não foi possível carregar',
    'Null check operator',
    'DatabaseException',
    'SqliteException',
    'Connection.*database',
    '>null<'
  )
  foreach ($pattern in $forbidden) {
    if ($content -match $pattern) {
      throw "Texto de erro detectado em ${XmlPath}: $pattern"
    }
  }
}

function Assert-ContainsTexts {
  param(
    [Parameter(Mandatory = $true)][string]$XmlPath,
    [Parameter(Mandatory = $true)][string[]]$Texts
  )
  $content = (Get-Content -Raw -Encoding UTF8 -LiteralPath $XmlPath) `
    -replace [char]0xA0, ' '
  foreach ($expected in $Texts) {
    if ($content -notmatch [regex]::Escape($expected)) {
      throw "Conteúdo esperado não encontrado em ${XmlPath}: '$expected'"
    }
  }
}

function Save-Screenshot {
  param([Parameter(Mandatory = $true)][string]$Name)
  $remote = "/sdcard/$Name.png"
  Invoke-LdAdb -Command "shell screencap -p $remote" | Out-Null
  Pull-AndroidFile -Remote $remote -Local (Join-Path $evidenceDir "$Name.png")
}

function Get-NodeCenter {
  param(
    [Parameter(Mandatory = $true)][string]$XmlPath,
    [Parameter(Mandatory = $true)][string]$Text
  )
  [xml]$tree = Get-Content -Raw -Encoding UTF8 -LiteralPath $XmlPath
  $matchingNodes = $tree.SelectNodes('//node') | Where-Object {
    $descriptionParts = ([string]$_.'content-desc') -split "`n"
    $_.text -eq $Text -or $descriptionParts -contains $Text
  }
  $node = $matchingNodes | Sort-Object {
    if (([string]$_.'content-desc') -match 'Tab\s+\d+\s+of\s+5') { 0 } else { 1 }
  } | Select-Object -First 1
  if ($null -eq $node) { return $null }
  $match = [regex]::Match($node.bounds, '\[(\d+),(\d+)\]\[(\d+),(\d+)\]')
  if (-not $match.Success) { return $null }
  $left = [int]$match.Groups[1].Value
  $top = [int]$match.Groups[2].Value
  $right = [int]$match.Groups[3].Value
  $bottom = [int]$match.Groups[4].Value
  return [PSCustomObject]@{
    X = [int](($left + $right) / 2)
    Y = [int](($top + $bottom) / 2)
  }
}

function Tap-Text {
  param(
    [Parameter(Mandatory = $true)][string]$Text,
    [int]$ScrollAttempts = 0
  )
  for ($attempt = 0; $attempt -le $ScrollAttempts; $attempt++) {
    $xml = Export-Ui -Name 'current'
    $center = Get-NodeCenter -XmlPath $xml -Text $Text
    if ($null -ne $center) {
      Invoke-LdAdb -Command "shell input tap $($center.X) $($center.Y)" | Out-Null
      Start-Sleep -Seconds 2
      return
    }
    Invoke-LdAdb -Command 'shell input swipe 500 850 500 250 350' | Out-Null
    Start-Sleep -Milliseconds 700
  }
  throw "Elemento '$Text' não foi encontrado na interface."
}

function Capture-And-Assert {
  param([Parameter(Mandatory = $true)][string]$Name)
  $xml = Export-Ui -Name $Name
  Assert-NoTechnicalError -XmlPath $xml
  Save-Screenshot -Name $Name
}

try {
Write-Host '1/5 - Conectando ao Android sem alterar o perfil visual...'
$running = (Invoke-LdConsole isrunning --index $Index) -join ''
if ($running -notmatch 'running|1') {
  Invoke-LdConsole launch --index $Index | Out-Null
}
Wait-Android
$wmSize = (Invoke-LdAdb -Command 'shell wm size') -join ' '
$wmDensity = (Invoke-LdAdb -Command 'shell wm density') -join ' '
Write-Host "Perfil atual mantido: $wmSize; $wmDensity"

if ($NaoInstalar) {
  Write-Host '2/5 - Reutilizando a instalação e os dados atuais...'
  $resolvedApk = (Resolve-Path $ApkPath).Path
} else {
  Write-Host '2/5 - Instalando a APK...'
  if (-not $ManterDados) {
    & $adb -s $script:androidSerial uninstall $packageName 2>&1 | Out-Null
  }
  $resolvedApk = (Resolve-Path $ApkPath).Path
  $installOutput = & $adb -s $script:androidSerial install -r $resolvedApk 2>&1
  if ($LASTEXITCODE -ne 0 -or ($installOutput -join '') -notmatch 'Success') {
    throw "Falha ao instalar a APK:`n$installOutput"
  }
}
Invoke-LdAdb -Command "shell monkey -p $packageName -c android.intent.category.LAUNCHER 1" |
  Out-Null
Wait-AppForeground
Start-Sleep -Seconds 5

Write-Host '3/5 - Validando Dashboard e navegação principal...'
Tap-Text -Text 'Início'
Capture-And-Assert -Name '01_dashboard'
if ($ValidarDadosPopulados) {
  Assert-ContainsTexts -XmlPath (Join-Path $evidenceDir '01_dashboard.xml') `
    -Texts @('DIA EM ANDAMENTO', 'Receita atual R$ 62,00', '2 pendente(s)')
}
if ($ExecutarVendaPixPopulada -and -not $ValidarDadosPopulados) {
  throw '-ExecutarVendaPixPopulada exige -ValidarDadosPopulados.'
}
if ($ExecutarCancelamentoPopulado -and -not $ExecutarVendaPixPopulada) {
  throw '-ExecutarCancelamentoPopulado exige -ExecutarVendaPixPopulada.'
}
foreach ($tab in @('Pedidos', 'Cardápio', 'Caixa', 'Mais')) {
  Tap-Text -Text $tab
  $tabEvidenceName = "02_tab_" + $tab.ToLowerInvariant()
  Capture-And-Assert -Name $tabEvidenceName
  if ($ValidarDadosPopulados) {
    $tabExpected = switch ($tab) {
      'Pedidos' { @('2', 'Em andamento', '4', 'Finalizados', 'R$ 62,00', 'Pedido #426', 'Pedido #427') }
      'Cardápio' { @('Cardápio de hoje', 'Ativo', 'Abrir Cardápio') }
      'Caixa' {
        if ($ExecutarVendaPixPopulada) {
          @('Caixa aberto', 'R$ 72,00', 'R$ 100,00', 'R$ 127,00', 'R$ 45,00', 'Conferir e fechar caixa')
        } else {
          @('Caixa aberto', 'R$ 62,00', 'R$ 100,00', 'R$ 127,00', 'Conferir e fechar caixa')
        }
      }
      default { @('Produtos', 'Categorias', 'Insumos e custos', 'Estoque') }
    }
    Assert-ContainsTexts -XmlPath (Join-Path $evidenceDir "$tabEvidenceName.xml") `
      -Texts $tabExpected
  }
  if ($tab -eq 'Pedidos' -and $ExecutarVendaPixPopulada) {
    Tap-Text -Text 'Pedido #426 • Mesa Atual 5'
    Tap-Text -Text 'Finalizar'
    Tap-Text -Text 'Pix'
    Tap-Text -Text 'Confirmar venda'
    Capture-And-Assert -Name '02_tab_pedidos_apos_pix'
    Assert-ContainsTexts `
      -XmlPath (Join-Path $evidenceDir '02_tab_pedidos_apos_pix.xml') `
      -Texts @('1', 'Em andamento', '5', 'Finalizados', 'R$ 72,00', 'Pedido #426', 'Finalizado')
    if ($ExecutarCancelamentoPopulado) {
      Tap-Text -Text 'Pedido #427 • Mesa Cancelar robô'
      Tap-Text -Text 'Cancelar'
      Tap-Text -Text 'Cancelar pedido'
      Capture-And-Assert -Name '02_tab_pedidos_apos_cancelamento'
      Assert-ContainsTexts `
        -XmlPath (Join-Path $evidenceDir '02_tab_pedidos_apos_cancelamento.xml') `
        -Texts @('0', 'Em andamento', '5', 'Finalizados', 'R$ 72,00', 'Pedido #427', 'Cancelado')
    }
  }
}

if ($ExecutarVendaPixPopulada) {
  Tap-Text -Text 'Início'
  Capture-And-Assert -Name '04_dashboard_apos_pix'
  Assert-ContainsTexts `
    -XmlPath (Join-Path $evidenceDir '04_dashboard_apos_pix.xml') `
    -Texts $(if ($ExecutarCancelamentoPopulado) {
      @('DIA EM ANDAMENTO', 'Receita atual R$ 72,00', '0 pendente(s)')
    } else {
      @('DIA EM ANDAMENTO', 'Receita atual R$ 72,00', '1 pendente(s)')
    })
}

Write-Host '4/5 - Abrindo módulos secundários...'
Tap-Text -Text 'Mais'
$modules = @(
  'Produtos', 'Categorias', 'Insumos e custos', 'Estoque', 'Despesas',
  'Relatórios', 'Histórico', 'Backup', 'Configurações', 'Sobre'
)
foreach ($module in $modules) {
  Tap-Text -Text $module -ScrollAttempts 5
  $safeName = $module.ToLowerInvariant() -replace '[^a-z0-9]+', '_'
  Capture-And-Assert -Name "03_modulo_$safeName"
  if ($module -eq 'Estoque' -and $ExecutarCancelamentoPopulado) {
    Assert-ContainsTexts `
      -XmlPath (Join-Path $evidenceDir "03_modulo_$safeName.xml") `
      -Texts @('Espetos • Espeto pronto premium', '16 un')
  }
  Invoke-LdAdb -Command 'shell input keyevent 4' | Out-Null
  Start-Sleep -Seconds 1
}

Write-Host '5/5 - Registrando o resultado...'
$apkHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $ApkPath).Hash
$summary = @"
Gestor Cezinha - homologação LDPlayer
Data: $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')
APK: $((Resolve-Path $ApkPath).Path)
SHA256: $apkHash
Perfil: LDPlayer index $Index
Dispositivo: $((Invoke-LdAdb -Command 'shell getprop ro.product.model') -join '')
Tela: $((Invoke-LdAdb -Command 'shell wm size') -join '')
Densidade: $((Invoke-LdAdb -Command 'shell wm density') -join '')
Resultado: APROVADO
Dados controlados: $(if ($ValidarDadosPopulados) { 'VALIDADOS' } else { 'não solicitado' })
Venda Pix controlada: $(if ($ExecutarVendaPixPopulada) { 'EXECUTADA E PROPAGADA' } else { 'não solicitada' })
Cancelamento controlado: $(if ($ExecutarCancelamentoPopulado) { 'EXECUTADO COM DEVOLUÇÃO EXATA' } else { 'não solicitado' })
Evidências: $evidenceDir
"@
$summary | Set-Content -LiteralPath (Join-Path $evidenceDir 'resultado.txt') -Encoding UTF8
Write-Host $summary
} catch {
  $failure = @"
Gestor Cezinha - homologação LDPlayer
Data: $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')
Resultado: REPROVADO
Etapa/erro: $($_.Exception.Message)
Log: $transcriptPath
Evidências parciais: $evidenceDir
"@
  $failure | Set-Content -LiteralPath (Join-Path $evidenceDir 'resultado.txt') -Encoding UTF8
  Write-Host $failure -ForegroundColor Red
  exit 1
} finally {
  try { Stop-Transcript | Out-Null } catch {}
}
