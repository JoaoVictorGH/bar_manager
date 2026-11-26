import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/design/responsive_layout.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/produto_controller.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/categoria_controller.dart';
import 'package:bar_manager/shared/widgets/app_dialog.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/shared/services/failure.dart';

class ProdutoFormPage extends ConsumerStatefulWidget {
  final Produto? produto;
  final bool isDuplicate;
  const ProdutoFormPage({super.key, this.produto, this.isDuplicate = false});

  @override
  ConsumerState<ProdutoFormPage> createState() => _ProdutoFormPageState();
}

class _ProdutoFormPageState extends ConsumerState<ProdutoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _categoriaFieldKey = GlobalKey();
  late final TextEditingController _nomeController;
  late final TextEditingController _descricaoController;
  late final TextEditingController _precoController;
  late final TextEditingController _precoCustoController;
  late final TextEditingController _markupController;
  late final TextEditingController _rendimentoController;
  late final TextEditingController _observacoesController;

  int? _categoriaId;
  String _tipo = ProdutoTipo.ec.value;
  bool _ativo = true;
  bool _controlaEstoque = true;
  bool _isSaving = false;

  bool get _isEditing => widget.produto != null && !widget.isDuplicate;

  late List<Categoria> _categorias;

  @override
  void initState() {
    super.initState();
    final p = widget.produto;
    _nomeController = TextEditingController(text: p?.nome ?? '');
    _descricaoController = TextEditingController(text: p?.descricao ?? '');
    _precoController = TextEditingController(
      text: p != null ? p.preco.toStringAsFixed(2) : '',
    );
    _precoCustoController = TextEditingController(
      text: p != null ? p.precoCusto.toStringAsFixed(2) : '',
    );
    _markupController = TextEditingController(
      text: (p?.markupPercentual ?? 100).toStringAsFixed(0),
    );
    _rendimentoController = TextEditingController(
      text: (p?.rendimentoLote ?? 1).toStringAsFixed(0),
    );
    _observacoesController = TextEditingController(text: p?.observacoes ?? '');
    _categoriaId = p?.categoriaId;
    _tipo = p?.tipo ?? ProdutoTipo.ec.value;
    _ativo = p?.ativo ?? true;
    _controlaEstoque = true;
    _categorias = [];
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    _precoController.dispose();
    _precoCustoController.dispose();
    _markupController.dispose();
    _rendimentoController.dispose();
    _observacoesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriasAsync = ref.watch(categoriasListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Produto' : 'Novo Produto'),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            context.responsivePadding,
            AppSpacing.lg,
            context.responsivePadding,
            AppSpacing.huge + 52,
          ),
          children: [
            _buildFormSection(
              title: 'Dados do produto',
              icon: Icons.inventory_2_outlined,
              children: [
                PremiumTextField(
                  label: 'Nome *',
                  controller: _nomeController,
                  prefixIcon: Icons.inventory_2_rounded,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Campo obrigatÃ³rio';
                    }
                    if (v.trim().length > 100) {
                      return 'MÃ¡ximo 100 caracteres';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                PremiumTextField(
                  label: 'DescriÃ§Ã£o',
                  controller: _descricaoController,
                  prefixIcon: Icons.description_rounded,
                  maxLines: 2,
                  validator: (v) {
                    if (v != null && v.trim().length > 500) {
                      return 'MÃ¡ximo 500 caracteres';
                    }
                    return null;
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            _buildFormSection(
              title: 'Venda e classificaÃ§Ã£o',
              icon: Icons.sell_outlined,
              children: [
                KeyedSubtree(
                  key: _categoriaFieldKey,
                  child: categoriasAsync.when(
                    loading:
                        () => const LinearProgressIndicator(
                          color: AppColors.primary,
                        ),
                    error:
                        (_, _) => PremiumCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'NÃ£o foi possÃ­vel carregar as categorias.',
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              TextButton.icon(
                                onPressed:
                                    () =>
                                        ref.invalidate(categoriasListProvider),
                                icon: const Icon(Icons.refresh_rounded),
                                label: const Text('Tentar novamente'),
                              ),
                            ],
                          ),
                        ),
                    data: (categorias) {
                      final categoriasDisponiveis =
                          categorias
                              .where(
                                (categoria) =>
                                    categoria.ativo ||
                                    categoria.id == _categoriaId,
                              )
                              .toList();
                      _categorias = categoriasDisponiveis;
                      if (categoriasDisponiveis.isEmpty) {
                        return PremiumCard(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.category_outlined,
                                color: AppColors.warning,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  'Crie ou reative uma categoria antes de cadastrar o produto.',
                                  style: AppTypography.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return DropdownButtonFormField<int>(
                        isExpanded: true,
                        value: _categoriaId,
                        style: TextStyle(color: context.themeTextPrimary),
                        decoration: const InputDecoration(
                          labelText: 'Categoria *',
                          prefixIcon: Icon(Icons.category_rounded),
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                        ),
                        dropdownColor: context.themeCard,
                        items:
                            categoriasDisponiveis
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text(
                                      c.nome,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                        onChanged: (v) {
                          setState(() {
                            _categoriaId = v;
                            if (!_isEditing && v != null) {
                              final cat = _categorias.firstWhere(
                                (c) => c.id == v,
                              );
                              _precoController.text =
                                  cat.precoPadrao > 0
                                      ? cat.precoPadrao.toStringAsFixed(2)
                                      : '';
                            }
                          });
                        },
                        validator:
                            (v) => v == null ? 'Selecione uma categoria' : null,
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Tipo selector visual
                _buildTipoSelector(),
                const SizedBox(height: AppSpacing.md),
                PremiumTextField(
                  label: 'PreÃ§o de Venda *',
                  controller: _precoController,
                  prefixIcon: Icons.attach_money_rounded,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Campo obrigatÃ³rio';
                    }
                    final parsed = double.tryParse(v.replaceAll(',', '.'));
                    if (parsed == null) return 'Valor invÃ¡lido';
                    if (parsed < 0) return 'Valor nÃ£o pode ser negativo';
                    return null;
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildFormSection(
              title: 'Custo e produÃ§Ã£o',
              icon: Icons.calculate_outlined,
              children: [
                PremiumTextField(
                  label: 'PreÃ§o de Custo',
                  controller: _precoCustoController,
                  prefixIcon: Icons.inventory_rounded,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (v) {
                    if (v != null && v.trim().isNotEmpty) {
                      final parsed = double.tryParse(v.replaceAll(',', '.'));
                      if (parsed == null) return 'Valor invÃ¡lido';
                      if (parsed < 0) return 'Valor nÃ£o pode ser negativo';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 4),
                Text(
                  'Custo de aquisiÃ§Ã£o do produto.',
                  style: AppTypography.caption.copyWith(
                    color: context.themeTextTertiary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                PremiumTextField(
                  label: 'Markup desejado (%)',
                  controller: _markupController,
                  prefixIcon: Icons.percent_rounded,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    final parsed = double.tryParse(
                      (value ?? '').replaceAll(',', '.'),
                    );
                    return parsed == null || parsed < 0
                        ? 'Markup invÃ¡lido'
                        : null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                PremiumTextField(
                  label: 'Rendimento do lote (unidades)',
                  controller: _rendimentoController,
                  prefixIcon: Icons.factory_rounded,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    final parsed = double.tryParse(
                      (value ?? '').replaceAll(',', '.'),
                    );
                    if (parsed == null || parsed <= 0) {
                      return 'Rendimento deve ser maior que zero';
                    }
                    if (parsed % 1 != 0) {
                      return 'Informe uma quantidade inteira de unidades';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),

                // Margem de lucro preview
                _buildLucroPreview(),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            _buildFormSection(
              title: 'Disponibilidade',
              icon: Icons.visibility_outlined,
              children: [
                _buildSwitchTile(
                  title: 'Produto ativo',
                  subtitle: 'Permite novas entradas no estoque.',
                  value: _ativo,
                  icon:
                      _ativo
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                  color: _ativo ? AppColors.success : AppColors.error,
                  onChanged: (v) => setState(() => _ativo = v),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            _buildFormSection(
              title: 'ObservaÃ§Ãµes',
              icon: Icons.notes_outlined,
              children: [
                PremiumTextField(
                  label: 'ObservaÃ§Ãµes internas',
                  controller: _observacoesController,
                  prefixIcon: Icons.note_rounded,
                  maxLines: 2,
                  validator: (v) {
                    if (v != null && v.trim().length > 500) {
                      return 'MÃ¡ximo 500 caracteres';
                    }
                    return null;
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxxl),

            // BotÃ£o salvar
            PremiumButton(
              label: _isEditing ? 'Salvar AlteraÃ§Ãµes' : 'Criar Produto',
              icon: Icons.save_rounded,
              isLoading: _isSaving,
              onPressed: _isSaving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return PremiumCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.moduleProdutos),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(title, style: context.typography.titleSmall),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          ...children,
        ],
      ),
    );
  }

  Widget _buildLucroPreview() {
    final precoVenda =
        double.tryParse(_precoController.text.replaceAll(',', '.')) ?? 0;
    final precoCustoVal =
        double.tryParse(_precoCustoController.text.replaceAll(',', '.')) ?? 0;
    final lucro = precoVenda - precoCustoVal;
    final margem = precoVenda > 0 ? (lucro / precoVenda * 100) : 0.0;

    if (precoCustoVal <= 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: (lucro >= 0 ? AppColors.secondary : AppColors.error).withValues(
          alpha: 0.08,
        ),
        borderRadius: AppSpacing.borderRadiusMd,
        border: Border.all(
          color: (lucro >= 0 ? AppColors.secondary : AppColors.error)
              .withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            lucro >= 0
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            size: 20,
            color: lucro >= 0 ? AppColors.secondary : AppColors.error,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Margem de Lucro',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.themeTextSecondary,
                  ),
                ),
                Text(
                  '${lucro >= 0 ? '+' : ''}R\$ ${lucro.toStringAsFixed(2)} (${margem.toStringAsFixed(1)}%)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: lucro >= 0 ? AppColors.secondary : AppColors.error,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipoSelector() {
    final ec = _buildTipoOption(
      label: 'Edson Cesar',
      description: 'EC',
      icon: Icons.kebab_dining_rounded,
      color: AppColors.primary,
      isSelected: _tipo == ProdutoTipo.ec.value,
      onTap: () => setState(() => _tipo = ProdutoTipo.ec.value),
    );
    final m = _buildTipoOption(
      label: 'MÃ¡rcia',
      description: 'M',
      icon: Icons.egg_rounded,
      color: AppColors.secondary,
      isSelected: _tipo == ProdutoTipo.m.value,
      onTap: () => setState(() => _tipo = ProdutoTipo.m.value),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 340) {
          return Column(
            children: [ec, const SizedBox(height: AppSpacing.sm), m],
          );
        }
        return Row(
          children: [
            Expanded(child: ec),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: m),
          ],
        );
      },
    );
  }

  Widget _buildTipoOption({
    required String label,
    required String description,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color:
              isSelected ? color.withValues(alpha: 0.15) : context.themeSurface,
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(
            color: isSelected ? color : AppColors.border.withValues(alpha: 0.3),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? color : context.themeTextTertiary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? color : context.themeTextSecondary,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 11,
                      color: context.themeTextTertiary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, size: 18, color: color),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    String? subtitle,
    required bool value,
    required IconData icon,
    required Color color,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle:
          subtitle != null
              ? Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: context.themeTextTertiary,
                ),
              )
              : null,
      value: value,
      onChanged: onChanged,
      secondary: Icon(icon, color: color),
    );
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final formValido = _formKey.currentState?.validate() ?? false;
    final categoriaId = _categoriaId;
    if (categoriaId == null) {
      final mensagem =
          _categorias.isEmpty
              ? 'Cadastre ou reative uma categoria antes de criar o produto.'
              : 'Selecione a categoria do produto.';
      AnimatedSnackBar.show(
        context: context,
        message: mensagem,
        icon: Icons.info_outline_rounded,
        color: AppColors.warning,
      );
      final fieldContext = _categoriaFieldKey.currentContext;
      if (fieldContext != null) {
        await Scrollable.ensureVisible(
          fieldContext,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          alignment: 0.25,
        );
      }
      return;
    }
    if (!formValido) {
      AnimatedSnackBar.show(
        context: context,
        message: 'Revise os campos destacados para continuar.',
        icon: Icons.edit_note_rounded,
        color: AppColors.warning,
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      final repo = ref.read(produtoRepositoryProvider);
      final preco = double.parse(
        _precoController.text.trim().replaceAll(',', '.'),
      );
      final precoCusto =
          _precoCustoController.text.trim().isEmpty
              ? 0.0
              : double.parse(
                _precoCustoController.text.trim().replaceAll(',', '.'),
              );
      final markupPercentual = double.parse(
        _markupController.text.trim().replaceAll(',', '.'),
      );
      final rendimentoLote = double.parse(
        _rendimentoController.text.trim().replaceAll(',', '.'),
      );
      final nome = _nomeController.text.trim();
      final descricao =
          _descricaoController.text.trim().isEmpty
              ? null
              : _descricaoController.text.trim();
      final observacoes =
          _observacoesController.text.trim().isEmpty
              ? null
              : _observacoesController.text.trim();

      if (!_isEditing) {
        final existente =
            (await repo.getProdutos(categoriaId: categoriaId))
                .where(
                  (produto) =>
                      produto.nome.trim().toLowerCase() == nome.toLowerCase(),
                )
                .firstOrNull;
        if (existente != null) {
          if (existente.ativo) {
            if (mounted) {
              ErrorDialog.show(
                context,
                message: 'Este produto jÃ¡ existe na categoria selecionada.',
              );
            }
            return;
          }

          if (!mounted) return;
          final reativar = await PremiumDialog.show(
            context: context,
            title: 'Produto inativo encontrado',
            message:
                'JÃ¡ existe â€œ${existente.nome}â€ nesta categoria. Deseja reativar e atualizar esse cadastro com os dados informados?',
            confirmLabel: 'Reativar e editar',
            icon: Icons.refresh_rounded,
            confirmColor: AppColors.success,
          );
          if (reativar != true) return;

          await repo.updateProduto(
            existente.id,
            nome: nome,
            descricao: descricao,
            categoriaId: categoriaId,
            preco: preco,
            precoCusto: precoCusto,
            markupPercentual: markupPercentual,
            rendimentoLote: rendimentoLote,
            tipo: _tipo,
            ativo: true,
            controlaEstoque: _controlaEstoque,
            observacoes: observacoes,
          );
          ref.invalidate(produtosListProvider);
          if (!mounted) return;
          AnimatedSnackBar.show(
            context: context,
            message: 'Produto reativado e atualizado',
            icon: Icons.check_rounded,
            color: AppColors.success,
          );
          Navigator.of(context).pop(true);
          return;
        }
      }

      if (_isEditing) {
        await repo.updateProduto(
          widget.produto!.id,
          nome: nome,
          descricao: descricao,
          categoriaId: categoriaId,
          preco: preco,
          precoCusto: precoCusto,
          markupPercentual: markupPercentual,
          rendimentoLote: rendimentoLote,
          tipo: _tipo,
          ativo: _ativo,
          controlaEstoque: _controlaEstoque,
          observacoes: observacoes,
        );
      } else {
        await repo.createProduto(
          nome: nome,
          descricao: descricao,
          categoriaId: categoriaId,
          preco: preco,
          precoCusto: precoCusto,
          markupPercentual: markupPercentual,
          rendimentoLote: rendimentoLote,
          tipo: _tipo,
          ativo: _ativo,
          controlaEstoque: _controlaEstoque,
          observacoes: observacoes,
        );
      }
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: _isEditing ? 'Produto atualizado' : 'Produto criado',
          icon: Icons.check_rounded,
          color: AppColors.success,
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ErrorDialog.show(
          context,
          message:
              e is Failure
                  ? e.message
                  : 'NÃ£o foi possÃ­vel salvar o produto. Revise os dados e tente novamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

