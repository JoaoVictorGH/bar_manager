import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/design/responsive_layout.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/features/caixa/presentation/controllers/caixa_controller.dart';
import 'package:bar_manager/features/caixa/presentation/pages/encerrar_dia_page.dart';
import 'package:bar_manager/features/cardapio/presentation/controllers/cardapio_controller.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'package:bar_manager/features/caixa/domain/entities/caixa_resumo.dart';
import 'package:intl/intl.dart';

class CaixaPage extends ConsumerStatefulWidget {
  const CaixaPage({super.key});

  @override
  ConsumerState<CaixaPage> createState() => _CaixaPageState();
}

class _CaixaPageState extends ConsumerState<CaixaPage> {
  bool _showHistory = false;

  @override
  Widget build(BuildContext context) {
    final caixaAbertoAsync = ref.watch(caixaAbertoProvider);
    final caixasAsync = ref.watch(caixasProvider);
    final currencyFormat = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
    );
    final isAberto = caixaAbertoAsync.asData?.value != null;
    final caixaAtual = caixaAbertoAsync.asData?.value;
    final resumo =
        caixaAtual == null
            ? CaixaResumo.vazio
            : ref.watch(caixaResumoAtualProvider(caixaAtual.id)).valueOrNull ??
                CaixaResumo.vazio;
    final padding = context.responsivePadding;

    return AppShell(
      title: 'Caixa',
      floatingActionButton:
          isAberto
              ? null
              : PremiumFAB(
                icon: Icons.lock_open_rounded,
                color: AppColors.success,
                semanticLabel: 'Abrir caixa',
                onPressed: () => _abrirCaixa(),
              ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          padding,
          AppSpacing.md,
          padding,
          AppSpacing.massive,
        ),
        children: [
          _buildHeader(context),
          const SizedBox(height: AppSpacing.xxl),
          caixaAbertoAsync.when(
            loading:
                () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                  child: LoadingView(),
                ),
            error:
                (e, _) => EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Erro ao carregar',
                  message: 'NÃ£o foi possÃ­vel carregar os dados do caixa.',
                  actionLabel: 'Tentar novamente',
                  actionIcon: Icons.refresh_rounded,
                  onAction: () => ref.invalidate(caixaAbertoProvider),
                ),
            data: (caixa) {
              if (caixa != null) {
                return Column(
                  children: [
                    _buildCaixaAbertoHero(caixa, resumo, currencyFormat),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildKpiGrid(resumo, currencyFormat),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildCloseButton(currencyFormat),
                  ],
                );
              }
              return _buildCaixaFechado();
            },
          ),
          const SizedBox(height: AppSpacing.xxl),
          _buildHistoryToggle(),
          if (_showHistory) ...[
            const SizedBox(height: AppSpacing.md),
            caixasAsync.when(
              loading:
                  () => const LoadingView(message: 'Carregando histÃ³rico...'),
              error: (_, __) => const SizedBox.shrink(),
              data: (caixas) {
                final fechados =
                    caixas
                        .where((c) => c.status == CaixaStatus.fechado.value)
                        .toList();
                if (fechados.isEmpty) {
                  return const EmptyState(
                    icon: Icons.account_balance_wallet_rounded,
                    title: 'Nenhum fechamento',
                    message: 'Os caixas fechados aparecerÃ£o aqui.',
                  );
                }
                return Column(
                  children: fechados
                      .map((c) => _buildHistoryItem(c, currencyFormat))
                      .toList(),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(
                        AppRadius.smallWidget,
                      ),
                    ),
          child: const Icon(
            Icons.point_of_sale_rounded,
            color: AppColors.success,
            size: 22,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Caixa', style: AppTypography.pageTitle),
              Text(
                'Controle do turno operacional',
                style: AppTypography.auxiliary.copyWith(
                  color: context.themeTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCaixaAbertoHero(
    CaixaData caixa,
    CaixaResumo resumo,
    NumberFormat currencyFormat,
  ) {
    final dinheiroEsperado = caixa.saldoInicial + resumo.receitaDinheiro;
    return HeroCard(
      title: 'Caixa aberto',
      value: currencyFormat.format(dinheiroEsperado),
      icon: Icons.lock_open_rounded,
      gradient: AppGradients.success,
      badge: 'Aberto',
      isBadgePositive: true,
      children: [
        const SizedBox(height: AppSpacing.md),
        Text(
          AppDateUtils.fromStorageToDateTimeBR(caixa.dataAbertura),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _buildInlineStat(
                'Saldo inicial',
                currencyFormat.format(caixa.saldoInicial),
              ),
            ),
            Expanded(
              child: _buildInlineStat(
                'Receita',
                currencyFormat.format(resumo.receitaTotal),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInlineStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption),
        const SizedBox(height: AppSpacing.xs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppTypography.currencyMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKpiGrid(CaixaResumo resumo, NumberFormat currencyFormat) {
    return PremiumCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: 'Resumo do Turno',
            icon: Icons.summarize_rounded,
            color: AppColors.primary,
          ),
          const SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - AppSpacing.sm) / 2;
              return Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  SizedBox(
                    width: width,
                    child: _buildPaymentValue(
                      'Pix',
                      currencyFormat.format(resumo.receitaPix),
                      Icons.pix_rounded,
                      AppColors.info,
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _buildPaymentValue(
                      'CartÃ£o',
                      currencyFormat.format(resumo.receitaCartao),
                      Icons.credit_card_rounded,
                      AppColors.secondary,
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _buildPaymentValue(
                      'Dinheiro',
                      currencyFormat.format(resumo.receitaDinheiro),
                      Icons.payments_outlined,
                      AppColors.success,
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _buildPaymentValue(
                      'Lucro',
                      currencyFormat.format(resumo.lucro),
                      Icons.trending_up_rounded,
                      resumo.lucro >= 0 ? AppColors.success : AppColors.error,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  'Pedidos Finalizados',
                  '${resumo.pedidosFinalizados}',
                  Icons.check_circle_rounded,
                  AppColors.success,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _buildMetricItem(
                  'Cancelados',
                  '${resumo.pedidosCancelados}',
                  Icons.cancel_rounded,
                  AppColors.error,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _buildMetricItem(
                  'Em Andamento',
                  '${resumo.pedidosEmAndamento}',
                  Icons.pending_rounded,
                  AppColors.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentValue(
    String label,
    String value,
    IconData icon,
    Color color,
  ) => Container(
    padding: const EdgeInsets.all(AppSpacing.sm),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: AppSpacing.borderRadiusMd,
      border: Border.all(color: color.withValues(alpha: 0.2), width: 0.5),
    ),
    child: Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: context.typography.caption),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: context.typography.labelLarge.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildMetricItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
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
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.caption.copyWith(
                    color: context.themeTextTertiary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTypography.currencySmall.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCloseButton(NumberFormat currencyFormat) {
    return SizedBox(
      width: double.infinity,
      child: PremiumButton(
        label: 'Encerrar Dia',
        icon: Icons.lock_rounded,
        variant: PremiumButtonVariant.primary,
        onPressed: _abrirFechamento,
      ),
    );
  }

  Widget _buildCaixaFechado() {
    return EmptyState(
      icon: Icons.account_balance_wallet_rounded,
      title: 'Caixa Fechado',
      message: 'Abra o caixa para iniciar as vendas',
      actionLabel: 'Abrir Caixa',
      actionIcon: Icons.lock_open_rounded,
      onAction: () => _abrirCaixa(),
    );
  }

  Widget _buildHistoryToggle() {
    return OutlinedButton.icon(
      onPressed: () => setState(() => _showHistory = !_showHistory),
      icon: Icon(
        _showHistory ? Icons.expand_less_rounded : Icons.history_rounded,
      ),
      label: Text(
        _showHistory ? 'Ocultar histÃ³rico' : 'Ver caixas anteriores',
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
      ),
    );
  }

  Widget _buildHistoryItem(CaixaData caixa, NumberFormat currencyFormat) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: PremiumCard(
        padding: AppSpacing.cardPadding,
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.smallWidget),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    size: 20,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppDateUtils.fromStorageToDateTimeBR(
                          caixa.dataAbertura,
                        ),
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${caixa.pedidosFinalizados} pedidos',
                        style: AppTypography.auxiliary,
                      ),
                    ],
                  ),
                ),
                StatusBadge(type: StatusType.fechado, isPill: true),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _buildInlineValue(
                    'Receita',
                    currencyFormat.format(caixa.receitaTotal),
                  ),
                ),
                Expanded(
                  child: _buildInlineValue(
                    'Contado',
                    currencyFormat.format(caixa.dinheiroContado),
                  ),
                ),
                Expanded(
                  child: _buildInlineValue(
                    caixa.diferencaCaixa >= 0 ? 'Sobra' : 'Falta',
                    currencyFormat.format(caixa.diferencaCaixa.abs()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInlineValue(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption),
        Text(value, style: AppTypography.labelLarge),
      ],
    );
  }

  Future<void> _abrirCaixa() async {
    final controller = TextEditingController();
    final saldo = await showDialog<double>(
      context: context,
      builder:
          (ctx) => Dialog(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            child: Container(
              padding: AppSpacing.cardPaddingXxl,
              decoration: BoxDecoration(
                borderRadius: AppRadius.dialogBorder,
                color: context.themeCard,
                border: Border.all(color: context.themeBorderSubtle),
                boxShadow: AppShadows.cardElevated,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: AppSpacing.massive,
                    height: AppSpacing.massive,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.success.withValues(alpha: 0.12),
                    ),
                    child: const Icon(
                      Icons.lock_open_rounded,
                      size: 28,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Iniciar dia', style: context.typography.titleLarge),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Informe o saldo inicial do caixa',
                    style: context.typography.bodyMedium.copyWith(
                      color: context.themeTextSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  PremiumTextField(
                    label: 'Saldo inicial (R\$)',
                    hint: '0,00',
                    controller: controller,
                    prefixIcon: Icons.attach_money_rounded,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Row(
                    children: [
                      Expanded(
                        child: PremiumButton(
                          label: 'Cancelar',
                          variant: PremiumButtonVariant.secondary,
                          isSmall: true,
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: PremiumButton(
                          label: 'Iniciar dia',
                          icon: Icons.lock_open_rounded,
                          isSmall: true,
                          customColor: AppColors.success,
                          onPressed: () {
                            final text = controller.text.trim();
                            if (text.isEmpty) return;
                            final normalized =
                                text.contains(',')
                                    ? text.replaceAll('.', '').replaceFirst(
                                      ',',
                                      '.',
                                    )
                                    : text;
                            final v = double.tryParse(normalized);
                            if (v == null || v < 0) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(
                                  content: Text('Valor invÃ¡lido'),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                              return;
                            }
                            Navigator.of(ctx).pop(v);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
    controller.dispose();

    if (saldo != null && mounted) {
      try {
        await ref
            .read(caixaRepositoryProvider)
            .abrirCaixa(AppDateUtils.nowStorage(), saldo);
        if (!mounted) return;
        AnimatedSnackBar.show(
          context: context,
          message: 'Dia iniciado e caixa aberto com sucesso!',
          icon: Icons.check_circle_rounded,
          color: AppColors.success,
        );
        ref.invalidate(caixaAbertoProvider);
        ref.invalidate(caixasProvider);
        ref.invalidate(diaOperacionalProvider);
        ref.invalidate(cardapiosProvider);
        ref.invalidate(cardapioAtivoProvider);
      } catch (e) {
        if (!mounted) return;
        AnimatedSnackBar.show(
          context: context,
          message: 'Erro ao abrir caixa: $e',
          icon: Icons.error_outline_rounded,
          color: AppColors.error,
        );
      }
    }
  }

  Future<void> _abrirFechamento() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const EncerrarDiaPage()));
    if (!mounted) return;
    ref.invalidate(caixaAbertoProvider);
    ref.invalidate(caixasProvider);
    ref.invalidate(diaOperacionalProvider);
    ref.invalidate(cardapiosProvider);
    ref.invalidate(cardapioAtivoProvider);
    ref.invalidate(caixaResumoAtualProvider);
  }
}

