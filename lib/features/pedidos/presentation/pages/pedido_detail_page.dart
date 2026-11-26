import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/design/responsive_layout.dart';
import 'package:bar_manager/features/pedidos/presentation/controllers/pedido_controller.dart';
import 'package:bar_manager/features/cardapio/presentation/controllers/cardapio_controller.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/produto_controller.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/categoria_controller.dart';
import 'package:bar_manager/features/estoque/presentation/controllers/estoque_controller.dart';
import 'package:bar_manager/features/caixa/presentation/controllers/caixa_controller.dart';
import 'package:bar_manager/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:bar_manager/shared/widgets/app_dialog.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/shared/services/user_error_message.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'package:bar_manager/core/utils/pix_payload.dart';
import 'package:bar_manager/features/configuracoes/presentation/controllers/configuracao_controller.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

class PedidoDetailPage extends ConsumerStatefulWidget {
  final int pedidoId;
  const PedidoDetailPage({super.key, required this.pedidoId});

  @override
  ConsumerState<PedidoDetailPage> createState() => _PedidoDetailPageState();
}

class _ConcaveHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(18, 0)
      ..quadraticBezierTo(0, 0, 0, 18)
      ..lineTo(0, size.height - 28)
      ..quadraticBezierTo(
        size.width / 2,
        size.height - 64,
        size.width,
        size.height - 28,
      )
      ..lineTo(size.width, 18)
      ..quadraticBezierTo(size.width, 0, size.width - 18, 0)
      ..close();
  }

  @override
  bool shouldReclip(_ConcaveHeaderClipper oldClipper) => false;
}

class _PagamentoPedido {
  const _PagamentoPedido({
    required this.tipo,
    required this.pix,
    required this.cartao,
    required this.dinheiro,
    required this.troco,
    required this.desconto,
  });

  final String tipo;
  final double pix;
  final double cartao;
  final double dinheiro;
  final double troco;
  final double desconto;
}

class _PedidoDetailPageState extends ConsumerState<PedidoDetailPage> {
  final Set<int> _itensEmAtualizacao = {};
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final pedidoAsync = ref.watch(getPedidoByIdProvider(widget.pedidoId));
    final itensAsync = ref.watch(getItensByPedidoIdProvider(widget.pedidoId));
    final currencyFormat = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
    );

    return pedidoAsync.when(
      loading: () => const AppShell(title: '', body: LoadingView()),
      error:
          (e, _) => AppShell(
            title: 'Erro',
            body: EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Erro ao carregar',
              message: userErrorMessage(e),
            ),
          ),
      data:
          (pedido) => AppShell(
            title: 'Pedido #${pedido.id}',
            actions:
                pedido.status == PedidoStatus.emAndamento.value
                    ? [
                      IconButton(
                        tooltip: 'Adicionar Item',
                        style: IconButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          shape: const CircleBorder(),
                          backgroundColor: AppColors.surfaceSecondary,
                          foregroundColor: AppColors.primary,
                        ),
                        onPressed: () => _addItensEmLote(pedido),
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ]
                    : null,
            bottomPanel:
                pedido.status == PedidoStatus.emAndamento.value
                    ? _buildCheckoutPanel(pedido)
                    : null,
            leading: IconButton(
              style: IconButton.styleFrom(
                minimumSize: const Size(48, 48),
                shape: const CircleBorder(),
                backgroundColor: AppColors.surfaceSecondary,
              ),
              icon: Icon(
                Icons.arrow_back_rounded,
                color: context.themeTextPrimary,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            body: ListView(
              padding: EdgeInsets.all(context.responsivePadding),
              children: [
                _buildHeader(pedido, currencyFormat),
                const SizedBox(height: AppSpacing.lg),
                if (pedido.status == PedidoStatus.emAndamento.value) ...[
                  _buildActions(pedido),
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (pedido.status == PedidoStatus.finalizado.value) ...[
                  PremiumButton(
                    label: 'Estornar pedido',
                    icon: Icons.undo_rounded,
                    variant: PremiumButtonVariant.danger,
                    onPressed: () => _estornarPedido(pedido),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                _buildSectionTitle('Itens do Pedido'),
                const SizedBox(height: AppSpacing.sm),
                itensAsync.when(
                  loading: () => const LoadingView(),
                  error:
                      (e, _) => EmptyState(
                        icon: Icons.error_outline_rounded,
                        title: 'Erro ao carregar itens',
                        message: userErrorMessage(e),
                      ),
                  data:
                      (itens) => _buildItensList(itens, currencyFormat, pedido),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildHeader(Pedido pedido, NumberFormat currencyFormat) {
    Color statusColor;
    String statusLabel;
    IconData statusIcon;
    StatusType statusType;

    switch (PedidoStatus.fromString(pedido.status)) {
      case PedidoStatus.emAndamento:
        statusColor = AppColors.statusEmAndamento;
        statusLabel = PedidoStatus.emAndamento.label;
        statusIcon = Icons.pending_rounded;
        statusType = StatusType.emAndamento;
        break;
      case PedidoStatus.finalizado:
        statusColor = AppColors.statusFinalizado;
        statusLabel = PedidoStatus.finalizado.label;
        statusIcon = Icons.check_circle_rounded;
        statusType = StatusType.finalizado;
        break;
      case PedidoStatus.cancelado:
        statusColor = AppColors.statusCancelado;
        statusLabel = PedidoStatus.cancelado.label;
        statusIcon = Icons.cancel_rounded;
        statusType = StatusType.cancelado;
        break;
      case PedidoStatus.estornado:
        statusColor = AppColors.warning;
        statusLabel = PedidoStatus.estornado.label;
        statusIcon = Icons.undo_rounded;
        statusType = StatusType.cancelado;
        break;
    }

    return ClipPath(
      clipper: _ConcaveHeaderClipper(),
      child: PremiumCard(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          52,
        ),
        borderColor: statusColor.withValues(alpha: 0.3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final identity = Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: AppSpacing.borderRadiusMd,
                      ),
                      child: Icon(statusIcon, size: 24, color: statusColor),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mesa ${pedido.mesa ?? '-'}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: context.themeTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Pedido #${pedido.id}',
                            style: TextStyle(
                              fontSize: 12,
                              color: context.themeTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
                final badge = StatusBadge(
                  type: statusType,
                  customLabel: statusLabel,
                  customColor: statusColor,
                  isPill: true,
                );

                if (constraints.maxWidth < 300) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      identity,
                      const SizedBox(height: AppSpacing.sm),
                      badge,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: identity),
                    const SizedBox(width: AppSpacing.sm),
                    badge,
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Abertura',
                        style: TextStyle(
                          fontSize: 11,
                          color: context.themeTextTertiary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppDateUtils.fromStorageToDateTimeBR(
                          pedido.dataAbertura,
                        ),
                        style: TextStyle(
                          fontSize: 13,
                          color: context.themeTextPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (pedido.dataFechamento != null)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Fechamento',
                          style: TextStyle(
                            fontSize: 11,
                            color: context.themeTextTertiary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppDateUtils.fromStorageToDateTimeBR(
                            pedido.dataFechamento!,
                          ),
                          style: TextStyle(
                            fontSize: 13,
                            color: context.themeTextPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runAlignment: WrapAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                Text(
                  'Valor Total',
                  style: TextStyle(
                    fontSize: 13,
                    color: context.themeTextSecondary,
                  ),
                ),
                Text(
                  currencyFormat.format(pedido.valorTotal),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ],
            ),
            if (pedido.desconto > 0) ...[
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  Text(
                    'Subtotal ${currencyFormat.format(pedido.valorTotal + pedido.desconto)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.themeTextSecondary,
                    ),
                  ),
                  Text(
                    'Desconto -${currencyFormat.format(pedido.desconto)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
            ],
            if (pedido.tipoPagamento != null &&
                pedido.tipoPagamento!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(
                    _paymentIcon(pedido.tipoPagamento!),
                    size: 20,
                    color: AppColors.modulePedidos,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Pagamento ${pedido.tipoPagamento}',
                      style: AppTypography.labelLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  if (pedido.receitaPix > 0)
                    _paymentValueBadge(
                      'Pix',
                      currencyFormat.format(pedido.receitaPix),
                      Icons.pix_rounded,
                    ),
                  if (pedido.receitaCartao > 0)
                    _paymentValueBadge(
                      'CartÃ£o',
                      currencyFormat.format(pedido.receitaCartao),
                      Icons.credit_card_rounded,
                    ),
                  if (pedido.receitaDinheiro > 0)
                    _paymentValueBadge(
                      'Recebido',
                      currencyFormat.format(pedido.receitaDinheiro),
                      Icons.money_rounded,
                    ),
                  if (pedido.troco > 0)
                    _paymentValueBadge(
                      'Troco',
                      currencyFormat.format(pedido.troco),
                      Icons.currency_exchange_rounded,
                      color: AppColors.warning,
                    ),
                ],
              ),
            ],
            if (pedido.observacoes != null &&
                pedido.observacoes!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Obs: ${pedido.observacoes}',
                style: TextStyle(
                  fontSize: 12,
                  color: context.themeTextSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _paymentIcon(String tipo) {
    return switch (tipo.toLowerCase()) {
      'pix' => Icons.pix_rounded,
      'cartÃ£o' || 'cartao' => Icons.credit_card_rounded,
      'dinheiro' => Icons.money_rounded,
      _ => Icons.account_balance_wallet_rounded,
    };
  }

  Widget _paymentValueBadge(
    String label,
    String value,
    IconData icon, {
    Color color = AppColors.modulePedidos,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: AppSpacing.borderRadiusSm,
        border: Border.all(color: color.withValues(alpha: .18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text('$label $value', style: AppTypography.labelSmall),
        ],
      ),
    );
  }

  Widget _buildActions(Pedido pedido) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        PremiumButton(
          label: 'Cancelar',
          icon: Icons.cancel_rounded,
          onPressed: () => _cancelarPedido(pedido),
          isSmall: true,
          variant: PremiumButtonVariant.danger,
        ),
      ],
    );
  }

  Widget _buildCheckoutPanel(Pedido pedido) {
    return SafeArea(
      top: false,
      bottom: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: context.themeCard,
          border: Border(top: BorderSide(color: context.themeBorderSubtle)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _paymentSummaryLine(
              'Subtotal',
              pedido.valorTotal + pedido.desconto,
              muted: true,
            ),
            _paymentSummaryLine('Desconto', -pedido.desconto, muted: true),
            _paymentSummaryLine('Total', pedido.valorTotal, emphasized: true),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: () => _finalizarPedidoModerno(pedido),
                icon: const Icon(Icons.check_circle_rounded),
                label: const Text('Finalizar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: context.themeTextSecondary,
      ),
    );
  }

  Widget _buildItensList(
    List<ItensPedidoData> itens,
    NumberFormat currencyFormat,
    Pedido pedido,
  ) {
    if (itens.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_rounded,
        title: 'Nenhum item',
        message: 'Adicione itens a este pedido.',
        actionLabel:
            pedido.status == PedidoStatus.emAndamento.value
                ? 'Adicionar Item'
                : null,
        actionIcon: Icons.add_rounded,
        onAction:
            pedido.status == PedidoStatus.emAndamento.value
                ? () => _addItensEmLote(pedido)
                : null,
      );
    }

    final produtosAsync = ref.watch(produtosListProvider);
    return produtosAsync.when(
      loading: () => const LoadingView(),
      error:
          (_, __) => Column(
            children:
                itens
                    .map(
                      (item) =>
                          _buildItemCard(item, null, currencyFormat, pedido),
                    )
                    .toList(),
          ),
      data: (produtos) {
        final produtosMap = {for (final p in produtos) p.id: p};
        return Column(
          children:
              itens.map((item) {
                final produto = produtosMap[item.produtoId];
                return _buildItemCard(item, produto, currencyFormat, pedido);
              }).toList(),
        );
      },
    );
  }

  Widget _buildItemCard(
    ItensPedidoData item,
    Produto? produto,
    NumberFormat currencyFormat,
    Pedido pedido,
  ) {
    final nome =
        item.produtoNomeSnapshot.isNotEmpty
            ? item.produtoNomeSnapshot
            : produto?.nome ?? 'Produto #${item.produtoId}';
    final categorias = ref.read(categoriasListProvider).valueOrNull ?? [];
    final categoriasMap = {for (final c in categorias) c.id: c};
    final catNome =
        item.categoriaNomeSnapshot.isNotEmpty
            ? item.categoriaNomeSnapshot
            : produto != null
            ? categoriasMap[produto.categoriaId]?.nome ?? ''
            : '';
    final isEmAndamento = pedido.status == PedidoStatus.emAndamento.value;
    final atualizando = _itensEmAtualizacao.contains(item.id);
    return PremiumCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.modulePedidos.withValues(alpha: 0.1),
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: const Icon(
                  Icons.restaurant_rounded,
                  size: 22,
                  color: AppColors.modulePedidos,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nome,
                      style: AppTypography.labelLarge.copyWith(
                        color: context.themeTextPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (catNome.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(catNome, style: AppTypography.caption),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                currencyFormat.format(item.subtotal),
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.modulePedidos,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${currencyFormat.format(item.precoUnitario)} por unidade',
                  maxLines: 2,
                  style: AppTypography.caption,
                ),
              ),
              if (isEmAndamento) ...[
                QuantityStepperField(
                  value: item.quantidade.round(),
                  min: 1,
                  isLoading: atualizando,
                  accentColor: AppColors.modulePedidos,
                  decreaseTooltip:
                      item.quantidade <= 1
                          ? 'Remover item'
                          : 'Diminuir quantidade',
                  onRemoveAtMin: () => _removerItem(item, pedido),
                  onChanged:
                      (novaQtd) => _alterarQuantidadeRapida(
                        item,
                        pedido,
                        novaQtd.toDouble(),
                      ),
                ),
                const SizedBox(width: AppSpacing.xs),
                IconButton(
                  tooltip: 'Remover item',
                  onPressed:
                      atualizando ? null : () => _removerItem(item, pedido),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: AppColors.error,
                    backgroundColor: AppColors.error.withValues(alpha: .08),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                ),
              ] else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: context.themeSurfaceSecondary,
                    borderRadius: AppSpacing.borderRadiusSm,
                  ),
                  child: Text(
                    '${item.quantidade.toStringAsFixed(item.quantidade == item.quantidade.truncateToDouble() ? 0 : 2)} unidade(s)',
                    style: AppTypography.labelMedium,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _alterarQuantidadeRapida(
    ItensPedidoData item,
    Pedido pedido,
    double novaQuantidade,
  ) async {
    setState(() => _itensEmAtualizacao.add(item.id));
    try {
      await ref
          .read(pedidoRepositoryProvider)
          .updateItemQuantidade(
            item.id,
            pedido.id,
            novaQuantidade,
            item.precoUnitario,
          );
      _invalidateOrderRelations();
    } catch (e) {
      if (mounted) ErrorDialog.show(context, message: userErrorMessage(e));
    } finally {
      if (mounted) setState(() => _itensEmAtualizacao.remove(item.id));
    }
  }

  Future<void> _removerItem(ItensPedidoData item, Pedido pedido) async {
    final confirm = await ConfirmationDialog.show(
      context,
      title: 'Remover Item',
      message: 'Deseja remover este item do pedido?',
      confirmLabel: 'Remover',
      icon: Icons.delete_outline_rounded,
      confirmColor: AppColors.error,
      isDanger: true,
    );
    if (confirm == true && mounted) {
      try {
        await ref
            .read(pedidoRepositoryProvider)
            .removeItemFromPedido(item.id, pedido.id);
        _invalidateOrderRelations();
        if (mounted) {
          AnimatedSnackBar.show(
            context: context,
            message: '${item.quantidade.toInt()} un devolvida(s) ao estoque',
            icon: Icons.check_rounded,
            color: AppColors.statusFinalizado,
          );
        }
      } catch (e) {
        if (mounted) ErrorDialog.show(context, message: userErrorMessage(e));
      }
    }
  }

  Future<void> _addItensEmLote(Pedido pedido) async {
    final cardapio = await ref.read(cardapioAtivoProvider.future);
    if (cardapio == null || !mounted) {
      if (mounted) {
        ErrorDialog.show(
          context,
          message: 'Nenhum cardÃ¡pio ativo para este dia.',
        );
      }
      return;
    }
    final menu = await ref.read(cardapioItensProvider(cardapio.id).future);
    if (!mounted) return;
    final produtos = ref.read(produtosListProvider).valueOrNull ?? [];
    final estoques = ref.read(estoquesProvider).valueOrNull ?? [];
    final estoque = {
      for (final e in estoques) e.produtoId: e.quantidadeAtual.toInt(),
    };
    final produtoMap = {for (final p in produtos) p.id: p};
    final categorias = ref.read(categoriasListProvider).valueOrNull ?? [];
    final selecionados = <int, int>{};
    String busca = '';
    int? categoriaId;

    final confirmou = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => StatefulBuilder(
            builder: (ctx, setLocal) {
              final visiveis =
                  menu.where((m) {
                    final p = produtoMap[m.produtoId];
                    return p != null &&
                        p.ativo &&
                        (categoriaId == null || p.categoriaId == categoriaId) &&
                        p.nome.toLowerCase().contains(busca);
                  }).toList();
              final unidades = selecionados.values.fold<int>(
                0,
                (a, b) => a + b,
              );
              final total = selecionados.entries.fold<double>(0, (soma, entry) {
                return soma + (produtoMap[entry.key]?.preco ?? 0) * entry.value;
              });

              return FractionallySizedBox(
                heightFactor: .92,
                child: Material(
                  color: context.themeCard,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.bottomSheet),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.lg,
                                AppSpacing.md,
                                AppSpacing.sm,
                                AppSpacing.sm,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppColors.modulePedidos.withValues(
                                        alpha: .12,
                                      ),
                                      borderRadius: AppSpacing.borderRadiusMd,
                                    ),
                                    child: const Icon(
                                      Icons.add_shopping_cart_rounded,
                                      color: AppColors.modulePedidos,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Adicionar itens',
                                          style: AppTypography.titleMedium,
                                        ),
                                        Text(
                                          'Selecione vÃ¡rios produtos de uma vez',
                                          style: AppTypography.caption,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Fechar',
                                    onPressed: () => Navigator.pop(ctx, false),
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.lg,
                              ),
                              child: TextField(
                                decoration: const InputDecoration(
                                  hintText: 'Buscar no cardÃ¡pio...',
                                  prefixIcon: Icon(Icons.search_rounded),
                                ),
                                onChanged:
                                    (v) =>
                                        setLocal(() => busca = v.toLowerCase()),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            SizedBox(
                              height: 42,
                              child: ListView(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                ),
                                scrollDirection: Axis.horizontal,
                                children: [
                                  PremiumChip(
                                    label: 'Todos',
                                    isSelected: categoriaId == null,
                                    selectedColor: AppColors.modulePedidos,
                                    onTap:
                                        () =>
                                            setLocal(() => categoriaId = null),
                                    isSmall: true,
                                  ),
                                  for (final categoria in categorias.where(
                                    (c) => menu.any(
                                      (m) =>
                                          produtoMap[m.produtoId]
                                              ?.categoriaId ==
                                          c.id,
                                    ),
                                  )) ...[
                                    const SizedBox(width: AppSpacing.sm),
                                    PremiumChip(
                                      label: categoria.nome,
                                      isSelected: categoriaId == categoria.id,
                                      selectedColor: AppColors.modulePedidos,
                                      onTap:
                                          () => setLocal(
                                            () => categoriaId = categoria.id,
                                          ),
                                      isSmall: true,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Expanded(
                              child:
                                  visiveis.isEmpty
                                      ? const EmptyState(
                                        icon: Icons.search_off_rounded,
                                        title: 'Nenhum item encontrado',
                                        message:
                                            'Altere a busca ou a categoria.',
                                      )
                                      : ListView.builder(
                                        padding: const EdgeInsets.fromLTRB(
                                          AppSpacing.lg,
                                          AppSpacing.sm,
                                          AppSpacing.lg,
                                          AppSpacing.lg,
                                        ),
                                        itemCount: visiveis.length,
                                        itemBuilder: (_, index) {
                                          final item = visiveis[index];
                                          final p = produtoMap[item.produtoId]!;
                                          final maximo = [
                                            estoque[p.id] ?? 0,
                                            item.quantidadeDisponivel.toInt(),
                                          ].reduce((a, b) => a < b ? a : b);
                                          final qtd = selecionados[p.id] ?? 0;
                                          final esgotado = maximo <= 0;
                                          final categoria =
                                              categorias
                                                  .where(
                                                    (c) =>
                                                        c.id == p.categoriaId,
                                                  )
                                                  .firstOrNull;
                                          return Container(
                                            margin: const EdgeInsets.only(
                                              bottom: AppSpacing.sm,
                                            ),
                                            padding: const EdgeInsets.all(
                                              AppSpacing.sm,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  qtd > 0
                                                      ? AppColors.modulePedidos
                                                          .withValues(
                                                            alpha: .07,
                                                          )
                                                      : context
                                                          .themeSurfaceSecondary,
                                              borderRadius:
                                                  AppSpacing.borderRadiusMd,
                                              border: Border.all(
                                                color:
                                                    qtd > 0
                                                        ? AppColors
                                                            .modulePedidos
                                                            .withValues(
                                                              alpha: .35,
                                                            )
                                                        : context
                                                            .themeBorderSubtle,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        p.nome,
                                                        maxLines: 2,
                                                        overflow:
                                                            TextOverflow
                                                                .ellipsis,
                                                        style: AppTypography
                                                            .labelLarge
                                                            .copyWith(
                                                              color:
                                                                  esgotado
                                                                      ? context
                                                                          .themeTextTertiary
                                                                      : context
                                                                          .themeTextPrimary,
                                                            ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        '${categoria?.nome ?? 'Sem categoria'} â€¢ R\$ ${p.preco.toStringAsFixed(2).replaceAll('.', ',')}',
                                                        maxLines: 1,
                                                        overflow:
                                                            TextOverflow
                                                                .ellipsis,
                                                        style:
                                                            AppTypography
                                                                .caption,
                                                      ),
                                                      Text(
                                                        esgotado
                                                            ? 'Esgotado'
                                                            : '$maximo disponÃ­veis',
                                                        style: AppTypography
                                                            .caption
                                                            .copyWith(
                                                              color:
                                                                  esgotado
                                                                      ? AppColors
                                                                          .error
                                                                      : AppColors
                                                                          .success,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: AppSpacing.sm,
                                                ),
                                                if (!esgotado)
                                                  Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      _batchQtyButton(
                                                        Icons.remove_rounded,
                                                        qtd > 0
                                                            ? () => setLocal(
                                                              () {
                                                                if (qtd == 1) {
                                                                  selecionados
                                                                      .remove(
                                                                        p.id,
                                                                      );
                                                                } else {
                                                                  selecionados[p
                                                                          .id] =
                                                                      qtd - 1;
                                                                }
                                                              },
                                                            )
                                                            : null,
                                                      ),
                                                      SizedBox(
                                                        width: 34,
                                                        child: Text(
                                                          '$qtd',
                                                          textAlign:
                                                              TextAlign.center,
                                                          style:
                                                              AppTypography
                                                                  .titleSmall,
                                                        ),
                                                      ),
                                                      _batchQtyButton(
                                                        Icons.add_rounded,
                                                        qtd < maximo
                                                            ? () => setLocal(
                                                              () =>
                                                                  selecionados[p
                                                                          .id] =
                                                                      qtd + 1,
                                                            )
                                                            : null,
                                                      ),
                                                    ],
                                                  ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                            ),
                          ],
                        ),
                      ),
                      SafeArea(
                        top: false,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.sm,
                            AppSpacing.lg,
                            AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: context.themeCard,
                            border: Border(
                              top: BorderSide(color: context.themeBorderSubtle),
                            ),
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final resumo = Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$unidades unidade(s)',
                                    style: AppTypography.caption,
                                  ),
                                  Text(
                                    NumberFormat.currency(
                                      locale: 'pt_BR',
                                      symbol: 'R\$',
                                    ).format(total),
                                    style: AppTypography.titleMedium,
                                  ),
                                ],
                              );
                              final adicionar = FilledButton.icon(
                                onPressed:
                                    selecionados.isEmpty
                                        ? null
                                        : () => Navigator.pop(ctx, true),
                                icon: const Icon(Icons.check_rounded),
                                label: const Text('Adicionar'),
                              );

                              if (constraints.maxWidth < 320) {
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    resumo,
                                    const SizedBox(height: AppSpacing.sm),
                                    adicionar,
                                  ],
                                );
                              }
                              return Row(
                                children: [
                                  Expanded(child: resumo),
                                  const SizedBox(width: AppSpacing.md),
                                  adicionar,
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
    );
    if (confirmou != true || !mounted) return;
    try {
      await ref
          .read(pedidoRepositoryProvider)
          .addItensToPedido(
            pedido.id,
            selecionados.map(
              (id, quantidade) => MapEntry(id, quantidade.toDouble()),
            ),
          );
      _invalidateOrderRelations();
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: '${selecionados.length} produto(s) adicionados ao pedido',
          icon: Icons.check_rounded,
          color: AppColors.success,
        );
      }
    } catch (e) {
      if (mounted) ErrorDialog.show(context, message: userErrorMessage(e));
    }
  }

  Widget _batchQtyButton(IconData icon, VoidCallback? onPressed) {
    return IconButton(
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        backgroundColor:
            onPressed == null
                ? context.themeSurfaceSecondary
                : AppColors.modulePedidos.withValues(alpha: .12),
        foregroundColor: AppColors.modulePedidos,
      ),
      icon: Icon(icon, size: 20),
    );
  }

  double? _parseMoney(String value) {
    final normalized = value.trim().replaceAll('R\$', '').replaceAll(' ', '');
    if (normalized.isEmpty) return 0;
    final decimal =
        normalized.contains(',')
            ? normalized.replaceAll('.', '').replaceAll(',', '.')
            : normalized;
    return double.tryParse(decimal);
  }

  void _prepareMoneyInput(TextEditingController controller) {
    final value = _parseMoney(controller.text);
    if (value == 0) {
      controller.clear();
      return;
    }
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );
  }

  Future<void> _finalizarPedidoModerno(Pedido pedido) async {
    final configuracaoRepository = ref.read(configuracaoRepositoryProvider);
    final pixTelefone = await configuracaoRepository.getValor('pix_telefone') ?? '';
    final pixCidade = await configuracaoRepository.getValor('pix_cidade') ?? 'SAO PAULO';
    final nomeEstabelecimento =
        await configuracaoRepository.getValor('nome_estabelecimento') ?? 'GESTOR CEZINHA';
    if (!mounted) return;
    final descontoController = TextEditingController();
    final pixController = TextEditingController();
    final cartaoController = TextEditingController();
    final dinheiroController = TextEditingController(
      text: pedido.valorTotal.toStringAsFixed(2).replaceAll('.', ','),
    );
    String? metodo;
    String? erro;

    final resultado = await showDialog<_PagamentoPedido>(
      context: context,
      builder:
          (dialogContext) => StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              final desconto = _parseMoney(descontoController.text) ?? -1;
              final totalLiquido =
                  (pedido.valorTotal - desconto)
                      .clamp(0, pedido.valorTotal)
                      .toDouble();
              final pix = _parseMoney(pixController.text) ?? -1;
              final cartao = _parseMoney(cartaoController.text) ?? -1;
              final dinheiro = _parseMoney(dinheiroController.text) ?? -1;
              final restanteMisto = totalLiquido - pix - cartao;
              final troco =
                  metodo == 'Dinheiro'
                      ? (dinheiro - totalLiquido)
                          .clamp(0, double.infinity)
                          .toDouble()
                      : metodo == 'Misto'
                      ? (dinheiro - restanteMisto)
                          .clamp(0, double.infinity)
                          .toDouble()
                      : 0.0;
              final valorPixQr =
                  metodo == 'Pix'
                      ? totalLiquido
                      : metodo == 'Misto' && pix > 0
                      ? pix
                      : 0.0;
              String? pixPayload;
              String? erroPix;
              if (pixTelefone.isNotEmpty && valorPixQr > 0) {
                try {
                  pixPayload = PixPayload.gerar(
                    telefone: pixTelefone,
                    nomeRecebedor: nomeEstabelecimento,
                    cidade: pixCidade,
                    valor: valorPixQr,
                    txid: 'PED${pedido.id}',
                  );
                } catch (e) {
                  erroPix = userErrorMessage(
                    e,
                    fallback: 'NÃ£o foi possÃ­vel gerar o QR Code Pix.',
                  );
                  pixPayload = null;
                }
              }

              bool confirmar() {
                erro = null;
                if (metodo == null) {
                  erro = 'Selecione a forma de pagamento.';
                } else if (desconto < 0 || desconto > pedido.valorTotal) {
                  erro = 'Informe um desconto entre zero e o total.';
                } else if (metodo == 'Dinheiro' && dinheiro < totalLiquido) {
                  erro = 'O valor recebido nÃ£o cobre o total do pedido.';
                } else if (metodo == 'Misto') {
                  if (pix < 0 || cartao < 0 || dinheiro < 0) {
                    erro = 'Os valores dos pagamentos nÃ£o podem ser negativos.';
                  } else if (pix + cartao > totalLiquido) {
                    erro = 'Pix e cartÃ£o nÃ£o podem ultrapassar o total.';
                  } else if (dinheiro < restanteMisto) {
                    erro = 'A soma dos pagamentos ainda nÃ£o cobre o total.';
                  } else if (totalLiquido > 0 &&
                      [
                            pix,
                            cartao,
                            dinheiro,
                          ].where((valor) => valor > 0).length <
                          2) {
                    erro = 'Use pelo menos duas formas no pagamento misto.';
                  }
                }
                if (erro != null) {
                  setDialogState(() {});
                  return false;
                }

                final pagamento = switch (metodo) {
                  'Pix' => _PagamentoPedido(
                    tipo: 'Pix',
                    pix: totalLiquido,
                    cartao: 0,
                    dinheiro: 0,
                    troco: 0,
                    desconto: desconto,
                  ),
                  'CartÃ£o' => _PagamentoPedido(
                    tipo: 'CartÃ£o',
                    pix: 0,
                    cartao: totalLiquido,
                    dinheiro: 0,
                    troco: 0,
                    desconto: desconto,
                  ),
                  'Dinheiro' => _PagamentoPedido(
                    tipo: 'Dinheiro',
                    pix: 0,
                    cartao: 0,
                    dinheiro: dinheiro,
                    troco: troco,
                    desconto: desconto,
                  ),
                  _ => _PagamentoPedido(
                    tipo: 'Misto',
                    pix: pix,
                    cartao: cartao,
                    dinheiro: dinheiro,
                    troco: troco,
                    desconto: desconto,
                  ),
                };
                Navigator.of(dialogContext).pop(pagamento);
                return true;
              }

              return AlertDialog(
                backgroundColor: context.themeCard,
                insetPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.lg,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: AppSpacing.borderRadiusXl,
                ),
                title: const Row(
                  children: [
                    Icon(
                      Icons.payments_rounded,
                      color: AppColors.modulePedidos,
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text('Finalizar pedido')),
                  ],
                ),
                content: SizedBox(
                  width: 460,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.modulePedidos.withValues(
                              alpha: .08,
                            ),
                            borderRadius: AppSpacing.borderRadiusMd,
                          ),
                          child: Column(
                            children: [
                              _paymentSummaryLine(
                                'Subtotal',
                                pedido.valorTotal,
                                muted: true,
                              ),
                              _paymentSummaryLine(
                                'Desconto',
                                -desconto
                                    .clamp(0, pedido.valorTotal)
                                    .toDouble(),
                                muted: true,
                              ),
                              const Divider(height: AppSpacing.md),
                              _paymentSummaryLine(
                                'Total a receber',
                                totalLiquido,
                                emphasized: true,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: descontoController,
                          onTap: () => _prepareMoneyInput(descontoController),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setDialogState(() => erro = null),
                          decoration: const InputDecoration(
                            labelText: 'Desconto geral',
                            prefixText: 'R\$ ',
                            prefixIcon: Icon(Icons.sell_outlined),
                            helperText: 'SerÃ¡ registrado nos relatÃ³rios.',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Forma de pagamento',
                          style: AppTypography.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _paymentMethodChip(
                                'Pix',
                                Icons.pix_rounded,
                                AppColors.moduleCardapio,
                                metodo,
                                () => setDialogState(() {
                                  metodo = 'Pix';
                                  erro = null;
                                }),
                              ),
                              _paymentMethodChip(
                                'CartÃ£o',
                                Icons.credit_card_rounded,
                                AppColors.modulePedidos,
                                metodo,
                                () => setDialogState(() {
                                  metodo = 'CartÃ£o';
                                  erro = null;
                                }),
                              ),
                              _paymentMethodChip(
                                'Dinheiro',
                                Icons.payments_outlined,
                                AppColors.moduleCaixa,
                                metodo,
                                () => setDialogState(() {
                                  metodo = 'Dinheiro';
                                  dinheiroController.text = totalLiquido
                                      .toStringAsFixed(2)
                                      .replaceAll('.', ',');
                                  erro = null;
                                }),
                              ),
                              _paymentMethodChip(
                                'Misto',
                                Icons.account_balance_wallet_outlined,
                                AppColors.warning,
                                metodo,
                                () => setDialogState(() {
                                  metodo = 'Misto';
                                  dinheiroController.clear();
                                  erro = null;
                                }),
                              ),
                            ],
                          ),
                        ),
                        if (metodo == 'Dinheiro') ...[
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: dinheiroController,
                            onTap: () => _prepareMoneyInput(dinheiroController),
                            autofocus: true,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: (_) => setDialogState(() => erro = null),
                            decoration: InputDecoration(
                              labelText: 'Valor recebido',
                              prefixText: 'R\$ ',
                              prefixIcon: const Icon(Icons.money_rounded),
                              helperText:
                                  troco > 0
                                      ? 'Troco: R\$ ${troco.toStringAsFixed(2).replaceAll('.', ',')}'
                                      : 'Informe quanto foi recebido.',
                            ),
                          ),
                        ],
                        if (metodo == 'Misto') ...[
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'DistribuiÃ§Ã£o do pagamento',
                            style: AppTypography.labelLarge,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: pixController,
                            onTap: () => _prepareMoneyInput(pixController),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: (_) => setDialogState(() => erro = null),
                            decoration: const InputDecoration(
                              labelText: 'Pix',
                              prefixText: 'R\$ ',
                              prefixIcon: Icon(Icons.pix_rounded),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: cartaoController,
                            onTap: () => _prepareMoneyInput(cartaoController),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: (_) => setDialogState(() => erro = null),
                            decoration: const InputDecoration(
                              labelText: 'CartÃ£o',
                              prefixText: 'R\$ ',
                              prefixIcon: Icon(Icons.credit_card_rounded),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: dinheiroController,
                            onTap: () => _prepareMoneyInput(dinheiroController),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: (_) => setDialogState(() => erro = null),
                            decoration: InputDecoration(
                              labelText: 'Dinheiro recebido',
                              prefixText: 'R\$ ',
                              prefixIcon: const Icon(Icons.money_rounded),
                              helperText:
                                  troco > 0
                                      ? 'Troco: R\$ ${troco.toStringAsFixed(2).replaceAll('.', ',')}'
                                      : 'O troco considera somente o dinheiro.',
                            ),
                          ),
                        ],
                        if (metodo == 'Pix' ||
                            (metodo == 'Misto' && pix > 0)) ...[
                          const SizedBox(height: AppSpacing.md),
                          if (pixPayload == null)
                            if (erroPix != null) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                erroPix,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ]
                            else
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withValues(alpha: .1),
                                borderRadius: AppSpacing.borderRadiusMd,
                              ),
                              child: const Text(
                                'Configure o telefone Pix em Mais â€º ConfiguraÃ§Ãµes para gerar o QR Code. A venda ainda pode ser registrada normalmente.',
                                style: AppTypography.bodySmall,
                              ),
                            )
                          else
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: .08),
                                borderRadius: AppSpacing.borderRadiusMd,
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'CobranÃ§a Pix â€¢ ${NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(valorPixQr)}',
                                    style: AppTypography.titleSmall,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Semantics(
                                    label:
                                        'QR Code Pix no valor de ${valorPixQr.toStringAsFixed(2)} reais',
                                    child: Container(
                                      color: Colors.white,
                                      padding: const EdgeInsets.all(8),
                                      child: QrImageView(
                                        data: pixPayload,
                                        version: QrVersions.auto,
                                        size: 176,
                                        backgroundColor: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  OutlinedButton.icon(
                                    onPressed: () async {
                                      await Clipboard.setData(
                                        ClipboardData(text: pixPayload!),
                                      );
                                      if (dialogContext.mounted) {
                                        ScaffoldMessenger.of(
                                          dialogContext,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'CÃ³digo Pix copiado.',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    icon: const Icon(Icons.copy_rounded),
                                    label: const Text('Copiar cÃ³digo Pix'),
                                  ),
                                ],
                              ),
                            ),
                        ],
                        if (erro != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            erro!,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text('Cancelar'),
                  ),
                  FilledButton.icon(
                    onPressed: _isSubmitting
                        ? null
                        : () async {
                            final passou = confirmar();
                            if (!passou) return;
                            setState(() => _isSubmitting = true);
                          },
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text(
                      _isSubmitting ? 'Processando...' : 'Confirmar venda',
                    ),
                  ),
                ],
              );
            },
          ),
    );

    descontoController.dispose();
    pixController.dispose();
    cartaoController.dispose();
    dinheiroController.dispose();
    if (resultado == null || !mounted) return;

    try {
      await ref
          .read(pedidoRepositoryProvider)
          .finalizarPedido(
            pedido.id,
            AppDateUtils.nowStorage(),
            pedido.valorTotal,
            tipoPagamento: resultado.tipo,
            receitaPix: resultado.pix,
            receitaCartao: resultado.cartao,
            receitaDinheiro: resultado.dinheiro,
            troco: resultado.troco,
            desconto: resultado.desconto,
          );
      _invalidateOrderRelations();
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: 'Pedido #${pedido.id} finalizado â€¢ ${resultado.tipo}',
          icon: Icons.check_rounded,
          color: AppColors.success,
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) ErrorDialog.show(context, message: userErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _paymentSummaryLine(
    String label,
    double value, {
    bool emphasized = false,
    bool muted = false,
  }) {
    final format = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style:
                  emphasized
                      ? AppTypography.titleSmall
                      : AppTypography.bodySmall.copyWith(
                        color: muted ? AppColors.textSecondary : null,
                      ),
            ),
          ),
          Text(
            format.format(value),
            style:
                emphasized
                    ? AppTypography.titleMedium.copyWith(
                      color: AppColors.modulePedidos,
                      fontWeight: FontWeight.w800,
                    )
                    : AppTypography.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _paymentMethodChip(
    String label,
    IconData icon,
    Color color,
    String? selected,
    VoidCallback onTap,
  ) {
    final isSelected = selected == label;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppSpacing.borderRadiusMd,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          constraints: const BoxConstraints(minHeight: 52, minWidth: 96),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color:
                isSelected ? color.withValues(alpha: .12) : context.themeCard,
            borderRadius: AppSpacing.borderRadiusMd,
            border: Border.all(
              color: isSelected ? color : context.themeBorderSubtle,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? color : context.themeTextSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: AppTypography.labelMedium.copyWith(
                  color: isSelected ? color : context.themeTextPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _invalidateOrderRelations() {
    final cardapio = ref.read(cardapioAtivoProvider).valueOrNull;
    if (cardapio != null) {
      ref.invalidate(cardapioItensProvider(cardapio.id));
    }
    ref.invalidate(getPedidoByIdProvider(widget.pedidoId));
    ref.invalidate(getItensByPedidoIdProvider(widget.pedidoId));
    ref.invalidate(getPedidosProvider(null));
    ref.invalidate(estoquesProvider);
    ref.invalidate(cardapioAtivoProvider);
    ref.invalidate(caixaResumoAtualProvider);
    ref.invalidate(dashboardControllerProvider);
  }

  Future<void> _estornarPedido(Pedido pedido) async {
    final confirmar = await PremiumDialog.show(
      context: context,
      title: 'Estornar pedido',
      message:
          'O estoque serÃ¡ devolvido e a venda permanecerÃ¡ no histÃ³rico como '
          'estornada. Para corrigir, crie um novo pedido.',
      confirmLabel: 'Estornar',
      icon: Icons.undo_rounded,
      isDanger: true,
    );
    if (confirmar != true || !mounted) return;
    try {
      await ref
          .read(pedidoRepositoryProvider)
          .estornarPedido(pedido.id, AppDateUtils.nowStorage());
      _invalidateOrderRelations();
    } catch (e) {
      if (mounted) ErrorDialog.show(context, message: userErrorMessage(e));
    }
  }

  Future<void> _cancelarPedido(Pedido pedido) async {
    final confirm = await ConfirmationDialog.show(
      context,
      title: 'Cancelar Pedido',
      message: 'Deseja cancelar o pedido #${pedido.id}?',
      cancelLabel: 'Manter pedido',
      confirmLabel: 'Cancelar pedido',
      icon: Icons.cancel_rounded,
      confirmColor: AppColors.error,
      isDanger: true,
    );
    if (confirm == true && mounted) {
      try {
        final now = AppDateUtils.nowStorage();
        await ref.read(pedidoRepositoryProvider).cancelarPedido(pedido.id, now);
        _invalidateOrderRelations();
        if (mounted) {
          AnimatedSnackBar.show(
            context: context,
            message:
                'Pedido #${pedido.id} cancelado; itens devolvidos ao estoque',
            icon: Icons.cancel_rounded,
            color: AppColors.error,
          );
          Navigator.of(context).pop(true);
        }
      } catch (e) {
        if (mounted) ErrorDialog.show(context, message: userErrorMessage(e));
      }
    }
  }
}

