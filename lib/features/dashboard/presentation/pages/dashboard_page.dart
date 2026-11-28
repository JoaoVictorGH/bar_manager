import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:bar_manager/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:bar_manager/features/pedidos/presentation/pages/pedido_form_page.dart';
import 'package:bar_manager/features/caixa/presentation/controllers/caixa_controller.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:bar_manager/shared/widgets/app_dialog.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/shared/widgets/app_logo.dart';
import 'package:intl/intl.dart';
import 'package:bar_manager/core/config/establishment_config.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});
  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  final _money = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardControllerProvider);
    final weeklyMetrics =
        ref.watch(historicoSemanalProvider).valueOrNull?.dias ??
        const <KpiDiario>[];
    final weeklyRevenue = weeklyMetrics.map((day) => day.receita).toList();
    final weeklyOrders =
        weeklyMetrics.map((day) => day.pedidos.toDouble()).toList();
    final weeklyTicket = weeklyMetrics.map((day) => day.ticketMedio).toList();
    final expectedCash = state.caixaSaldoInicial + state.receitaDinheiro;
    return AppShell(
      title: 'InÃ­cio',
      showAppBar: false,
      body: SafeArea(
        child:
            state.isLoading
                ? const _DashboardLoading()
                : state.error != null
                ? EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'NÃ£o foi possÃ­vel carregar',
                  message: state.error!,
                  actionLabel: 'Tentar novamente',
                  onAction:
                      () =>
                          ref
                              .read(dashboardControllerProvider.notifier)
                              .loadDashboard(),
                )
                : RefreshIndicator(
                  onRefresh:
                      () =>
                          ref
                              .read(dashboardControllerProvider.notifier)
                              .loadDashboard(),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 112),
                    children: [
                      _BrandHeader(state: state),
                      const SizedBox(height: 20),
                      _AnalyticsGrid(
                        state: state,
                        money: _money,
                        revenueTrend: weeklyRevenue,
                        orderTrend: weeklyOrders,
                        ticketTrend: weeklyTicket,
                        cashTrend:
                            state.caixaStatus == null
                                ? const []
                                : [state.caixaSaldoInicial, expectedCash],
                        expectedCash: expectedCash,
                        onTap: () => _showFinancialDetails(state),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 54,
                        child: FilledButton.icon(
                          onPressed:
                              state.caixaStatus == CaixaStatus.aberto.value
                                  ? _newOrder
                                  : () => context.go('/caixa'),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Continuar operaÃ§Ã£o'),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const _SectionHeader(title: 'Acesso rÃ¡pido'),
                      const SizedBox(height: 10),
                      _QuickActions(
                        onMenu: () => context.go('/cardapio'),
                        onStock: () => context.push('/estoque'),
                      ),
                      const SizedBox(height: 24),
                      _OpenOrders(
                        orders:
                            state.ultimosPedidos
                                .where(
                                  (order) =>
                                      order.status ==
                                      PedidoStatus.emAndamento.value,
                                )
                                .toList(),
                        money: _money,
                        onSeeAll: () => context.go('/pedidos'),
                      ),
                      if (state.estoqueBaixo > 0 ||
                          state.produtosEsgotados > 0) ...[
                        const SizedBox(height: 12),
                        _StockAlert(
                          low: state.estoqueBaixo,
                          out: state.produtosEsgotados,
                          onTap: () => context.go('/estoque'),
                        ),
                      ],
                      const SizedBox(height: 24),
                      const _SectionHeader(title: 'Produtos mais vendidos'),
                      const SizedBox(height: 10),
                      _TopProducts(
                        products: state.produtosMaisVendidos,
                        onTap: _showProduct,
                        onReport: () => context.push('/relatorios'),
                      ),
                      ref
                          .watch(backupPendenteProvider)
                          .maybeWhen(
                            data:
                                (pending) =>
                                    pending
                                        ? Padding(
                                          padding: const EdgeInsets.only(
                                            top: 16,
                                          ),
                                          child: _BackupReminder(
                                            onTap:
                                                () => context.push('/backup'),
                                          ),
                                        )
                                        : const SizedBox.shrink(),
                            orElse: () => const SizedBox.shrink(),
                          ),
                    ],
                  ),
                ),
      ),
    );
  }

  Future<void> _newOrder() async {
    final caixa = await ref.read(caixaAbertoProvider.future);
    if (caixa == null || !mounted) {
      if (mounted) {
        ErrorDialog.show(
          context,
          message: 'Abra o caixa e inicie o dia antes de criar pedidos.',
        );
      }
      return;
    }
    final id = await Navigator.of(
      context,
    ).push<int>(MaterialPageRoute(builder: (_) => const PedidoFormPage()));
    if (id != null && mounted) {
      context.go('/pedidos');
    } else {
      await ref.read(dashboardControllerProvider.notifier).loadDashboard();
    }
  }

  Future<void> _showFinancialDetails(
    DashboardState state,
  ) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder:
        (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Resultado detalhado',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 15),
                _DetailLine('Receita total', _money.format(state.receitaHoje)),
                _DetailLine('Pix', _money.format(state.receitaPix)),
                _DetailLine('CartÃ£o', _money.format(state.receitaCartao)),
                _DetailLine(
                  'Dinheiro lÃ­quido',
                  _money.format(state.receitaDinheiro),
                ),
                const Divider(height: 24),
                _DetailLine('EC', _money.format(state.receitaEc)),
                _DetailLine('M', _money.format(state.receitaM)),
                _DetailLine('Despesas', _money.format(state.despesasHoje)),
                _DetailLine(
                  'Lucro estimado',
                  _money.format(state.lucroEstimado),
                  strong: true,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      this.context.push('/relatorios');
                    },
                    child: const Text('Abrir relatÃ³rios'),
                  ),
                ),
              ],
            ),
          ),
        ),
  );

  Future<void> _showProduct(
    ProdutoVendido product,
    int position,
  ) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder:
        (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$positionÂº mais vendido',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  product.categoria.isEmpty
                      ? product.nome
                      : '${product.categoria} â€¢ ${product.nome}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                _DetailLine(
                  'Unidades vendidas',
                  '${product.quantidade}',
                  strong: true,
                ),
                _DetailLine(
                  'ResponsÃ¡vel',
                  product.tipo.isEmpty ? '-' : product.tipo,
                ),
                _DetailLine('Receita lÃ­quida', _money.format(product.receita)),
                _DetailLine('Custo vendido', _money.format(product.custo)),
                _DetailLine(
                  'Margem',
                  '${_money.format(product.margem)} â€¢ ${product.margemPercentual.toStringAsFixed(1).replaceAll('.', ',')}%',
                  strong: true,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      this.context.push('/relatorios');
                    },
                    child: const Text('Analisar nos relatÃ³rios'),
                  ),
                ),
              ],
            ),
          ),
        ),
  );
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.state});

  final DashboardState state;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .08),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const AppLogo(height: 52, showBorder: false),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Consumer(
                builder: (context, ref, _) {
                  final establishmentConfig = ref.watch(establishmentConfigProvider);
                  return Text(
                    establishmentConfig.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  );
                },
              ),
              Text(
                DateFormat("EEEE, dd/MM", 'pt_BR').format(now),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        _CashStatusBadge(isOpen: state.caixaStatus == CaixaStatus.aberto.value),
      ],
    );
  }
}

class _CashStatusBadge extends StatelessWidget {
  const _CashStatusBadge({required this.isOpen});

  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final color = isOpen ? AppColors.success : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(AppRadius.badge),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            isOpen ? 'Aberto' : 'Fechado',
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsGrid extends StatelessWidget {
  const _AnalyticsGrid({
    required this.state,
    required this.money,
    required this.revenueTrend,
    required this.orderTrend,
    required this.ticketTrend,
    required this.cashTrend,
    required this.expectedCash,
    required this.onTap,
  });

  final DashboardState state;
  final NumberFormat money;
  final List<double> revenueTrend;
  final List<double> orderTrend;
  final List<double> ticketTrend;
  final List<double> cashTrend;
  final double expectedCash;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cashOpen = state.caixaStatus == CaixaStatus.aberto.value;
    final metrics = [
      _DashboardMetricData(
        label: 'Faturamento do dia',
        value: money.format(state.receitaHoje),
        detail: 'Lucro ${money.format(state.lucroEstimado)}',
        icon: Icons.trending_up_rounded,
        color: AppColors.primary,
        trend: revenueTrend,
        onTap: onTap,
      ),
      _DashboardMetricData(
        label: 'Pedidos',
        value: '${state.pedidosFinalizados}',
        detail: '${state.pedidosEmAndamento} em andamento',
        icon: Icons.receipt_long_rounded,
        color: AppColors.modulePedidos,
        trend: orderTrend,
      ),
      _DashboardMetricData(
        label: 'Ticket mÃ©dio',
        value: money.format(state.ticketMedio),
        detail: 'Por pedido finalizado',
        icon: Icons.price_check_rounded,
        color: AppColors.success,
        trend: ticketTrend,
      ),
      _DashboardMetricData(
        label: 'Caixa',
        value: money.format(expectedCash),
        detail:
            state.caixaStatus == null
                ? 'Sem caixa'
                : cashOpen
                ? 'Dinheiro esperado Â· Aberto'
                : 'Ãšltimo turno fechado',
        icon: Icons.point_of_sale_rounded,
        color: cashOpen ? AppColors.success : AppColors.textSecondary,
        trend: cashTrend,
      ),
    ];

    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: metrics.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: textScale > 1.2 ? 180 : 148,
      ),
      itemBuilder:
          (context, index) => _DashboardMetricCard(metric: metrics[index]),
    );
  }
}

class _DashboardMetricData {
  const _DashboardMetricData({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
    required this.trend,
    this.onTap,
  });

  final String label;
  final String value;
  final String detail;
  final IconData icon;
  final Color color;
  final List<double> trend;
  final VoidCallback? onTap;
}

class _DashboardMetricCard extends StatelessWidget {
  const _DashboardMetricCard({required this.metric});

  final _DashboardMetricData metric;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: metric.onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(metric.icon, size: 18, color: metric.color),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    metric.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                metric.value,
                maxLines: 1,
                style: AppTypography.titleMedium.copyWith(
                  color: metric.color,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Text(
              metric.detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
            const Spacer(),
            SizedBox(
              height: 28,
              width: double.infinity,
              child: SparklineWidget(
                data: metric.trend,
                lineColor: metric.color,
                fillColor: metric.color.withValues(alpha: .14),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: context.typography.titleLarge.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}

class _StockAlert extends StatelessWidget {
  const _StockAlert({
    required this.low,
    required this.out,
    required this.onTap,
  });
  final int low, out;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    child: Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        leading: const Icon(
          Icons.inventory_2_outlined,
          color: AppColors.warning,
        ),
        title: const Text(
          'AtenÃ§Ã£o ao estoque',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text('$low produto(s) baixo(s) â€¢ $out esgotado(s)'),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Revisar estoque'),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.onMenu, required this.onStock});
  final VoidCallback onMenu, onStock;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: _SmallAction(
              icon: Icons.restaurant_menu_rounded,
              title: 'CardÃ¡pio',
              helper: 'Preparar itens',
              color: AppColors.moduleCardapio,
              onTap: onMenu,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: _SmallAction(
              icon: Icons.add_box_outlined,
              title: 'Estoque',
              helper: 'Dar entrada',
              color: AppColors.moduleEstoque,
              onTap: onStock,
            ),
          ),
        ],
      ),
    ],
  );
}

class _SmallAction extends StatelessWidget {
  const _SmallAction({
    required this.icon,
    required this.title,
    required this.helper,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String title, helper;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 11),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
            Text(
              helper,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    ),
  );
}

class _TopProducts extends StatelessWidget {
  const _TopProducts({
    required this.products,
    required this.onTap,
    required this.onReport,
  });
  final List<ProdutoVendido> products;
  final void Function(ProdutoVendido, int) onTap;
  final VoidCallback onReport;
  @override
  Widget build(BuildContext context) => Card(
    child:
        products.isEmpty
            ? const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Os produtos mais vendidos aparecerÃ£o apÃ³s as primeiras vendas.',
                textAlign: TextAlign.center,
              ),
            )
            : Column(
              children: [
                for (var i = 0; i < products.length; i++) ...[
                  ListTile(
                    onTap: () => onTap(products[i], i + 1),
                    minTileHeight: 68,
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: .12),
                      foregroundColor: AppColors.primary,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                    title: Text(
                      products[i].categoria.isEmpty
                          ? products[i].nome
                          : '${products[i].categoria} â€¢ ${products[i].nome}',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${products[i].tipo} â€¢ ${products[i].quantidade} un â€¢ ${NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(products[i].receita)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                  if (i < products.length - 1)
                    const Divider(height: 1, indent: 70),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: onReport,
                      child: const Text('Ver relatÃ³rio completo'),
                    ),
                  ),
                ),
              ],
            ),
  );
}

class _OpenOrders extends StatelessWidget {
  const _OpenOrders({
    required this.orders,
    required this.money,
    required this.onSeeAll,
  });
  final List<Pedido> orders;
  final NumberFormat money;
  final VoidCallback onSeeAll;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'OPERAÃ‡ÃƒO',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  'Pedidos em andamento',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
          TextButton(onPressed: onSeeAll, child: const Text('Ver todos')),
        ],
      ),
      const SizedBox(height: 8),
      Card(
        child:
            orders.isEmpty
                ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        color: AppColors.success,
                      ),
                      SizedBox(width: 10),
                      Expanded(child: Text('Nenhum pedido em andamento.')),
                    ],
                  ),
                )
                : Column(
                  children: [
                    for (var i = 0; i < orders.take(4).length; i++) ...[
                      Builder(
                        builder: (context) {
                          final status = PedidoStatus.fromString(
                            orders[i].status,
                          );
                          final statusType = switch (status) {
                            PedidoStatus.emAndamento => StatusType.emAndamento,
                            PedidoStatus.finalizado => StatusType.finalizado,
                            PedidoStatus.cancelado ||
                            PedidoStatus.estornado => StatusType.cancelado,
                          };
                          return ListTile(
                            onTap: onSeeAll,
                            leading: const Icon(Icons.receipt_long_rounded),
                            title: Text(
                              orders[i].mesa?.isNotEmpty == true
                                  ? orders[i].mesa!
                                  : 'Pedido #${orders[i].id}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: StatusBadge(
                                type: statusType,
                                compact: true,
                              ),
                            ),
                            trailing: Text(
                              money.format(orders[i].valorTotal),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          );
                        },
                      ),
                      if (i < orders.take(4).length - 1)
                        const Divider(height: 1, indent: 60),
                    ],
                  ],
                ),
      ),
    ],
  );
}

class _BackupReminder extends StatelessWidget {
  const _BackupReminder({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    color: AppColors.warning.withValues(alpha: .1),
    child: ListTile(
      onTap: onTap,
      leading: const Icon(Icons.backup_rounded, color: AppColors.warning),
      title: const Text(
        'Backup semanal pendente',
        style: TextStyle(fontWeight: FontWeight.w900),
      ),
      subtitle: const Text('Proteja os dados deste aparelho.'),
      trailing: const Icon(Icons.chevron_right_rounded),
    ),
  );
}

class _DetailLine extends StatelessWidget {
  const _DetailLine(this.label, this.value, {this.strong = false});
  final String label, value;
  final bool strong;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          value,
          style: TextStyle(
            fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
            fontSize: strong ? 18 : null,
          ),
        ),
      ],
    ),
  );
}

class _DashboardLoading extends StatelessWidget {
  const _DashboardLoading();
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: List.generate(
      5,
      (_) => const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: SkeletonCard(),
      ),
    ),
  );
}

