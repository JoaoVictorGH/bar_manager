# Como Instalar o Gestor Cezinha no Celular

## ðŸ“± Dispositivos Alvo: Redmi 11, Redmi 12 (MIUI) â€” Qualquer Android 5.0+

---

## 1. Preparar o Celular

### 1.1 Ativar OpÃ§Ãµes do Desenvolvedor
1. Abrir **ConfiguraÃ§Ãµes** â†’ **Sobre o telefone**
2. Tocar em **VersÃ£o do MIUI** **7 vezes** seguidas
3. AparecerÃ¡ "Agora vocÃª Ã© um desenvolvedor!"

### 1.2 Ativar DepuraÃ§Ã£o USB
1. **ConfiguraÃ§Ãµes** â†’ **ConfiguraÃ§Ãµes adicionais** â†’ **OpÃ§Ãµes do desenvolvedor**
2. Ativar **DepuraÃ§Ã£o USB**
3. Ativar **Instalar via USB** (permite instalar APKs pelo computador)

### 1.3 (Opcional) Desligar OtimizaÃ§Ã£o MIUI
Se o app apresentar falhas ao rodar em segundo plano:
1. Em **OpÃ§Ãµes do desenvolvedor**, desligar **OtimizaÃ§Ã£o MIUI**
2. Reiniciar o celular

### 1.4 Permitir InstalaÃ§Ã£o de Apps Desconhecidos
1. **ConfiguraÃ§Ãµes** â†’ **Senhas e SeguranÃ§a** â†’ **Fontes desconhecidas**
2. Permitir que o gerenciador de arquivos (ou o app que usarÃ¡ para abrir o APK) instale apps

---

## 2. Gerar o APK

### 2.1 PrÃ©-requisitos (Computador)
- **Flutter SDK** 3.7+ instalado
- **JDK 17** ou superior
- **Android Studio** ou linha de comando configurada

```bash
# Verificar ambiente
flutter doctor
```

### 2.2 Gerar APK de Debug (Mais RÃ¡pido â€” Ideal para Testes)
```bash
cd C:\bar_manager

# Gerar APK de debug
flutter build apk --debug
```
APK gerado em: `build\app\outputs\flutter-apk\app-debug.apk` (~50 MB)

### 2.3 Gerar APK de Release (Menor e Otimizado)
A build de release inclui:
- **R8/ProGuard**: ofuscaÃ§Ã£o e reduÃ§Ã£o de cÃ³digo Java
- **ShrinkResources**: remove recursos nÃ£o utilizados
- **android:largeHeap="true"**: mais memÃ³ria disponÃ­vel (evita crashes)
- **Core Library Desugaring**: compatibilidade com APIs modernas no Android 5.0+

```bash
cd C:\bar_manager

# APK universal (funciona em todos os dispositivos)
flutter build apk --release
# Gera: build\app\outputs\flutter-apk\app-release.apk (~30 MB)

# APK split por ABI (mais recomendado â€” APKs menores)
flutter build apk --split-per-abi --release
# Gera:
#   build\app\outputs\flutter-apk\app-arm64-v8a-release.apk (~25 MB)
#   build\app\outputs\flutter-apk\app-armeabi-v7a-release.apk (~22 MB)
#   build\app\outputs\flutter-apk\app-x86_64-release.apk (~25 MB)
```

> **RecomendaÃ§Ã£o:** Use `--split-per-abi` e instale o `arm64-v8a` (Redmi 11/12 sÃ£o 64 bits).

### 2.4 Instalar no Celular via USB

**Passo 1:** Conectar o celular ao computador via cabo USB

**Passo 2:** No celular, ao conectar, escolher **"Transferir arquivos"** (MTP)

**Passo 3:** Verificar se o celular estÃ¡ visÃ­vel:
```bash
flutter devices
```
Deve aparecer algo como: `Redmi Note 12 â€¢ xxxxxx â€¢ android-arm64`

**Passo 4:** Instalar diretamente:
```bash
# Instalar e rodar em modo release
flutter run --release

# OU instalar APK manualmente sem rodar
flutter install
```

### 2.5 Instalar via Arquivo (Sem Cabo USB)
1. Copiar o APK (ex.: `app-arm64-v8a-release.apk`) para o celular (Google Drive, WhatsApp, Email, etc.)
2. No celular, abrir o arquivo APK
3. Confirmar a instalaÃ§Ã£o
4. Se pedir "Instalar mesmo assim?", confirmar

---

## 3. Primeira ExecuÃ§Ã£o

1. O app criarÃ¡ o banco de dados SQLite automaticamente na primeira execuÃ§Ã£o
2. Tema inicial: **sistema** (segue o tema do celular)
3. A tela inicial Ã© o **Dashboard** (painel principal)
4. Use a **barra inferior** para Dashboard, Pedidos, CardÃ¡pio e Caixa; os demais mÃ³dulos ficam em **Mais**
5. Para criar pedidos, acesse a aba **Pedidos** e toque no botÃ£o **+** (flutuante)

---

## 4. Estrutura de Dados

| Item | LocalizaÃ§Ã£o |
|---|---|
| Banco de dados | `Android/data/com.gestorcezinha.bar_manager/files/bar_manager.db` |
| Backups | Arquivo compartilhÃ¡vel escolhido pelo usuÃ¡rio no seletor do Android |
| Logs de execuÃ§Ã£o | Via `flutter logs` com cabo USB |

---

## 5. SoluÃ§Ã£o de Problemas no Redmi / Android

| Problema | SoluÃ§Ã£o |
|---|---|
| **"App nÃ£o instalado"** | Ativar "Instalar via USB" nas OpÃ§Ãµes do Desenvolvedor |
| **"APK corrompido"** | Rodar `flutter clean && flutter build apk --release` |
| **Tela preta ao abrir** | Desligar "OtimizaÃ§Ã£o MIUI" nas OpÃ§Ãµes do Desenvolvedor e reiniciar |
| **USB nÃ£o reconhecido** | Instalar driver Xiaomi: https://xiaomifirmwareupdater.com/miui-drivers/ |
| **"flutter devices" nÃ£o detecta** | Ativar "DepuraÃ§Ã£o USB", desconectar e conectar novamente |
| **Erro de permissÃ£o** | Verificar se `AndroidManifest.xml` tem as permissÃµes necessÃ¡rias |
| **Banco de dados corrompido** | Desinstalar o app e reinstalar |
| **Estoque nÃ£o atualiza na tela** | Puxar para atualizar (pull-to-refresh) na pÃ¡gina de Estoque |
| **App fecha sem motivo** | Desligar "OtimizaÃ§Ã£o MIUI" e/ou ativar "NÃ£o otimizar" nas configuraÃ§Ãµes de bateria do app |

---

## 6. Comandos Ãšteis

```bash
# Verificar ambiente
flutter doctor

# Ver dispositivos conectados
flutter devices

# Rodar em modo debug (com hot reload)
flutter run

# Rodar em release
flutter run --release

# Ver logs do dispositivo
flutter logs

# AnÃ¡lise estÃ¡tica (verificar erros no cÃ³digo)
flutter analyze

# Gerar cÃ³digo do banco (Drift)
dart run build_runner build --delete-conflicting-outputs

# Limpar tudo e reconstruir do zero
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter build apk --release
```

---

## 7. Requisitos MÃ­nimos

- **Android:** 5.0 (API 21) ou superior
- **Armazenamento:** ~80 MB (debug) / ~50 MB (release)
- **RAM:** 2 GB (recomendado 3 GB+)
- **ConexÃ£o USB:** Apenas para desenvolvimento/instalaÃ§Ã£o inicial

