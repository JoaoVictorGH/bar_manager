import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/design/responsive_layout.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/produto_controller.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/categoria_controller.dart';
import 'package:bar_manager/features/produtos/presentation/pages/produto_form_page.dart';
import 'package:bar_manager/features/insumos/presentation/pages/produto_insumos_page.dart';
import 'package:bar_manager/features/estoque/presentation/controllers/estoque_controller.dart';
import 'package:bar_manager/features/estoque/presentation/pages/estoque_page.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:intl/intl.dart';

class ProdutosPage extends ConsumerStatefulWidget {
  const ProdutosPage({super.key});

  @override
  ConsumerState<ProdutosPage> createState() => _ProdutosPageState();
}

class _ProdutosPageState extends ConsumerState<ProdutosPage> {
  String _searchQuery = '';
  String _tipoFilter = 'todos';
  int? _categoriaFilter;
  String _statusFilter = 'todos';
  bool _showAdvancedFilters = false;

  @override
  Widget build(BuildContext context) {
    final produtosAsync = ref.watch(produtosListProvider);
    final categoriasAsync = ref.watch(categoriasListProvider);
    final currencyFormat = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
    );

    return AppShell(
      title: 'Produtos',
      actions: [
        IconButton(
          icon: const Icon(Icons.category_rounded),
          tooltip: 'Gerenciar Categorias',
          onPressed:
              () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const CategoriasPageWrapper(),
                ),
              ),
        ),
      ],
      floatingActionButton: PremiumFAB(
        color: AppColors.moduleProdutos,
        onPressed: () => _openForm(context),
      ),
      body: Column(
        children: [
          Padding(
            padding: AppSpacing.horizontalPadding,
            child: PremiumSearchField(
              hintText: 'Buscar produto por nome...',
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _buildFilters(
            categoriasAsync,
            produtosAsync.valueOrNull ?? const <Produto>[],
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: produtosAsync.when(
              loading:
                  () => const LoadingView(message: 'Carregando produtos...'),
              error:
                  (e, _) => EmptyState(
                    icon: Icons.error_outline,
                    title: 'Erro ao carregar',
                    message: '$e',
                  ),
              data:
                  (produtos) => _buildProdutosGrid(
                    produtos,
                    categoriasAsync,
                    currencyFormat,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(
    AsyncValue<List<Categoria>> categoriasAsync,
    List<Produto> produtos,
  ) {
    final ativos = produtos.where((produto) => produto.ativo).length;
    final inativos = produtos.length - ativos;
    return Padding(
      padding: AppSpacing.horizontalPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                PremiumChip(
                  label: 'Todos ${produtos.length}',
                  isSelected: _statusFilter == 'todos',
                  onTap: () => setState(() => _statusFilter = 'todos'),
                ),
                const SizedBox(width: AppSpacing.sm),
                PremiumChip(
                  label: 'Ativos $ativos',
                  icon: Icons.check_circle_outline_rounded,
                  isSelected: _statusFilter == 'ativos',
                  selectedColor: AppColors.success,
                  onTap: () => setState(() => _statusFilter = 'ativos'),
                ),
                const SizedBox(width: AppSpacing.sm),
                PremiumChip(
                  label: 'Inativos $inativos',
                  icon: Icons.pause_circle_outline_rounded,
                  isSelected: _statusFilter == 'inativos',
                  selectedColor: AppColors.textTertiary,
                  onTap: () => setState(() => _statusFilter = 'inativos'),
                ),
                const SizedBox(width: AppSpacing.sm),
                PremiumChip(
                  label: 'Filtros',
                  icon: Icons.tune_rounded,
                  isSelected:
                      _showAdvancedFilters ||
                      _tipoFilter != 'todos' ||
                      _categoriaFilter != null,
                  selectedColor: AppColors.info,
                  onTap:
                      () => setState(
                        () => _showAdvancedFilters = !_showAdvancedFilters,
                      ),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: AppAnimation.fast,
            curve: Curves.easeOut,
            child:
                _showAdvancedFilters
                    ? Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            PremiumChip(
                              label: 'EC e M',
                              isSelected: _tipoFilter == 'todos',
                              isSmall: true,
                              onTap:
                                  () => setState(() => _tipoFilter = 'todos'),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            PremiumChip(
                              label: 'EC',
                              icon: Icons.kebab_dining_rounded,
                              isSelected: _tipoFilter == ProdutoTipo.ec.value,
                              selectedColor: AppColors.moduleProdutos,
                              isSmall: true,
                              onTap:
                                  () => setState(
                                    () => _tipoFilter = ProdutoTipo.ec.value,
                                  ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            PremiumChip(
                              label: 'M',
                              icon: Icons.egg_rounded,
                              isSelected: _tipoFilter == ProdutoTipo.m.value,
                              selectedColor: AppColors.moduleCardapio,
                              isSmall: true,
                              onTap:
                                  () => setState(
                                    () => _tipoFilter = ProdutoTipo.m.value,
                                  ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            categoriasAsync.when(
                              data:
                                  (cats) => PremiumChip(
                                    label:
                                        _categoriaFilter == null
                                            ? 'Categorias'
                                            : cats
                                                    .where(
                                                      (c) =>
                                                          c.id ==
                                                          _categoriaFilter,
                                                    )
                                                    .firstOrNull
                                                    ?.nome ??
                                                'Categoria',
                                    icon: Icons.category_rounded,
                                    isSelected: _categoriaFilter != null,
                                    selectedColor: AppColors.info,
                                    isSmall: true,
                                    onTap: () => _showCategoryPicker(cats),
                                  ),
                              error: (_, __) => const SizedBox.shrink(),
                              loading: () => const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  void _showCategoryPicker(List<Categoria> cats) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.overlay,
      builder:
          (ctx) => Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              borderRadius: AppRadius.bottomSheetBorder,
              color: ctx.themeCardElevated,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ctx.themeTextTertiary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Text(
                      'Filtrar por Categoria',
                      style: AppTypography.titleLarge,
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      color: ctx.themeTextTertiary,
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                ListTile(
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color:
                          _categoriaFilter == null
                              ? AppColors.primary.withValues(alpha: 0.15)
                              : ctx.themeSurfaceTertiary,
                      borderRadius: BorderRadius.circular(
                        AppRadius.smallWidget,
                      ),
                    ),
                    child: Icon(
                      Icons.clear_all_rounded,
                      size: 18,
                      color:
                          _categoriaFilter == null
                              ? AppColors.primary
                              : ctx.themeTextTertiary,
                    ),
                  ),
                  title: Text(
                    'Todas as categorias',
                    style: AppTypography.bodyMedium,
                  ),
                  trailing:
                      _categoriaFilter == null
                          ? const Icon(
                            Icons.check_rounded,
                            color: AppColors.primary,
                            size: 20,
                          )
                          : null,
                  onTap: () {
                    setState(() => _categoriaFilter = null);
                    Navigator.of(ctx).pop();
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                ...cats.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: ListTile(
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color:
                              _categoriaFilter == cat.id
                                  ? AppColors.primary.withValues(alpha: 0.15)
                                  : ctx.themeSurfaceTertiary,
                          borderRadius: BorderRadius.circular(
                            AppRadius.smallWidget,
                          ),
                        ),
                        child: Icon(
                          Icons.category_rounded,
                          size: 18,
                          color:
                              _categoriaFilter == cat.id
                                  ? AppColors.primary
                                  : ctx.themeTextTertiary,
                        ),
                      ),
                      title: Text(cat.nome, style: AppTypography.bodyMedium),
                      subtitle:
                          cat.descricao != null
                              ? Text(
                                cat.descricao!,
                                style: AppTypography.caption,
                              )
                              : null,
                      trailing:
                          _categoriaFilter == cat.id
                              ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.primary,
                                size: 20,
                              )
                              : null,
                      onTap: () {
                        setState(() => _categoriaFilter = cat.id);
                        Navigator.of(ctx).pop();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildProdutosGrid(
    List<Produto> produtos,
    AsyncValue<List<Categoria>> categoriasAsync,
    NumberFormat currencyFormat,
  ) {
    final filtered =
        produtos.where((p) {
          if (_tipoFilter != 'todos' && p.tipo != _tipoFilter) return false;
          if (_statusFilter == 'ativos' && !p.ativo) return false;
          if (_statusFilter == 'inativos' && p.ativo) return false;
          if (_categoriaFilter != null && p.categoriaId != _categoriaFilter) {
            return false;
          }
          if (_searchQuery.isNotEmpty &&
              !p.nome.toLowerCase().contains(_searchQuery)) {
            return false;
          }
          return true;
        }).toList();

    if (filtered.isEmpty) {
      return EmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'Nenhum produto encontrado',
        message: 'Cadastre seu primeiro produto ou ajuste os filtros.',
        actionLabel: 'Novo Produto',
        actionIcon: Icons.add_rounded,
        onAction: () => _openForm(context),
      );
    }

    final categorias = categoriasAsync.asData?.value ?? [];
    final categoriasMap = {for (final c in categorias) c.id: c};
    filtered.sort((a, b) {
      final catA = categoriasMap[a.categoriaId]?.nome.toLowerCase() ?? 'zzz';
      final catB = categoriasMap[b.categoriaId]?.nome.toLowerCase() ?? 'zzz';
      final catCmp = catA.compareTo(catB);
      if (catCmp != 0) return catCmp;
      return a.nome.toLowerCase().compareTo(b.nome.toLowerCase());
    });
    final padding = context.responsivePadding;

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(produtosListProvider),
      color: AppColors.primary,
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(padding, 0, padding, AppSpacing.huge + 52),
        itemCount: filtered.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final produto = filtered[index];
          final categoria =
              categorias.where((c) => c.id == produto.categoriaId).firstOrNull;
          return _buildProductCard(produto, categoria, currencyFormat, index);
        },
      ),
    );
  }

  Widget _buildProductCard(
    Produto produto,
    Categoria? categoria,
    NumberFormat currencyFormat,
    int index,
  ) {
    final isEc = produto.tipo == ProdutoTipo.ec.value;
    final tipoColor = isEc ? AppColors.primary : AppColors.secondary;
    final estoques = ref.watch(estoquesProvider).valueOrNull ?? [];
    final estoque =
        estoques.where((e) => e.produtoId == produto.id).firstOrNull;
    final saldo = estoque?.quantidadeAtual.toInt() ?? 0;
    final custo = produto.precoCusto;
    final margem =
        produto.preco > 0 ? ((produto.preco - custo) / produto.preco) * 100 : 0;
    final precoSugerido = custo * (1 + produto.markupPercentual / 100);
    final markupRealizado =
        custo > 0 ? ((produto.preco / custo) - 1) * 100 : 0.0;
    final diferencaAlvo = produto.preco - precoSugerido;
    final abaixoDoAlvo = custo > 0 && diferencaAlvo < -0.005;
    final minimo = estoque?.quantidadeMinima.toInt() ?? 0;
    final estoqueBaixo = saldo > 0 && minimo > 0 && saldo <= minimo;
    final stockColor =
        saldo <= 0
            ? AppColors.error
            : estoqueBaixo
            ? AppColors.warning
            : AppColors.success;
    final stockLabel =
        saldo <= 0
            ? 'Esgotado'
            : estoqueBaixo
            ? 'Baixo: $saldo (mÃ­n. $minimo)'
            : '$saldo em estoque';

    return PremiumCard(
      noPadding: true,
      borderRadius: AppRadius.smallWidget,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: tipoColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadius.smallWidget),
          ),
          child: Icon(
            isEc ? Icons.kebab_dining_rounded : Icons.egg_rounded,
            size: 22,
            color: tipoColor,
          ),
        ),
        title: Text(
          '${categoria?.nome ?? 'Sem categoria'} â€¢ ${produto.nome}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodyMedium.copyWith(
            fontWeight: FontWeight.w700,
            color:
                produto.ativo
                    ? context.themeTextPrimary
                    : context.themeTextTertiary,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ProductBadge(label: produto.tipo, isEc: isEc),
              if (!produto.ativo) const StatusBadge(type: StatusType.inativo),
              Text(
                currencyFormat.format(produto.preco),
                style: AppTypography.captionBold.copyWith(
                  color: context.themeTextPrimary,
                ),
              ),
              Text(
                stockLabel,
                style: AppTypography.captionBold.copyWith(color: stockColor),
              ),
              if (abaixoDoAlvo)
                const StatusBadge(
                  type: StatusType.custom,
                  customLabel: 'PreÃ§o abaixo do alvo',
                  customColor: AppColors.warning,
                  isPill: true,
                ),
            ],
          ),
        ),
        children: [
          const Divider(),
          LayoutBuilder(
            builder: (context, constraints) {
              final largura = (constraints.maxWidth - AppSpacing.sm) / 2;
              return Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.md,
                children: [
                  SizedBox(
                    width: largura,
                    child: _buildDetailValue(
                      'Preco atual',
                      currencyFormat.format(produto.preco),
                    ),
                  ),
                  SizedBox(
                    width: largura,
                    child: _buildDetailValue(
                      'Custo unitario',
                      currencyFormat.format(custo),
                    ),
                  ),
                  SizedBox(
                    width: largura,
                    child: _buildDetailValue(
                      'Lucro por unidade',
                      currencyFormat.format(produto.preco - custo),
                      valueColor:
                          (produto.preco - custo) >= 0
                              ? AppColors.success
                              : AppColors.error,
                    ),
                  ),
                  SizedBox(
                    width: largura,
                    child: _buildDetailValue(
                      'Margem',
                      '${margem.toStringAsFixed(1)}%',
                    ),
                  ),
                  SizedBox(
                    width: largura,
                    child: _buildDetailValue(
                      'Preco sugerido',
                      currencyFormat.format(precoSugerido),
                    ),
                  ),
                  SizedBox(
                    width: largura,
                    child: _buildDetailValue(
                      'Markup alvo',
                      '${produto.markupPercentual.toStringAsFixed(0)}%',
                    ),
                  ),
                  SizedBox(
                    width: largura,
                    child: _buildDetailValue(
                      'Markup realizado',
                      custo > 0
                          ? '${markupRealizado.toStringAsFixed(1)}%'
                          : '-',
                    ),
                  ),
                  SizedBox(
                    width: largura,
                    child: _buildDetailValue(
                      'Diferenca para o alvo',
                      custo > 0
                          ? '${diferencaAlvo >= 0 ? '+' : ''}${currencyFormat.format(diferencaAlvo)}'
                          : '-',
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _openForm(context, produto: produto),
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: const Text('Editar'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  PopupMenuButton<String>(
                    tooltip: 'Mais aÃ§Ãµes',
                    onSelected: (value) async {
                      if (value == 'status') {
                        await _toggleProdutoAtivo(produto);
                      } else if (value == 'duplicar') {
                        await _duplicateProduto(produto);
                      } else if (value == 'excluir') {
                        await _confirmDelete(produto);
                      }
                    },
                    itemBuilder:
                        (_) => [
                          PopupMenuItem(
                            value: 'status',
                            child: Text(
                              produto.ativo
                                  ? 'Inativar produto'
                                  : 'Reativar produto',
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'duplicar',
                            child: Text('Duplicar produto'),
                          ),
                          const PopupMenuItem(
                            value: 'excluir',
                            child: Text(
                              'Excluir produto',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ),
                        ],
                    icon: const Icon(Icons.more_horiz_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed:
                    () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (_) => ProdutoInsumosPage(
                              produtoId: produto.id,
                              produtoNome: produto.nome,
                            ),
                      ),
                    ),
                icon: const Icon(Icons.science_rounded, size: 18),
                label: const Text('Insumos e custo'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.moduleInsumos,
                  side: const BorderSide(color: AppColors.moduleInsumos),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed:
                    produto.ativo ? () => _openStockMovement(produto) : null,
                icon: const Icon(Icons.add_box_outlined, size: 18),
                label: const Text('Entrada no estoque'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.moduleEstoque,
                  side: const BorderSide(color: AppColors.moduleEstoque),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailValue(
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTypography.labelMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Future<void> _duplicateProduto(Produto produto) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder:
            (_) => ProdutoFormPage(
              produto: Produto(
                id: 0,
                nome: '${produto.nome} (cÃ³pia)',
                descricao: produto.descricao,
                categoriaId: produto.categoriaId,
                preco: produto.preco,
                precoCusto: produto.precoCusto,
                markupPercentual: produto.markupPercentual,
                rendimentoLote: produto.rendimentoLote,
                tipo: produto.tipo,
                ativo: produto.ativo,
                controlaEstoque: produto.controlaEstoque,
                observacoes: produto.observacoes,
                createdAt: DateTime.now(),
                updatedAt: null,
              ),
              isDuplicate: true,
            ),
      ),
    );
    if (result == true && mounted) {
      ref.invalidate(produtosListProvider);
    }
  }

  Future<void> _toggleProdutoAtivo(Produto produto) async {
    try {
      await ref
          .read(produtoRepositoryProvider)
          .updateProduto(produto.id, ativo: !produto.ativo);
      ref.invalidate(produtosListProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            produto.ativo
                ? '${produto.nome} foi inativado. O histÃ³rico foi preservado.'
                : '${produto.nome} foi reativado.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('NÃ£o foi possÃ­vel alterar o produto: $error'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _openForm(BuildContext context, {Produto? produto}) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ProdutoFormPage(produto: produto)),
    );
    if (result == true && mounted) {
      ref.invalidate(produtosListProvider);
    }
  }

  Future<void> _openStockMovement(Produto produto) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MovimentacaoFormPage(produtoId: produto.id),
      ),
    );
    if (changed == true && mounted) {
      ref.invalidate(estoquesProvider);
    }
  }

  Future<void> _confirmDelete(Produto produto) async {
    final confirm = await PremiumDialog.show(
      context: context,
      title: 'Excluir Produto',
      message:
          'Deseja excluir "${produto.nome}"? Esta aÃ§Ã£o nÃ£o pode ser desfeita.',
      confirmLabel: 'Excluir',
      icon: Icons.delete_outline_rounded,
      confirmColor: AppColors.error,
      isDanger: true,
    );
    if (confirm == true && mounted) {
      try {
        await ref.read(produtoRepositoryProvider).deleteProduto(produto.id);
        ref.invalidate(produtosListProvider);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('"${produto.nome}" excluÃ­do')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro ao excluir: $e'),
              backgroundColor: AppColors.error.withValues(alpha: 0.9),
            ),
          );
        }
      }
    }
  }
}

// ===== CATEGORIAS (sub-tela) =====

class CategoriasPageWrapper extends StatelessWidget {
  const CategoriasPageWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoriasPage();
  }
}

class CategoriasPage extends ConsumerStatefulWidget {
  const CategoriasPage({super.key});

  @override
  ConsumerState<CategoriasPage> createState() => CategoriasPageState();
}

class CategoriasPageState extends ConsumerState<CategoriasPage> {
  String _searchQuery = '';
  String _statusFilter = 'todos';

  @override
  Widget build(BuildContext context) {
    final categoriasAsync = ref.watch(categoriasListProvider);
    final produtos = ref.watch(produtosListProvider).valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Categorias')),
      floatingActionButton: PremiumFAB(
        icon: Icons.add_rounded,
        color: AppColors.moduleProdutos,
        onPressed: () => _openCategoriaForm(context),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            child: PremiumSearchField(
              hintText: 'Buscar categoria...',
              onChanged:
                  (value) =>
                      setState(() => _searchQuery = value.trim().toLowerCase()),
            ),
          ),
          categoriasAsync.when(
            data: (categorias) {
              final ativos =
                  categorias.where((categoria) => categoria.ativo).length;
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
                      PremiumChip(
                        label: 'Todas ${categorias.length}',
                        isSelected: _statusFilter == 'todos',
                        onTap: () => setState(() => _statusFilter = 'todos'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      PremiumChip(
                        label: 'Ativas $ativos',
                        icon: Icons.check_circle_outline_rounded,
                        isSelected: _statusFilter == 'ativos',
                        selectedColor: AppColors.success,
                        onTap: () => setState(() => _statusFilter = 'ativos'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      PremiumChip(
                        label: 'Inativas ${categorias.length - ativos}',
                        icon: Icons.pause_circle_outline_rounded,
                        isSelected: _statusFilter == 'inativos',
                        selectedColor: AppColors.textTertiary,
                        onTap: () => setState(() => _statusFilter = 'inativos'),
                      ),
                    ],
                  ),
                ),
              );
            },
            error: (_, __) => const SizedBox(height: AppSpacing.md),
            loading: () => const SizedBox(height: AppSpacing.md),
          ),
          Expanded(
            child: categoriasAsync.when(
              loading: () => const LoadingView(),
              error:
                  (e, _) => EmptyState(
                    icon: Icons.error_outline,
                    title: 'Erro ao carregar',
                    message: '$e',
                  ),
              data: (categorias) {
                final filtradas =
                    categorias.where((categoria) {
                        if (_statusFilter == 'ativos' && !categoria.ativo) {
                          return false;
                        }
                        if (_statusFilter == 'inativos' && categoria.ativo) {
                          return false;
                        }
                        return _searchQuery.isEmpty ||
                            categoria.nome.toLowerCase().contains(
                              _searchQuery,
                            ) ||
                            (categoria.descricao ?? '').toLowerCase().contains(
                              _searchQuery,
                            );
                      }).toList()
                      ..sort(
                        (a, b) => a.nome.toLowerCase().compareTo(
                          b.nome.toLowerCase(),
                        ),
                      );
                if (filtradas.isEmpty) {
                  return EmptyState(
                    icon: Icons.category_outlined,
                    title:
                        categorias.isEmpty
                            ? 'Nenhuma categoria'
                            : 'Nenhuma categoria encontrada',
                    message:
                        categorias.isEmpty
                            ? 'Crie categorias para organizar seus produtos.'
                            : 'Ajuste a busca ou os filtros.',
                    actionLabel: categorias.isEmpty ? 'Adicionar' : null,
                    actionIcon: categorias.isEmpty ? Icons.add_rounded : null,
                    onAction:
                        categorias.isEmpty
                            ? () => _openCategoriaForm(context)
                            : null,
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.huge + 52,
                  ),
                  itemCount: filtradas.length,
                  itemBuilder: (context, index) {
                    final categoria = filtradas[index];
                    final total =
                        produtos
                            .where(
                              (produto) => produto.categoriaId == categoria.id,
                            )
                            .length;
                    return _buildCategoriaCard(categoria, total);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconeCategoria(String nome) {
    final valor = nome.toLowerCase();
    if (valor.contains('espeto') ||
        valor.contains('churras') ||
        valor.contains('carne')) {
      return Icons.kebab_dining_rounded;
    }
    if (valor.contains('pastel') || valor.contains('salgado')) {
      return Icons.bakery_dining_rounded;
    }
    if (valor.contains('porÃ§Ã£o') ||
        valor.contains('porcao') ||
        valor.contains('frito') ||
        valor.contains('batata')) {
      return Icons.tapas_rounded;
    }
    if (valor.contains('lanche') ||
        valor.contains('sanduÃ­che') ||
        valor.contains('sanduiche')) {
      return Icons.lunch_dining_rounded;
    }
    if (valor.contains('combo')) return Icons.grid_view_rounded;
    if (valor.contains('molho')) return Icons.soup_kitchen_rounded;
    if (valor.contains('revenda') || valor.contains('comprado')) {
      return Icons.shopping_bag_rounded;
    }
    if (valor.contains('bebida') || valor.contains('suco')) {
      return Icons.local_drink_rounded;
    }
    if (valor.contains('doce') || valor.contains('sobremesa')) {
      return Icons.cake_rounded;
    }
    return Icons.restaurant_rounded;
  }

  Widget _buildCategoriaCard(Categoria cat, int totalProdutos) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: PremiumCard(
        onTap: () => _openCategoriaForm(context, categoria: cat),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: (cat.ativo
                        ? AppColors.primary
                        : context.themeSurfaceTertiary)
                    .withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadius.smallWidget),
              ),
              alignment: Alignment.center,
              child: Icon(
                _iconeCategoria(cat.nome),
                size: 22,
                color:
                    cat.ativo ? AppColors.primary : context.themeTextTertiary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cat.nome, style: AppTypography.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    '$totalProdutos ${totalProdutos == 1 ? 'produto' : 'produtos'}${cat.descricao?.isNotEmpty == true ? ' â€¢ ${cat.descricao}' : ''}',
                    style: AppTypography.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    cat.precoPadrao > 0
                        ? 'PreÃ§o inicial: ${NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(cat.precoPadrao)}'
                        : 'Sem preÃ§o inicial',
                    style: AppTypography.captionBold.copyWith(
                      color:
                          cat.precoPadrao > 0
                              ? context.themeTextSecondary
                              : context.themeTextTertiary,
                    ),
                  ),
                ],
              ),
            ),
            if (!cat.ativo)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: StatusBadge(type: StatusType.inativo),
              ),
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert_rounded,
                color: context.themeTextSecondary,
              ),
              onSelected: (v) async {
                if (v == 'editar') {
                  await _openCategoriaForm(context, categoria: cat);
                } else if (v == 'status') {
                  await _toggleCategoriaAtiva(cat);
                } else if (v == 'excluir') {
                  await _confirmDeleteCategoria(cat);
                }
              },
              itemBuilder:
                  (_) => [
                    const PopupMenuItem(
                      value: 'editar',
                      child: Row(
                        children: [
                          Icon(Icons.edit_rounded, size: 18),
                          SizedBox(width: AppSpacing.md),
                          Text('Editar'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'status',
                      child: Row(
                        children: [
                          Icon(
                            cat.ativo
                                ? Icons.pause_circle_outline_rounded
                                : Icons.refresh_rounded,
                            size: 18,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Text(cat.ativo ? 'Inativar' : 'Reativar'),
                        ],
                      ),
                    ),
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
      ),
    );
  }

  Future<void> _openCategoriaForm(
    BuildContext context, {
    Categoria? categoria,
  }) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _CategoriaFormPage(categoria: categoria),
      ),
    );
    if (result == true && mounted) {
      ref.invalidate(categoriasListProvider);
    }
  }

  Future<void> _toggleCategoriaAtiva(Categoria categoria) async {
    try {
      await ref
          .read(categoriaRepositoryProvider)
          .updateCategoria(categoria.id, ativo: !categoria.ativo);
      ref.invalidate(categoriasListProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            categoria.ativo
                ? '${categoria.nome} foi inativada. Os produtos foram preservados.'
                : '${categoria.nome} foi reativada.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('NÃ£o foi possÃ­vel alterar a categoria: $error'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _confirmDeleteCategoria(Categoria categoria) async {
    final confirm = await PremiumDialog.show(
      context: context,
      title: 'Excluir Categoria',
      message:
          'Deseja excluir "${categoria.nome}"? Apenas categorias nunca usadas podem ser excluÃ­das.',
      confirmLabel: 'Excluir',
      icon: Icons.delete_outline_rounded,
      confirmColor: AppColors.error,
      isDanger: true,
    );
    if (confirm == true && mounted) {
      try {
        await ref
            .read(categoriaRepositoryProvider)
            .deleteCategoria(categoria.id);
        ref.invalidate(categoriasListProvider);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('"${categoria.nome}" excluÃ­da')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro ao excluir: $e'),
              backgroundColor: AppColors.error.withValues(alpha: 0.9),
            ),
          );
        }
      }
    }
  }
}

class _CategoriaFormPage extends ConsumerStatefulWidget {
  final Categoria? categoria;
  const _CategoriaFormPage({this.categoria});

  @override
  ConsumerState<_CategoriaFormPage> createState() => _CategoriaFormPageState();
}

class _CategoriaFormPageState extends ConsumerState<_CategoriaFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomeController;
  late final TextEditingController _descricaoController;
  late final TextEditingController _precoController;
  bool _isSaving = false;
  bool _isAtivo = true;

  bool get _isEditing => widget.categoria != null;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(text: widget.categoria?.nome ?? '');
    _descricaoController = TextEditingController(
      text: widget.categoria?.descricao ?? '',
    );
    _precoController = TextEditingController(
      text:
          widget.categoria != null
              ? widget.categoria!.precoPadrao.toStringAsFixed(2)
              : '',
    );
    _isAtivo = widget.categoria?.ativo ?? true;
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    _precoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Categoria' : 'Nova Categoria'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PremiumTextField(
                    label: 'Nome *',
                    controller: _nomeController,
                    prefixIcon: Icons.category_rounded,
                    validator:
                        (v) =>
                            v == null || v.trim().isEmpty
                                ? 'Campo obrigatÃ³rio'
                                : null,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PremiumTextField(
                    label: 'DescriÃ§Ã£o (opcional)',
                    controller: _descricaoController,
                    prefixIcon: Icons.description_rounded,
                    maxLines: 2,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PremiumTextField(
                    label: 'PreÃ§o padrÃ£o',
                    hint: 'Usado como sugestÃ£o ao criar um produto',
                    controller: _precoController,
                    prefixIcon: Icons.attach_money_rounded,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      if (double.tryParse(v.replaceAll(',', '.')) == null) {
                        return 'Valor invÃ¡lido';
                      }
                      return null;
                    },
                  ),
                  if (_isEditing) ...[
                    const SizedBox(height: AppSpacing.md),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Categoria ativa'),
                      subtitle: const Text(
                        'Categorias inativas continuam no histÃ³rico.',
                      ),
                      value: _isAtivo,
                      onChanged: (v) => setState(() => _isAtivo = v),
                      secondary: Icon(
                        _isAtivo
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        color: _isAtivo ? AppColors.success : AppColors.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxxl),
            PremiumButton(
              label: _isEditing ? 'Salvar AlteraÃ§Ãµes' : 'Criar Categoria',
              icon: Icons.save_rounded,
              isLoading: _isSaving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final repo = ref.read(categoriaRepositoryProvider);
      final precoText = _precoController.text.trim();
      final precoPadrao =
          precoText.isEmpty
              ? null
              : double.parse(precoText.replaceAll(',', '.'));
      final nome = _nomeController.text.trim();
      final descricao =
          _descricaoController.text.trim().isEmpty
              ? null
              : _descricaoController.text.trim();

      if (!_isEditing) {
        final existente =
            (await repo.getCategorias())
                .where(
                  (categoria) =>
                      categoria.nome.trim().toLowerCase() == nome.toLowerCase(),
                )
                .firstOrNull;
        if (existente != null) {
          if (existente.ativo) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('JÃ¡ existe uma categoria com este nome.'),
                  backgroundColor: AppColors.error,
                ),
              );
            }
            return;
          }

          if (!mounted) return;
          final reativar = await PremiumDialog.show(
            context: context,
            title: 'Categoria inativa encontrada',
            message:
                'JÃ¡ existe â€œ${existente.nome}â€. Deseja reativar e atualizar o cadastro com os dados informados?',
            confirmLabel: 'Reativar e editar',
            icon: Icons.refresh_rounded,
            confirmColor: AppColors.success,
          );
          if (reativar != true) return;
          await repo.updateCategoria(
            existente.id,
            nome: nome,
            descricao: descricao,
            ativo: true,
            precoPadrao: precoPadrao,
          );
          ref.invalidate(categoriasListProvider);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Categoria reativada e atualizada')),
          );
          Navigator.of(context).pop(true);
          return;
        }
      }
      if (_isEditing) {
        await repo.updateCategoria(
          widget.categoria!.id,
          nome: nome,
          descricao: descricao,
          ativo: _isAtivo,
          precoPadrao: precoPadrao,
        );
      } else {
        await repo.createCategoria(
          nome,
          descricao: descricao,
          precoPadrao: precoPadrao,
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing ? 'Categoria atualizada' : 'Categoria criada',
            ),
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro: $e'),
            backgroundColor: AppColors.error.withValues(alpha: 0.9),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

