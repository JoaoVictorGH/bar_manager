import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/features/pedidos/presentation/controllers/pedido_controller.dart';
import 'package:bar_manager/features/pedidos/presentation/pages/pedido_form_page.dart';
import 'package:bar_manager/features/caixa/presentation/controllers/caixa_controller.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:bar_manager/shared/widgets/app_dialog.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'package:intl/intl.dart';

class PedidosPage extends ConsumerStatefulWidget {
  const PedidosPage({super.key});

  @override
  ConsumerState<PedidosPage> createState() => _PedidosPageState();
}

class _PedidosPageState extends ConsumerState<PedidosPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  DateTime _selectedDate = DateTime.now();
  bool _dataEscolhidaManualmente = false;

  // A lista abre em "Todos" para que um pedido recÃ©m-finalizado nÃ£o pareÃ§a
  // ter desaparecido ao retornar do detalhe.
  static const _statuses = <String?>[null, 'em_andamento', 'finalizado'];

  String get _dateStr => AppDateUtils.formatStorage(_selectedDate);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statuses.length, vsync: this);
    _tabController.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshProviders());
  }

  void _refreshProviders() {
    for (final s in _statuses) {
      final key = s != null ? '$_dateStr|$s' : _dateStr;
      ref.invalidate(getPedidosByDateAndStatusProvider(key));
    }
    ref.invalidate(pedidosSummaryByDateProvider(_dateStr));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dataOperacional = ref.watch(diaOperacionalProvider).valueOrNull;
    if (!_dataEscolhidaManualmente && dataOperacional != null) {
      final parsed = DateTime.tryParse(dataOperacional);
      if (parsed != null && !_isSameDay(parsed, _selectedDate)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_dataEscolhidaManualmente) {
            setState(() => _selectedDate = parsed);
            _refreshProviders();
          }
        });
      }
    }
    final currencyFormat = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
    );
    return AppShell(
      title: 'Pedidos',
      body: Column(
        children: [
          const SizedBox(height: AppSpacing.sm),
          _buildDateSelector(),
          _buildSummaryCard(currencyFormat),
          _buildChips(),
          _buildSearch(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children:
                  _statuses
                      .map((s) => _buildPedidosList(s, currencyFormat))
                      .toList(),
            ),
          ),
        ],
      ),
      floatingActionButton: PremiumFAB(
        color: AppColors.modulePedidos,
        onPressed: () => _novoPedido(),
      ),
    );
  }

  Widget _buildDateSelector() {
    final operacional = DateTime.tryParse(
      ref.watch(diaOperacionalProvider).valueOrNull ?? '',
    );
    final isToday = _isSameDay(_selectedDate, operacional ?? DateTime.now());

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            PremiumChip(
              label: 'Dia atual',
              isSelected: isToday,
              selectedColor: AppColors.modulePedidos,
              onTap:
                  () => setState(() {
                    _selectedDate = operacional ?? DateTime.now();
                    _dataEscolhidaManualmente = true;
                  }),
              isSmall: true,
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton(
              icon: Icon(
                Icons.chevron_left_rounded,
                color: context.themeTextSecondary,
              ),
              onPressed:
                  () => setState(() {
                    _selectedDate = _selectedDate.subtract(
                      const Duration(days: 1),
                    );
                    _dataEscolhidaManualmente = true;
                  }),
              style: IconButton.styleFrom(
                backgroundColor: context.themeSurfaceSecondary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.smallWidget),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                  builder:
                      (ctx, child) => Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: Theme.of(context).colorScheme.copyWith(
                            primary: AppColors.modulePedidos,
                          ),
                        ),
                        child: child!,
                      ),
                );
                if (picked != null) {
                  setState(() {
                    _selectedDate = picked;
                    _dataEscolhidaManualmente = true;
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: context.themeSurfaceSecondary,
                  borderRadius: BorderRadius.circular(AppRadius.smallWidget),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: AppColors.modulePedidos,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      AppDateUtils.formatBR(_selectedDate),
                      style: AppTypography.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            IconButton(
              icon: Icon(
                Icons.chevron_right_rounded,
                color: context.themeTextSecondary,
              ),
              onPressed:
                  _isSameDay(_selectedDate, DateTime.now())
                      ? null
                      : () => setState(() {
                        _selectedDate = _selectedDate.add(
                          const Duration(days: 1),
                        );
                        _dataEscolhidaManualmente = true;
                      }),
              style: IconButton.styleFrom(
                backgroundColor: context.themeSurfaceSecondary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.smallWidget),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Widget _buildSummaryCard(NumberFormat fmt) {
    final summaryAsync = ref.watch(pedidosSummaryByDateProvider(_dateStr));

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: context.themeCard,
          borderRadius: BorderRadius.circular(AppRadius.smallWidget),
          border: Border.all(color: context.themeBorderSubtle),
        ),
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.md,
        ),
        child: summaryAsync.when(
          loading:
              () => const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.modulePedidos,
                ),
              ),
          error: (_, __) => _buildSummaryGrid('-', '-', '-'),
          data:
              (s) => _buildSummaryGrid(
                '${s.ativos}',
                '${s.finalizados}',
                fmt.format(s.receita),
              ),
        ),
      ),
    );
  }

  Widget _buildSummaryGrid(String ativos, String finalizados, String receita) {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryItem(
            'Em andamento',
            ativos,
            Icons.pending_rounded,
          ),
        ),
        Container(width: 1, height: 34, color: context.themeBorderSubtle),
        Expanded(
          child: _buildSummaryItem(
            'Finalizados',
            finalizados,
            Icons.check_circle_rounded,
          ),
        ),
        Container(width: 1, height: 34, color: context.themeBorderSubtle),
        Expanded(
          flex: 2,
          child: _buildSummaryItem(
            'Receita lÃ­quida',
            receita,
            Icons.payments_outlined,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.modulePedidos),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: AppTypography.labelLarge.copyWith(
              color: context.themeTextPrimary,
              fontSize: 16,
            ),
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: context.themeTextSecondary),
        ),
      ],
    );
  }

  Widget _buildChips() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip('Todos', null),
            const SizedBox(width: AppSpacing.sm),
            _buildFilterChip('Em andamento', PedidoStatus.emAndamento.value),
            const SizedBox(width: AppSpacing.sm),
            _buildFilterChip('Finalizados', PedidoStatus.finalizado.value),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String? status) {
    final isSelected = _statuses[_tabController.index] == status;
    return PremiumChip(
      label: label,
      isSelected: isSelected,
      selectedColor: AppColors.modulePedidos,
      onTap: () {
        final idx = _statuses.indexOf(status);
        if (idx >= 0) _tabController.animateTo(idx);
      },
      isSmall: true,
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: PremiumSearchField(
        hintText: 'Pesquisar mesa ou pedido...',
        onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
      ),
    );
  }

  Widget _buildPedidosList(String? status, NumberFormat fmt) {
    final key = status != null ? '$_dateStr|$status' : _dateStr;
    final asyncPedidos = ref.watch(getPedidosByDateAndStatusProvider(key));

    return asyncPedidos.when(
      loading: () => const LoadingView(),
      error:
          (e, _) => EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Erro ao carregar',
            message: '$e',
          ),
      data: (list) {
        final filtered =
            list.where((p) {
              if (_searchQuery.isEmpty) return true;
              final mesa = p.mesa?.toString() ?? '';
              return mesa.contains(_searchQuery) ||
                  '#${p.id}'.contains(_searchQuery);
            }).toList();

        if (filtered.isEmpty) {
          return EmptyState(
            icon: Icons.receipt_long_rounded,
            title: 'Nenhum pedido',
            message: 'Nenhum pedido encontrado para esta data.',
            actionLabel: 'Novo Pedido',
            actionIcon: Icons.add_rounded,
            onAction: () => _novoPedido(),
          );
        }

        return RefreshIndicator(
          onRefresh:
              () async =>
                  ref.invalidate(getPedidosByDateAndStatusProvider(key)),
          color: AppColors.primary,
          child: ListView.builder(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.huge + 52,
            ),
            itemCount: filtered.length,
            itemBuilder: (_, i) => _buildOrderCard(filtered[i], fmt),
          ),
        );
      },
    );
  }

  Widget _buildOrderCard(Pedido pedido, NumberFormat fmt) {
    Color statusColor;
    StatusType statusType;

    switch (PedidoStatus.fromString(pedido.status)) {
      case PedidoStatus.emAndamento:
        statusColor = AppColors.statusEmAndamento;
        statusType = StatusType.emAndamento;
        break;
      case PedidoStatus.finalizado:
        statusColor = AppColors.statusFinalizado;
        statusType = StatusType.finalizado;
        break;
      case PedidoStatus.cancelado:
        statusColor = AppColors.statusCancelado;
        statusType = StatusType.cancelado;
        break;
      case PedidoStatus.estornado:
        statusColor = AppColors.warning;
        statusType = StatusType.cancelado;
        break;
    }

    final titulo = Text(
      'Pedido #${pedido.id} â€¢ Mesa ${pedido.mesa ?? '-'}',
      style: AppTypography.cardTitle,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    final horario = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.access_time_rounded,
          size: 13,
          color: context.themeTextTertiary,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            AppDateUtils.fromStorageToDateTimeBR(pedido.dataAbertura),
            style: AppTypography.caption,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
    final valor = Text(
      fmt.format(pedido.valorTotal),
      maxLines: 1,
      style: AppTypography.titleMedium.copyWith(
        color: context.themeTextPrimary,
        fontWeight: FontWeight.w700,
      ),
    );

    return PremiumCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      glowOnHover: true,
      onTap: () => _openPedido(pedido.id),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 80,
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compacto =
                    MediaQuery.sizeOf(context).width < 380 ||
                    MediaQuery.textScalerOf(context).scale(1) > 1.2;
                if (compacto) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: titulo),
                          const SizedBox(width: AppSpacing.sm),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.topRight,
                              child: valor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          StatusBadge(type: statusType, isPill: true),
                          horario,
                        ],
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: titulo),
                              const SizedBox(width: AppSpacing.sm),
                              StatusBadge(type: statusType, isPill: true),
                            ],
                          ),
                          const SizedBox(height: 4),
                          horario,
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        valor,
                        const SizedBox(height: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: context.themeTextTertiary,
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _novoPedido() async {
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
    final pedidoId = await Navigator.of(
      context,
    ).push<int>(MaterialPageRoute(builder: (_) => const PedidoFormPage()));
    if (pedidoId == null || !mounted) return;
    _refreshProviders();
    await GoRouter.of(context).push<bool>('/pedidos/$pedidoId');
    if (mounted) _refreshProviders();
  }

  Future<void> _openPedido(int pedidoId) async {
    await GoRouter.of(context).push<bool>('/pedidos/$pedidoId');
    if (mounted) _refreshProviders();
  }
}

