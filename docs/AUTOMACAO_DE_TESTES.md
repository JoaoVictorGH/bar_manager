# Automação de testes do Gestor Cezinha

O robô operacional cria um banco SQLite temporário em memória. Ele não
abre, altera nem apaga o banco usado pelo aplicativo instalado.

## Pirâmide adotada

| Camada | Objetivo | Estado |
|---|---|---|
| Unidade | cálculos, validações e consultas | implementada |
| Integração | relações entre repositórios e transações | implementada |
| Widget | formulários, mensagens e responsividade | implementada |
| Robô operacional | jornada completa com banco descartável | implementada |
| Robô de dispositivo | instalação, navegação e operação da APK no LDPlayer | smoke e venda Pix aprovados; demais mutações em expansão |

## Execução rápida

No PowerShell, a partir da raiz do projeto:

```powershell
.\tool\testar_app.cmd
```

Esse modo percorre categoria, produto, compras de insumos, ficha técnica,
custo por lote, estoque, cardápio, pedidos, desconto, Pix, dinheiro, troco,
cancelamento, estorno, despesas, Dashboard, fechamento, KPI, relatório e
previsão por dia da semana.

## Operação e layout de celular

```powershell
.\tool\testar_app.cmd -Visual
```

Além do fluxo operacional, valida formulários, mensagens e telas entre 320 e
430 dp, inclusive com fonte do Android em 150%.

## Homologação completa

```powershell
.\tool\testar_app.cmd -Completo
```

Executa a análise estática e toda a suíte. Esse é o comando de liberação de
uma nova APK.

## Próxima camada: APK no LDPlayer

Os testes atuais verificam regras e widgets com banco isolado. A camada de
dispositivo deve instalar uma APK limpa no LDPlayer, dirigir os toques e
confirmar inicialização do SQLite, teclado, botão voltar, navegação inferior e
capturas de tela. Ela complementa os testes atuais; não os substitui.

O executor inicial dessa camada está em:

```powershell
.\tool\homologar_ldplayer.cmd
```

Antes do primeiro uso, habilite no LDPlayer:

```text
Configurações > Outros > Depuração ADB > Abrir conexão local
```

O script não altera essa preferência externa automaticamente. Quando habilitada,
ele mantém a resolução, densidade e orientação escolhidas pelo usuário, instala
a APK limpa, abre as rotas, procura mensagens técnicas e salva XML, screenshots,
log, resultado e hash em
`build/homologacao_ldplayer/<data_hora>/`. Em 10 de agosto de 2026, esse smoke
terminou aprovado no perfil Redmi 10 com a APK release de hash
`BAEE2F42D9DC5BD95FAD869EB6F131BE23E85BFD91FA4F0BB55114420E1647DF`.

Também foi executada no Android uma jornada operacional guiada com dados
descartáveis: categoria, produto, entrada de estoque, cardápio, abertura do dia,
pedido com duas unidades, pagamento Pix e conferência das métricas no Dashboard.
O preenchimento automático já cobre a finalização Pix e sua propagação entre
Pedidos, Caixa e Dashboard. Cancelamento com devolução de estoque, dinheiro,
pagamento misto, fechamento e restauração de backup são as próximas extensões.

### Banco volumoso para análise visual

Para instalar no LDPlayer uma massa determinística, totalmente descartável:

```powershell
.\tool\popular_ldplayer.cmd
```

O executor gera uma APK debug separada e popula 42 dias fechados, 410 pedidos,
compras de insumos, fichas técnicas, estoque normal/baixo/esgotado, cardápios,
despesas, descontos, cancelamentos, quatro formas de pagamento, diferenças de
caixa, KPIs e relatórios detalhados. O dia atual fica aberto com quatro vendas e
um pedido pendente, permitindo testar bloqueios de fechamento.

Esse banco não faz parte da APK release. Para regenerá-lo sem recompilar a APK
debug, execute `popular_ldplayer.cmd -NaoRecompilar`.

Para preparar essa massa e também conferir automaticamente a coerência entre
Dashboard, Pedidos, Cardápio e Caixa, execute:

```powershell
.\tool\homologar_dados_ldplayer.cmd
```

O executor reprova quando o dia não aparece aberto, quando o cardápio não está
ativo ou quando quantidade de pedidos e receita divergem entre as telas. Ele
também finaliza o pedido controlado de R$ 10,00 em Pix e exige a propagação de
R$ 62,00 para R$ 72,00, de quatro para cinco pedidos finalizados e de um para
um pedido pendente. Em seguida cancela um segundo pedido criado pelos
repositórios reais, exigindo que as duas unidades reservadas do Espeto pronto
premium retornem ao estoque (14 para 16) e que os pendentes cheguem a zero. Ele
não altera resolução, densidade ou orientação do LDPlayer.

### Perfil Redmi opcional

O executor principal não altera o perfil do LDPlayer. Ajuste o formato
manualmente quando desejar comparar com um Redmi. O utilitário legado abaixo
continua disponível somente para uso explícito:

```powershell
.\tool\testar_apk_redmi_temporario.cmd
```

O executor salva a resolução atual, ativa 1080×2400/400 dpi, abre o aplicativo
populado e aguarda. Ao terminar, pressione Enter na janela do executor; a
resolução anterior será restaurada automaticamente.

Se for necessário restaurar manualmente o formato padrão de tablet do LDPlayer:

```powershell
.\tool\restaurar_ldplayer_normal.cmd
```

O padrão normal desta instalação é 1920×1080/280 dpi. É possível informar outro formato, por
exemplo: `restaurar_ldplayer_normal.cmd -Width 1280 -Height 720 -Dpi 240`.

### Cenário obrigatório do robô de dispositivo

1. limpar dados e instalar APK;
2. abrir todas as rotas e verificar ausência de erro de banco;
3. criar categoria, produto e insumos;
4. registrar compras, montar ficha e conferir custo/markup;
5. criar entrada de estoque e cardápio por prévia;
6. abrir caixa e criar pedido com múltiplos itens;
7. testar desconto, Pix, cartão, dinheiro, misto e troco;
8. testar redução, cancelamento e estorno, conferindo saldo;
9. criar despesa depois da meia-noite no mesmo turno;
10. conferir Dashboard, fechar o dia e abrir relatórios;
11. exportar backup, alterar dados e restaurar;
12. salvar screenshots e banco final para auditoria.

### Segurança dos dados

- Testes automatizados nunca apontam para o banco pessoal do usuário.
- O LDPlayer usa um pacote/sandbox limpo de homologação.
- Manipulação SQL direta é permitida somente para preparar histórico
  controlado, nunca para contornar a regra que está sendo testada.
- Cenário direto no banco precisa ser identificado no nome do teste.

## Resultado de referência

Em 10 de agosto de 2026, `flutter analyze` concluiu sem problemas e a suíte
completa aprovou 228 testes. O robô também cobre corretamente o turno iniciado
na data anterior quando executado entre meia-noite e 18h.
