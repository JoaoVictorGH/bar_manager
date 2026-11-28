import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';

import 'package:excel/excel.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'package:bar_manager/shared/services/database_service.dart';

class RelatorioExportService {
  RelatorioExportService(this._database);

  final DatabaseService _database;

  Map<String, dynamic> _dados(Relatorio relatorio) {
    try {
      final decoded = jsonDecode(relatorio.dadosJson ?? '');
      return decoded is Map<String, dynamic> ? decoded : const {};
    } catch (_) {
      return const {};
    }
  }

  double _numero(Map<String, dynamic> dados, String chave) =>
      (dados[chave] as num?)?.toDouble() ?? 0;

  String _periodo(Relatorio item) =>
      '${AppDateUtils.fromStorageToBR(item.dataInicio)} a '
      '${AppDateUtils.fromStorageToBR(item.dataFim)}';

Future<File> exportarPdf(List<Relatorio> relatorios) async {
    final document = pw.Document();
    final establishmentName = await _getEstablishmentName();
    final receita = relatorios.fold<double>(
      0,
      (total, item) => total + item.receitaTotal,
    );
    final pedidos = relatorios.fold<int>(
      0,
      (total, item) => total + item.totalPedidos,
    );
    final lucro = relatorios.fold<double>(
      0,
      (total, item) => total + item.lucroEstimado,
    );
    final custo = relatorios.fold<double>(
      0,
      (total, item) => total + _numero(_dados(item), 'custoProdutos'),
    );
    final despesas = relatorios.fold<double>(
      0,
      (total, item) => total + _numero(_dados(item), 'despesasConsideradas'),
    );
document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build:
            (_) => [
              pw.Text(
                '$establishmentName \u2014 Relat\u00f3rio gerencial',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Text('Receita: R\$ ${receita.toStringAsFixed(2)}'),
              pw.Text('Custo vendido: R\$ ${custo.toStringAsFixed(2)}'),
              pw.Text('Despesas: R\$ ${despesas.toStringAsFixed(2)}'),
              pw.Text('Lucro estimado: R\$ ${lucro.toStringAsFixed(2)}'),
              pw.Text('Pedidos: $pedidos'),
              pw.SizedBox(height: 16),
              pw.TableHelper.fromTextArray(
                headers: const [
                  'PerÃ­odo',
                  'Tipo',
                  'Receita',
                  'Custo',
                  'Despesas',
                  'Pedidos',
                  'Lucro',
                ],
                data:
                    relatorios
                        .map(
                          (item) => [
                            _periodo(item),
                            item.tipo,
                            'R\$ ${item.receitaTotal.toStringAsFixed(2)}',
                            'R\$ ${_numero(_dados(item), 'custoProdutos').toStringAsFixed(2)}',
                            'R\$ ${_numero(_dados(item), 'despesasConsideradas').toStringAsFixed(2)}',
                            '${item.totalPedidos}',
                            'R\$ ${item.lucroEstimado.toStringAsFixed(2)}',
                          ],
                        )
                        .toList(),
              ),
            ],
      ),
    );
    return _salvarECompartilhar(
      Uint8List.fromList(await document.save()),
      'relatorio_bar_manager.pdf',
      'application/pdf',
    );
  }

  Future<File> exportarXlsx(List<Relatorio> relatorios) async {
    final workbook = Excel.createExcel();
    final resumo = workbook['Resumo'];
    resumo.appendRow([
      TextCellValue('PerÃ­odo'),
      TextCellValue('Tipo'),
      TextCellValue('Receita'),
      TextCellValue('Custo vendido'),
      TextCellValue('Despesas consideradas'),
      TextCellValue('Descontos'),
      TextCellValue('Pedidos'),
      TextCellValue('Produtos vendidos'),
      TextCellValue('Ticket mÃ©dio'),
      TextCellValue('Lucro'),
    ]);
    for (final item in relatorios) {
      resumo.appendRow([
        TextCellValue(_periodo(item)),
        TextCellValue(item.tipo),
        DoubleCellValue(item.receitaTotal),
        DoubleCellValue(_numero(_dados(item), 'custoProdutos')),
        DoubleCellValue(_numero(_dados(item), 'despesasConsideradas')),
        DoubleCellValue(_numero(_dados(item), 'descontos')),
        IntCellValue(item.totalPedidos),
        IntCellValue(item.produtosVendidos),
        DoubleCellValue(item.ticketMedio),
        DoubleCellValue(item.lucroEstimado),
      ]);
    }
    final vendas = workbook['Vendas'];
    vendas.appendRow([
      TextCellValue('PerÃ­odo'),
      TextCellValue('ResponsÃ¡vel'),
      TextCellValue('Pix'),
      TextCellValue('CartÃ£o'),
      TextCellValue('Dinheiro'),
      TextCellValue('Receita EC'),
      TextCellValue('Receita M'),
    ]);
    final produtos = workbook['Produtos'];
    produtos.appendRow([
      TextCellValue('PerÃ­odo'),
      TextCellValue('Categoria'),
      TextCellValue('Produto'),
      TextCellValue('ResponsÃ¡vel'),
      TextCellValue('Quantidade'),
      TextCellValue('Receita'),
      TextCellValue('Custo'),
      TextCellValue('Margem'),
    ]);
    final custos = workbook['Custos'];
    custos.appendRow([
      TextCellValue('PerÃ­odo'),
      TextCellValue('Custo vendido'),
      TextCellValue('Descontos'),
      TextCellValue('Margem antes de despesas'),
    ]);
    final despesas = workbook['Despesas'];
    despesas.appendRow([
      TextCellValue('PerÃ­odo'),
      TextCellValue('Despesas gerais'),
      TextCellValue('Despesas consideradas'),
      TextCellValue('ObservaÃ§Ã£o'),
    ]);

    for (final item in relatorios) {
      final dados = _dados(item);
      final periodo = _periodo(item);
      vendas.appendRow([
        TextCellValue(periodo),
        TextCellValue(item.filtroEcM ?? 'Geral'),
        DoubleCellValue(_numero(dados, 'receitaPix')),
        DoubleCellValue(_numero(dados, 'receitaCartao')),
        DoubleCellValue(_numero(dados, 'receitaDinheiro')),
        DoubleCellValue(_numero(dados, 'receitaEc')),
        DoubleCellValue(_numero(dados, 'receitaM')),
      ]);
      final itens = dados['produtos'];
      if (itens is List) {
        for (final raw in itens.whereType<Map>()) {
          final receita = (raw['receita'] as num?)?.toDouble() ?? 0;
          final custo = (raw['custo'] as num?)?.toDouble() ?? 0;
          produtos.appendRow([
            TextCellValue(periodo),
            TextCellValue(raw['categoria']?.toString() ?? ''),
            TextCellValue(raw['produto']?.toString() ?? ''),
            TextCellValue(raw['responsavel']?.toString() ?? ''),
            DoubleCellValue((raw['quantidade'] as num?)?.toDouble() ?? 0),
            DoubleCellValue(receita),
            DoubleCellValue(custo),
            DoubleCellValue(receita - custo),
          ]);
        }
      }
      final custo = _numero(dados, 'custoProdutos');
      final descontos = _numero(dados, 'descontos');
      custos.appendRow([
        TextCellValue(periodo),
        DoubleCellValue(custo),
        DoubleCellValue(descontos),
        DoubleCellValue(item.receitaTotal - custo),
      ]);
      despesas.appendRow([
        TextCellValue(periodo),
        DoubleCellValue(_numero(dados, 'despesas')),
        DoubleCellValue(_numero(dados, 'despesasConsideradas')),
        TextCellValue(
          item.filtroEcM == null
              ? 'Resultado geral'
              : 'Despesas gerais nÃ£o rateadas no filtro EC/M',
        ),
      ]);
    }

    final estoque = workbook['Estoque'];
    estoque.appendRow([
      TextCellValue('Categoria'),
      TextCellValue('Produto'),
      TextCellValue('Saldo atual'),
      TextCellValue('MÃ­nimo'),
      TextCellValue('Estado'),
    ]);
    final produtosAtuais = await _database.produtos.get();
    final categoriasAtuais = await _database.categorias.get();
    final estoquesAtuais = await _database.estoque.get();
    final categoriasPorId = {
      for (final item in categoriasAtuais) item.id: item,
    };
    final estoquePorProduto = {
      for (final item in estoquesAtuais) item.produtoId: item,
    };
    for (final produto in produtosAtuais) {
      final saldo = estoquePorProduto[produto.id];
      final atual = saldo?.quantidadeAtual ?? 0;
      final minimo = saldo?.quantidadeMinima ?? 0;
      final estado =
          saldo == null
              ? 'Sem entrada'
              : atual <= 0
              ? 'Esgotado'
              : minimo > 0 && atual <= minimo
              ? 'Baixo'
              : 'Normal';
      estoque.appendRow([
        TextCellValue(categoriasPorId[produto.categoriaId]?.nome ?? ''),
        TextCellValue(produto.nome),
        DoubleCellValue(atual),
        DoubleCellValue(minimo),
        TextCellValue(estado),
      ]);
    }
    workbook.delete('Sheet1');
    final bytes = workbook.encode();
    if (bytes == null) throw StateError('NÃ£o foi possÃ­vel gerar o XLSX.');
    return _salvarECompartilhar(
      Uint8List.fromList(bytes),
      'relatorio_bar_manager.xlsx',
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
  }

Future<File> _salvarECompartilhar(
    Uint8List bytes,
    String nome,
    String mime,
  ) async {
    final directory = await getTemporaryDirectory();
    final file = File(p.join(directory.path, nome));
    await file.writeAsBytes(bytes, flush: true);
    final establishmentName = await _getEstablishmentName();
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mime)],
        subject: 'Relat\u00f3rio $establishmentName',
      ),
    );
    return file;
  }

Future<String> _getEstablishmentName() async {
    try {
      final configs = await _database.configuracoes
          .filter((f) => f.chave.equals('nome_estabelecimento'))
          .get();
      if (configs.isNotEmpty) {
        return configs.first.valor;
      }
    } catch (_) {}
    return 'Meu Estabelecimento';
  }
}

