import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/design/responsive_layout.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:bar_manager/features/caixa/presentation/controllers/caixa_controller.dart';
import 'package:bar_manager/features/caixa/domain/entities/caixa_resumo.dart';
import 'package:bar_manager/features/pedidos/presentation/controllers/pedido_controller.dart';
import 'package:bar_manager/features/pedidos/presentation/pages/pedido_detail_page.dart';
import 'package:bar_manager/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:bar_manager/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:bar_manager/features/cardapio/presentation/controllers/cardapio_controller.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'package:intl/intl.dart';

class EncerrarDiaPage extends ConsumerStatefulWidget {
  const EncerrarDiaPage({super.key});

  @override
  ConsumerState<EncerrarDiaPage> createState() => _EncerrarDiaPageState();
}

class _EncerrarDiaPageState extends ConsumerState<EncerrarDiaPage> {
  int _currentStep = 0;
  bool _isProcessing = false;
  bool _confirmedData = false;
  bool _isFinishing = false;
  final _dinheiroContadoController = TextEditingController();
  bool _dinheiroContadoInicializado = false;

  final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  @override
  void dispose() {
    _dinheiroContadoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final caixaAbertoAsync = ref.watch(caixaAbertoProvider);

    return AppShell(
      title: 'Encerrar Dia',
      automaticallyImplyLeading: !_isFinishing,
      body: Column(
        children: [
          _buildStepIndicator(),
          Divider(height: 1, color: context.themeDivider),
          Expanded(
            child:
                _currentStep == 3
                    ? _buildStepConcluido()
                    : caixaAbertoAsync.when(
                      loading:
                          () => const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpacing.xxxl,
                              ),
                              child: LoadingView(
                                message: 'Carregando dados do caixa...',
                              ),
                            ),
                          ),
                      error:
                          (e, _) => Center(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.xxl),
                              child: EmptyState(
                                icon: Icons.error_outline_rounded,
                                title: 'Erro ao carregar',
                                message:
                                    'NÃ£o foi possÃ­vel carregar os dados do caixa.',
                                actionLabel: 'Voltar',
                                actionIcon: Icons.arrow_back_rounded,
                                onAction: () => Navigator.of(context).pop(),
                              ),
                            ),
                          ),
                      data: (caixa) {
                        if (caixa == null) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.xxl),
                              child: EmptyState(
                                icon: Icons.account_balance_wallet_rounded,
                                title: 'Caixa Fechado',
                                message:
                                    'NÃ£o hÃ¡ caixa aberto para encerrar.',
                                actionLabel: 'Voltar',
                                actionIcon: Icons.arrow_back_rounded,
                                onAction: () => Navigator.of(context).pop(),
                              ),
                            ),
                          );
                        }
                        return _buildStepContent(caixa);
                      },
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    final steps = [
      _StepInfo('Pedidos', Icons.receipt_long_rounded),
      _StepInfo('Resumo', Icons.summarize_rounded),
      _StepInfo('ConfirmaÃ§Ã£o', Icons.lock_rounded),
      _StepInfo('ConcluÃ­do', Icons.check_circle_rounded),
    ];

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      color: context.themeSurface,
      child: Row(
        children: List.generate(steps.length, (index) {
          final step = steps[index];
          final isActive = index == _currentStep;
          final isCompleted = index < _currentStep;
          final color =
              isCompleted || isActive
                  ? AppColors.primary
                  : context.themeTextTertiary;

          return Expanded(
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        isCompleted || isActive
                            ? AppColors.primary.withValues(alpha: 0.15)
                            : context.themeSurfaceTertiary,
                    border: Border.all(
                      color: color.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child:
                        isCompleted
                            ? Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: AppColors.primary,
                            )
                            : Text(
                              '${index + 1}',
                              style: AppTypography.captionBold.copyWith(
                                color: color,
                                fontSize: 11,
                              ),
                            ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    step.label,
                    style: AppTypography.captionBold.copyWith(
                      color:
                          isActive
                              ? AppColors.primary
                              : isCompleted
                              ? context.themeTextPrimary
                              : context.themeTextTertiary,
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStepContent(CaixaData caixa) {
    switch (_currentStep) {
      case 0:
        return _buildStepPedidosPendentes(caixa);
      case 1:
        return _buildStepResumoDoDia(caixa);
      case 2:
        return _buildStepConfirmacao(caixa);
      case 3:
        return _buildStepConcluido();
      default:
        return const SizedBox.shrink();
    }
  }

  // ---------------------------------------------------------------------------
  // STEP 1: Pedidos Pendentes
  // ---------------------------------------------------------------------------
  Widget _buildStepPedidosPendentes(CaixaData caixa) {
    return FutureBuilder<List<Pedido>>(
      future: ref
          .read(pedidoRepositoryProvider)
          .getPedidos(status: PedidoStatus.emAndamento.value),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
              child: LoadingView(message: 'Verificando pedidos pendentes...'),
            ),
          );
        }

        final pedidosAbertos = snapshot.data ?? [];

        return ListView(
          padding: EdgeInsets.fromLTRB(
            context.responsivePadding,
            AppSpacing.lg,
            context.responsivePadding,
            AppSpacing.massive,
          ),
          children: [
            Text(
              'Passo 1 de 4',
              style: AppTypography.caption.copyWith(
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text('Pedidos Pendentes', style: AppTypography.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              pedidosAbertos.isEmpty
                  ? 'Todos os pedidos foram finalizados.'
                  : 'Existem ${pedidosAbertos.length} pedido(s) em andamento que precisam ser encerrados antes de fechar o dia.',
              style: AppTypography.bodyMedium.copyWith(
                color: context.themeTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            if (pedidosAbertos.isNotEmpty) ...[
              _buildWarningCard(
                'Existem pedidos em andamento',
                'Todos os pedidos devem ser finalizados ou cancelados antes de encerrar o dia.',
              ),
              const SizedBox(height: AppSpacing.lg),
              ...pedidosAbertos.map((p) => _buildPedidoPendenteCard(p)),
            ],
            if (pedidosAbertos.isEmpty) ...[
              _buildSuccessCard(
                'Nenhum pedido pendente',
                'Todos os pedidos jÃ¡ foram encerrados. VocÃª pode prosseguir para o prÃ³ximo passo.',
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
            _buildNavigationButtons(
              showBack: false,
              nextLabel:
                  pedidosAbertos.isEmpty
                      ? 'Continuar'
                      : 'Aguardando pedidos...',
              nextEnabled: pedidosAbertos.isEmpty,
              onNext: () => _goToStep(1),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPedidoPendenteCard(Pedido pedido) {
    final dataAbertura = AppDateUtils.fromStorageToTime(pedido.dataAbertura);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: PremiumCard(
        padding: AppSpacing.cardPadding,
        borderColor: AppColors.warning.withValues(alpha: 0.2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.smallWidget),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    size: 20,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pedido #${pedido.id}',
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Mesa ${pedido.mesa ?? 'Sem mesa'} Â· Aberto Ã s $dataAbertura',
                        style: AppTypography.auxiliary,
                      ),
                    ],
                  ),
                ),
                StatusBadge(type: StatusType.emAndamento, isPill: true),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Valor Total', style: AppTypography.caption),
                      const SizedBox(height: 2),
                      Text(
                        currencyFormat.format(pedido.valorTotal),
                        style: AppTypography.currencySmall.copyWith(
                          color: AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: PremiumButton(
                    label: 'Abrir pedido',
                    icon: Icons.open_in_new_rounded,
                    variant: PremiumButtonVariant.primary,
                    isSmall: true,
                    customColor: AppColors.modulePedidos,
                    onPressed: () => _abrirPedidoPendente(pedido),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: PremiumButton(
                    label: 'Cancelar',
                    icon: Icons.cancel_rounded,
                    variant: PremiumButtonVariant.danger,
                    isSmall: true,
                    onPressed: () => _cancelarPedidoRapido(pedido),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningCard(String title, String message) {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.2),
          width: 0.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.smallWidget),
            ),
            child: const Icon(
              Icons.warning_rounded,
              size: 18,
              color: AppColors.warning,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message,
                  style: AppTypography.bodyMedium.copyWith(
                    color: context.themeTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessCard(String title, String message) {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: AppColors.success.withValues(alpha: 0.2),
          width: 0.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.smallWidget),
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              size: 18,
              color: AppColors.success,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message,
                  style: AppTypography.bodyMedium.copyWith(
                    color: context.themeTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 2: Resumo do Dia
  // ---------------------------------------------------------------------------
  Widget _buildStepResumoDoDia(CaixaData caixa) {
    return FutureBuilder<DashboardData>(
      future: ref.read(dashboardRepositoryProvider).getDashboardData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
              child: LoadingView(message: 'Carregando resumo do dia...'),
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Erro ao carregar resumo',
                message: 'NÃ£o foi possÃ­vel carregar os dados do dia.',
                actionLabel: 'Tentar novamente',
                actionIcon: Icons.refresh_rounded,
                onAction: () => setState(() {}),
              ),
            ),
          );
        }

        final resumo =
            ref.watch(caixaResumoAtualProvider(caixa.id)).valueOrNull ??
            CaixaResumo.vazio;
        final ticketMedio =
            resumo.pedidosFinalizados > 0
                ? resumo.receitaTotal / resumo.pedidosFinalizados
                : 0.0;
        final lucro = resumo.lucro;

        return ListView(
          padding: EdgeInsets.fromLTRB(
            context.responsivePadding,
            AppSpacing.lg,
            context.responsivePadding,
            AppSpacing.massive,
          ),
          children: [
            Text(
              'Passo 2 de 4',
              style: AppTypography.caption.copyWith(
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text('Resumo do Dia', style: AppTypography.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Confira os dados do dia antes de encerrar.',
              style: AppTypography.bodyMedium.copyWith(
                color: context.themeTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            HeroCard(
              title: 'Receita Total',
              value: currencyFormat.format(resumo.receitaTotal),
              icon: Icons.attach_money_rounded,
              gradient: AppGradients.success,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: MetricCard(
                    title: 'Ticket MÃ©dio',
                    value: currencyFormat.format(ticketMedio),
                    icon: Icons.trending_up_rounded,
                    color: AppColors.info,
                    compact: true,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: MetricCard(
                    title: 'Lucro',
                    value: currencyFormat.format(lucro),
                    icon: Icons.attach_money_rounded,
                    color: lucro >= 0 ? AppColors.success : AppColors.error,
                    compact: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _buildSmallMetric(
                    'Edson Cesar',
                    currencyFormat.format(resumo.receitaEc),
                    AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _buildSmallMetric(
                    'MÃ¡rcia',
                    currencyFormat.format(resumo.receitaM),
                    AppColors.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text('Pedidos', style: AppTypography.labelLarge),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: MetricCard(
                    title: 'Finalizados',
                    value: '${resumo.pedidosFinalizados}',
                    icon: Icons.check_circle_rounded,
                    color: AppColors.success,
                    compact: true,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: MetricCard(
                    title: 'Cancelados',
                    value: '${resumo.pedidosCancelados}',
                    icon: Icons.cancel_rounded,
                    color: AppColors.error,
                    compact: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text('Despesas', style: AppTypography.labelLarge),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: MetricCard(
                    title: 'Total Despesas',
                    value: currencyFormat.format(resumo.totalDespesas),
                    icon: Icons.receipt_long_rounded,
                    color: AppColors.error,
                    compact: true,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: MetricCard(
                    title: 'Custo vendido',
                    value: currencyFormat.format(resumo.custoProdutos),
                    icon: Icons.inventory_2_outlined,
                    color: AppColors.warning,
                    compact: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text('Lucro Estimado', style: AppTypography.labelLarge),
            const SizedBox(height: AppSpacing.md),
            _buildLucroCard(lucro),
            const SizedBox(height: AppSpacing.xxl),
            _buildNavigationButtons(
              showBack: true,
              nextLabel: 'Continuar',
              nextEnabled: true,
              onBack: () => _goToStep(0),
              onNext: () => _goToStep(2),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSmallMetric(String label, String value, Color color) {
    return Container(
      padding: AppSpacing.cardPaddingSm,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.smallWidget),
        border: Border.all(color: color.withValues(alpha: 0.15), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: context.themeTextTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: AppTypography.currencySmall.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildLucroCard(double lucro) {
    final isPositive = lucro >= 0;
    final color = isPositive ? AppColors.success : AppColors.error;
    final icon =
        isPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded;
    final label = isPositive ? 'Lucro Positivo' : 'PrejuÃ­zo';

    return PremiumCard(
      padding: AppSpacing.cardPadding,
      borderColor: color.withValues(alpha: 0.2),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.smallWidget),
            ),
            child: Icon(icon, size: 24, color: color),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  currencyFormat.format(lucro),
                  style: AppTypography.statMedium.copyWith(color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 3: ConfirmaÃ§Ã£o
  // ---------------------------------------------------------------------------
  Widget _buildStepConfirmacao(CaixaData caixa) {
    final resumoAsync = ref.watch(caixaResumoAtualProvider(caixa.id));
    final resumo = resumoAsync.valueOrNull;
    if (resumo == null) {
      return const Center(
        child: LoadingView(message: 'Atualizando conferÃªncia do caixa...'),
      );
    }
    final dinheiroEsperado = caixa.saldoInicial + resumo.receitaDinheiro;
    if (!_dinheiroContadoInicializado) {
      _dinheiroContadoController.text = dinheiroEsperado
          .toStringAsFixed(2)
          .replaceAll('.', ',');
      _dinheiroContadoInicializado = true;
    }
    final dinheiroContado = _parseMoney(_dinheiroContadoController.text);
    final diferenca =
        dinheiroContado == null ? null : dinheiroContado - dinheiroEsperado;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        context.responsivePadding,
        AppSpacing.lg,
        context.responsivePadding,
        AppSpacing.massive,
      ),
      children: [
        Text(
          'Passo 3 de 4',
          style: AppTypography.caption.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text('ConfirmaÃ§Ã£o', style: AppTypography.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Confirme os dados abaixo para encerrar o dia.',
          style: AppTypography.bodyMedium.copyWith(
            color: context.themeTextSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        HeroCard(
          title: 'Dinheiro Esperado',
          value: currencyFormat.format(dinheiroEsperado),
          icon: Icons.account_balance_wallet_rounded,
          gradient: AppGradients.success,
        ),
        const SizedBox(height: AppSpacing.xxl),
        _buildResumoItem(
          'Saldo Inicial',
          currencyFormat.format(caixa.saldoInicial),
          AppColors.info,
        ),
        const SizedBox(height: AppSpacing.sm),
        _buildResumoItem(
          'Vendas em dinheiro',
          currencyFormat.format(resumo.receitaDinheiro),
          AppColors.primary,
        ),
        const SizedBox(height: AppSpacing.lg),
        const Divider(height: 1, color: AppColors.divider),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Dinheiro Contado',
          hint: '0,00',
          controller: _dinheiroContadoController,
          prefixIcon: Icons.calculate_outlined,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
        ),
        if (diferenca != null) ...[
          const SizedBox(height: AppSpacing.md),
          _buildResumoItem(
            diferenca >= 0 ? 'Sobra no caixa' : 'Falta no caixa',
            currencyFormat.format(diferenca.abs()),
            diferenca == 0
                ? AppColors.success
                : diferenca > 0
                ? AppColors.info
                : AppColors.error,
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),
        _buildResumoItem(
          'Pedidos Finalizados',
          '${resumo.pedidosFinalizados}',
          AppColors.success,
        ),
        const SizedBox(height: AppSpacing.sm),
        _buildResumoItem(
          'Pedidos Cancelados',
          '${resumo.pedidosCancelados}',
          AppColors.error,
        ),
        const SizedBox(height: AppSpacing.xxl),
        _buildConfirmationCheckbox(),
        const SizedBox(height: AppSpacing.xxl),
        _buildNavigationButtons(
          showBack: true,
          nextLabel: 'Encerrar Dia',
          nextEnabled:
              _confirmedData &&
              !_isProcessing &&
              dinheiroContado != null &&
              dinheiroContado >= 0,
          isLoading: _isProcessing,
          nextColor: AppColors.error,
          onBack: () => _goToStep(1),
          onNext: () => _encerrarDia(caixa),
        ),
      ],
    );
  }

  Widget _buildResumoItem(String label, String value, Color color) {
    return PremiumCard(
      padding: AppSpacing.cardPadding,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.smallWidget),
            ),
            child: Icon(
              label.contains('Saldo') || label.contains('Receita')
                  ? Icons.attach_money_rounded
                  : label.contains('Finalizados')
                  ? Icons.check_circle_rounded
                  : Icons.cancel_rounded,
              size: 18,
              color: color,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(label, style: AppTypography.bodyMedium)),
          Text(
            value,
            style: AppTypography.currencySmall.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationCheckbox() {
    return GestureDetector(
      onTap: () => setState(() => _confirmedData = !_confirmedData),
      child: PremiumCard(
        padding: AppSpacing.cardPadding,
        borderColor:
            _confirmedData
                ? AppColors.primary.withValues(alpha: 0.3)
                : null,
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: _confirmedData ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color:
                      _confirmedData
                          ? AppColors.primary
                          : context.themeBorder,
                  width: 1.5,
                ),
              ),
              child:
                  _confirmedData
                      ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: AppColors.textOnPrimary,
                      )
                      : null,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'Confirmo que os dados estÃ£o corretos e desejo encerrar o dia.',
                style: AppTypography.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 4: ConcluÃ­do
  // ---------------------------------------------------------------------------
  Widget _buildStepConcluido() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.responsivePadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppGradients.success,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.success.withValues(alpha: 0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 48,
                color: AppColors.textOnPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text('Dia Encerrado!', style: AppTypography.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'O fechamento do caixa foi realizado com sucesso.',
              style: AppTypography.bodyMedium.copyWith(
                color: context.themeTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xxxl),
            PremiumCard(
              padding: AppSpacing.cardPadding,
              child: Column(
                children: [
                  _buildSummaryRow(
                    Icons.account_balance_wallet_rounded,
                    'Caixa fechado',
                    AppColors.primary,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _buildSummaryRow(
                    Icons.receipt_long_rounded,
                    'Pedidos processados',
                    AppColors.info,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _buildSummaryRow(
                    Icons.check_circle_rounded,
                    'Registro salvo no histÃ³rico',
                    AppColors.success,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxxl),
            SizedBox(
              width: double.infinity,
              child: PremiumButton(
                label: 'Voltar ao Dashboard',
                icon: Icons.dashboard_rounded,
                customColor: AppColors.primary,
                onPressed: () {
                  ref.invalidate(caixaAbertoProvider);
                  ref.invalidate(caixasProvider);
                  ref.invalidate(diaOperacionalProvider);
                  ref.invalidate(cardapiosProvider);
                  ref.invalidate(cardapioAtivoProvider);
                  ref.invalidate(dashboardControllerProvider);
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: AppSpacing.sm),
        Text(
          text,
          style: AppTypography.bodyMedium.copyWith(
            color: context.themeTextSecondary,
          ),
        ),
        const Spacer(),
        Icon(Icons.check_rounded, size: 16, color: AppColors.success),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Navigation
  // ---------------------------------------------------------------------------
  Widget _buildNavigationButtons({
    required bool showBack,
    required String nextLabel,
    required bool nextEnabled,
    required VoidCallback? onNext,
    VoidCallback? onBack,
    bool isLoading = false,
    Color? nextColor,
  }) {
    return Row(
      children: [
        if (showBack && onBack != null)
          Expanded(
            child: PremiumButton(
              label: 'Voltar',
              icon: Icons.arrow_back_rounded,
              variant: PremiumButtonVariant.secondary,
              isSmall: true,
              onPressed: onBack,
            ),
          ),
        if (showBack) const SizedBox(width: AppSpacing.md),
        Expanded(
          flex: showBack ? 2 : 1,
          child: PremiumButton(
            label: nextLabel,
            icon: nextEnabled ? Icons.arrow_forward_rounded : null,
            customColor: nextColor ?? AppColors.primary,
            isLoading: isLoading,
            isDisabled: !nextEnabled,
            isSmall: true,
            onPressed: nextEnabled ? onNext : null,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------
  void _goToStep(int step) {
    if (step < _currentStep || (step == _currentStep + 1)) {
      setState(() => _currentStep = step);
    }
  }

  Future<void> _abrirPedidoPendente(Pedido pedido) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PedidoDetailPage(pedidoId: pedido.id)),
    );
    if (!mounted) return;
    ref.invalidate(getPedidosProvider(PedidoStatus.emAndamento.value));
    setState(() {});
  }

  Future<void> _cancelarPedidoRapido(Pedido pedido) async {
    final confirm = await PremiumDialog.show(
      context: context,
      title: 'Cancelar Pedido',
      message:
          'Deseja cancelar o Pedido #${pedido.id}?\nEsta aÃ§Ã£o nÃ£o pode ser desfeita.',
      cancelLabel: 'Manter pedido',
      confirmLabel: 'Cancelar pedido',
      icon: Icons.cancel_rounded,
      isDanger: true,
    );

    if (confirm != true || !mounted) return;

    try {
      await ref
          .read(pedidoRepositoryProvider)
          .cancelarPedido(pedido.id, AppDateUtils.nowStorage());
      ref.invalidate(getPedidosProvider(PedidoStatus.emAndamento.value));
      ref.invalidate(caixaResumoAtualProvider);
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: 'Pedido #${pedido.id} cancelado.',
          icon: Icons.check_circle_rounded,
          color: AppColors.warning,
        );
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: 'Erro ao cancelar pedido: $e',
          icon: Icons.error_outline_rounded,
          color: AppColors.error,
        );
      }
    }
  }

  Future<void> _encerrarDia(CaixaData caixa) async {
    final dinheiroContado = _parseMoney(_dinheiroContadoController.text);
    if (dinheiroContado == null || dinheiroContado < 0) {
      AnimatedSnackBar.show(
        context: context,
        message: 'Informe um valor vÃ¡lido para o dinheiro contado.',
        icon: Icons.error_outline_rounded,
        color: AppColors.error,
      );
      return;
    }
    final resumo = await ref.read(caixaResumoAtualProvider(caixa.id).future);
    if (!mounted) return;
    final dinheiroEsperado = caixa.saldoInicial + resumo.receitaDinheiro;
    final diferenca = dinheiroContado - dinheiroEsperado;
    final confirm = await PremiumDialog.show(
      context: context,
      title: 'Encerrar Dia',
      message:
          'Dinheiro esperado: ${currencyFormat.format(dinheiroEsperado)}\n'
          'Dinheiro contado: ${currencyFormat.format(dinheiroContado)}\n'
          '${diferenca >= 0 ? 'Sobra' : 'Falta'}: ${currencyFormat.format(diferenca.abs())}\n\n'
          'Confirma o encerramento deste dia?',
      confirmLabel: 'Encerrar',
      icon: Icons.lock_rounded,
      isDanger: true,
    );

    if (confirm != true || !mounted) return;

    setState(() => _isProcessing = true);

    try {
      await ref
          .read(dashboardRepositoryProvider)
          .fecharDia(dinheiroContado: dinheiroContado);

      ref.invalidate(caixaAbertoProvider);
      ref.invalidate(caixasProvider);
      ref.invalidate(diaOperacionalProvider);
      ref.invalidate(cardapiosProvider);
      ref.invalidate(cardapioAtivoProvider);
      ref.invalidate(caixaResumoAtualProvider);
      ref.invalidate(dashboardControllerProvider);

      if (mounted) {
        setState(() {
          _isProcessing = false;
          _isFinishing = true;
          _currentStep = 3;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        AnimatedSnackBar.show(
          context: context,
          message: 'Erro ao encerrar o dia.',
          icon: Icons.error_outline_rounded,
          color: AppColors.error,
        );
      }
    }
  }

  double? _parseMoney(String value) {
    final text = value.trim().replaceAll('R\$', '').replaceAll(' ', '');
    if (text.isEmpty) return null;
    final normalized =
        text.contains(',')
            ? text.replaceAll('.', '').replaceAll(',', '.')
            : text;
    return double.tryParse(normalized);
  }
}

class _StepInfo {
  final String label;
  final IconData icon;
  _StepInfo(this.label, this.icon);
}

