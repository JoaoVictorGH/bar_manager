import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/database/app_database_service_provider.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/design/responsive_layout.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/features/relatorios/presentation/controllers/relatorio_controller.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:bar_manager/features/relatorios/presentation/pages/historico_page.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'package:intl/intl.dart';
import 'dart:math' show max, min;
import 'dart:convert';
import 'package:bar_manager/features/relatorios/data/services/relatorio_export_service.dart';
import 'package:bar_manager/shared/services/user_error_message.dart';

final relatoriosListProvider = FutureProvider<List<Relatorio>>((ref) async {
  final repository = ref.watch(relatorioRepositoryProvider);
  return repository.getRelatorios();
});

// ===== RELATORIOS PAGE =====

class RelatoriosPage extends ConsumerStatefulWidget {
  const RelatoriosPage({super.key});

  @override
  ConsumerState<RelatoriosPage> createState() => _RelatoriosPageState();
}

class _RelatoriosPageState extends ConsumerState<RelatoriosPage> {
  String _selectedFilter = 'Todos';
  bool _isExportingPdf = false;
  bool _isExportingExcel = false;
  int _costDays = 7;
  String _selectedSection = 'resumo';

  final _filters = [
    'Hoje',
    'Ontem',
    'Semana',
    'MÃªs',
    'Edson Cesar',
    'MÃ¡rcia',
    'Todos',
  ];

  @override
  Widget build(BuildContext context) {
    final relatoriosAsync = ref.watch(relatoriosListProvider);
    final chartDataAsync = ref.watch(relatorioChartDataProvider);
    final currencyFormat = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
    );
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return AppShell(
      title: 'RelatÃ³rios',
      floatingActionButton: PremiumFAB(
        icon: Icons.add_chart_rounded,
        color: AppColors.moduleRelatorios,
        onPressed: () => _gerarRelatorio(context),
      ),
      body: relatoriosAsync.when(
        loading: () => const LoadingView(),
        error:
            (e, _) => EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Erro ao carregar',
              message: '$e',
            ),
        data: (relatorios) {
          final allSorted = List<Relatorio>.from(relatorios)..sort((a, b) {
            final periodComparison = b.dataFim.compareTo(a.dataFim);
            if (periodComparison != 0) return periodComparison;
            return b.createdAt.compareTo(a.createdAt);
          });

          final sorted = _applyFilter(allSorted);
          final relatorioDestaque = sorted.firstOrNull;

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(relatoriosListProvider),
            color: AppColors.moduleRelatorios,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(bottom: AppSpacing.huge + 52),
              child: Column(
                children: [
                  _buildFilterChips(),
                  const SizedBox(height: AppSpacing.md),
                  _buildSectionChips(),
                  const SizedBox(height: AppSpacing.md),
                  if (_selectedSection == 'resumo') ...[
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.responsivePadding,
                      ),
                      child: _buildHeroHeader(context, sorted, currencyFormat),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (relatorioDestaque != null)
                      _buildKpiGrid(currencyFormat, relatorioDestaque)
                    else if (allSorted.isNotEmpty)
                      Padding(
                        padding: AppSpacing.horizontalPadding,
                        child: const EmptyState(
                          icon: Icons.filter_alt_off_rounded,
                          title: 'Nenhum relatÃ³rio neste filtro',
                          message:
                              'Escolha outro perÃ­odo ou gere um relatÃ³rio.',
                        ),
                      )
                    else
                      _buildEmptyState(context),
                  ],
                  if (_selectedSection == 'tendencias')
                    chartDataAsync.when(
                      loading:
                          () => const SizedBox(
                            height: 180,
                            child: Center(child: CircularProgressIndicator()),
                          ),
                      error: (_, __) => const SizedBox.shrink(),
                      data:
                          (chartData) =>
                              _buildChartsSection(chartData, currencyFormat),
                    ),
                  if (_selectedSection == 'previsao') _buildPrevisao(),
                  if (_selectedSection == 'custos')
                    _buildCostPressure(currencyFormat),
                  if (_selectedSection == 'arquivos') ...[
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.responsivePadding,
                      ),
                      child: PremiumButton(
                        label: 'AnÃ¡lise histÃ³rica',
                        icon: Icons.show_chart_rounded,
                        variant: PremiumButtonVariant.secondary,
                        isSmall: true,
                        width: double.infinity,
                        onPressed:
                            () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const HistoricoPage(),
                              ),
                            ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildExportButtons(context, sorted),
                    const SizedBox(height: AppSpacing.md),
                    Padding(
                      padding: AppSpacing.horizontalPadding,
                      child: const SectionTitle(
                        title: 'RelatÃ³rios gerados',
                        icon: Icons.history_rounded,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (allSorted.isEmpty)
                      _buildEmptyState(context)
                    else if (isDesktop)
                      _buildDesktopTable(sorted, currencyFormat)
                    else
                      _buildMobileList(sorted, currencyFormat),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionChips() {
    const sections = [
      ('resumo', 'Resumo', Icons.dashboard_outlined),
      ('tendencias', 'TendÃªncias', Icons.query_stats_rounded),
      ('previsao', 'PrevisÃ£o', Icons.auto_graph_rounded),
      ('custos', 'Custos', Icons.trending_up_rounded),
      ('arquivos', 'Arquivos', Icons.folder_outlined),
    ];
    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final section in sections)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: PremiumChip(
                  label: section.$2,
                  icon: section.$3,
                  isSmall: true,
                  isSelected: _selectedSection == section.$1,
                  selectedColor: AppColors.moduleRelatorios,
                  onTap: () => setState(() => _selectedSection = section.$1),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Relatorio> _applyFilter(List<Relatorio> reports) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return reports.where((report) {
      final reportDateValue = DateTime.tryParse(report.dataFim);
      final reportDate =
          reportDateValue == null
              ? DateTime(
                report.createdAt.year,
                report.createdAt.month,
                report.createdAt.day,
              )
              : DateTime(
                reportDateValue.year,
                reportDateValue.month,
                reportDateValue.day,
              );
      switch (_selectedFilter) {
        case 'Hoje':
          return reportDate == today;
        case 'Ontem':
          return reportDate == today.subtract(const Duration(days: 1));
        case 'Semana':
          return !reportDate.isBefore(
                today.subtract(const Duration(days: 6)),
              ) &&
              !reportDate.isAfter(today);
        case 'MÃªs':
          return reportDate.year == today.year &&
              reportDate.month == today.month;
        case 'Edson Cesar':
          return report.filtroEcM == ProdutoTipo.ec.value;
        case 'MÃ¡rcia':
          return report.filtroEcM == ProdutoTipo.m.value;
        default:
          return true;
      }
    }).toList();
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: EmptyState(
        icon: Icons.bar_chart_rounded,
        title: 'Nenhum relatÃ³rio',
        message: 'Gere seu primeiro relatÃ³rio para visualizar anÃ¡lises.',
        actionLabel: 'Gerar RelatÃ³rio',
        actionIcon: Icons.add_chart_rounded,
        onAction: () => _gerarRelatorio(context),
      ),
    );
  }

  Widget _buildHeroHeader(
    BuildContext context,
    List<Relatorio> sorted,
    NumberFormat currencyFormat,
  ) {
    final destaque = sorted.firstOrNull;
    final periodoLabel =
        destaque == null
            ? 'Nenhum relatÃ³rio neste filtro'
            : '${AppDateUtils.fromStorageToBR(destaque.dataInicio)} a '
                '${AppDateUtils.fromStorageToBR(destaque.dataFim)}';

    return PremiumCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      borderColor: AppColors.moduleRelatorios.withValues(alpha: .3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bar_chart_rounded,
                color: AppColors.moduleRelatorios,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(periodoLabel, style: AppTypography.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Receita do relatÃ³rio mais recente',
            style: AppTypography.bodySmall,
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              currencyFormat.format(destaque?.receitaTotal ?? 0),
              style: AppTypography.currencyLarge,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${destaque?.totalPedidos ?? 0} pedidos â€¢ toque no relatÃ³rio para detalhes',
            style: AppTypography.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children:
              _filters.map((f) {
                final isSelected = _selectedFilter == f;
                Color? color;
                if (f == 'Edson Cesar') {
                  color = AppColors.primary;
                } else if (f == 'MÃ¡rcia') {
                  color = AppColors.secondary;
                } else if (isSelected) {
                  color = AppColors.moduleRelatorios;
                }

                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: PremiumChip(
                    label: f,
                    isSelected: isSelected,
                    selectedColor: color,
                    onTap: () => setState(() => _selectedFilter = f),
                  ),
                );
              }).toList(),
        ),
      ),
    );
  }

  Widget _buildKpiGrid(NumberFormat currencyFormat, Relatorio relatorio) {
    final detalhes = _decodeDetalhes(relatorio);
    final custo = _numeroDetalhe(detalhes, 'custoProdutos');
    final despesas = _numeroDetalhe(detalhes, 'despesasConsideradas');
    final descontos = _numeroDetalhe(detalhes, 'descontos');
    final maisVendido = _getProdutoMaisVendido([relatorio]);
    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;
          final fonteAmpliada = MediaQuery.textScalerOf(context).scale(1) > 1.2;
          final larguraCard =
              (constraints.maxWidth - AppSpacing.sm * (crossAxisCount - 1)) /
              crossAxisCount;
          return GridView.count(
            crossAxisCount: crossAxisCount,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: larguraCard / (fonteAmpliada ? 225 : 170),
            children: [
              MetricCard(
                title: 'Receita Total',
                value: currencyFormat.format(relatorio.receitaTotal),
                icon: Icons.attach_money_rounded,
                color: AppColors.moduleRelatorios,
                compact: true,
              ),
              MetricCard(
                title: 'Custo vendido',
                value: currencyFormat.format(custo),
                icon: Icons.inventory_2_rounded,
                color: AppColors.warning,
                compact: true,
              ),
              MetricCard(
                title: 'Despesas',
                value: currencyFormat.format(despesas),
                icon: Icons.receipt_long_rounded,
                color: AppColors.error,
                compact: true,
              ),
              MetricCard(
                title: 'Lucro',
                value: currencyFormat.format(relatorio.lucroEstimado),
                icon: Icons.trending_up_rounded,
                color: AppColors.success,
                compact: true,
              ),
              MetricCard(
                title: 'Pedidos Finalizados',
                value: '${relatorio.totalPedidos}',
                icon: Icons.checklist_rounded,
                color: AppColors.info,
                compact: true,
              ),
              MetricCard(
                title: 'Ticket MÃ©dio',
                value: currencyFormat.format(relatorio.ticketMedio),
                icon: Icons.calculate_rounded,
                color: AppColors.primary,
                compact: true,
              ),
              MetricCard(
                title: 'Descontos',
                value: currencyFormat.format(descontos),
                icon: Icons.discount_rounded,
                color: AppColors.secondary,
                compact: true,
              ),
              MetricCard(
                title: 'Produto + Vendido',
                value: maisVendido,
                icon: Icons.star_rounded,
                color: AppColors.warning,
                compact: true,
              ),
            ],
          );
        },
      ),
    );
  }

  String _getProdutoMaisVendido(List<Relatorio> relatorios) {
    if (relatorios.isEmpty) return 'N/A';
    final detalhes = _decodeDetalhes(relatorios.first);
    final produto = detalhes['produtoMaisVendido'];
    if (produto is Map) {
      final nome = produto['produto']?.toString() ?? '';
      final categoria = produto['categoria']?.toString() ?? '';
      if (nome.isNotEmpty) {
        return categoria.isEmpty ? nome : '$categoria â€¢ $nome';
      }
    }
    return 'Sem vendas';
  }

  Map<String, dynamic> _decodeDetalhes(Relatorio relatorio) {
    final raw = relatorio.dadosJson;
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : const {};
    } catch (_) {
      return const {};
    }
  }

  double _numeroDetalhe(Map<String, dynamic> detalhes, String chave) {
    return (detalhes[chave] as num?)?.toDouble() ?? 0;
  }

  Widget _buildChartsSection(
    RelatorioChartData chartData,
    NumberFormat currencyFormat,
  ) {
    final linhaColor = AppColors.moduleRelatorios;
    final barColor = AppColors.primary;
    final chartHeight =
        MediaQuery.textScalerOf(context).scale(1) > 1.2 ? 220.0 : 180.0;

    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 700;
              if (isWide) {
                final chartWidth = (constraints.maxWidth - AppSpacing.sm) / 2;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: chartWidth,
                      child: ChartCard(
                        title: 'Receita por Hora',
                        icon: Icons.show_chart_rounded,
                        color: linhaColor,
                        height: chartHeight,
                        chart: CustomPaint(
                          size: Size(chartWidth, chartHeight),
                          painter: _LineChartPainter(
                            points:
                                chartData.receitaPorHora.isEmpty
                                    ? List.filled(12, 0)
                                    : chartData.receitaPorHora,
                            lineColor: linhaColor,
                            fillColor: linhaColor.withValues(alpha: 0.15),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: chartWidth,
                      child: ChartCard(
                        title: 'Receita por Dia',
                        icon: Icons.bar_chart_rounded,
                        color: barColor,
                        height: chartHeight,
                        chart: CustomPaint(
                          size: Size(chartWidth, chartHeight),
                          painter: _BarChartPainter(
                            values:
                                chartData.receitaPorDia.isEmpty
                                    ? List.filled(7, 0)
                                    : chartData.receitaPorDia,
                            barColor: barColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ChartCard(
                    title: 'Receita por Hora',
                    icon: Icons.show_chart_rounded,
                    color: linhaColor,
                    height: chartHeight,
                    chart: CustomPaint(
                      size: Size(constraints.maxWidth, chartHeight),
                      painter: _LineChartPainter(
                        points:
                            chartData.receitaPorHora.isEmpty
                                ? List.filled(12, 0)
                                : chartData.receitaPorHora,
                        lineColor: linhaColor,
                        fillColor: linhaColor.withValues(alpha: 0.15),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ChartCard(
                    title: 'Receita por Dia',
                    icon: Icons.bar_chart_rounded,
                    color: barColor,
                    height: chartHeight,
                    chart: CustomPaint(
                      size: Size(constraints.maxWidth, chartHeight),
                      painter: _BarChartPainter(
                        values:
                            chartData.receitaPorDia.isEmpty
                                ? List.filled(7, 0)
                                : chartData.receitaPorDia,
                        barColor: barColor,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 700;
              if (isWide) {
                final chartWidth = (constraints.maxWidth - AppSpacing.sm) / 2;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: chartWidth,
                      child: ChartCard(
                        title: 'Produtos Mais Vendidos',
                        icon: Icons.shopping_bag_rounded,
                        color: AppColors.success,
                        height: chartHeight,
                        chart: _buildProdutosChart(
                          chartData.produtosNomes,
                          chartData.produtosValores,
                        ),
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: chartWidth,
                      child: ChartCard(
                        title: 'DistribuiÃ§Ã£o Edson Cesar x MÃ¡rcia',
                        icon: Icons.pie_chart_rounded,
                        color: AppColors.secondary,
                        height: chartHeight,
                        chart: _buildDistribuicaoChart(
                          chartData.distribuicaoEc,
                          chartData.distribuicaoM,
                        ),
                      ),
                    ),
                  ],
                );
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ChartCard(
                    title: 'Produtos Mais Vendidos',
                    icon: Icons.shopping_bag_rounded,
                    color: AppColors.success,
                    height: chartHeight,
                    chart: _buildProdutosChart(
                      chartData.produtosNomes,
                      chartData.produtosValores,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ChartCard(
                    title: 'DistribuiÃ§Ã£o Edson Cesar x MÃ¡rcia',
                    icon: Icons.pie_chart_rounded,
                    color: AppColors.secondary,
                    height: chartHeight,
                    chart: _buildDistribuicaoChart(
                      chartData.distribuicaoEc,
                      chartData.distribuicaoM,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProdutosChart(List<String> nomes, List<double> valores) {
    if (nomes.isEmpty) {
      return Center(
        child: Text(
          'Sem dados',
          style: AppTypography.caption.copyWith(
            color: context.themeTextTertiary,
          ),
        ),
      );
    }
    final maxValor =
        valores.isNotEmpty ? valores.reduce((a, b) => a > b ? a : b) : 1.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(nomes.length, (i) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              SizedBox(
                width: 50,
                child: Text(
                  nomes[i],
                  style: AppTypography.labelMedium.copyWith(fontSize: 10),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: PremiumProgressBar(
                  value: valores[i],
                  max: maxValor,
                  height: 10,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              SizedBox(
                width: 32,
                child: Text(
                  '${((valores[i] / maxValor) * 100).toInt()}%',
                  style: AppTypography.caption.copyWith(fontSize: 9),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildDistribuicaoChart(double ecPercent, double mPercent) {
    final total = ecPercent + mPercent;
    final ec = total > 0 ? ecPercent / total : 0.0;
    final m = total > 0 ? mPercent / total : 0.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            _buildDistribuicaoItem(
              label: 'Edson Cesar',
              percent: ec,
              color: AppColors.primary,
              icon: Icons.store_rounded,
            ),
            const SizedBox(width: AppSpacing.lg),
            _buildDistribuicaoItem(
              label: 'MÃ¡rcia',
              percent: m,
              color: AppColors.moduleRelatorios,
              icon: Icons.smartphone_rounded,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ClipRRect(
          borderRadius: AppRadius.chipBorder,
          child: SizedBox(
            height: 14,
            width: double.infinity,
            child: Row(
              children: [
                Expanded(
                  flex: (ec * 100).round().clamp(1, 100),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryLight],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: (m * 100).round().clamp(1, 100),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.moduleRelatorios,
                          AppColors.moduleRelatorios.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            _buildLegendaDot('Edson Cesar', AppColors.primary),
            _buildLegendaDot('MÃ¡rcia', AppColors.moduleRelatorios),
          ],
        ),
      ],
    );
  }

  Widget _buildDistribuicaoItem({
    required String label,
    required double percent,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
          horizontal: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.smallWidget),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              '${(percent * 100).toInt()}%',
              style: AppTypography.statSmall.copyWith(
                fontSize: 18,
                color: color,
              ),
            ),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: context.themeTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendaDot(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 4),
        Text(label, style: AppTypography.caption.copyWith(fontSize: 10)),
      ],
    );
  }

  Widget _buildExportButtons(BuildContext context, List<Relatorio> sorted) {
    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: Row(
        children: [
          Expanded(
            child: PremiumButton(
              label: 'Exportar PDF',
              icon: Icons.picture_as_pdf_rounded,
              isLoading: _isExportingPdf,
              customColor: AppColors.error,
              onPressed: sorted.isEmpty ? null : () => _exportPdf(sorted),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: PremiumButton(
              label: 'Exportar Excel',
              icon: Icons.table_chart_rounded,
              isLoading: _isExportingExcel,
              customColor: AppColors.success,
              onPressed: sorted.isEmpty ? null : () => _exportExcel(sorted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrevisao() {
    final alvo = DateTime.now().add(const Duration(days: 1));
    final diaSemana = DateFormat('EEEE', 'pt_BR').format(alvo);
    final diaLabel =
        diaSemana.isEmpty
            ? 'amanhÃ£'
            : '${diaSemana[0].toUpperCase()}${diaSemana.substring(1)}';
    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: ref
          .watch(previsaoDemandaProvider)
          .when(
            loading: () => const LinearProgressIndicator(),
            error:
                (error, _) => Text(
                  userErrorMessage(
                    error,
                    fallback: 'PrevisÃ£o indisponÃ­vel no momento.',
                  ),
                ),
            data:
                (itens) => PremiumCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(
                        title: 'PrevisÃ£o â€¢ $diaLabel',
                        icon: Icons.auto_graph_rounded,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '$diaLabel â€¢ mÃ©dia das Ãºltimas quatro operaÃ§Ãµes equivalentes. '
                        'Dias em que o produto estava no cardÃ¡pio e nÃ£o vendeu entram como zero.',
                        style: AppTypography.caption,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (itens.isEmpty)
                        const Text(
                          'Dados insuficientes. SÃ£o necessÃ¡rias quatro '
                          'ocorrÃªncias do mesmo dia da semana.',
                        )
                      else
                        ...itens
                            .take(5)
                            .map(
                              (item) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.sm,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${item.categoria} â€¢ ${item.produto}',
                                            style: AppTypography.titleSmall,
                                          ),
                                          Text(
                                            '${item.amostras} dias comparÃ¡veis â€¢ estoque ${item.estoqueAtual.floor()} un.',
                                            style: AppTypography.caption,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${item.quantidadePlanejada} un.',
                                          style: AppTypography.titleMedium,
                                        ),
                                        Text(
                                          item.necessidadeReposicao > 0
                                              ? 'Preparar +${item.necessidadeReposicao}'
                                              : 'Estoque suficiente',
                                          style: AppTypography.caption.copyWith(
                                            color:
                                                item.necessidadeReposicao > 0
                                                    ? AppColors.warning
                                                    : AppColors.success,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
          ),
    );
  }

  Widget _buildCostPressure(NumberFormat currencyFormat) {
    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(
              title: 'PressÃ£o nos custos',
              icon: Icons.trending_up_rounded,
              color: AppColors.warning,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Insumos cuja compra mais recente ficou mais cara no perÃ­odo.',
              style: AppTypography.caption,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                PremiumChip(
                  label: '7 dias',
                  isSelected: _costDays == 7,
                  isSmall: true,
                  selectedColor: AppColors.warning,
                  onTap: () => setState(() => _costDays = 7),
                ),
                PremiumChip(
                  label: '30 dias',
                  isSelected: _costDays == 30,
                  isSmall: true,
                  selectedColor: AppColors.warning,
                  onTap: () => setState(() => _costDays = 30),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ref
                .watch(pressaoCustosProvider(_costDays))
                .when(
                  loading: () => const LinearProgressIndicator(),
                  error:
                      (error, _) => Text(
                        'NÃ£o foi possÃ­vel analisar os custos: $error',
                        style: AppTypography.caption,
                      ),
                  data:
                      (itens) =>
                          itens.isEmpty
                              ? const Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: AppSpacing.sm,
                                ),
                                child: Text(
                                  'Nenhum aumento recente identificado.',
                                ),
                              )
                              : Column(
                                children: [
                                  for (final item in itens.take(5))
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: AppSpacing.sm,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.insumo,
                                                  style:
                                                      AppTypography.titleSmall,
                                                ),
                                                Text(
                                                  '${_formatUnitCost(item.custoAnterior)} para '
                                                  '${_formatUnitCost(item.custoAtual)} / ${item.unidade}',
                                                  style: AppTypography.caption,
                                                ),
                                                Text(
                                                  item.produtosImpactados == 0
                                                      ? 'Sem produto vinculado'
                                                      : '${item.produtosImpactados} produto(s) afetado(s)',
                                                  style: AppTypography.caption,
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          StatusBadge(
                                            type: StatusType.custom,
                                            customLabel:
                                                '+${item.variacaoPercentual.toStringAsFixed(1)}%',
                                            customColor: AppColors.warning,
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                ),
          ],
        ),
      ),
    );
  }

  String _formatUnitCost(double value) {
    final digits = value.abs() < .1 ? 4 : (value.abs() < 1 ? 3 : 2);
    return NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
      decimalDigits: digits,
    ).format(value);
  }

  Future<void> _exportPdf(List<Relatorio> sorted) async {
    setState(() => _isExportingPdf = true);
    try {
      await RelatorioExportService(
        ref.read(databaseServiceProvider),
      ).exportarPdf(sorted);
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: 'PDF gerado e pronto para compartilhar.',
          icon: Icons.check_rounded,
          color: AppColors.success,
        );
      }
    } catch (e) {
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: 'Erro ao exportar PDF: $e',
          icon: Icons.error_outline_rounded,
          color: AppColors.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isExportingPdf = false);
    }
  }

  Future<void> _exportExcel(List<Relatorio> sorted) async {
    setState(() => _isExportingExcel = true);
    try {
      await RelatorioExportService(
        ref.read(databaseServiceProvider),
      ).exportarXlsx(sorted);
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: 'XLSX gerado e pronto para compartilhar.',
          icon: Icons.check_rounded,
          color: AppColors.success,
        );
      }
    } catch (e) {
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: 'Erro ao exportar XLSX: $e',
          icon: Icons.error_outline_rounded,
          color: AppColors.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isExportingExcel = false);
    }
  }

  Widget _buildDesktopTable(
    List<Relatorio> sorted,
    NumberFormat currencyFormat,
  ) {
    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: PremiumCard(
        noPadding: true,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(
              context.themeSurfaceSecondary,
            ),
            dataRowColor: WidgetStateProperty.all(Colors.transparent),
            border: TableBorder(
              horizontalInside: BorderSide(
                color: context.themeDivider.withValues(alpha: 0.5),
                width: 0.5,
              ),
            ),
            columns: const [
              DataColumn(label: Text('Tipo', style: AppTypography.labelLarge)),
              DataColumn(
                label: Text('PerÃ­odo', style: AppTypography.labelLarge),
              ),
              DataColumn(
                label: Text('Receita', style: AppTypography.labelLarge),
                numeric: true,
              ),
              DataColumn(
                label: Text('Pedidos', style: AppTypography.labelLarge),
                numeric: true,
              ),
              DataColumn(label: Text('AÃ§Ãµes', style: AppTypography.labelLarge)),
            ],
            rows:
                sorted.map((r) {
                  final tipoLabel =
                      r.tipo == RelatorioTipo.diario.value
                          ? 'DiÃ¡rio'
                          : r.tipo == RelatorioTipo.semanal.value
                          ? 'Semanal'
                          : r.tipo == RelatorioTipo.mensal.value
                          ? 'Mensal'
                          : r.tipo;
                  return DataRow(
                    cells: [
                      DataCell(_buildTipoChip(tipoLabel)),
                      DataCell(
                        Text(
                          '${AppDateUtils.fromStorageToBR(r.dataInicio)} a ${AppDateUtils.fromStorageToBR(r.dataFim)}',
                          style: AppTypography.bodySmall,
                        ),
                      ),
                      DataCell(
                        Text(
                          currencyFormat.format(r.receitaTotal),
                          style: AppTypography.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.moduleRelatorios,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          '${r.totalPedidos}',
                          style: AppTypography.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.visibility_rounded,
                                size: 18,
                              ),
                              color: context.themeTextSecondary,
                              onPressed:
                                  () => _detalhesRelatorio(r, currencyFormat),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_rounded, size: 18),
                              color: AppColors.error.withValues(alpha: 0.7),
                              onPressed: () => _confirmDelete(r),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileList(List<Relatorio> sorted, NumberFormat currencyFormat) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: AppSpacing.horizontalPadding,
      itemCount: sorted.length,
      itemBuilder:
          (context, index) =>
              _buildRelatorioCard(sorted[index], currencyFormat),
    );
  }

  Widget _buildTipoChip(String label) {
    final color =
        label == 'DiÃ¡rio'
            ? AppColors.info
            : label == 'Semanal'
            ? AppColors.warning
            : AppColors.success;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: AppRadius.chipBorder,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildRelatorioCard(Relatorio relatorio, NumberFormat currencyFormat) {
    final tipoLabel =
        relatorio.tipo == RelatorioTipo.diario.value
            ? 'DiÃ¡rio'
            : relatorio.tipo == RelatorioTipo.semanal.value
            ? 'Semanal'
            : relatorio.tipo == RelatorioTipo.mensal.value
            ? 'Mensal'
            : relatorio.tipo;

    return PremiumCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      onTap: () => _detalhesRelatorio(relatorio, currencyFormat),
      padding: AppSpacing.cardPadding,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.moduleRelatorios.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.smallWidget),
            ),
            child: const Icon(
              Icons.bar_chart_rounded,
              size: 22,
              color: AppColors.moduleRelatorios,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    _buildTipoChip(tipoLabel),
                    Text(
                      currencyFormat.format(relatorio.receitaTotal),
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.moduleRelatorios,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 12,
                      color: context.themeTextTertiary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${AppDateUtils.fromStorageToBR(relatorio.dataInicio)} a ${AppDateUtils.fromStorageToBR(relatorio.dataFim)}',
                      style: AppTypography.caption.copyWith(
                        color: context.themeTextSecondary,
                      ),
                    ),
                    Text(
                      AppDateUtils.formatDateTimeBR(relatorio.createdAt),
                      style: AppTypography.caption.copyWith(
                        color: context.themeTextTertiary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (relatorio.tipo == 'fechamento_caixa')
            IconButton(
              tooltip: 'RelatÃ³rio automÃ¡tico preservado',
              onPressed: null,
              icon: const Icon(Icons.lock_outline_rounded),
            )
          else
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert_rounded,
                color: context.themeTextSecondary,
              ),
              onSelected: (v) {
                if (v == 'excluir') {
                  _confirmDelete(relatorio);
                }
              },
              itemBuilder:
                  (_) => [
                    const PopupMenuItem(
                      value: 'excluir',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_rounded,
                            size: 18,
                            color: AppColors.error,
                          ),
                          SizedBox(width: AppSpacing.md),
                          Text(
                            'Excluir',
                            style: TextStyle(color: AppColors.error),
                          ),
                        ],
                      ),
                    ),
                  ],
            ),
        ],
      ),
    );
  }

  Future<void> _gerarRelatorio(BuildContext context) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const GerarRelatorioFormPage()),
    );
    if (result == true && mounted) {
      ref.invalidate(relatoriosListProvider);
    }
  }

  void _detalhesRelatorio(Relatorio relatorio, NumberFormat currencyFormat) {
    final detalhes = _decodeDetalhes(relatorio);
    showDialog(
      context: context,
      builder:
          (ctx) => Dialog(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            child: SingleChildScrollView(
              child: Container(
                padding: AppSpacing.cardPaddingXxl,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.dialogBorder,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [ctx.themeCardElevated, ctx.themeCard],
                  ),
                  border: Border.all(color: context.themeBorderSubtle),
                  boxShadow: AppShadows.cardElevated,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.moduleRelatorios.withValues(
                              alpha: 0.15,
                            ),
                            borderRadius: BorderRadius.circular(
                              AppRadius.smallWidget,
                            ),
                          ),
                          child: const Icon(
                            Icons.bar_chart_rounded,
                            color: AppColors.moduleRelatorios,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Text(
                          'Detalhes do RelatÃ³rio',
                          style: AppTypography.titleLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _buildDetalheLinha('Tipo', relatorio.tipo),
                    _buildDetalheLinha(
                      'PerÃ­odo',
                      '${AppDateUtils.fromStorageToBR(relatorio.dataInicio)} a ${AppDateUtils.fromStorageToBR(relatorio.dataFim)}',
                    ),
                    _buildDetalheLinha(
                      'ResponsÃ¡vel',
                      relatorio.filtroEcM == null
                          ? 'Geral'
                          : relatorio.filtroEcM == ProdutoTipo.ec.value
                          ? 'Edson Cesar'
                          : 'MÃ¡rcia',
                    ),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildDetalheLinha(
                      'Receita Total',
                      currencyFormat.format(relatorio.receitaTotal),
                    ),
                    _buildDetalheLinha(
                      'Total de Pedidos',
                      '${relatorio.totalPedidos}',
                    ),
                    _buildDetalheLinha(
                      'Produtos Vendidos',
                      '${relatorio.produtosVendidos}',
                    ),
                    if (relatorio.ticketMedio > 0)
                      _buildDetalheLinha(
                        'Ticket MÃ©dio',
                        currencyFormat.format(relatorio.ticketMedio),
                      ),
                    _buildDetalheLinha(
                      'Descontos concedidos',
                      currencyFormat.format(
                        _numeroDetalhe(detalhes, 'descontos'),
                      ),
                    ),
                    _buildDetalheLinha(
                      'Custo dos produtos',
                      currencyFormat.format(
                        _numeroDetalhe(detalhes, 'custoProdutos'),
                      ),
                    ),
                    _buildDetalheLinha(
                      'Despesas consideradas',
                      currencyFormat.format(
                        _numeroDetalhe(detalhes, 'despesasConsideradas'),
                      ),
                    ),
                    _buildDetalheLinha(
                      'Lucro',
                      currencyFormat.format(relatorio.lucroEstimado),
                    ),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildDetalheLinha(
                      'Pix',
                      currencyFormat.format(
                        _numeroDetalhe(detalhes, 'receitaPix'),
                      ),
                    ),
                    _buildDetalheLinha(
                      'CartÃ£o',
                      currencyFormat.format(
                        _numeroDetalhe(detalhes, 'receitaCartao'),
                      ),
                    ),
                    _buildDetalheLinha(
                      'Dinheiro lÃ­quido',
                      currencyFormat.format(
                        _numeroDetalhe(detalhes, 'receitaDinheiro'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PremiumButton(
                      label: 'Fechar',
                      onPressed: () => Navigator.of(ctx).pop(),
                      isSmall: true,
                      customColor: AppColors.moduleRelatorios,
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Widget _buildDetalheLinha(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: context.themeTextSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.bodySmall.copyWith(
                color: context.themeTextPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(Relatorio relatorio) async {
    final confirm = await PremiumDialog.show(
      context: context,
      title: 'Excluir RelatÃ³rio',
      message: 'Deseja excluir este relatÃ³rio permanentemente?',
      confirmLabel: 'Excluir',
      icon: Icons.delete_outline_rounded,
      confirmColor: AppColors.error,
      isDanger: true,
    );
    if (confirm == true && mounted) {
      try {
        await ref
            .read(relatorioRepositoryProvider)
            .deleteRelatorio(relatorio.id);
        ref.invalidate(relatoriosListProvider);
        if (mounted) {
          AnimatedSnackBar.show(
            context: context,
            message: 'RelatÃ³rio excluÃ­do com sucesso!',
            icon: Icons.check_rounded,
            color: AppColors.success,
          );
        }
      } catch (e) {
        if (mounted) {
          PremiumDialog.show(
            context: context,
            title: 'Erro',
            message: '$e',
            icon: Icons.error_outline_rounded,
            confirmColor: AppColors.error,
            isDanger: true,
          );
        }
      }
    }
  }
}

// ===== GERAR RELATORIO FORM PAGE =====

class GerarRelatorioFormPage extends ConsumerStatefulWidget {
  const GerarRelatorioFormPage({super.key});

  @override
  ConsumerState<GerarRelatorioFormPage> createState() =>
      _GerarRelatorioFormPageState();
}

class _GerarRelatorioFormPageState
    extends ConsumerState<GerarRelatorioFormPage> {
  String _tipo = RelatorioTipo.diario.value;
  String? _responsavel;
  late TextEditingController _dataInicioController;
  late TextEditingController _dataFimController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dataInicioController = TextEditingController(
      text: AppDateUtils.formatBR(now),
    );
    _dataFimController = TextEditingController(
      text: AppDateUtils.formatBR(now),
    );
  }

  @override
  void dispose() {
    _dataInicioController.dispose();
    _dataFimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Gerar RelatÃ³rio'),
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeroHeader(
              title: 'Novo RelatÃ³rio',
              subtitle: 'Selecione o tipo e perÃ­odo desejado',
              icon: Icons.add_chart_rounded,
              gradient: AppColors.gradientCyan,
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionTitle(
              title: 'Tipo de RelatÃ³rio',
              icon: Icons.category_rounded,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                PremiumChip(
                  label: 'DiÃ¡rio',
                  icon: Icons.today_rounded,
                  isSelected: _tipo == RelatorioTipo.diario.value,
                  selectedColor: AppColors.moduleRelatorios,
                  onTap:
                      () => setState(() => _tipo = RelatorioTipo.diario.value),
                ),
                PremiumChip(
                  label: 'Semanal',
                  icon: Icons.date_range_rounded,
                  isSelected: _tipo == RelatorioTipo.semanal.value,
                  selectedColor: AppColors.moduleRelatorios,
                  onTap:
                      () => setState(() => _tipo = RelatorioTipo.semanal.value),
                ),
                PremiumChip(
                  label: 'Mensal',
                  icon: Icons.calendar_month_rounded,
                  isSelected: _tipo == RelatorioTipo.mensal.value,
                  selectedColor: AppColors.moduleRelatorios,
                  onTap:
                      () => setState(() => _tipo = RelatorioTipo.mensal.value),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SectionTitle(
              title: 'ResponsÃ¡vel financeiro',
              icon: Icons.groups_rounded,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                PremiumChip(
                  label: 'Geral',
                  icon: Icons.all_inclusive_rounded,
                  isSelected: _responsavel == null,
                  selectedColor: AppColors.moduleRelatorios,
                  onTap: () => setState(() => _responsavel = null),
                ),
                PremiumChip(
                  label: 'Edson Cesar',
                  icon: Icons.person_rounded,
                  isSelected: _responsavel == ProdutoTipo.ec.value,
                  selectedColor: AppColors.primary,
                  onTap:
                      () => setState(() => _responsavel = ProdutoTipo.ec.value),
                ),
                PremiumChip(
                  label: 'MÃ¡rcia',
                  icon: Icons.person_outline_rounded,
                  isSelected: _responsavel == ProdutoTipo.m.value,
                  selectedColor: AppColors.secondary,
                  onTap:
                      () => setState(() => _responsavel = ProdutoTipo.m.value),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionTitle(title: 'PerÃ­odo', icon: Icons.date_range_rounded),
            const SizedBox(height: AppSpacing.md),
            PremiumTextField(
              label: 'Data InÃ­cio',
              controller: _dataInicioController,
              prefixIcon: Icons.calendar_today_rounded,
              suffixIcon: Icons.date_range_rounded,
              onSuffixTap: () => _pickDate(_dataInicioController),
            ),
            const SizedBox(height: AppSpacing.md),
            PremiumTextField(
              label: 'Data Fim',
              controller: _dataFimController,
              prefixIcon: Icons.calendar_today_rounded,
              suffixIcon: Icons.date_range_rounded,
              onSuffixTap: () => _pickDate(_dataFimController),
            ),
            const SizedBox(height: AppSpacing.xxxl),
            PremiumButton(
              label: _isSaving ? 'Gerando' : 'Gerar RelatÃ³rio',
              icon: Icons.add_chart_rounded,
              isLoading: _isSaving,
              customColor: AppColors.moduleRelatorios,
              onPressed: _isSaving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date != null) {
      controller.text = AppDateUtils.formatBR(date);
    }
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      final dataInicio = AppDateUtils.tryParseBR(
        _dataInicioController.text.trim(),
      );
      final dataFim = AppDateUtils.tryParseBR(_dataFimController.text.trim());
      if (dataInicio == null || dataFim == null) {
        throw const FormatException('Informe as datas no formato dd/mm/aaaa.');
      }
      await ref
          .read(relatorioRepositoryProvider)
          .gerarRelatorio(
            _tipo,
            AppDateUtils.formatStorage(dataInicio),
            AppDateUtils.formatStorage(dataFim),
            filtroEcM: _responsavel,
          );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        PremiumDialog.show(
          context: context,
          title: 'Erro',
          message: '$e',
          icon: Icons.error_outline_rounded,
          confirmColor: AppColors.error,
          isDanger: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

// ===== CHART PAINTERS =====

class _LineChartPainter extends CustomPainter {
  final List<double> points;
  final Color lineColor;
  final Color fillColor;

  _LineChartPainter({
    required this.points,
    required this.lineColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final paint =
        Paint()
          ..color = lineColor
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

    final fillPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [fillColor, fillColor.withValues(alpha: 0.0)],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();
    final fillPath = Path();
    final dx = size.width / (points.length - 1);
    final maxVal = points.reduce(max);
    final minVal = points.reduce(min);
    final range = maxVal - minVal > 0 ? maxVal - minVal : 1.0;

    for (var i = 0; i < points.length; i++) {
      final x = i * dx;
      final y =
          size.height -
          ((points[i] - minVal) / range) * (size.height - 20) -
          10;
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        final prevX = (i - 1) * dx;
        final prevY =
            size.height -
            ((points[i - 1] - minVal) / range) * (size.height - 20) -
            10;
        final ctrlX = (prevX + x) / 2;
        path.cubicTo(ctrlX, prevY, ctrlX, y, x, y);
        fillPath.cubicTo(ctrlX, prevY, ctrlX, y, x, y);
      }
    }

    fillPath.lineTo((points.length - 1) * dx, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);

    for (var i = 0; i < points.length; i++) {
      final x = i * dx;
      final y =
          size.height -
          ((points[i] - minVal) / range) * (size.height - 20) -
          10;
      canvas.drawCircle(Offset(x, y), 3, Paint()..color = lineColor);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      points != oldDelegate.points;
}

class _BarChartPainter extends CustomPainter {
  final List<double> values;
  final Color barColor;

  _BarChartPainter({required this.values, required this.barColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final maxVal = values.reduce(max);
    final minVal = values.reduce(min);
    final range = maxVal - minVal > 0 ? maxVal - minVal : 1.0;
    final barWidth = size.width / (values.length * 1.8);
    final gap = size.width / (values.length * 1.8) * 0.8;

    for (var i = 0; i < values.length; i++) {
      final x = i * (barWidth + gap) + gap / 2;
      final barHeight = ((values[i] - minVal) / range) * (size.height - 10);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, size.height - barHeight, barWidth, barHeight),
        const Radius.circular(4),
      );

      final paint =
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [barColor, barColor.withValues(alpha: 0.6)],
            ).createShader(
              Rect.fromLTWH(x, size.height - barHeight, barWidth, barHeight),
            );

      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      values != oldDelegate.values;
}

