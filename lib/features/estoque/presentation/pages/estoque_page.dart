import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/design/responsive_layout.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/features/estoque/presentation/controllers/estoque_controller.dart';
import 'package:bar_manager/features/estoque/domain/repositories/estoque_repository.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/produto_controller.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/categoria_controller.dart';
import 'package:bar_manager/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:bar_manager/shared/widgets/app_dialog.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:intl/intl.dart';

class EstoquePage extends ConsumerStatefulWidget {
  const EstoquePage({super.key});

  @override
  ConsumerState<EstoquePage> createState() => _EstoquePageState();
}

class _EstoquePageState extends ConsumerState<EstoquePage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _statusFilter = 'todos';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final estoquesAsync = ref.watch(estoquesProvider);
    final produtosAsync = ref.watch(produtosListProvider);

    return AppShell(
      title: 'Estoque',
      floatingActionButton: PremiumFAB(
        color: AppColors.primary,
        icon: Icons.swap_vert_rounded,
        semanticLabel: 'Nova movimentaÃ§Ã£o de estoque',
        onPressed: () => _openMovimentacao(context),
      ),
      body: Column(
        children: [
          Expanded(
            child: estoquesAsync.when(
              loading:
                  () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                    child: LoadingView(message: 'Carregando estoque...'),
                  ),
              error:
                  (e, _) => EmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Erro ao carregar',
                    message: 'NÃ£o foi possÃ­vel carregar o estoque.',
                    actionLabel: 'Tentar novamente',
                    actionIcon: Icons.refresh_rounded,
                    onAction: () => ref.invalidate(estoquesProvider),
                  ),
              data: (estoques) => _buildContent(estoques, produtosAsync),
            ),
          ),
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
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: AppRadius.cardBorder,
          ),
          child: const Icon(
            Icons.inventory_2_rounded,
            color: AppColors.primary,
            size: 22,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Estoque', style: AppTypography.pageTitle),
              Text(
                'Controle de saldo e lotes dos produtos',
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

  Widget _buildContent(
    List<EstoqueData> estoques,
    AsyncValue<List<Produto>> produtosAsync,
  ) {
    final produtos = produtosAsync.asData?.value ?? [];
    final produtosMap = {for (final p in produtos) p.id: p};
    final padding = context.responsivePadding;

    final estoquesOperacionais =
        estoques.where((e) => produtosMap[e.produtoId]?.ativo == true).toList();
    final criticalCount =
        estoquesOperacionais
            .where(
              (e) =>
                  e.quantidadeAtual <= e.quantidadeMinima &&
                  e.quantidadeAtual > 0,
            )
            .length;
    final soldOutCount =
        estoquesOperacionais.where((e) => e.quantidadeAtual <= 0).length;
    final availableCount =
        estoquesOperacionais.length - criticalCount - soldOutCount;
    final categorias = ref.watch(categoriasListProvider).valueOrNull ?? [];
    final categoriasMap = {for (final c in categorias) c.id: c};

    final filtered =
        estoques.where((e) {
          final produto = produtosMap[e.produtoId];
          if (produto == null) return false;
          if (!produto.ativo && _statusFilter != 'todos') return false;
          final baixo =
              e.quantidadeAtual > 0 &&
              e.quantidadeMinima > 0 &&
              e.quantidadeAtual <= e.quantidadeMinima;
          final esgotado = e.quantidadeAtual <= 0;
          if (_statusFilter == 'disponiveis' && (baixo || esgotado)) {
            return false;
          }
          if (_statusFilter == 'baixos' && !baixo) return false;
          if (_statusFilter == 'esgotados' && !esgotado) return false;
          if (_searchQuery.isEmpty) return true;
          final categoria =
              categoriasMap[produto.categoriaId]?.nome.toLowerCase() ?? '';
          return produto.nome.toLowerCase().contains(_searchQuery) ||
              categoria.contains(_searchQuery);
        }).toList();

    filtered.sort((a, b) {
      final pa = produtosMap[a.produtoId];
      final pb = produtosMap[b.produtoId];
      if (pa == null || pb == null) return 0;
      final catA = categoriasMap[pa.categoriaId]?.nome.toLowerCase() ?? 'zzz';
      final catB = categoriasMap[pb.categoriaId]?.nome.toLowerCase() ?? 'zzz';
      final catCmp = catA.compareTo(catB);
      if (catCmp != 0) return catCmp;
      return pa.nome.toLowerCase().compareTo(pb.nome.toLowerCase());
    });

    return Column(
      children: [
        _buildHeader(context),
        const SizedBox(height: AppSpacing.xxl),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: padding),
          child: PremiumSearchField(
            hintText: 'Buscar produto no estoque...',
            onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
            controller: _searchController,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: padding),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                PremiumChip(
                  label: 'Todos ${estoques.length}',
                  isSelected: _statusFilter == 'todos',
                  onTap: () => setState(() => _statusFilter = 'todos'),
                ),
                const SizedBox(width: AppSpacing.sm),
                PremiumChip(
                  label: 'DisponÃ­veis $availableCount',
                  icon: Icons.check_circle_outline_rounded,
                  isSelected: _statusFilter == 'disponiveis',
                  selectedColor: AppColors.success,
                  onTap: () => setState(() => _statusFilter = 'disponiveis'),
                ),
                const SizedBox(width: AppSpacing.sm),
                PremiumChip(
                  label: 'Baixos $criticalCount',
                  icon: Icons.warning_amber_rounded,
                  isSelected: _statusFilter == 'baixos',
                  selectedColor: AppColors.warning,
                  onTap: () => setState(() => _statusFilter = 'baixos'),
                ),
                const SizedBox(width: AppSpacing.sm),
                PremiumChip(
                  label: 'Esgotados $soldOutCount',
                  icon: Icons.error_outline_rounded,
                  isSelected: _statusFilter == 'esgotados',
                  selectedColor: AppColors.error,
                  onTap: () => setState(() => _statusFilter = 'esgotados'),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: AppSpacing.md),
        Expanded(
          child:
              filtered.isEmpty
                  ? EmptyState(
                    icon: Icons.warehouse_rounded,
                    title:
                        _searchQuery.isNotEmpty
                            ? 'Nenhum produto encontrado'
                            : 'Estoque vazio',
                    message:
                        _searchQuery.isNotEmpty
                            ? 'Tente outro termo de busca.'
                            : 'Adicione produtos ao estoque para comeÃ§ar.',
                  )
                  : RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(estoquesProvider);
                      ref.invalidate(produtosListProvider);
                      ref.invalidate(dashboardControllerProvider);
                    },
                    color: AppColors.primary,
                    child: ListView.builder(
                      padding: EdgeInsets.fromLTRB(
                        padding,
                        0,
                        padding,
                        AppSpacing.huge + 52,
                      ),
                      itemCount: filtered.length,
                      itemBuilder:
                          (_, i) => _buildStockCard(
                            filtered[i],
                            produtosMap,
                            categoriasMap,
                          ),
                    ),
                  ),
        ),
      ],
    );
  }

  Widget _buildStockCard(
    EstoqueData estoque,
    Map<int, Produto> produtosMap,
    Map<int, Categoria> categoriasMap,
  ) {
    final produto = produtosMap[estoque.produtoId];
    if (produto == null) return const SizedBox.shrink();
    final categoria = categoriasMap[produto.categoriaId];

    final isEc = produto.tipo == ProdutoTipo.ec.value;
    final tipoColor = isEc ? AppColors.primary : AppColors.secondary;
    final isLow =
        estoque.quantidadeAtual <= estoque.quantidadeMinima &&
        estoque.quantidadeAtual > 0;
    final isSoldOut = estoque.quantidadeAtual <= 0;

    final progressMax = (estoque.quantidadeMinima * 3).clamp(
      1.0,
      double.infinity,
    );

    String statusLabel;
    Color statusColor;
    if (!produto.ativo) {
      statusLabel = 'Inativo';
      statusColor = context.themeTextTertiary;
    } else if (isSoldOut) {
      statusLabel = 'Esgotado';
      statusColor = AppColors.error;
    } else if (isLow) {
      statusLabel = 'CrÃ­tico';
      statusColor = AppColors.warning;
    } else {
      statusLabel = 'DisponÃ­vel';
      statusColor = AppColors.success;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: PremiumCard(
        borderColor:
            isSoldOut
                ? AppColors.error.withValues(alpha: 0.4)
                : isLow
                ? AppColors.warning.withValues(alpha: 0.5)
                : null,
        boxShadow:
            isLow
                ? [
                  BoxShadow(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    blurRadius: 20,
                    spreadRadius: 0,
                    offset: Offset.zero,
                  ),
                ]
                : isSoldOut
                ? [
                  BoxShadow(
                    color: AppColors.error.withValues(alpha: 0.06),
                    blurRadius: 12,
                    spreadRadius: 0,
                    offset: Offset.zero,
                  ),
                ]
                : null,
        onTap:
            produto.ativo
                ? () => _openMovimentacao(context, produtoId: produto.id)
                : () => _openHistorico(estoque.produtoId, produto.nome),
        child: Opacity(
          opacity: !produto.ativo ? 0.68 : 1.0,
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: tipoColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(
                        AppRadius.smallWidget,
                      ),
                    ),
                    child: Icon(
                      isEc ? Icons.kebab_dining_rounded : Icons.egg_rounded,
                      size: 22,
                      color: tipoColor,
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${categoria?.nome ?? 'Sem categoria'} â€¢ ${produto.nome}',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(width: AppSpacing.sm),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${estoque.quantidadeAtual.toInt()} un',
                                  style: context.typography.titleMedium
                                      .copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: statusColor,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                StatusBadge(
                                  type: isEc ? StatusType.ec : StatusType.m,
                                  isPill: true,
                                  compact: true,
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.sm),
                        PremiumProgressBar(
                          value: estoque.quantidadeAtual,
                          max: progressMax,
                          height: 6,
                        ),
                        SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            StatusBadge(
                              type: StatusType.custom,
                              customLabel: statusLabel,
                              customColor: statusColor,
                              isPill: true,
                            ),
                            Text(
                              estoque.quantidadeMinima > 0
                                  ? 'MÃ­nimo: ${estoque.quantidadeMinima.toInt()} un'
                                  : 'Sem mÃ­nimo definido',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: context.themeTextSecondary,
                      size: 20,
                    ),
                    onSelected: (v) {
                      if (v == 'ajustar') {
                        _openMovimentacao(context, produtoId: produto.id);
                      } else if (v == 'minimo') {
                        _ajustarMinimo(estoque, produto.nome);
                      } else if (v == 'historico') {
                        _openHistorico(estoque.produtoId, produto.nome);
                      }
                    },
                    itemBuilder:
                        (_) => [
                          if (produto.ativo)
                            const PopupMenuItem(
                              value: 'ajustar',
                              child: Row(
                                children: [
                                  Icon(Icons.swap_vert_rounded, size: 18),
                                  SizedBox(width: AppSpacing.md),
                                  Text('Movimentar'),
                                ],
                              ),
                            ),
                          if (produto.ativo)
                            const PopupMenuItem(
                              value: 'minimo',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.settings_rounded,
                                    size: 18,
                                    color: AppColors.info,
                                  ),
                                  SizedBox(width: AppSpacing.md),
                                  Text(
                                    'Qtd. MÃ­nima',
                                    style: TextStyle(color: AppColors.info),
                                  ),
                                ],
                              ),
                            ),
                          const PopupMenuItem(
                            value: 'historico',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.history_rounded,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                SizedBox(width: AppSpacing.md),
                                Text(
                                  'HistÃ³rico',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                  ),
                ],
              ),
              if (isSoldOut && produto.ativo) ...[
                SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: PremiumButton(
                    label: 'Repor Estoque',
                    icon: Icons.add_rounded,
                    onPressed:
                        () => _showAddStockSheet(
                          produtoId: produto.id,
                          nomeProduto: produto.nome,
                        ),
                    isSmall: true,
                    customColor: AppColors.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showAddStockSheet({
    required int produtoId,
    required String nomeProduto,
  }) {
    final qtdController = TextEditingController();
    final valorTotalController = TextEditingController();
    var origem = OrigemEntradaEstoque.producao;

    PremiumBottomSheet.show(
      context: context,
      title: 'Repor Estoque',
      icon: Icons.add_rounded,
      color: AppColors.primary,
      height: 0.72,
      child: StatefulBuilder(
        builder:
            (sheetContext, setSheetState) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nomeProduto, style: AppTypography.titleLarge),
                SizedBox(height: AppSpacing.lg),
                Text('Origem da entrada', style: AppTypography.labelLarge),
                RadioListTile<OrigemEntradaEstoque>(
                  contentPadding: EdgeInsets.zero,
                  value: OrigemEntradaEstoque.producao,
                  groupValue: origem,
                  title: const Text('ProduÃ§Ã£o prÃ³pria'),
                  subtitle: const Text('Usa o custo atual da ficha tÃ©cnica'),
                  onChanged: (value) => setSheetState(() => origem = value!),
                ),
                RadioListTile<OrigemEntradaEstoque>(
                  contentPadding: EdgeInsets.zero,
                  value: OrigemEntradaEstoque.compraPronta,
                  groupValue: origem,
                  title: const Text('Comprado pronto'),
                  subtitle: const Text('Informe quanto pagou pela compra'),
                  onChanged: (value) => setSheetState(() => origem = value!),
                ),
                PremiumTextField(
                  label: 'Quantidade',
                  hint: 'Ex: 10',
                  controller: qtdController,
                  prefixIcon: Icons.numbers_rounded,
                  keyboardType: TextInputType.number,
                ),
                if (origem == OrigemEntradaEstoque.compraPronta) ...[
                  SizedBox(height: AppSpacing.lg),
                  PremiumTextField(
                    label: 'Valor total pago',
                    hint: 'Ex: 85,00',
                    controller: valorTotalController,
                    prefixIcon: Icons.payments_outlined,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ],
                SizedBox(height: AppSpacing.xxl),
                PremiumButton(
                  label: 'Adicionar ao Estoque',
                  icon: Icons.check_rounded,
                  onPressed: () async {
                    final qtd = double.tryParse(
                      qtdController.text.replaceAll(',', '.'),
                    );
                    final valorTotal = double.tryParse(
                      valorTotalController.text.replaceAll(',', '.'),
                    );
                    if (qtd == null || qtd <= 0 || qtd % 1 != 0) {
                      ScaffoldMessenger.of(sheetContext).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Informe uma quantidade inteira vÃ¡lida',
                          ),
                          backgroundColor: AppColors.error,
                        ),
                      );
                      return;
                    }
                    if (origem == OrigemEntradaEstoque.compraPronta &&
                        (valorTotal == null || valorTotal <= 0)) {
                      ScaffoldMessenger.of(sheetContext).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Informe o valor total pago pela compra',
                          ),
                          backgroundColor: AppColors.error,
                        ),
                      );
                      return;
                    }
                    try {
                      await ref
                          .read(estoqueRepositoryProvider)
                          .ajustarEstoque(
                            produtoId,
                            MovimentacaoTipo.entrada.value,
                            qtd,
                            null,
                            origem: origem,
                            valorTotalEntrada:
                                origem == OrigemEntradaEstoque.compraPronta
                                    ? valorTotal
                                    : null,
                          );
                      if (!sheetContext.mounted) return;
                      Navigator.of(sheetContext).pop();
                      ref.invalidate(estoquesProvider);
                      ref.invalidate(dashboardControllerProvider);
                    } catch (e) {
                      if (!sheetContext.mounted) return;
                      ErrorDialog.show(sheetContext, message: '$e');
                    }
                  },
                  customColor: AppColors.primary,
                ),
              ],
            ),
      ),
    );
  }

  Future<void> _openMovimentacao(BuildContext context, {int? produtoId}) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MovimentacaoFormPage(produtoId: produtoId),
      ),
    );
    if (result == true && mounted) {
      ref.invalidate(estoquesProvider);
      ref.invalidate(dashboardControllerProvider);
    }
  }

  Future<void> _ajustarMinimo(EstoqueData estoque, String nomeProduto) async {
    final controller = TextEditingController(
      text: estoque.quantidadeMinima.toStringAsFixed(0),
    );
    final value = await showDialog<double>(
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
                      color: AppColors.info.withValues(alpha: 0.12),
                    ),
                    child: const Icon(
                      Icons.settings_rounded,
                      size: 28,
                      color: AppColors.info,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Qtd. MÃ­nima', style: context.typography.titleLarge),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Defina a quantidade mÃ­nima para "$nomeProduto"',
                    style: AppTypography.bodyMedium.copyWith(
                      color: context.themeTextSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: AppSpacing.md),
                  PremiumTextField(
                    label: 'Quantidade mÃ­nima',
                    controller: controller,
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: AppSpacing.xxl),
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
                          label: 'Salvar',
                          isSmall: true,
                          customColor: AppColors.primary,
                          onPressed: () {
                            final text = controller.text.trim();
                            if (text.isEmpty) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Informe a quantidade mÃ­nima',
                                  ),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                              return;
                            }
                            final v = double.tryParse(
                              text.replaceAll(',', '.'),
                            );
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

    if (value != null && mounted) {
      try {
        await ref
            .read(estoqueRepositoryProvider)
            .updateQuantidadeMinima(estoque.produtoId, value);
        ref.invalidate(estoquesProvider);
        ref.invalidate(dashboardControllerProvider);
        if (!mounted) return;
        AnimatedSnackBar.show(
          context: context,
          message: 'Quantidade mÃ­nima atualizada',
          icon: Icons.check_circle_rounded,
          color: AppColors.success,
        );
      } catch (e) {
        if (!mounted) return;
        ErrorDialog.show(context, message: '$e');
      }
    }
  }

  Future<void> _openHistorico(int produtoId, String produtoNome) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => HistoricoEstoquePage(
              produtoId: produtoId,
              produtoNome: produtoNome,
            ),
      ),
    );
  }
}

// ===== HISTORICO ESTOQUE PAGE =====

class HistoricoEstoquePage extends ConsumerWidget {
  final int produtoId;
  final String produtoNome;

  const HistoricoEstoquePage({
    super.key,
    required this.produtoId,
    required this.produtoNome,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movimentos = ref.watch(movimentacoesEstoqueProvider(produtoId));
    final lotesAsync = ref.watch(lotesEstoqueProvider(produtoId));
    return AppShell(
      title: 'HistÃ³rico do estoque',
      automaticallyImplyLeading: true,
      body: movimentos.when(
        loading:
            () => const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
              child: LoadingView(message: 'Carregando movimentaÃ§Ãµes...'),
            ),
        error:
            (error, _) => EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Erro ao carregar',
              message: 'NÃ£o foi possÃ­vel carregar o histÃ³rico.',
            ),
        data: (itens) {
          if (itens.isEmpty) {
            return const EmptyState(
              icon: Icons.history_rounded,
              title: 'Nenhuma movimentaÃ§Ã£o',
              message: 'As entradas e saÃ­das aparecerÃ£o aqui.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(movimentacoesEstoqueProvider(produtoId));
              ref.invalidate(lotesEstoqueProvider(produtoId));
            },
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(
                context.responsivePadding,
                AppSpacing.md,
                context.responsivePadding,
                AppSpacing.xxl,
              ),
              itemCount: itens.length + 1,
              separatorBuilder:
                  (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                if (index == 0) {
                  final lotes =
                      lotesAsync.valueOrNull ?? const <LotesEstoqueData>[];
                  final ativos =
                      lotes
                          .where((lote) => lote.quantidadeDisponivel > 0)
                          .toList();
                  final quantidade = ativos.fold<double>(
                    0,
                    (total, lote) => total + lote.quantidadeDisponivel,
                  );
                  final custoTotal = ativos.fold<double>(
                    0,
                    (total, lote) =>
                        total + lote.quantidadeDisponivel * lote.custoUnitario,
                  );
                  final custoMedio =
                      quantidade == 0 ? 0 : custoTotal / quantidade;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          produtoNome,
                          style: context.typography.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${itens.length} movimentaÃ§Ã£o(Ãµes) auditada(s)',
                          style: context.typography.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        PremiumCard(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.smallWidget,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.layers_outlined,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${ativos.length} lote(s) ativo(s) Â· ${quantidade.toInt()} un.',
                                      style: context.typography.titleSmall,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Custo mÃ©dio atual: ${NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(custoMedio)} Â· saÃ­da FIFO',
                                      style: context.typography.caption,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }
                final movimento = itens[index - 1];
                final entrada =
                    movimento.tipo == MovimentacaoTipo.entrada.value;
                final cor = entrada ? AppColors.success : AppColors.error;
                final sinal = entrada ? '+' : 'âˆ’';
                return PremiumCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: cor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(
                            AppRadius.smallWidget,
                          ),
                        ),
                        child: Icon(
                          entrada
                              ? Icons.south_west_rounded
                              : Icons.north_east_rounded,
                          color: cor,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    entrada ? 'Entrada' : 'SaÃ­da',
                                    style: context.typography.titleSmall,
                                  ),
                                ),
                                Text(
                                  '$sinal${movimento.quantidade.toInt()} un.',
                                  style: context.typography.titleSmall.copyWith(
                                    color: cor,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${movimento.saldoAnterior.toInt()} â†’ ${movimento.saldoPosterior.toInt()} Â· ${DateFormat('dd/MM/yyyy HH:mm', 'pt_BR').format(movimento.createdAt)}',
                              style: context.typography.caption,
                            ),
                            if (movimento.observacao?.trim().isNotEmpty ==
                                    true ||
                                movimento.pedidoId != null) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                movimento.observacao?.trim().isNotEmpty == true
                                    ? movimento.observacao!
                                    : 'Pedido #${movimento.pedidoId}',
                                style: context.typography.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ===== MOVIMENTACAO FORM PAGE =====

class MovimentacaoFormPage extends ConsumerStatefulWidget {
  final int? produtoId;
  const MovimentacaoFormPage({super.key, this.produtoId});

  @override
  ConsumerState<MovimentacaoFormPage> createState() =>
      _MovimentacaoFormPageState();
}

class _MovimentacaoFormPageState extends ConsumerState<MovimentacaoFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _quantidadeController;
  late TextEditingController _observacaoController;
  late TextEditingController _minimaController;
  late TextEditingController _valorTotalController;
  int? _selectedProdutoId;
  String _tipo = MovimentacaoTipo.entrada.value;
  final OrigemEntradaEstoque _origem = OrigemEntradaEstoque.producao;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedProdutoId = widget.produtoId;
    _quantidadeController = TextEditingController();
    _observacaoController = TextEditingController();
    _minimaController = TextEditingController();
    _valorTotalController = TextEditingController();
    if (_selectedProdutoId != null) {
      _loadEstoqueAtual(_selectedProdutoId!);
    }
  }

  Future<void> _loadEstoqueAtual(int produtoId) async {
    try {
      final estoque = await ref
          .read(estoqueRepositoryProvider)
          .getEstoqueByProdutoId(produtoId);
      if (estoque != null && mounted) {
        setState(() {
          _minimaController.text =
              estoque.quantidadeMinima > 0
                  ? estoque.quantidadeMinima.toStringAsFixed(0)
                  : '';
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _quantidadeController.dispose();
    _observacaoController.dispose();
    _minimaController.dispose();
    _valorTotalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final produtosAsync = ref.watch(produtosListProvider);

    return AppShell(
      title: 'MovimentaÃ§Ã£o de Estoque',
      automaticallyImplyLeading: true,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tipo de MovimentaÃ§Ã£o',
                style: AppTypography.auxiliary.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap:
                          () => setState(
                            () => _tipo = MovimentacaoTipo.entrada.value,
                          ),
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 200),
                        padding: EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          borderRadius: AppRadius.cardBorder,
                          color:
                              _tipo == MovimentacaoTipo.entrada.value
                                  ? AppColors.success.withValues(alpha: 0.12)
                                  : context.themeSurfaceSecondary,
                          border: Border.all(
                            color:
                                _tipo == MovimentacaoTipo.entrada.value
                                    ? AppColors.success.withValues(alpha: 0.5)
                                    : context.themeBorderSubtle,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.add_circle_outline_rounded,
                              size: 28,
                              color:
                                  _tipo == MovimentacaoTipo.entrada.value
                                      ? AppColors.success
                                      : context.themeTextTertiary,
                            ),
                            SizedBox(height: AppSpacing.sm),
                            Text(
                              'Entrada',
                              style: AppTypography.labelLarge.copyWith(
                                fontWeight: FontWeight.w600,
                                color:
                                    _tipo == MovimentacaoTipo.entrada.value
                                        ? AppColors.success
                                        : context.themeTextSecondary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Adicionar ao estoque',
                              style: AppTypography.caption.copyWith(
                                color:
                                    _tipo == MovimentacaoTipo.entrada.value
                                        ? AppColors.success.withValues(
                                          alpha: 0.7,
                                        )
                                        : context.themeTextTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: GestureDetector(
                      onTap:
                          () => setState(
                            () => _tipo = MovimentacaoTipo.saida.value,
                          ),
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 200),
                        padding: EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          borderRadius: AppRadius.cardBorder,
                          color:
                              _tipo == MovimentacaoTipo.saida.value
                                  ? AppColors.error.withValues(alpha: 0.12)
                                  : context.themeSurfaceSecondary,
                          border: Border.all(
                            color:
                                _tipo == MovimentacaoTipo.saida.value
                                    ? AppColors.error.withValues(alpha: 0.5)
                                    : context.themeBorderSubtle,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.remove_circle_outline_rounded,
                              size: 28,
                              color:
                                  _tipo == MovimentacaoTipo.saida.value
                                      ? AppColors.error
                                      : context.themeTextTertiary,
                            ),
                            SizedBox(height: AppSpacing.sm),
                            Text(
                              'SaÃ­da',
                              style: AppTypography.labelLarge.copyWith(
                                fontWeight: FontWeight.w600,
                                color:
                                    _tipo == MovimentacaoTipo.saida.value
                                        ? AppColors.error
                                        : context.themeTextSecondary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Remover do estoque',
                              style: AppTypography.caption.copyWith(
                                color:
                                    _tipo == MovimentacaoTipo.saida.value
                                        ? AppColors.error.withValues(alpha: 0.7)
                                        : context.themeTextTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.lg),
              Text(
                'Produto',
                style: AppTypography.auxiliary.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              produtosAsync.when(
                loading: () => const LoadingView(),
                error:
                    (e, _) =>
                        Text('$e', style: TextStyle(color: AppColors.error)),
                data: (produtos) {
                  final ativos = produtos.where((p) => p.ativo).toList();
                  final categorias =
                      ref.watch(categoriasListProvider).valueOrNull ?? [];
                  final categoriasMap = {for (final c in categorias) c.id: c};
                  final grouped = <int?, List<Produto>>{};
                  for (final p in ativos) {
                    grouped.putIfAbsent(p.categoriaId, () => []).add(p);
                  }
                  final sortedCatIds =
                      grouped.keys.toList()..sort((a, b) {
                        final na = categoriasMap[a]?.nome.toLowerCase() ?? '';
                        final nb = categoriasMap[b]?.nome.toLowerCase() ?? '';
                        return na.compareTo(nb);
                      });
                  for (final catId in sortedCatIds) {
                    grouped[catId]!.sort(
                      (a, b) =>
                          a.nome.toLowerCase().compareTo(b.nome.toLowerCase()),
                    );
                  }
                  final dropdownItems = <DropdownMenuItem<int>>[];
                  for (final catId in sortedCatIds) {
                    final cat = categoriasMap[catId];
                    dropdownItems.add(
                      DropdownMenuItem(
                        value: null,
                        enabled: false,
                        child: Text(
                          cat?.nome ?? 'Sem categoria',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.info,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                    for (final p in grouped[catId]!) {
                      final isEc = p.tipo == ProdutoTipo.ec.value;
                      dropdownItems.add(
                        DropdownMenuItem(
                          value: p.id,
                          child: Row(
                            children: [
                              Icon(
                                isEc
                                    ? Icons.kebab_dining_rounded
                                    : Icons.egg_rounded,
                                size: 16,
                                color:
                                    isEc
                                        ? AppColors.primary
                                        : AppColors.secondary,
                              ),
                              SizedBox(width: AppSpacing.sm),
                              Text(p.nome, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      );
                    }
                  }
                  return DropdownButtonFormField<int>(
                    isExpanded: true,
                    value: _selectedProdutoId,
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.inventory_2_rounded),
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.inputBorder,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppRadius.inputBorder,
                        borderSide: BorderSide(
                          color: context.themeBorderSubtle,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppRadius.inputBorder,
                        borderSide: BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                      filled: true,
                      fillColor: context.themeSurfaceSecondary,
                    ),
                    dropdownColor: context.themeCard,
                    style: TextStyle(color: context.themeTextPrimary),
                    hint: Text(
                      'Selecione um produto',
                      style: TextStyle(color: context.themeTextSecondary),
                    ),
                    items: dropdownItems,
                    onChanged: (v) {
                      setState(() => _selectedProdutoId = v);
                      if (v != null) _loadEstoqueAtual(v);
                    },
                    validator: (v) => v == null ? 'Selecione um produto' : null,
                  );
                },
              ),
              SizedBox(height: AppSpacing.lg),
              PremiumTextField(
                label: 'Quantidade',
                hint: 'Ex: 10',
                controller: _quantidadeController,
                prefixIcon: Icons.numbers_rounded,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Informe a quantidade';
                  }
                  if (double.tryParse(v) == null) {
                    return 'Quantidade invÃ¡lida';
                  }
                  final qtd = double.parse(v);
                  if (qtd <= 0) return 'Deve ser maior que zero';
                  if (qtd % 1 != 0) return 'Informe unidades inteiras';
                  return null;
                },
              ),
              if (_tipo == MovimentacaoTipo.entrada.value &&
                  _origem == OrigemEntradaEstoque.compraPronta) ...[
                SizedBox(height: AppSpacing.lg),
                PremiumTextField(
                  label: 'Valor total pago',
                  hint: 'Ex: 85,00',
                  controller: _valorTotalController,
                  prefixIcon: Icons.payments_outlined,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Informe o valor total';
                    }
                    final parsed = double.tryParse(v.replaceAll(',', '.'));
                    if (parsed == null || parsed <= 0) {
                      return 'Valor invÃ¡lido';
                    }
                    return null;
                  },
                ),
              ],
              SizedBox(height: AppSpacing.lg),
              PremiumTextField(
                label: 'ObservaÃ§Ãµes',
                hint: 'Detalhes adicionais...',
                controller: _observacaoController,
                prefixIcon: Icons.notes_rounded,
                maxLines: 2,
              ),
              SizedBox(height: AppSpacing.xxxl),
              SizedBox(
                width: double.infinity,
                child: PremiumButton(
                  label: 'Salvar MovimentaÃ§Ã£o',
                  icon: Icons.save_rounded,
                  isLoading: _isSaving,
                  customColor: AppColors.primary,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final qtd = double.parse(_quantidadeController.text);
      final valorTotal = _valorTotalController.text.isNotEmpty
          ? double.parse(_valorTotalController.text.replaceAll(',', '.'))
          : null;
      await ref
          .read(estoqueRepositoryProvider)
          .ajustarEstoque(
            _selectedProdutoId!,
            _tipo,
            qtd,
            _observacaoController.text.trim().isEmpty
                ? null
                : _observacaoController.text.trim(),
            origem: _origem,
            valorTotalEntrada: valorTotal,
          );
      if (!mounted) return;
      Navigator.of(context).pop(true);
      ref.invalidate(estoquesProvider);
      ref.invalidate(dashboardControllerProvider);
      AnimatedSnackBar.show(
        context: context,
        message: 'MovimentaÃ§Ã£o registrada com sucesso!',
        icon: Icons.check_circle_rounded,
        color: AppColors.success,
      );
    } catch (e) {
      if (!mounted) return;
      ErrorDialog.show(context, message: '$e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

