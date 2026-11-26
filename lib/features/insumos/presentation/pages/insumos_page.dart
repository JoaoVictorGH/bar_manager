import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/design/responsive_layout.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/shared/widgets/app_dialog.dart';
import 'package:bar_manager/features/insumos/presentation/controllers/insumo_controller.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/produto_controller.dart';

import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:intl/intl.dart';

String _formatCustoUnitario(double valor) {
  var texto = valor.toStringAsFixed(valor.abs() < 0.01 && valor != 0 ? 6 : 2);
  while (texto.contains('.') &&
      texto.endsWith('0') &&
      texto.split('.').last.length > 2) {
    texto = texto.substring(0, texto.length - 1);
  }
  return 'R\$ ${texto.replaceAll('.', ',')}';
}

Future<bool?> showInsumoFormSheet(BuildContext context, {Insumo? insumo}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.overlay,
    builder: (_) => _InsumoFormSheet(insumo: insumo),
  );
}

class InsumosPage extends ConsumerStatefulWidget {
  const InsumosPage({super.key});

  @override
  ConsumerState<InsumosPage> createState() => _InsumosPageState();
}

class _InsumosPageState extends ConsumerState<InsumosPage> {
  String _searchQuery = '';
  String _statusFilter = 'todos';

  String _unidadeLabel(String value) {
    final u = InsumoUnidade.fromString(value);
    switch (u) {
      case InsumoUnidade.kg:
        return 'Quilograma (kg)';
      case InsumoUnidade.unidade:
        return 'Unidade (un)';
      case InsumoUnidade.litro:
        return 'Litro (l)';
      case InsumoUnidade.grama:
        return 'Grama (g)';
      case InsumoUnidade.mililitro:
        return 'Mililitro (ml)';
      case InsumoUnidade.pacote:
        return 'Pacote';
    }
  }

  @override
  Widget build(BuildContext context) {
    final insumosAsync = ref.watch(insumosListProvider);
    final currencyFormat = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
    );

    return AppShell(
      title: 'Insumos',
      floatingActionButton: PremiumFAB(
        color: AppColors.moduleInsumos,
        onPressed: () => _openForm(context),
      ),
      body: Column(
        children: [
          Padding(
            padding: AppSpacing.horizontalPadding,
            child: PremiumSearchField(
              hintText: 'Buscar insumo por nome...',
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: AppSpacing.horizontalPadding,
            child: insumosAsync.when(
              data: (insumos) {
                final ativos = insumos.where((insumo) => insumo.ativo).length;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      PremiumChip(
                        label: 'Todos ${insumos.length}',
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
                        label: 'Inativos ${insumos.length - ativos}',
                        icon: Icons.pause_circle_outline_rounded,
                        isSelected: _statusFilter == 'inativos',
                        selectedColor: AppColors.textTertiary,
                        onTap: () => setState(() => _statusFilter = 'inativos'),
                      ),
                    ],
                  ),
                );
              },
              error: (_, __) => const SizedBox.shrink(),
              loading: () => const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: insumosAsync.when(
              loading:
                  () => const LoadingView(message: 'Carregando insumos...'),
              error:
                  (e, _) => EmptyState(
                    icon: Icons.error_outline,
                    title: 'Erro ao carregar',
                    message: '$e',
                  ),
              data: (insumos) => _buildInsumosList(insumos, currencyFormat),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsumosList(List<Insumo> insumos, NumberFormat currencyFormat) {
    final filtered =
        insumos.where((i) {
          if (_statusFilter == 'ativos' && !i.ativo) return false;
          if (_statusFilter == 'inativos' && i.ativo) return false;
          if (_searchQuery.isNotEmpty &&
              !i.nome.toLowerCase().contains(_searchQuery)) {
            return false;
          }
          return true;
        }).toList();

    if (filtered.isEmpty) {
      return EmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'Nenhum insumo encontrado',
        message: 'Cadastre seu primeiro insumo ou ajuste os filtros.',
        actionLabel: 'Novo Insumo',
        actionIcon: Icons.add_rounded,
        onAction: () => _openForm(context),
      );
    }

    filtered.sort(
      (a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()),
    );

    final padding = context.responsivePadding;

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(insumosListProvider),
      color: AppColors.moduleInsumos,
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(padding, 0, padding, AppSpacing.huge + 52),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final insumo = filtered[index];
          return _buildInsumoCard(insumo, currencyFormat);
        },
      ),
    );
  }

  Widget _buildInsumoCard(Insumo insumo, NumberFormat currencyFormat) {
    final comprasAsync = ref.watch(comprasInsumoProvider(insumo.id));
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: PremiumCard(
        noPadding: true,
        margin: EdgeInsets.zero,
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
              color: AppColors.moduleInsumos.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.smallWidget),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.scale_rounded,
              size: 22,
              color: AppColors.moduleInsumos,
            ),
          ),
          title: Text(
            insumo.nome,
            style: context.typography.titleMedium.copyWith(
              color:
                  insumo.ativo
                      ? context.themeTextPrimary
                      : context.themeTextTertiary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${_formatCustoUnitario(insumo.precoAtual)} / ${insumo.unidade}',
                  style: AppTypography.captionBold.copyWith(
                    color: context.themeTextPrimary,
                  ),
                ),
                if (!insumo.ativo) const StatusBadge(type: StatusType.inativo),
              ],
            ),
          ),
          children: [
            const Divider(),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                insumo.descricao?.trim().isNotEmpty == true
                    ? insumo.descricao!
                    : 'Unidade-base: ${_unidadeLabel(insumo.unidade)}',
                style: context.typography.bodySmall,
              ),
            ),
            comprasAsync.when(
              loading:
                  () => const Padding(
                    padding: EdgeInsets.only(top: AppSpacing.sm),
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
              error:
                  (_, __) => const Padding(
                    padding: EdgeInsets.only(top: AppSpacing.sm),
                    child: Text('NÃ£o foi possÃ­vel carregar as compras.'),
                  ),
              data: (compras) {
                if (compras.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.only(top: AppSpacing.sm),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Nenhuma compra registrada.'),
                    ),
                  );
                }
                final ultima = compras.first;
                final anterior = compras.length > 1 ? compras[1] : null;
                final variacao =
                    anterior == null || anterior.custoUnitarioBase == 0
                        ? null
                        : ((ultima.custoUnitarioBase /
                                    anterior.custoUnitarioBase) -
                                1) *
                            100;
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Ãšltima compra: ${DateFormat('dd/MM/yyyy', 'pt_BR').format(ultima.dataCompra)}'
                          '${variacao == null ? '' : ' â€¢ ${variacao >= 0 ? '+' : ''}${variacao.toStringAsFixed(1)}%'}',
                          style: AppTypography.caption,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _showHistoricoCompras(insumo),
                        icon: const Icon(Icons.history_rounded, size: 18),
                        label: const Text('HistÃ³rico'),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.end,
              children: [
                FilledButton.icon(
                  onPressed:
                      insumo.ativo ? () => _registrarCompra(insumo) : null,
                  icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                  label: const Text('Registrar compra'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _openForm(context, insumo: insumo),
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: const Text('Editar'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _toggleInsumoAtivo(insumo),
                  icon: Icon(
                    insumo.ativo
                        ? Icons.pause_circle_outline_rounded
                        : Icons.refresh_rounded,
                    size: 18,
                  ),
                  label: Text(insumo.ativo ? 'Inativar' : 'Reativar'),
                ),
                IconButton(
                  tooltip: 'Excluir cadastro nunca utilizado',
                  onPressed: () => _confirmDelete(insumo),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleInsumoAtivo(Insumo insumo) async {
    try {
      await ref
          .read(insumoRepositoryProvider)
          .updateInsumo(insumo.id, ativo: !insumo.ativo);
      ref.invalidate(insumosListProvider);
      ref.invalidate(insumosAtivosProvider);
      if (!mounted) return;
      AnimatedSnackBar.show(
        context: context,
        message:
            insumo.ativo
                ? '${insumo.nome} foi inativado. O histÃ³rico foi preservado.'
                : '${insumo.nome} foi reativado.',
        icon: insumo.ativo ? Icons.pause_rounded : Icons.refresh_rounded,
        color: insumo.ativo ? AppColors.warning : AppColors.success,
      );
    } catch (error) {
      if (mounted) ErrorDialog.show(context, message: '$error');
    }
  }

  Future<void> _openForm(BuildContext context, {Insumo? insumo}) async {
    final result = await showInsumoFormSheet(context, insumo: insumo);
    if (result == true && mounted) {
      ref.invalidate(insumosListProvider);
      ref.invalidate(insumosAtivosProvider);
    }
  }

  Future<void> _registrarCompra(Insumo insumo) async {
    final quantidade = TextEditingController();
    final valor = TextEditingController();
    final conteudoPorPacote = TextEditingController();
    var unidade = insumo.unidade;
    final confirmado = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  title: Text('Compra de ${insumo.nome}'),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<String>(
                          value: unidade,
                          decoration: const InputDecoration(
                            labelText: 'Unidade',
                          ),
                          items:
                              const ['kg', 'g', 'l', 'ml', 'un', 'pacote']
                                  .map(
                                    (item) => DropdownMenuItem(
                                      value: item,
                                      child: Text(item),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => unidade = value);
                            }
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: quantidade,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Quantidade comprada',
                          ),
                        ),
                        if (unidade == 'pacote' &&
                            insumo.unidade != 'pacote') ...[
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: conteudoPorPacote,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: 'ConteÃºdo de cada pacote',
                              suffixText: insumo.unidade,
                              helperText:
                                  'Ex.: pacote com 500 ${insumo.unidade}',
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: valor,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Valor total da compra',
                            prefixText: 'R\$ ',
                          ),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text('Cancelar'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: const Text('Registrar'),
                    ),
                  ],
                ),
          ),
    );
    if (confirmado != true || !mounted) {
      quantidade.dispose();
      valor.dispose();
      conteudoPorPacote.dispose();
      return;
    }
    try {
      final compraRepository = ref.read(compraInsumoRepositoryProvider);
      await compraRepository.registrarCompra(
        insumoId: insumo.id,
        quantidade: double.parse(quantidade.text.trim().replaceAll(',', '.')),
        unidadeCompra: unidade,
        valorTotal: double.parse(valor.text.trim().replaceAll(',', '.')),
        dataCompra: DateTime.now(),
        conteudoPorEmbalagem:
            conteudoPorPacote.text.trim().isEmpty
                ? null
                : double.parse(
                  conteudoPorPacote.text.trim().replaceAll(',', '.'),
                ),
      );
      ref.invalidate(insumosListProvider);
      ref.invalidate(insumosAtivosProvider);
      ref.invalidate(comprasInsumoProvider(insumo.id));
      final produtosImpactados = await compraRepository.getProdutosImpactados(
        insumo.id,
      );
      if (produtosImpactados.isNotEmpty && mounted) {
        final nomes = produtosImpactados
            .take(5)
            .map((produto) => 'â€¢ ${produto.nome}')
            .join('\n');
        final restantes = produtosImpactados.length - 5;
        await PremiumDialog.show(
          context: context,
          title: '${produtosImpactados.length} produto(s) atualizado(s)',
          message:
              'O novo custo de ${insumo.nome} foi salvo e recalculou automaticamente:\n\n$nomes${restantes > 0 ? '\nâ€¢ e mais $restantes' : ''}\n\nOs preÃ§os de venda nÃ£o foram alterados. Revise o preÃ§o sugerido antes de decidir.',
          confirmLabel: 'Entendi',
          showCancelButton: false,
          icon: Icons.calculate_rounded,
          confirmColor: AppColors.primary,
        );
      }
      ref.invalidate(produtosListProvider);
      if (!mounted) return;
      AnimatedSnackBar.show(
        context: context,
        message: 'Compra registrada e custos recalculados.',
        icon: Icons.check_rounded,
        color: AppColors.success,
      );
    } catch (e) {
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: '$e',
          icon: Icons.error_outline_rounded,
          color: AppColors.error,
        );
      }
    } finally {
      quantidade.dispose();
      valor.dispose();
      conteudoPorPacote.dispose();
    }
  }

  Future<void> _showHistoricoCompras(Insumo insumo) async {
    final compras = await ref.read(comprasInsumoProvider(insumo.id).future);
    if (!mounted) return;
    final currencyFormat = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
    );
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder:
          (context) => FractionallySizedBox(
            heightFactor: .82,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HistÃ³rico â€¢ ${insumo.nome}',
                        style: AppTypography.titleMedium,
                      ),
                      Text(
                        '${compras.length} compra(s) â€¢ custo atual por ${insumo.unidade}',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.xl,
                    ),
                    itemCount: compras.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final compra = compras[index];
                      final anterior =
                          index + 1 < compras.length
                              ? compras[index + 1]
                              : null;
                      final variacao =
                          anterior == null || anterior.custoUnitarioBase == 0
                              ? null
                              : ((compra.custoUnitarioBase /
                                          anterior.custoUnitarioBase) -
                                      1) *
                                  100;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.shopping_cart_outlined),
                        title: Text(
                          '${compra.quantidadeCompra.toStringAsFixed(2).replaceAll('.', ',')} ${compra.unidadeCompra} â€¢ ${currencyFormat.format(compra.valorTotal)}',
                        ),
                        subtitle: Text(
                          '${DateFormat('dd/MM/yyyy', 'pt_BR').format(compra.dataCompra)} â€¢ '
                          '${_formatCustoUnitario(compra.custoUnitarioBase)} / ${insumo.unidade}',
                        ),
                        trailing:
                            variacao == null
                                ? null
                                : Text(
                                  '${variacao >= 0 ? '+' : ''}${variacao.toStringAsFixed(1)}%',
                                  style: AppTypography.captionBold.copyWith(
                                    color:
                                        variacao > 0
                                            ? AppColors.error
                                            : AppColors.success,
                                  ),
                                ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Future<void> _confirmDelete(Insumo insumo) async {
    final confirm = await PremiumDialog.show(
      context: context,
      title: 'Excluir Insumo',
      message:
          'Deseja excluir "${insumo.nome}"? Esta acao nao pode ser desfeita.',
      confirmLabel: 'Excluir',
      icon: Icons.delete_outline_rounded,
      confirmColor: AppColors.error,
      isDanger: true,
    );
    if (confirm == true && mounted) {
      try {
        await ref.read(insumoRepositoryProvider).deleteInsumo(insumo.id);
        ref.invalidate(insumosListProvider);
        ref.invalidate(insumosAtivosProvider);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('"${insumo.nome}" excluido')));
        }
      } catch (e) {
        if (mounted) {
          ErrorDialog.show(context, message: '$e');
        }
      }
    }
  }
}

class _InsumoFormSheet extends ConsumerStatefulWidget {
  final Insumo? insumo;
  const _InsumoFormSheet({this.insumo});

  @override
  ConsumerState<_InsumoFormSheet> createState() => _InsumoFormSheetState();
}

class _InsumoFormSheetState extends ConsumerState<_InsumoFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomeController;
  late final TextEditingController _precoController;
  late final TextEditingController _descricaoController;
  late InsumoUnidade _unidade;
  late ProdutoTipo _responsavel;
  bool _isAtivo = true;
  bool _isSaving = false;

  bool get _isEditing => widget.insumo != null;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(text: widget.insumo?.nome ?? '');
    _precoController = TextEditingController(
      text:
          widget.insumo != null
              ? widget.insumo!.precoAtual.toStringAsFixed(2)
              : '',
    );
    _descricaoController = TextEditingController(
      text: widget.insumo?.descricao ?? '',
    );
    _unidade =
        widget.insumo != null
            ? InsumoUnidade.fromString(widget.insumo!.unidade)
            : InsumoUnidade.kg;
    _isAtivo = widget.insumo?.ativo ?? true;
    _responsavel = ProdutoTipo.fromString(widget.insumo?.responsavel ?? 'EC');
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _precoController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        borderRadius: AppRadius.bottomSheetBorder,
        color: context.themeCard,
        border: Border(top: BorderSide(color: context.themeBorderSubtle)),
      ),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: context.themeTextTertiary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          Padding(
            padding: AppSpacing.cardPadding,
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.moduleInsumos.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.smallWidget),
                  ),
                  child: Icon(
                    _isEditing ? Icons.edit_rounded : Icons.add_rounded,
                    size: 18,
                    color: AppColors.moduleInsumos,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    _isEditing ? 'Editar Insumo' : 'Novo Insumo',
                    style: context.typography.titleLarge,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  color: context.themeTextTertiary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: context.themeDivider),
          Expanded(
            child: SingleChildScrollView(
              padding: AppSpacing.cardPadding,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PremiumTextField(
                      label: 'Nome',
                      hint: 'Ex: Farinha de trigo',
                      controller: _nomeController,
                      prefixIcon: Icons.label_rounded,
                      validator:
                          (v) =>
                              v == null || v.trim().isEmpty
                                  ? 'Campo obrigatorio'
                                  : null,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'ResponsÃ¡vel',
                      style: context.typography.auxiliary.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: ProdutoTipo.values.map((tipo) {
                        final selected = _responsavel == tipo;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: tipo == ProdutoTipo.ec ? AppSpacing.sm : 0,
                            ),
                            child: PremiumChip(
                              label: '${tipo.value} â€¢ ${tipo.label}',
                              isSelected: selected,
                              selectedColor: AppColors.moduleInsumos,
                              onTap: () => setState(() => _responsavel = tipo),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Unidade',
                      style: context.typography.auxiliary.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children:
                            InsumoUnidade.values.map((u) {
                              final isSelected = _unidade == u;
                              return Padding(
                                padding: const EdgeInsets.only(
                                  right: AppSpacing.sm,
                                ),
                                child: PremiumChip(
                                  label: u.value,
                                  isSelected: isSelected,
                                  selectedColor: AppColors.moduleEstoque,
                                  isSmall: true,
                                  onTap: () => setState(() => _unidade = u),
                                ),
                              );
                            }).toList(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (!_isEditing)
                      PremiumTextField(
                        label: 'Custo inicial estimado',
                        hint: '0,00',
                        controller: _precoController,
                        prefixIcon: Icons.attach_money_rounded,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return null;
                          if (double.tryParse(v.replaceAll(',', '.')) == null) {
                            return 'Valor invalido';
                          }
                          return null;
                        },
                      )
                    else ...[
                      PremiumTextField(
                        label: 'Custo atual',
                        hint: '0,00',
                        controller: _precoController,
                        prefixIcon: Icons.attach_money_rounded,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return null;
                          if (double.tryParse(v.replaceAll(',', '.')) == null) {
                            return 'Valor invalido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.sm),
                        child: Text(
                          'O custo tambem e atualizado ao registrar uma compra.',
                          style: AppTypography.caption.copyWith(
                            color: context.themeTextTertiary,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    PremiumTextField(
                      label: 'Descricao (opcional)',
                      hint: 'Descricao do insumo',
                      controller: _descricaoController,
                      prefixIcon: Icons.description_rounded,
                      maxLines: 2,
                    ),
                    if (_isEditing) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        decoration: BoxDecoration(
                          color: context.themeCard,
                          borderRadius: BorderRadius.circular(
                            AppRadius.smallWidget,
                          ),
                          border: Border.all(
                            color: context.themeBorder.withValues(alpha: 0.3),
                          ),
                        ),
                        child: SwitchListTile(
                          title: const Text('Ativo'),
                          value: _isAtivo,
                          onChanged: (v) => setState(() => _isAtivo = v),
                          secondary: Icon(
                            _isAtivo
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color:
                                _isAtivo ? AppColors.success : AppColors.error,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xxl),
                    PremiumButton(
                      label: _isEditing ? 'Salvar Alteracoes' : 'Criar Insumo',
                      icon: Icons.save_rounded,
                      isLoading: _isSaving,
                      customColor: AppColors.moduleInsumos,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final repo = ref.read(insumoRepositoryProvider);
      final precoText = _precoController.text.trim();
      final precoAtual =
          precoText.isEmpty
              ? 0.0
              : double.parse(precoText.replaceAll(',', '.'));
      final nome = _nomeController.text.trim();
      final descricao =
          _descricaoController.text.trim().isEmpty
              ? null
              : _descricaoController.text.trim();

      if (!_isEditing) {
        final existente =
            (await repo.getInsumos())
                .where(
                  (insumo) =>
                      insumo.nome.trim().toLowerCase() == nome.toLowerCase(),
                )
                .firstOrNull;
        if (existente != null) {
          if (existente.ativo) {
            if (mounted) {
              ErrorDialog.show(
                context,
                message: 'JÃ¡ existe um insumo com este nome.',
              );
            }
            return;
          }
          if (!mounted) return;
          final reativar = await PremiumDialog.show(
            context: context,
            title: 'Insumo inativo encontrado',
            message:
                'JÃ¡ existe â€œ${existente.nome}â€. Deseja reativar o cadastro e preservar seu histÃ³rico de custos?',
            confirmLabel: 'Reativar e editar',
            icon: Icons.refresh_rounded,
            confirmColor: AppColors.success,
          );
          if (reativar != true) return;
          await repo.updateInsumo(
            existente.id,
            nome: nome,
            unidade: _unidade.value,
            descricao: descricao,
            ativo: true,
            responsavel: _responsavel.value,
          );
          ref.invalidate(insumosListProvider);
          ref.invalidate(insumosAtivosProvider);
          if (!mounted) return;
          Navigator.of(context).pop(true);
          return;
        }
      }

      if (_isEditing) {
        await repo.updateInsumo(
          widget.insumo!.id,
          nome: nome,
          unidade: _unidade.value,
          precoAtual:
              precoText.isEmpty
                  ? widget.insumo!.precoAtual
                  : precoAtual,
          descricao: descricao,
          ativo: _isAtivo,
          responsavel: _responsavel.value,
        );
      } else {
        await repo.createInsumo(
          nome: nome,
          unidade: _unidade.value,
          precoAtual: precoAtual,
          descricao: descricao,
          responsavel: _responsavel.value,
        );
      }
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message:
              _isEditing
                  ? 'Insumo atualizado com sucesso!'
                  : 'Insumo criado com sucesso!',
          icon: Icons.check_circle_rounded,
          color: AppColors.success,
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ErrorDialog.show(context, message: '$e');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

