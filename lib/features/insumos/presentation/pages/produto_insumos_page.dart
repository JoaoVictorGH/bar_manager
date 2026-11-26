import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/design/responsive_layout.dart';
import 'package:bar_manager/features/insumos/presentation/controllers/produto_insumo_controller.dart';
import 'package:bar_manager/features/insumos/presentation/controllers/insumo_controller.dart';
import 'package:bar_manager/features/insumos/presentation/pages/insumos_page.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/produto_controller.dart';
import 'package:bar_manager/shared/widgets/app_dialog.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';

class ProdutoInsumosPage extends ConsumerStatefulWidget {
  final int produtoId;
  final String produtoNome;

  const ProdutoInsumosPage({
    super.key,
    required this.produtoId,
    required this.produtoNome,
  });

  @override
  ConsumerState<ProdutoInsumosPage> createState() => _ProdutoInsumosPageState();
}

class _ProdutoInsumosPageState extends ConsumerState<ProdutoInsumosPage> {
  @override
  Widget build(BuildContext context) {
    final insumosAsync = ref.watch(insumosByProdutoProvider(widget.produtoId));
    final custoAsync = ref.watch(custoProdutoProvider(widget.produtoId));
    final produtosAsync = ref.watch(produtosListProvider);

    return AppShell(
      title: 'Ficha tÃ©cnica',
      body: Column(
        children: [
          Expanded(
            child: insumosAsync.when(
              loading:
                  () => const LoadingView(message: 'Carregando receita...'),
              error:
                  (e, _) => EmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Erro ao carregar',
                    message: '$e',
                  ),
              data:
                  (insumos) =>
                      _buildContent(insumos, custoAsync, produtosAsync),
            ),
          ),
        ],
      ),
      floatingActionButton: PremiumFAB(
        color: AppColors.moduleInsumos,
        icon: Icons.add_rounded,
        onPressed: () => _openAddInsumoSheet(),
      ),
    );
  }

  Widget _buildContent(
    List<ProdutoInsumo> insumos,
    AsyncValue<double> custoAsync,
    AsyncValue<List<Produto>> produtosAsync,
  ) {
    final padding = context.responsivePadding;
    final custoTotal = custoAsync.asData?.value ?? 0.0;
    final produto =
        produtosAsync.asData?.value
            .where((p) => p.id == widget.produtoId)
            .firstOrNull;

    if (insumos.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_rounded,
        title: 'Nenhum insumo na receita',
        message: 'Adicione insumos para calcular o custo deste produto.',
        actionLabel: 'Adicionar Insumo',
        actionIcon: Icons.add_rounded,
        onAction: () => _openAddInsumoSheet(),
      );
    }

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(insumosByProdutoProvider(widget.produtoId));
              ref.invalidate(custoProdutoProvider(widget.produtoId));
            },
            color: AppColors.primary,
            child: ListView.builder(
              padding: EdgeInsets.fromLTRB(
                padding,
                AppSpacing.md,
                padding,
                AppSpacing.huge + 140,
              ),
              itemCount: insumos.length,
              itemBuilder: (_, i) => _buildInsumoCard(insumos[i]),
            ),
          ),
        ),
        _buildCostSummary(custoTotal, produto),
      ],
    );
  }

  Widget _buildInsumoCard(ProdutoInsumo vinculo) {
    final insumosAsync = ref.watch(insumosListProvider);
    final insumos = insumosAsync.asData?.value ?? [];
    final insumo = insumos.where((i) => i.id == vinculo.insumoId).firstOrNull;

    if (insumo == null) return const SizedBox.shrink();

    final subtotal = insumo.precoAtual * vinculo.quantidade;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: PremiumCard(
        onTap: () => _openEditQuantitySheet(vinculo, insumo),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.moduleInsumos.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadius.smallWidget),
              ),
              child: Icon(
                Icons.inventory_2_rounded,
                size: 22,
                color: AppColors.moduleInsumos,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    insumo.nome,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Text(
                        '${vinculo.quantidade.toStringAsFixed(2).replaceAll('.', ',')} ${insumo.unidade}',
                        style: AppTypography.caption,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text('Ã—', style: AppTypography.caption),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        _formatCustoBase(insumo.precoAtual),
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'R\$ ${subtotal.toStringAsFixed(2).replaceAll('.', ',')}',
                  style: AppTypography.currencySmall.copyWith(
                    color: context.themeTextPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                GestureDetector(
                  onTap: () => _confirmDelete(vinculo, insumo.nome),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(
                        AppRadius.smallWidget,
                      ),
                    ),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 16,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCostSummary(double custoTotal, Produto? produto) {
    final precoVenda = produto?.preco ?? 0;
    final markupAlvo = produto?.markupPercentual ?? 0;
    final rendimento = produto?.rendimentoLote ?? 1;
    final custoLote = custoTotal * rendimento;
    final precoSugerido = custoTotal * (1 + markupAlvo / 100);
    final margem =
        precoVenda > 0 ? ((precoVenda - custoTotal) / precoVenda * 100) : 0.0;
    final isLucro = precoVenda >= custoTotal;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        MediaQuery.of(context).padding.bottom + AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: context.themeSurface,
        border: Border(
          top: BorderSide(color: context.themeDivider.withValues(alpha: 0.3)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                widget.produtoNome,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.typography.labelLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = (constraints.maxWidth - AppSpacing.md) / 2;
                return Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  children: [
                    SizedBox(
                      width: itemWidth,
                      child: _summaryValue(
                        'Custo do lote',
                        'R\$ ${custoLote.toStringAsFixed(2).replaceAll('.', ',')}',
                      ),
                    ),
                    SizedBox(
                      width: itemWidth,
                      child: _summaryValue(
                        'Rendimento',
                        '${rendimento.toStringAsFixed(0)} unidades',
                      ),
                    ),
                    SizedBox(
                      width: itemWidth,
                      child: _summaryValue(
                        'Custo unitÃ¡rio',
                        'R\$ ${custoTotal.toStringAsFixed(2).replaceAll('.', ',')}',
                        emphasized: true,
                      ),
                    ),
                    SizedBox(
                      width: itemWidth,
                      child: _summaryValue(
                        'PreÃ§o atual',
                        'R\$ ${precoVenda.toStringAsFixed(2).replaceAll('.', ',')}',
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: (precoVenda >= precoSugerido
                        ? AppColors.success
                        : AppColors.warning)
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.smallWidget),
              ),
              child: Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    'Sugerido: R\$ ${precoSugerido.toStringAsFixed(2).replaceAll('.', ',')} ($markupAlvo% markup)',
                    style: AppTypography.labelMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Margem atual: ${margem.toStringAsFixed(1).replaceAll('.', ',')}% Â· lote: ${rendimento.toStringAsFixed(0)} un.',
                    style: AppTypography.captionBold.copyWith(
                      color: isLucro ? AppColors.success : AppColors.error,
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

  Widget _summaryValue(String label, String value, {bool emphasized = false}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: context.typography.caption),
          const SizedBox(height: 2),
          Text(
            value,
            style: context.typography.titleSmall.copyWith(
              fontWeight: FontWeight.w700,
              color: emphasized ? AppColors.moduleInsumos : null,
            ),
          ),
        ],
      );

  void _openAddInsumoSheet() {
    int? selectedInsumoId;
    String busca = '';
    final quantidadeController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    PremiumBottomSheet.show(
      context: context,
      title: 'Adicionar Insumo',
      icon: Icons.add_rounded,
      color: AppColors.moduleInsumos,
      height: 0.55,
      // Consumer prÃ³prio: o conteÃºdo do modal precisa escutar os providers
      // depois que a rota do bottom sheet foi criada. Usar o ref da pÃ¡gina
      // aqui deixava a primeira abertura presa no estado de carregamento.
      child: Consumer(
        builder: (context, ref, _) => StatefulBuilder(
        builder: (context, setSheetState) {
          final insumosAsync = ref.watch(insumosAtivosProvider);
          final vinculosAsync = ref.watch(
            insumosByProdutoProvider(widget.produtoId),
          );

          return insumosAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error:
                (e, _) => Center(
                  child: Text(
                    'Erro ao carregar insumos: $e',
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
            data: (insumos) {
              final vinculos = vinculosAsync.asData?.value ?? [];
              final vinculadosIds = vinculos.map((v) => v.insumoId).toSet();
              final disponiveis =
                  insumos
                      .where((i) => i.ativo && !vinculadosIds.contains(i.id))
                      .toList()
                    ..sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));

              if (disponiveis.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 48,
                        color: AppColors.success.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        insumos.isEmpty
                            ? 'Cadastre o primeiro insumo para vinculÃ¡-lo a este produto.'
                            : 'Todos os insumos ativos jÃ¡ estÃ£o vinculados.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: context.themeTextSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FilledButton.icon(
                        onPressed: () => _createInsumoAndReopen(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Cadastrar novo insumo'),
                      ),
                    ],
                  ),
                );
              }

              return Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _createInsumoAndReopen(context),
                        icon: const Icon(Icons.add_circle_outline_rounded),
                        label: const Text('Cadastrar novo insumo'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Escolha o insumo',
                      style: AppTypography.auxiliary.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    PremiumSearchField(
                      hintText: 'Buscar insumo por nome...',
                      onChanged: (v) => setSheetState(() => busca = v.trim().toLowerCase()),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DefaultTabController(
                      length: 2,
                      child: Column(
                        children: [
                          TabBar(
                            labelColor: AppColors.moduleInsumos,
                            indicatorColor: AppColors.moduleInsumos,
                            tabs: const [Tab(text: 'Insumos EC'), Tab(text: 'Insumos M')],
                          ),
                          SizedBox(
                            height: 150,
                            child: TabBarView(
                              children: ['EC', 'M'].map((responsavel) {
                                final itens = disponiveis
                                    .where((i) =>
                                        i.responsavel == responsavel &&
                                        (busca.isEmpty ||
                                            i.nome.toLowerCase().contains(busca)))
                                    .toList();
                                if (itens.isEmpty) {
                                  return Center(child: Text('Nenhum insumo $responsavel disponÃ­vel.'));
                                }
                                return ListView.separated(
                                  itemCount: itens.length,
                                  separatorBuilder: (_, __) => const Divider(height: 1),
                                  itemBuilder: (_, index) {
                                    final insumo = itens[index];
                                    final selected = selectedInsumoId == insumo.id;
                                    return ListTile(
                                      dense: true,
                                      leading: Icon(
                                        selected ? Icons.check_circle_rounded : Icons.inventory_2_outlined,
                                        color: AppColors.moduleInsumos,
                                      ),
                                      title: Text(insumo.nome),
                                      trailing: Text(insumo.unidade),
                                      selected: selected,
                                      onTap: () => setSheetState(() => selectedInsumoId = insumo.id),
                                    );
                                  },
                                );
                              }).toList(),
                            ),
                          ),
                          if (selectedInsumoId == null)
                            Padding(
                              padding: const EdgeInsets.only(top: AppSpacing.xs),
                              child: Text('Selecione um insumo em uma das abas.', style: AppTypography.caption.copyWith(color: AppColors.error)),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PremiumTextField(
                      label: 'Quantidade necessÃ¡ria',
                      hint: 'Ex: 0,500',
                      controller: quantidadeController,
                      prefixIcon: Icons.numbers_rounded,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Informe a quantidade';
                        }
                        final parsed = double.tryParse(v.replaceAll(',', '.'));
                        if (parsed == null) return 'Quantidade invÃ¡lida';
                        if (parsed <= 0) return 'Deve ser maior que zero';
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    PremiumButton(
                      label: 'Adicionar',
                      icon: Icons.check_rounded,
                      onPressed: () async {
                        if (!formKey.currentState!.validate() || selectedInsumoId == null) return;
                        final qtd = double.parse(
                          quantidadeController.text.replaceAll(',', '.'),
                        );
                        try {
                          await ref
                              .read(produtoInsumoRepositoryProvider)
                              .addInsumoToProduto(
                                widget.produtoId,
                                selectedInsumoId!,
                                qtd,
                              );
                          if (!mounted) return;
                          // ignore: use_build_context_synchronously
                          Navigator.of(context).pop();
                          ref.invalidate(
                            insumosByProdutoProvider(widget.produtoId),
                          );
                          ref.invalidate(
                            custoProdutoProvider(widget.produtoId),
                          );
                          ref.invalidate(produtosListProvider);
                        } catch (e) {
                          if (!mounted) return;
                          // ignore: use_build_context_synchronously
                          ErrorDialog.show(context, message: '$e');
                        }
                      },
                      customColor: AppColors.moduleInsumos,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      ),
    );
  }

  Future<void> _createInsumoAndReopen(BuildContext sheetContext) async {
    Navigator.of(sheetContext).pop();
    final criado = await showInsumoFormSheet(context);
    if (criado == true && mounted) {
      ref.invalidate(insumosListProvider);
      ref.invalidate(insumosAtivosProvider);
      _openAddInsumoSheet();
    }
  }

  void _openEditQuantitySheet(ProdutoInsumo vinculo, Insumo insumo) {
    final quantidadeController = TextEditingController(
      text: vinculo.quantidade.toStringAsFixed(3).replaceAll('.', ','),
    );
    final formKey = GlobalKey<FormState>();

    PremiumBottomSheet.show(
      context: context,
      title: 'Editar Quantidade',
      icon: Icons.edit_rounded,
      color: AppColors.moduleInsumos,
      height: 0.45,
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: context.themeSurfaceSecondary,
                borderRadius: AppRadius.cardBorder,
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.moduleInsumos.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(
                        AppRadius.smallWidget,
                      ),
                    ),
                    child: const Icon(
                      Icons.inventory_2_rounded,
                      size: 22,
                      color: AppColors.moduleInsumos,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          insumo.nome,
                          style: AppTypography.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Unidade: ${insumo.unidade} Â· PreÃ§o: R\$ ${insumo.precoAtual.toStringAsFixed(2).replaceAll('.', ',')}',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PremiumTextField(
              label: 'Quantidade necessÃ¡ria',
              hint: 'Ex: 0,500',
              controller: quantidadeController,
              prefixIcon: Icons.numbers_rounded,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Informe a quantidade';
                }
                final parsed = double.tryParse(v.replaceAll(',', '.'));
                if (parsed == null) return 'Quantidade invÃ¡lida';
                if (parsed <= 0) return 'Deve ser maior que zero';
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.xxl),
            PremiumButton(
              label: 'Salvar',
              icon: Icons.save_rounded,
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final qtd = double.parse(
                  quantidadeController.text.replaceAll(',', '.'),
                );
                try {
                  await ref
                      .read(produtoInsumoRepositoryProvider)
                      .updateProdutoInsumo(vinculo.id, quantidade: qtd);
                  if (!mounted) return;
                  Navigator.of(context).pop();
                  ref.invalidate(insumosByProdutoProvider(widget.produtoId));
                  ref.invalidate(custoProdutoProvider(widget.produtoId));
                  ref.invalidate(produtosListProvider);
                  AnimatedSnackBar.show(
                    context: context,
                    message: 'Quantidade atualizada!',
                    icon: Icons.check_circle_rounded,
                    color: AppColors.success,
                  );
                } catch (e) {
                  if (!mounted) return;
                  ErrorDialog.show(context, message: '$e');
                }
              },
              customColor: AppColors.moduleInsumos,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(ProdutoInsumo vinculo, String insumoNome) async {
    final confirm = await ConfirmationDialog.show(
      context,
      title: 'Remover Insumo',
      message: 'Deseja remover "$insumoNome" da receita deste produto?',
      confirmLabel: 'Remover',
      icon: Icons.delete_outline_rounded,
      confirmColor: AppColors.error,
      isDanger: true,
    );
    if (confirm == true && mounted) {
      try {
        await ref
            .read(produtoInsumoRepositoryProvider)
            .removeInsumoFromProduto(vinculo.id);
        ref.invalidate(insumosByProdutoProvider(widget.produtoId));
        ref.invalidate(custoProdutoProvider(widget.produtoId));
        ref.invalidate(produtosListProvider);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('"$insumoNome" removido da receita')),
          );
        }
      } catch (e) {
        if (mounted) {
          ErrorDialog.show(context, message: '$e');
        }
      }
    }
  }
}

String _formatCustoBase(double valor) {
  var texto = valor.toStringAsFixed(valor.abs() < 0.01 && valor != 0 ? 6 : 2);
  while (texto.contains('.') &&
      texto.endsWith('0') &&
      texto.split('.').last.length > 2) {
    texto = texto.substring(0, texto.length - 1);
  }
  return 'R\$ ${texto.replaceAll('.', ',')}';
}

