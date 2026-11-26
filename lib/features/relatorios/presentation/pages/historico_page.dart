import 'dart:math' show max, min, pi;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:bar_manager/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'package:intl/intl.dart';

class HistoricoPage extends ConsumerStatefulWidget {
  const HistoricoPage({super.key});

  @override
  ConsumerState<HistoricoPage> createState() => _HistoricoPageState();
}

class _HistoricoPageState extends ConsumerState<HistoricoPage> {
  String _viewMode = 'Semanal';
  int _selectedWeek = -1;
  bool _showCharts = false;

  final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'AnÃ¡lise HistÃ³rica',
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(bottom: AppSpacing.huge + 52),
        child: Column(
          children: [
            _buildViewToggle(),
            const SizedBox(height: AppSpacing.md),
            if (_viewMode == 'Semanal')
              _buildSemanalView()
            else
              _buildMensalView(),
          ],
        ),
      ),
    );
  }

  Widget _buildViewToggle() {
    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: Row(
        children: [
          Expanded(
            child: PremiumChip(
              label: 'Semanal',
              icon: Icons.date_range_rounded,
              isSelected: _viewMode == 'Semanal',
              selectedColor: AppColors.moduleRelatorios,
              onTap:
                  () => setState(() {
                    _viewMode = 'Semanal';
                    _selectedWeek = -1;
                  }),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: PremiumChip(
              label: 'Mensal',
              icon: Icons.calendar_month_rounded,
              isSelected: _viewMode == 'Mensal',
              selectedColor: AppColors.moduleRelatorios,
              onTap:
                  () => setState(() {
                    _viewMode = 'Mensal';
                    _selectedWeek = -1;
                  }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSemanalView() {
    final historicoAsync = ref.watch(historicoSemanalProvider);

    return historicoAsync.when(
      loading:
          () =>
              const SizedBox(height: 400, child: Center(child: LoadingView())),
      error:
          (e, _) => EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Erro ao carregar',
            message: '$e',
          ),
      data: (historico) {
        if (historico.dias.isEmpty) {
          return _buildEmptyState();
        }
        return _buildHistoricoContent(
          dias: historico.dias,
          receitaTotal: historico.receitaTotal,
          custoTotal: historico.custoTotal,
          despesasTotal: historico.despesasTotal,
          lucroTotal: historico.lucroTotal,
          totalPedidos: historico.totalPedidos,
          ticketMedio: historico.ticketMedio,
          receitaPorSemana: null,
        );
      },
    );
  }

  Widget _buildMensalView() {
    final now = DateTime.now();
    final params = (ano: now.year, mes: now.month);
    final historicoAsync = ref.watch(historicoMensalProvider(params));

    return historicoAsync.when(
      loading:
          () =>
              const SizedBox(height: 400, child: Center(child: LoadingView())),
      error:
          (e, _) => EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Erro ao carregar',
            message: '$e',
          ),
      data: (historico) {
        if (historico.dias.isEmpty) {
          return _buildEmptyState();
        }
        final diasExibidos =
            _selectedWeek < 0
                ? historico.dias
                : historico.dias.where((dia) {
                  final data = AppDateUtils.tryParseStorage(dia.data);
                  return data != null && ((data.day - 1) ~/ 7) == _selectedWeek;
                }).toList();
        final receita = diasExibidos.fold(
          0.0,
          (soma, dia) => soma + dia.receita,
        );
        final custo = diasExibidos.fold(0.0, (soma, dia) => soma + dia.custo);
        final despesas = diasExibidos.fold(
          0.0,
          (soma, dia) => soma + dia.despesas,
        );
        final lucro = diasExibidos.fold(0.0, (soma, dia) => soma + dia.lucro);
        final pedidos = diasExibidos.fold(0, (soma, dia) => soma + dia.pedidos);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildWeekSelector(historico.receitaPorSemana),
            _buildHistoricoContent(
              dias: diasExibidos,
              receitaTotal: receita,
              custoTotal: custo,
              despesasTotal: despesas,
              lucroTotal: lucro,
              totalPedidos: pedidos,
              ticketMedio: pedidos > 0 ? receita / pedidos : 0,
              receitaPorSemana: historico.receitaPorSemana,
            ),
          ],
        );
      },
    );
  }

  Widget _buildWeekSelector(Map<String, double> receitaPorSemana) {
    if (receitaPorSemana.isEmpty) return const SizedBox.shrink();
    final weeks = receitaPorSemana.keys.toList();

    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(title: 'Semanas', icon: Icons.view_week_rounded),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: PremiumChip(
                    label: 'MÃªs inteiro',
                    isSelected: _selectedWeek < 0,
                    selectedColor: AppColors.moduleRelatorios,
                    onTap: () => setState(() => _selectedWeek = -1),
                  ),
                ),
                ...List.generate(weeks.length, (i) {
                  final isSelected = _selectedWeek == i;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: PremiumChip(
                      label: 'Semana ${i + 1}',
                      isSelected: isSelected,
                      selectedColor: AppColors.moduleRelatorios,
                      onTap: () => setState(() => _selectedWeek = i),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxxl),
      child: EmptyState(
        icon: Icons.history_rounded,
        title: 'Sem dados histÃ³ricos',
        message:
            'Aguarde a coleta de dados para visualizar a anÃ¡lise histÃ³rica.',
      ),
    );
  }

  Widget _buildHistoricoContent({
    required List<KpiDiario> dias,
    required double receitaTotal,
    required double custoTotal,
    required double despesasTotal,
    required double lucroTotal,
    required int totalPedidos,
    required double ticketMedio,
    required Map<String, double>? receitaPorSemana,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSummaryCards(
          receitaTotal: receitaTotal,
          custoTotal: custoTotal,
          despesasTotal: despesasTotal,
          lucroTotal: lucroTotal,
          ticketMedio: ticketMedio,
          totalPedidos: totalPedidos,
        ),
        const SizedBox(height: AppSpacing.md),
        Padding(
          padding: AppSpacing.horizontalPadding,
          child: OutlinedButton.icon(
            onPressed: () => setState(() => _showCharts = !_showCharts),
            icon: Icon(
              _showCharts
                  ? Icons.expand_less_rounded
                  : Icons.query_stats_rounded,
            ),
            label: Text(
              _showCharts ? 'Ocultar grÃ¡ficos' : 'Ver evoluÃ§Ã£o e composiÃ§Ã£o',
            ),
          ),
        ),
        if (_showCharts) ...[
          const SizedBox(height: AppSpacing.md),
          _buildBarChartSection(dias),
          const SizedBox(height: AppSpacing.md),
          _buildLineChartSection(dias),
          const SizedBox(height: AppSpacing.md),
          _buildDonutChartSection(
            receitaTotal,
            custoTotal + despesasTotal,
            lucroTotal,
          ),
          if (receitaPorSemana != null && receitaPorSemana.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _buildWeeklyBreakdown(receitaPorSemana),
          ],
        ],
      ],
    );
  }

  Widget _buildSummaryCards({
    required double receitaTotal,
    required double custoTotal,
    required double despesasTotal,
    required double lucroTotal,
    required double ticketMedio,
    required int totalPedidos,
  }) {
    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          final crossAxisCount =
              constraints.maxWidth > 700
                  ? 4
                  : constraints.maxWidth >= 360 && textScale <= 1.3
                  ? 2
                  : 1;
          return GridView.builder(
            itemCount: 6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              mainAxisExtent: textScale > 1.3 ? 280 : 170,
            ),
            itemBuilder:
                (context, index) =>
                    [
                      MetricCard(
                        title: 'Receita Total',
                        value: currencyFormat.format(receitaTotal),
                        icon: Icons.attach_money_rounded,
                        color: AppColors.success,
                      ),
                      MetricCard(
                        title: 'Custo vendido',
                        value: currencyFormat.format(custoTotal),
                        icon: Icons.inventory_2_rounded,
                        color: AppColors.warning,
                      ),
                      MetricCard(
                        title: 'Despesas',
                        value: currencyFormat.format(despesasTotal),
                        icon: Icons.money_off_rounded,
                        color: AppColors.error,
                      ),
                      MetricCard(
                        title: 'Lucro Total',
                        value: currencyFormat.format(lucroTotal),
                        icon: Icons.trending_up_rounded,
                        color:
                            lucroTotal >= 0
                                ? AppColors.moduleRelatorios
                                : AppColors.error,
                        comparison: lucroTotal >= 0 ? 'Positivo' : 'Negativo',
                        isComparisonPositive: lucroTotal >= 0,
                      ),
                      MetricCard(
                        title: 'Pedidos',
                        value: '$totalPedidos',
                        icon: Icons.receipt_long_rounded,
                        color: AppColors.info,
                      ),
                      MetricCard(
                        title: 'Ticket MÃ©dio',
                        value: currencyFormat.format(ticketMedio),
                        icon: Icons.receipt_long_rounded,
                        color: AppColors.warning,
                      ),
                    ][index],
          );
        },
      ),
    );
  }

  Widget _buildBarChartSection(List<KpiDiario> dias) {
    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: ChartCard(
        title: 'Receita vs saÃ­das por dia',
        icon: Icons.bar_chart_rounded,
        color: AppColors.moduleRelatorios,
        height: 220,
        chart: CustomPaint(
          size: const Size(double.infinity, 220),
          painter: _BarChartPainter(
            receitas: dias.map((d) => d.receita).toList(),
            despesas: dias.map((d) => d.custo + d.despesas).toList(),
            labels:
                dias.map((d) {
                  final date = AppDateUtils.tryParseStorage(d.data);
                  if (date == null) return d.data;
                  return AppDateUtils.formatMonthDay(date);
                }).toList(),
            receitaColor: AppColors.success,
            despesaColor: AppColors.warning,
          ),
        ),
      ),
    );
  }

  Widget _buildLineChartSection(List<KpiDiario> dias) {
    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: ChartCard(
        title: 'Lucro por Dia',
        icon: Icons.show_chart_rounded,
        color: AppColors.moduleRelatorios,
        height: 220,
        chart: CustomPaint(
          size: const Size(double.infinity, 220),
          painter: _LucroLineChartPainter(
            values: dias.map((d) => d.lucro).toList(),
            labels:
                dias.map((d) {
                  final date = AppDateUtils.tryParseStorage(d.data);
                  if (date == null) return d.data;
                  return AppDateUtils.formatMonthDay(date);
                }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildDonutChartSection(
    double receitaTotal,
    double despesasTotal,
    double lucroTotal,
  ) {
    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: ChartCard(
        title: 'Receita x custos e despesas',
        icon: Icons.pie_chart_rounded,
        color: AppColors.moduleRelatorios,
        height: 220,
        chart: CustomPaint(
          size: const Size(double.infinity, 220),
          painter: _DonutChartPainter(
            receita: receitaTotal,
            despesas: despesasTotal,
            lucro: lucroTotal,
            receitaColor: AppColors.success,
            despesaColor: AppColors.error,
            currencyFormat: currencyFormat,
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyBreakdown(Map<String, double> receitaPorSemana) {
    final entries = receitaPorSemana.entries.toList();
    if (entries.isEmpty) return const SizedBox.shrink();
    final maxVal = entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: 'Receita por Semana',
            icon: Icons.view_week_rounded,
          ),
          const SizedBox(height: AppSpacing.sm),
          PremiumCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(entries.length, (i) {
                final entry = entries[i];
                final fraction = maxVal > 0 ? entry.value / maxVal : 0.0;
                final isSelected = _selectedWeek == i;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 28,
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? AppColors.moduleRelatorios
                                  : AppColors.textTertiary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      SizedBox(
                        width: 70,
                        child: Text(
                          'Semana ${i + 1}',
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                            color:
                                isSelected
                                    ? context.themeTextPrimary
                                    : context.themeTextSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: AppRadius.badgeBorder,
                          child: SizedBox(
                            height: 10,
                            child: LinearProgressIndicator(
                              value: fraction,
                              backgroundColor: context.themeSurfaceTertiary,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isSelected
                                    ? AppColors.moduleRelatorios
                                    : AppColors.info,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      SizedBox(
                        width: 80,
                        child: Text(
                          currencyFormat.format(entry.value),
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                            color: context.themeTextPrimary,
                          ),
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// ===== CHART PAINTERS =====

class _BarChartPainter extends CustomPainter {
  final List<double> receitas;
  final List<double> despesas;
  final List<String> labels;
  final Color receitaColor;
  final Color despesaColor;

  _BarChartPainter({
    required this.receitas,
    required this.despesas,
    required this.labels,
    required this.receitaColor,
    required this.despesaColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (receitas.isEmpty) return;

    final allValues = [...receitas, ...despesas];
    final maxVal = allValues.isNotEmpty ? allValues.reduce(max) : 1.0;
    final chartHeight = size.height - 32;
    final chartWidth = size.width - 16;
    final groupCount = receitas.length;
    final groupWidth = chartWidth / groupCount;
    final barWidth = groupWidth * 0.3;

    final gridPaint =
        Paint()
          ..color = const Color(0xFF333333).withValues(alpha: 0.3)
          ..strokeWidth = 0.5;

    for (var i = 0; i <= 4; i++) {
      final y = 8 + chartHeight - (i / 4) * chartHeight;
      canvas.drawLine(Offset(8, y), Offset(size.width - 8, y), gridPaint);
    }

    final gridLinePaint =
        Paint()
          ..color = const Color(0xFF333333).withValues(alpha: 0.2)
          ..strokeWidth = 0.5;

    for (var i = 0; i < groupCount; i++) {
      final x = 8 + i * groupWidth + groupWidth / 2;
      canvas.drawLine(Offset(x, 8), Offset(x, chartHeight + 8), gridLinePaint);
    }

    for (var i = 0; i < groupCount; i++) {
      final groupX = 8 + i * groupWidth + groupWidth / 2;

      final receitaH = maxVal > 0 ? (receitas[i] / maxVal) * chartHeight : 0.0;
      final receitaRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          groupX - barWidth - 1,
          chartHeight + 8 - receitaH,
          barWidth,
          receitaH,
        ),
        const Radius.circular(3),
      );
      final receitaPaint =
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [receitaColor, receitaColor.withValues(alpha: 0.6)],
            ).createShader(
              Rect.fromLTWH(
                groupX - barWidth - 1,
                chartHeight + 8 - receitaH,
                barWidth,
                receitaH,
              ),
            );
      canvas.drawRRect(receitaRect, receitaPaint);

      final despesaH = maxVal > 0 ? (despesas[i] / maxVal) * chartHeight : 0.0;
      final despesaRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          groupX + 1,
          chartHeight + 8 - despesaH,
          barWidth,
          despesaH,
        ),
        const Radius.circular(3),
      );
      final despesaPaint =
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [despesaColor, despesaColor.withValues(alpha: 0.6)],
            ).createShader(
              Rect.fromLTWH(
                groupX + 1,
                chartHeight + 8 - despesaH,
                barWidth,
                despesaH,
              ),
            );
      canvas.drawRRect(despesaRect, despesaPaint);

      if (labels.length > i) {
        final labelPainter = TextPainter(
          textDirection: ui.TextDirection.ltr,
          text: TextSpan(
            text: labels[i],
            style: const TextStyle(fontSize: 9, color: Color(0xFF6B7280)),
          ),
        )..layout();
        labelPainter.paint(
          canvas,
          Offset(groupX - labelPainter.width / 2, chartHeight + 14),
        );
      }
    }

    final receitaBox = Paint()..color = receitaColor;
    final despesaBox = Paint()..color = despesaColor;
    final legendY = size.height - 6;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(8, legendY - 6, 8, 8),
        const Radius.circular(2),
      ),
      receitaBox,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(50, legendY - 6, 8, 8),
        const Radius.circular(2),
      ),
      despesaBox,
    );

    final receitaLabel = TextPainter(
      textDirection: ui.TextDirection.ltr,
      text: const TextSpan(
        text: 'Receita',
        style: TextStyle(fontSize: 9, color: Color(0xFFA1A1AA)),
      ),
    )..layout();
    receitaLabel.paint(canvas, Offset(20, legendY - 8));

    final despesaLabel = TextPainter(
      textDirection: ui.TextDirection.ltr,
      text: const TextSpan(
        text: 'SaÃ­das',
        style: TextStyle(fontSize: 9, color: Color(0xFFA1A1AA)),
      ),
    )..layout();
    despesaLabel.paint(canvas, Offset(62, legendY - 8));
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      receitas != oldDelegate.receitas || despesas != oldDelegate.despesas;
}

class _LucroLineChartPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;

  _LucroLineChartPainter({required this.values, required this.labels});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final chartHeight = size.height - 40;
    final chartWidth = size.width - 16;
    final dx = chartWidth / (values.length - 1 > 0 ? values.length - 1 : 1);

    final maxVal = values.isNotEmpty ? values.reduce(max) : 0.0;
    final minVal = values.isNotEmpty ? values.reduce(min) : 0.0;
    final range = maxVal - minVal;
    final effectiveRange = range > 0 ? range : 1.0;

    final gridPaint =
        Paint()
          ..color = const Color(0xFF333333).withValues(alpha: 0.3)
          ..strokeWidth = 0.5;

    for (var i = 0; i <= 4; i++) {
      final y = 8 + chartHeight - (i / 4) * chartHeight;
      canvas.drawLine(Offset(8, y), Offset(size.width - 8, y), gridPaint);
    }

    double yForValue(double val) {
      final normalized = (val - minVal) / effectiveRange;
      return 8 + chartHeight - normalized * chartHeight;
    }

    final zeroY = yForValue(0);

    final linePaint =
        Paint()
          ..color = AppColors.moduleRelatorios
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final dots = <Offset>[];

    for (var i = 0; i < values.length; i++) {
      final x = 8 + i * dx;
      final y = yForValue(values[i]);
      dots.add(Offset(x, y));

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        final prevX = 8 + (i - 1) * dx;
        final prevY = yForValue(values[i - 1]);
        final ctrlX = (prevX + x) / 2;
        path.cubicTo(ctrlX, prevY, ctrlX, y, x, y);
      }
    }

    final positivePath = Path();
    final negativePath = Path();

    for (var i = 0; i < values.length; i++) {
      final x = 8 + i * dx;
      final y = yForValue(values[i]);
      final yClamped = y < zeroY ? y : zeroY;
      final yClampedNeg = y > zeroY ? y : zeroY;

      if (i == 0) {
        positivePath.moveTo(x, yClamped);
        negativePath.moveTo(x, yClampedNeg);
      } else {
        final prevX = 8 + (i - 1) * dx;
        final prevY = yForValue(values[i - 1]);
        final ctrlX = (prevX + x) / 2;

        positivePath.cubicTo(
          ctrlX,
          prevY < zeroY ? prevY : zeroY,
          ctrlX,
          yClamped,
          x,
          yClamped,
        );
        negativePath.cubicTo(
          ctrlX,
          prevY > zeroY ? prevY : zeroY,
          ctrlX,
          yClampedNeg,
          x,
          yClampedNeg,
        );
      }
    }

    positivePath.lineTo(8 + (values.length - 1) * dx, zeroY);
    positivePath.close();
    negativePath.lineTo(8 + (values.length - 1) * dx, zeroY);
    negativePath.close();

    final positiveFillPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.success.withValues(alpha: 0.25),
              AppColors.success.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final negativeFillPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              AppColors.error.withValues(alpha: 0.25),
              AppColors.error.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(positivePath, positiveFillPaint);
    canvas.drawPath(negativePath, negativeFillPaint);
    canvas.drawPath(path, linePaint);

    for (var i = 0; i < dots.length; i++) {
      final dotColor = values[i] >= 0 ? AppColors.success : AppColors.error;
      canvas.drawCircle(dots[i], 4, Paint()..color = dotColor);
      canvas.drawCircle(dots[i], 2, Paint()..color = const Color(0xFFFFFFFF));

      final valPainter = TextPainter(
        textDirection: ui.TextDirection.ltr,
        text: TextSpan(
          text: _currencyFormatShort(values[i]),
          style: TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w600,
            color: dotColor,
          ),
        ),
      )..layout();
      valPainter.paint(
        canvas,
        Offset(dots[i].dx - valPainter.width / 2, dots[i].dy - 16),
      );
    }

    if (labels.isNotEmpty) {
      final labelStep = labels.length > 7 ? (labels.length / 7).ceil() : 1;
      for (var i = 0; i < labels.length; i += labelStep) {
        final x = 8 + i * dx;
        final labelPainter = TextPainter(
          textDirection: ui.TextDirection.ltr,
          text: TextSpan(
            text: labels[i],
            style: const TextStyle(fontSize: 9, color: Color(0xFF6B7280)),
          ),
        )..layout();
        labelPainter.paint(
          canvas,
          Offset(x - labelPainter.width / 2, chartHeight + 14),
        );
      }
    }
  }

  String _currencyFormatShort(double value) {
    final absVal = value.abs();
    if (absVal >= 1000) {
      return '${value < 0 ? '-' : ''}R\$${(absVal / 1000).toStringAsFixed(1)}k';
    }
    return '${value < 0 ? '-' : ''}R\$${absVal.toStringAsFixed(0)}';
  }

  @override
  bool shouldRepaint(covariant _LucroLineChartPainter oldDelegate) =>
      values != oldDelegate.values;
}

class _DonutChartPainter extends CustomPainter {
  final double receita;
  final double despesas;
  final double lucro;
  final Color receitaColor;
  final Color despesaColor;
  final NumberFormat currencyFormat;

  _DonutChartPainter({
    required this.receita,
    required this.despesas,
    required this.lucro,
    required this.receitaColor,
    required this.despesaColor,
    required this.currencyFormat,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = receita + despesas;
    if (total == 0) return;

    final center = Offset(size.width / 2, size.height / 2 - 10);
    final outerRadius = min(size.width, size.height) / 2 - 24;
    final innerRadius = outerRadius * 0.6;

    final receitaAngle = (receita / total) * 2 * pi;
    final despesasAngle = (despesas / total) * 2 * pi;

    final receitaPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [receitaColor, receitaColor.withValues(alpha: 0.7)],
          ).createShader(Rect.fromCircle(center: center, radius: outerRadius))
          ..style = PaintingStyle.stroke
          ..strokeWidth = outerRadius - innerRadius
          ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: (outerRadius + innerRadius) / 2),
      -pi / 2,
      receitaAngle,
      false,
      receitaPaint,
    );

    final despesaPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [despesaColor, despesaColor.withValues(alpha: 0.7)],
          ).createShader(Rect.fromCircle(center: center, radius: outerRadius))
          ..style = PaintingStyle.stroke
          ..strokeWidth = outerRadius - innerRadius
          ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: (outerRadius + innerRadius) / 2),
      -pi / 2 + receitaAngle,
      despesasAngle,
      false,
      despesaPaint,
    );

    final lucroPainter = TextPainter(
      textDirection: ui.TextDirection.ltr,
      text: TextSpan(
        text: currencyFormat.format(lucro),
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Color(0xFFFFFFFF),
        ),
      ),
    )..layout();
    lucroPainter.paint(
      canvas,
      Offset(center.dx - lucroPainter.width / 2, center.dy - 10),
    );

    final labelPainter = TextPainter(
      textDirection: ui.TextDirection.ltr,
      text: const TextSpan(
        text: 'Lucro',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w400,
          color: Color(0xFF6B7280),
        ),
      ),
    )..layout();
    labelPainter.paint(
      canvas,
      Offset(center.dx - labelPainter.width / 2, center.dy + 8),
    );

    final legendY = size.height - 12;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width / 2 - 60, legendY - 6, 8, 8),
        const Radius.circular(2),
      ),
      Paint()..color = receitaColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width / 2 + 10, legendY - 6, 8, 8),
        const Radius.circular(2),
      ),
      Paint()..color = despesaColor,
    );

    final receitaLegLabel = TextPainter(
      textDirection: ui.TextDirection.ltr,
      text: const TextSpan(
        text: 'Receita',
        style: TextStyle(fontSize: 9, color: Color(0xFFA1A1AA)),
      ),
    )..layout();
    receitaLegLabel.paint(canvas, Offset(size.width / 2 - 48, legendY - 8));

    final despesaLegLabel = TextPainter(
      textDirection: ui.TextDirection.ltr,
      text: const TextSpan(
        text: 'SaÃ­das',
        style: TextStyle(fontSize: 9, color: Color(0xFFA1A1AA)),
      ),
    )..layout();
    despesaLegLabel.paint(canvas, Offset(size.width / 2 + 22, legendY - 8));
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      receita != oldDelegate.receita || despesas != oldDelegate.despesas;
}

