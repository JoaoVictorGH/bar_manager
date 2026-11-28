import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/design/responsive_layout.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/features/cardapio/presentation/controllers/cardapio_controller.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/produto_controller.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/categoria_controller.dart';
import 'package:bar_manager/features/estoque/presentation/controllers/estoque_controller.dart';
import 'package:bar_manager/features/caixa/presentation/controllers/caixa_controller.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'package:bar_manager/shared/services/user_error_message.dart';
import 'package:bar_manager/shared/services/failure.dart';
import 'package:bar_manager/features/pedidos/presentation/pages/pedido_form_page.dart';
import 'package:bar_manager/features/cardapio/presentation/widgets/today_menu_product_carousel.dart';
import 'package:intl/intl.dart';
import 'package:bar_manager/core/config/establishment_config.dart';
import 'package:bar_manager/shared/widgets/app_logo.dart';

class CardapioPage extends ConsumerStatefulWidget {
  const CardapioPage({super.key});

  @override
  ConsumerState<CardapioPage> createState() => _CardapioPageState();
}

class _CardapioPageState extends ConsumerState<CardapioPage> {
  String _searchQuery = '';
  String _todaySearchQuery = '';
  String _filter = 'all';
  int? _selectedTodayCategoryId;
  bool _showHistory = false;

  void _invalidateCardapioData() {
    ref.invalidate(cardapiosProvider);
    ref.invalidate(cardapioAtivoProvider);
  }

  @override
  Widget build(BuildContext context) {
    final cardapiosAsync = ref.watch(cardapiosProvider);
    final padding = context.responsivePadding;

    return AppShell(
      title: 'CardÃ¡pio',
      showAppBar: false,
      body: SafeArea(
        top: true,
        child: cardapiosAsync.when(
          loading:
              () => ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  padding,
                  AppSpacing.lg,
                  padding,
                  100,
                ),
                itemCount: 5,
                itemBuilder: (_, __) => const SkeletonCard(),
              ),
          error:
              (e, _) => EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Erro ao carregar',
                message: userErrorMessage(e),
              ),
          data: (cardapios) => _buildContent(cardapios),
        ),
      ),
    );
  }

  Widget _buildContent(List<Cardapio> cardapios) {
    final padding = context.responsivePadding;
    final diaOperacional =
        ref.watch(diaOperacionalProvider).valueOrNull ??
        AppDateUtils.formatStorage(DateTime.now());
    final historicos =
        cardapios
            .where(
              (cardapio) =>
                  !(cardapio.data == diaOperacional &&
                      cardapio.ativo &&
                      !cardapio.arquivado),
            )
            .toList();
    final menuToday =
        cardapios
            .where(
              (cardapio) =>
                  cardapio.data == diaOperacional &&
                  cardapio.ativo &&
                  !cardapio.arquivado,
            )
            .firstOrNull;

    return RefreshIndicator(
      onRefresh: () async => _invalidateCardapioData(),
      color: AppColors.moduleCardapio,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          padding,
          AppSpacing.lg,
          padding,
          AppSpacing.huge + 52,
        ),
        children: [
          _buildCatalogHeader(diaOperacional, menuToday),
          const SizedBox(height: AppSpacing.lg),
          _buildTodaySection(cardapios),
          if (menuToday != null) ...[
            const SizedBox(height: AppSpacing.lg),
            TodayMenuProductCarousel(
              cardapioId: menuToday.id,
              searchQuery: _todaySearchQuery,
              selectedCategoryId: _selectedTodayCategoryId,
              onSearchChanged:
                  (query) => setState(() => _todaySearchQuery = query),
              onCategorySelected:
                  (categoryId) =>
                      setState(() => _selectedTodayCategoryId = categoryId),
              onOpenMenu: () => _openDetail(context, menuToday),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => setState(() => _showHistory = !_showHistory),
            icon: Icon(
              _showHistory ? Icons.expand_less_rounded : Icons.history_rounded,
            ),
            label: Text(
              _showHistory ? 'Ocultar histÃ³rico' : 'Ver histÃ³rico de cardÃ¡pios',
            ),
          ),
          if (_showHistory) ...[
            const SizedBox(height: AppSpacing.lg),
            PremiumSearchField(
              hintText: 'Buscar no histÃ³rico...',
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
            ),
            const SizedBox(height: AppSpacing.md),
            _buildFilterChips(),
            const SizedBox(height: AppSpacing.md),
            _buildCardapiosList(historicos),
          ],
        ],
      ),
    );
  }

  Widget _buildCatalogHeader(String operationalDay, Cardapio? menuToday) {
    final date = AppDateUtils.tryParseStorage(operationalDay);
    final dateLabel =
        date == null ? operationalDay : AppDateUtils.formatBR(date);

    return Row(
      children: [
Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.smallWidget),
            border: Border.all(color: context.themeBorderSubtle),
          ),
          clipBehavior: Clip.antiAlias,
          child: const AppLogo(height: 48, showBorder: false),
        ),
        const SizedBox(width: AppSpacing.md),
Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Consumer(
                builder: (context, ref, _) {
                  final establishmentConfig = ref.watch(establishmentConfigProvider);
                  return Text(
                    establishmentConfig.name,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  );
                },
              ),
              Text(
                dateLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  color: context.themeTextSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        StatusBadge(
          type: menuToday == null ? StatusType.inativo : StatusType.ativo,
          customLabel: menuToday == null ? 'Sem cardÃ¡pio' : 'Ativo',
          isPill: true,
          compact: true,
        ),
      ],
    );
  }

  Widget _buildTodaySection(List<Cardapio> cardapios) {
    final hoje =
        ref.watch(diaOperacionalProvider).valueOrNull ??
        AppDateUtils.formatStorage(DateTime.now());
    final atual =
        cardapios
            .where((c) => c.data == hoje && c.ativo && !c.arquivado)
            .firstOrNull;
    return PremiumCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      borderColor: AppColors.moduleCardapio.withValues(alpha: .3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.moduleCardapio.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(AppRadius.smallWidget),
                ),
                child: const Icon(
                  Icons.today_rounded,
                  color: AppColors.moduleCardapio,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CardÃ¡pio de hoje',
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      atual == null ? 'Ainda nÃ£o criado' : atual.nome,
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              StatusBadge(
                type: atual == null ? StatusType.inativo : StatusType.ativo,
                isPill: true,
              ),
            ],
          ),
          if (atual == null) ...[
            const SizedBox(height: AppSpacing.md),
            LayoutBuilder(
              builder: (context, constraints) {
                final empilhar =
                    constraints.maxWidth < 360 ||
                    MediaQuery.textScalerOf(context).scale(1) > 1.2;
                final botoes = [
                  FilledButton.icon(
                    onPressed: () => _novoCardapio(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Criar hoje'),
                  ),
                  OutlinedButton.icon(
                    onPressed: cardapios.isEmpty ? null : () => _copyLastMenu(),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copiar Ãºltimo'),
                  ),
                ];
                if (!empilhar) {
                  return Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: botoes,
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var index = 0; index < botoes.length; index++) ...[
                      SizedBox(width: double.infinity, child: botoes[index]),
                      if (index < botoes.length - 1)
                        const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _copyLastMenu() async {
    try {
      final diaOperacional = await ref.read(diaOperacionalProvider.future);
      final data =
          AppDateUtils.tryParseStorage(diaOperacional) ?? DateTime.now();
      final cardapios = await ref.read(cardapiosProvider.future);
      final anteriores =
          cardapios.where((c) => c.data.compareTo(diaOperacional) < 0).toList()
            ..sort((a, b) => b.data.compareTo(a.data));
      if (anteriores.isEmpty) {
        throw const ValidationFailure(
          'NÃ£o existe um cardÃ¡pio anterior para copiar. Crie o cardÃ¡pio manualmente.',
        );
      }
      final anterior = anteriores.first;
      final itens = await ref.read(cardapioItensProvider(anterior.id).future);
      final produtos = await ref.read(produtosListProvider.future);
      final estoques = await ref.read(estoquesProvider.future);
      final idsAnteriores = itens.map((item) => item.produtoId).toSet();
      final elegiveis =
          produtos.where((produto) {
              final saldo =
                  estoques
                      .where((estoque) => estoque.produtoId == produto.id)
                      .firstOrNull
                      ?.quantidadeAtual ??
                  0;
              return idsAnteriores.contains(produto.id) &&
                  produto.ativo &&
                  saldo > 0;
            }).toList()
            ..sort((a, b) => a.nome.compareTo(b.nome));
      if (elegiveis.isEmpty) {
        throw const ValidationFailure(
          'O Ãºltimo cardÃ¡pio nÃ£o possui produtos ativos com estoque.',
        );
      }
      if (!mounted) return;
      final confirmar = await _showCopyPreview(
        anterior: anterior,
        produtos: elegiveis,
        estoques: estoques,
      );
      if (confirmar != true || !mounted) return;
      final novo = await ref
          .read(cardapioRepositoryProvider)
          .copiarUltimoCardapio(
            nome: 'CardÃ¡pio ${AppDateUtils.formatBR(data)}',
            data: diaOperacional,
          );
      _invalidateCardapioData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'CardÃ¡pio criado com os itens disponÃ­veis em estoque.',
            ),
            backgroundColor: AppColors.success,
          ),
        );
        await _openDetail(context, novo);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(userErrorMessage(e)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<bool?> _showCopyPreview({
    required Cardapio anterior,
    required List<Produto> produtos,
    required List<EstoqueData> estoques,
  }) => showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder:
        (sheetContext) => SafeArea(
          child: FractionallySizedBox(
            heightFactor: .72,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Revisar cÃ³pia',
                    style: context.typography.titleLarge.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${produtos.length} produtos de ${AppDateUtils.formatBR(AppDateUtils.tryParseStorage(anterior.data) ?? DateTime.now())}. '
                    'SerÃ£o usados o estoque e o preÃ§o atuais.',
                    style: context.typography.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: ListView.separated(
                      itemCount: produtos.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final produto = produtos[index];
                        final saldo =
                            estoques
                                .where((e) => e.produtoId == produto.id)
                                .firstOrNull
                                ?.quantidadeAtual
                                .toInt() ??
                            0;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.moduleCardapio,
                          ),
                          title: Text(
                            produto.nome,
                            style: context.typography.titleSmall,
                          ),
                          subtitle: Text('$saldo unidades disponÃ­veis'),
                          trailing: Text(
                            NumberFormat.currency(
                              locale: 'pt_BR',
                              symbol: 'R\$',
                            ).format(produto.preco),
                            style: context.typography.labelLarge,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.pop(sheetContext, true),
                      icon: const Icon(Icons.copy_rounded),
                      label: Text('Criar com ${produtos.length} produtos'),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(sheetContext, false),
                    child: const SizedBox(
                      width: double.infinity,
                      child: Text('Cancelar', textAlign: TextAlign.center),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
  );

  Widget _buildFilterChips() {
    final filters = [
      ('all', 'Todos'),
      ('ativos', 'Ativos'),
      ('inativos', 'Inativos'),
      ('arquivados', 'Arquivados'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children:
            filters.map((f) {
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: PremiumChip(
                  label: f.$2,
                  isSelected: _filter == f.$1,
                  selectedColor: AppColors.moduleCardapio,
                  onTap: () => setState(() => _filter = f.$1),
                  isSmall: true,
                ),
              );
            }).toList(),
      ),
    );
  }

  List<Cardapio> _filterCardapios(List<Cardapio> cardapios) {
    return cardapios.where((c) {
      if (_searchQuery.isNotEmpty &&
          !c.nome.toLowerCase().contains(_searchQuery)) {
        return false;
      }
      switch (_filter) {
        case 'ativos':
          return c.ativo && !c.arquivado;
        case 'inativos':
          return !c.ativo && !c.arquivado;
        case 'arquivados':
          return c.arquivado;
        default:
          return true;
      }
    }).toList();
  }

  Widget _buildCardapiosList(List<Cardapio> cardapios) {
    final filtered = _filterCardapios(cardapios);
    final hasAnyCardapio = cardapios.isNotEmpty;
    final labelToShow = switch (_filter) {
      'ativos' => 'ativo',
      'inativos' => 'inativo',
      'arquivados' => 'arquivado',
      _ => '',
    };

    if (filtered.isEmpty) {
      final isSearch = _searchQuery.isNotEmpty;
      final noResults = hasAnyCardapio || isSearch;

      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xxxl),
        child: EmptyState(
          icon: Icons.menu_book_rounded,
          title:
              noResults
                  ? (isSearch
                      ? 'Nenhum cardÃ¡pio encontrado'
                      : 'Nenhum cardÃ¡pio $labelToShow')
                  : 'Nenhum cardÃ¡pio criado',
          message:
              noResults
                  ? (isSearch
                      ? 'Tente outro termo de busca.'
                      : 'NÃ£o hÃ¡ cardÃ¡pios com este filtro.')
                  : 'Crie seu primeiro cardÃ¡pio para comeÃ§ar.',
          actionLabel: noResults ? null : 'Novo CardÃ¡pio',
          actionIcon: Icons.add_rounded,
          onAction: noResults ? null : () => _openForm(context),
        ),
      );
    }

    return Column(
      children:
          filtered.map((cardapio) => _buildCardapioCard(cardapio)).toList(),
    );
  }

  Widget _buildCardapioCard(Cardapio cardapio) {
    final parsedDate = AppDateUtils.tryParseStorage(cardapio.data);

    final isActive = cardapio.ativo;
    final isArchived = cardapio.arquivado;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: PremiumCard(
        padding: AppSpacing.cardPaddingSm,
        borderColor:
            isActive
                ? AppColors.moduleCardapio.withValues(alpha: 0.3)
                : context.themeBorderSubtle,
        glowOnHover: true,
        borderRadius: AppRadius.card,
        onTap: () => _openDetail(context, cardapio),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color:
                    isActive
                        ? AppColors.moduleCardapio.withValues(alpha: 0.15)
                        : context.themeTextTertiary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.smallWidget),
              ),
              child: Icon(
                Icons.menu_book_rounded,
                size: 22,
                color:
                    isActive
                        ? AppColors.moduleCardapio
                        : context.themeTextTertiary,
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
                          cardapio.nome,
                          style: AppTypography.bodyMedium.copyWith(
                            color:
                                isActive
                                    ? context.themeTextPrimary
                                    : context.themeTextTertiary,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      StatusBadge(
                        type:
                            isArchived
                                ? StatusType.custom
                                : (isActive
                                    ? StatusType.ativo
                                    : StatusType.inativo),
                        customLabel: isArchived ? 'Arquivado' : null,
                        customColor: isArchived ? AppColors.textTertiary : null,
                        isPill: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 12,
                        color: context.themeTextTertiary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        parsedDate != null
                            ? AppDateUtils.formatBR(parsedDate)
                            : cardapio.data,
                        style: AppTypography.caption.copyWith(
                          color: context.themeTextSecondary,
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
                size: 20,
                color: context.themeTextSecondary,
              ),
              onSelected: (v) async {
                if (v == 'editar') {
                  await _openForm(context, cardapio: cardapio);
                } else if (v == 'arquivar') {
                  await _confirmArchive(cardapio);
                } else if (v == 'excluir') {
                  await _confirmDelete(cardapio);
                }
              },
              itemBuilder:
                  (_) => [
                    if (isActive)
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
                    if (isActive)
                      const PopupMenuItem(
                        value: 'arquivar',
                        child: Row(
                          children: [
                            Icon(
                              Icons.archive_rounded,
                              size: 18,
                              color: AppColors.warning,
                            ),
                            SizedBox(width: AppSpacing.md),
                            Text(
                              'Arquivar',
                              style: TextStyle(color: AppColors.warning),
                            ),
                          ],
                        ),
                      ),
                    if (!isActive) const PopupMenuDivider(),
                    if (!isActive)
                      const PopupMenuItem(
                        value: 'excluir',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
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

  Future<void> _novoCardapio(BuildContext context) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const CardapioFormPage()));
    _invalidateCardapioData();
  }

  Future<void> _openForm(BuildContext context, {Cardapio? cardapio}) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => CardapioFormPage(cardapio: cardapio)),
    );
    if (result == true && mounted) {
      _invalidateCardapioData();
    }
  }

  Future<void> _openDetail(BuildContext context, Cardapio cardapio) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => CardapioDetailPage(cardapio: cardapio)),
    );
    if (result == true && mounted) {
      _invalidateCardapioData();
    }
  }

  Future<void> _confirmArchive(Cardapio cardapio) async {
    final confirm = await PremiumDialog.show(
      context: context,
      title: 'Arquivar CardÃ¡pio',
      message: 'Deseja arquivar "${cardapio.nome}"?',
      confirmLabel: 'Arquivar',
      icon: Icons.archive_rounded,
      confirmColor: AppColors.warning,
    );
    if (confirm == true && mounted) {
      try {
        await ref
            .read(cardapioRepositoryProvider)
            .arquivarCardapio(cardapio.id);
        _invalidateCardapioData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('"${cardapio.nome}" arquivado')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(userErrorMessage(e)),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _confirmDelete(Cardapio cardapio) async {
    final confirm = await PremiumDialog.show(
      context: context,
      title: 'Excluir CardÃ¡pio',
      message: 'Deseja excluir permanentemente "${cardapio.nome}"?',
      confirmLabel: 'Excluir',
      icon: Icons.delete_outline_rounded,
      confirmColor: AppColors.error,
      isDanger: true,
    );
    if (confirm == true && mounted) {
      try {
        await ref.read(cardapioRepositoryProvider).deleteCardapio(cardapio.id);
        _invalidateCardapioData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('"${cardapio.nome}" excluÃ­do')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(userErrorMessage(e)),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }
}

// ===== CARDAPIO FORM PAGE =====

class CardapioFormPage extends ConsumerStatefulWidget {
  final Cardapio? cardapio;
  const CardapioFormPage({super.key, this.cardapio});

  @override
  ConsumerState<CardapioFormPage> createState() => _CardapioFormPageState();
}

class _CardapioFormPageState extends ConsumerState<CardapioFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomeController;
  late TextEditingController _dataController;
  bool _isSaving = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.cardapio != null;
    _nomeController = TextEditingController(text: widget.cardapio?.nome ?? '');
    final dataInicial =
        widget.cardapio?.data ??
        ref.read(diaOperacionalProvider).valueOrNull ??
        AppDateUtils.formatStorage(DateTime.now());
    _dataController = TextEditingController(
      text: AppDateUtils.fromStorageToBR(dataInicial),
    );
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _dataController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar CardÃ¡pio' : 'Novo CardÃ¡pio'),
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'InformaÃ§Ãµes do CardÃ¡pio',
                style: AppTypography.auxiliary.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              PremiumTextField(
                label: 'Nome',
                hint: 'Ex: CardÃ¡pio do Fim de Semana',
                controller: _nomeController,
                prefixIcon: Icons.menu_book_rounded,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Informe o nome';
                  if (v.trim().length > 100) return 'MÃ¡ximo 100 caracteres';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              PremiumTextField(
                label: 'Data',
                hint: 'DD/MM/AAAA',
                controller: _dataController,
                prefixIcon: Icons.calendar_today_rounded,
                suffixIcon: Icons.date_range_rounded,
                onSuffixTap: _pickDate,
                validator:
                    (v) =>
                        (v == null || v.trim().isEmpty)
                            ? 'Informe a data'
                            : AppDateUtils.tryParseBR(v.trim()) == null
                            ? 'Use o formato DD/MM/AAAA'
                            : null,
              ),
              const SizedBox(height: AppSpacing.xxxl),
              PremiumButton(
                label:
                    _isSaving
                        ? 'Salvando'
                        : (_isEditing ? 'Atualizar' : 'Criar CardÃ¡pio'),
                icon: _isSaving ? null : Icons.save_rounded,
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _save,
                customColor: AppColors.moduleCardapio,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date != null) {
      _dataController.text = AppDateUtils.formatBR(date);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      if (_isEditing) {
        await ref
            .read(cardapioRepositoryProvider)
            .updateCardapio(
              widget.cardapio!.id,
              nome: _nomeController.text.trim(),
            );
      } else {
        await ref
            .read(cardapioRepositoryProvider)
            .createCardapio(
              _nomeController.text.trim(),
              AppDateUtils.formatStorage(
                AppDateUtils.tryParseBR(_dataController.text.trim())!,
              ),
            );
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(userErrorMessage(e)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

// ===== CARDAPIO DETAIL PAGE =====

class CardapioDetailPage extends ConsumerStatefulWidget {
  final Cardapio cardapio;
  const CardapioDetailPage({super.key, required this.cardapio});

  @override
  ConsumerState<CardapioDetailPage> createState() => _CardapioDetailPageState();
}

class _CardapioDetailPageState extends ConsumerState<CardapioDetailPage> {
  String _searchQuery = '';
  int? _selectedCategoryId;
  final Set<int> _updatingItemIds = {};

  @override
  Widget build(BuildContext context) {
    final parsedDate = AppDateUtils.tryParseStorage(widget.cardapio.data);

    final itensAsync = ref.watch(cardapioItensProvider(widget.cardapio.id));
    final itens = itensAsync.valueOrNull ?? const <ItensCardapioData>[];
    final produtos = ref.watch(produtosListProvider).valueOrNull ?? [];
    final categorias = ref.watch(categoriasListProvider).valueOrNull ?? [];
    final produtoMap = {for (final produto in produtos) produto.id: produto};
    final categoriasDoCardapio =
        itens
            .map((item) => produtoMap[item.produtoId]?.categoriaId)
            .whereType<int>()
            .toSet();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.cardapio.nome),
        surfaceTintColor: Colors.transparent,
        actions: [
          if (widget.cardapio.ativo)
            IconButton(
              tooltip: 'Adicionar item ao cardÃ¡pio',
              onPressed: _addItem,
              icon: const Icon(Icons.add_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          100,
        ),
        children: [
          _buildHeader(parsedDate),
          const SizedBox(height: AppSpacing.md),
          const SizedBox(height: AppSpacing.sm),
          if (itens.isNotEmpty) ...[
            PremiumSearchField(
              hintText: 'Buscar no cardÃ¡pio...',
              onChanged:
                  (query) => setState(() => _searchQuery = query.toLowerCase()),
            ),
            const SizedBox(height: AppSpacing.sm),
            CurvedCategorySelector(
              selectedValue: _selectedCategoryId,
              onSelected:
                  (categoryId) =>
                      setState(() => _selectedCategoryId = categoryId),
              options: [
                const CurvedCategoryOption(
                  value: null,
                  label: 'Todas',
                  icon: Icons.grid_view_rounded,
                ),
                for (final categoria in categorias.where(
                  (categoria) => categoriasDoCardapio.contains(categoria.id),
                ))
                  CurvedCategoryOption(
                    value: categoria.id,
                    label: categoria.nome,
                    icon: _categoryIcon(categoria.nome),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          SectionTitle(
            title: 'Itens do CardÃ¡pio',
            icon: Icons.list_alt_rounded,
            color: AppColors.moduleCardapio,
          ),
          const SizedBox(height: AppSpacing.md),
          _buildItemsList(itensAsync),
        ],
      ),
      bottomNavigationBar:
          widget.cardapio.ativo && itens.isNotEmpty
              ? SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: context.themeCard,
                    border: Border(
                      top: BorderSide(color: context.themeBorderSubtle),
                    ),
                  ),
                  child: SizedBox(
                    height: 52,
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _openOrderForm,
                      icon: const Icon(Icons.add_shopping_cart_rounded),
                      label: const Text('Novo pedido'),
                    ),
                  ),
                ),
              )
              : null,
    );
  }

  Future<void> _openOrderForm() async {
    try {
      final caixa = await ref.read(caixaAbertoProvider.future);
      if (!mounted) return;
      if (caixa == null) {
        context.go('/caixa');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Abra o caixa para iniciar um pedido.')),
        );
        return;
      }
      final pedidoId = await Navigator.of(
        context,
      ).push<int>(MaterialPageRoute(builder: (_) => const PedidoFormPage()));
      if (pedidoId != null && mounted) {
        context.go('/pedidos');
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(userErrorMessage(error)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Widget _buildHeader(DateTime? parsedDate) {
    return PremiumCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      borderRadius: AppRadius.smallWidget,
      borderColor: AppColors.moduleCardapio.withValues(alpha: 0.25),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.moduleCardapio.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.smallWidget),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              size: 24,
              color: AppColors.moduleCardapio,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.cardapio.nome,
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  parsedDate != null
                      ? 'Dia operacional Â· ${AppDateUtils.formatBR(parsedDate)}'
                      : widget.cardapio.data,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          StatusBadge(
            type: widget.cardapio.ativo ? StatusType.ativo : StatusType.inativo,
            isPill: true,
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList(AsyncValue<List<ItensCardapioData>> itensAsync) {
    return itensAsync.when(
      loading:
          () => Column(
            children: List.generate(
              3,
              (_) => const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                child: SkeletonCard(
                  height: 72,
                  hasIcon: true,
                  hasLines: true,
                  lineCount: 2,
                ),
              ),
            ),
          ),
      error:
          (e, _) => EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Erro ao carregar itens',
            message: userErrorMessage(e),
          ),
      data: (itens) {
        if (itens.isEmpty) {
          return EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Nenhum item adicionado',
            message: 'Adicione produtos a este cardÃ¡pio.',
            actionLabel: widget.cardapio.ativo ? 'Adicionar Item' : null,
            actionIcon: Icons.add_rounded,
            onAction: widget.cardapio.ativo ? () => _addItem() : null,
          );
        }

        final produtosAsync = ref.watch(produtosListProvider);
        final categoriasAsync = ref.watch(categoriasListProvider);

        return produtosAsync.when(
          loading:
              () => Column(
                children:
                    itens.map((item) => _buildItemCard(item, null)).toList(),
              ),
          error:
              (_, __) => Column(
                children:
                    itens.map((item) => _buildItemCard(item, null)).toList(),
              ),
          data: (produtos) {
            final produtosMap = {for (final p in produtos) p.id: p};
            final filteredItems =
                itens.where((item) {
                  final produto = produtosMap[item.produtoId];
                  if (_selectedCategoryId != null &&
                      produto?.categoriaId != _selectedCategoryId) {
                    return false;
                  }
                  return _searchQuery.isEmpty ||
                      (produto?.nome.toLowerCase().contains(_searchQuery) ??
                          false);
                }).toList();
            if (filteredItems.isEmpty) {
              return const EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Nenhum produto encontrado',
                message: 'Altere a busca ou a categoria selecionada.',
              );
            }

            final categoriasMap = {
              for (final c in categoriasAsync.valueOrNull ?? <Categoria>[])
                c.id: c,
            };
            final grouped = <int?, List<ItensCardapioData>>{};
            for (final item in filteredItems) {
              final catId = produtosMap[item.produtoId]?.categoriaId;
              grouped.putIfAbsent(catId, () => []).add(item);
            }

            final sortedKeys =
                grouped.keys.toList()..sort((a, b) {
                  final nameA = categoriasMap[a]?.nome.toLowerCase() ?? '';
                  final nameB = categoriasMap[b]?.nome.toLowerCase() ?? '';
                  return nameA.compareTo(nameB);
                });

            for (final catId in sortedKeys) {
              grouped[catId]!.sort((a, b) {
                final nomeA =
                    produtosMap[a.produtoId]?.nome.toLowerCase() ?? '';
                final nomeB =
                    produtosMap[b.produtoId]?.nome.toLowerCase() ?? '';
                return nomeA.compareTo(nomeB);
              });
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:
                  sortedKeys.expand((catId) {
                    final items = grouped[catId]!;
                    final categoria = categoriasMap[catId];

                    return [
                      Padding(
                        padding: EdgeInsets.only(
                          top: catId == sortedKeys.first ? 0 : AppSpacing.lg,
                          bottom: AppSpacing.sm,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.category_rounded,
                              size: 16,
                              color: AppColors.moduleCardapio,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                categoria?.nome ?? 'Sem categoria',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.labelMedium.copyWith(
                                  color: AppColors.moduleCardapio,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              '${items.length} ${items.length == 1 ? 'item' : 'itens'}',
                              style: AppTypography.caption.copyWith(
                                color: context.themeTextTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...items.map((item) {
                        final produto = produtosMap[item.produtoId];
                        return _buildItemCard(item, produto);
                      }),
                    ];
                  }).toList(),
            );
          },
        );
      },
    );
  }

  Widget _buildItemCard(ItensCardapioData item, Produto? produto) {
    final currencyFormat = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
    );
    final nome = produto?.nome ?? 'Produto #${item.produtoId}';
    final preco = currencyFormat.format(produto?.preco ?? item.preco);
    final estoques = ref.watch(estoquesProvider).valueOrNull ?? [];
    final saldo =
        estoques
            .where((e) => e.produtoId == item.produtoId)
            .firstOrNull
            ?.quantidadeAtual
            .toInt() ??
        0;
    final disponivelCardapio = item.quantidadeDisponivel.toInt();
    final produtoInativo = produto != null && !produto.ativo;
    final esgotado = saldo <= 0 || disponivelCardapio <= 0;
    final categorias = ref.watch(categoriasListProvider).valueOrNull ?? [];
    final categoria =
        categorias
            .where((categoria) => categoria.id == produto?.categoriaId)
            .firstOrNull
            ?.nome ??
        'Sem categoria';
    final maxStepper = saldo > disponivelCardapio ? saldo : disponivelCardapio;
    final updating = _updatingItemIds.contains(item.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: PremiumCard(
        padding: AppSpacing.cardPaddingSm,
        borderRadius: AppRadius.card,
        borderColor: AppColors.border.withValues(alpha: 0.2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.smallWidget),
                  ),
                  child: Icon(
                    _categoryIcon(categoria),
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nome,
                        style: AppTypography.bodyMedium.copyWith(
                          color: context.themeTextPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        categoria,
                        style: AppTypography.caption.copyWith(
                          color: context.themeTextSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (esgotado || produtoInativo)
                  StatusBadge(
                    type:
                        produtoInativo
                            ? StatusType.inativo
                            : StatusType.esgotado,
                    compact: true,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          preco,
                          style: AppTypography.titleMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        produtoInativo
                            ? 'Produto inativo'
                            : 'CardÃ¡pio $disponivelCardapio Â· estoque $saldo',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color:
                              esgotado || produtoInativo
                                  ? AppColors.error
                                  : context.themeTextSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.cardapio.ativo) ...[
                  const SizedBox(width: AppSpacing.sm),
                  QuantityStepperField(
                    value: disponivelCardapio,
                    min: 0,
                    max: maxStepper,
                    enabled: !produtoInativo,
                    isLoading: updating,
                    accentColor: AppColors.primary,
                    decreaseTooltip: 'Diminuir oferta',
                    increaseTooltip: 'Aumentar oferta',
                    onRemoveAtMin: () => _removeItem(item),
                    onChanged: (quantity) {
                      if (quantity == 0) {
                        _removeItem(item);
                      } else {
                        _updateItemQuantity(item, quantity);
                      }
                    },
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String name) {
    final normalized = name.toLowerCase();
    if (normalized.contains('bebid') || normalized.contains('drink')) {
      return Icons.local_bar_rounded;
    }
    if (normalized.contains('espet') || normalized.contains('churras')) {
      return Icons.outdoor_grill_rounded;
    }
    if (normalized.contains('petisc') || normalized.contains('porÃ§')) {
      return Icons.tapas_rounded;
    }
    if (normalized.contains('sobrem') || normalized.contains('doce')) {
      return Icons.cake_rounded;
    }
    if (normalized.contains('lanche') || normalized.contains('hamb')) {
      return Icons.lunch_dining_rounded;
    }
    return Icons.restaurant_menu_rounded;
  }

  Future<void> _updateItemQuantity(ItensCardapioData item, int quantity) async {
    if (_updatingItemIds.contains(item.id)) return;
    setState(() => _updatingItemIds.add(item.id));
    try {
      await ref
          .read(cardapioRepositoryProvider)
          .updateItemInCardapio(
            item.id,
            quantidadeDisponivel: quantity.toDouble(),
          );
      ref.invalidate(cardapioItensProvider(widget.cardapio.id));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(userErrorMessage(error)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _updatingItemIds.remove(item.id));
    }
  }

  Future<void> _addItem() async {
    final allProdutos = ref.read(produtosListProvider).valueOrNull ?? [];
    final estoques = ref.read(estoquesProvider).valueOrNull ?? [];
    final categorias = ref.read(categoriasListProvider).valueOrNull ?? [];
    final existingItens =
        ref.read(cardapioItensProvider(widget.cardapio.id)).valueOrNull ?? [];

    final estoquePorProduto = {
      for (final e in estoques) e.produtoId: e.quantidadeAtual,
    };
    final existingItemMap = {for (final i in existingItens) i.produtoId: i};
    final categoriasMap = {for (final c in categorias) c.id: c};

    final produtosVisiveis =
        allProdutos.where((p) {
          if (existingItemMap.containsKey(p.id)) return true;
          if (!p.ativo) return false;
          return (estoquePorProduto[p.id] ?? 0) > 0;
        }).toList();

    final grouped = <String, List<Produto>>{};
    for (final p in produtosVisiveis) {
      final catNome = categoriasMap[p.categoriaId]?.nome ?? 'Sem categoria';
      grouped.putIfAbsent(catNome, () => []).add(p);
    }
    final sortedCategorias = grouped.keys.toList()..sort();

    for (final catNome in sortedCategorias) {
      grouped[catNome]!.sort(
        (a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()),
      );
    }

    final controladores = <int, TextEditingController>{};
    final selecionados = <int, double>{};
    for (final item in existingItens) {
      selecionados[item.produtoId] = item.quantidadeDisponivel;
      controladores[item.produtoId] = TextEditingController(
        text: item.quantidadeDisponivel.toStringAsFixed(0),
      );
    }

    if (!mounted) return;

    final result = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => StatefulBuilder(
            builder: (ctx, setDialogState) {
              return Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: AppSpacing.borderRadiusXl,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.8,
                    maxWidth: 520,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.lg,
                          AppSpacing.lg,
                          0,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.moduleCardapio.withValues(
                                  alpha: 0.15,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.smallWidget,
                                ),
                              ),
                              child: const Icon(
                                Icons.menu_book_rounded,
                                size: 20,
                                color: AppColors.moduleCardapio,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Itens do CardÃ¡pio',
                                    style: AppTypography.titleMedium.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Cada item comeÃ§a com o saldo em estoque. Ajuste quanto deseja oferecer sem ultrapassar esse limite.',
                                    style: AppTypography.caption.copyWith(
                                      color: context.themeTextTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Flexible(
                        child: ListView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          shrinkWrap: true,
                          children: [
                            if (produtosVisiveis.isEmpty)
                              Padding(
                                padding: const EdgeInsets.all(AppSpacing.xl),
                                child: Text(
                                  'Nenhum produto disponÃ­vel.',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: context.themeTextTertiary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ...sortedCategorias.expand((catNome) {
                              final prods = grouped[catNome]!;
                              return [
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: AppSpacing.sm,
                                    bottom: 4,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.category_rounded,
                                        size: 14,
                                        color: AppColors.moduleCardapio,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        catNome,
                                        style: AppTypography.labelMedium
                                            .copyWith(
                                              color: AppColors.moduleCardapio,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                ...prods.map((prod) {
                                  final isSelected = selecionados.containsKey(
                                    prod.id,
                                  );
                                  final estoque =
                                      (estoquePorProduto[prod.id] ?? 0).toInt();
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 4),
                                    constraints: const BoxConstraints(
                                      minHeight: 56,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          isSelected
                                              ? AppColors.moduleCardapio
                                                  .withValues(alpha: 0.08)
                                              : ctx.themeSurfaceSecondary,
                                      borderRadius: AppSpacing.borderRadiusSm,
                                      border: Border.all(
                                        color:
                                            isSelected
                                                ? AppColors.moduleCardapio
                                                    .withValues(alpha: 0.3)
                                                : ctx.themeBorderSubtle,
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.sm,
                                        vertical: AppSpacing.xs,
                                      ),
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: 40,
                                            child: Checkbox(
                                              value: isSelected,
                                              activeColor:
                                                  AppColors.moduleCardapio,
                                              onChanged: (v) {
                                                if (v == true &&
                                                    (!prod.ativo ||
                                                        estoque <= 0)) {
                                                  return;
                                                }
                                                setDialogState(() {
                                                  if (v == true) {
                                                    selecionados[prod.id] =
                                                        estoque.toDouble();
                                                    controladores[prod.id] =
                                                        TextEditingController(
                                                          text: '$estoque',
                                                        );
                                                  } else {
                                                    controladores[prod.id]
                                                        ?.dispose();
                                                    controladores.remove(
                                                      prod.id,
                                                    );
                                                    selecionados.remove(
                                                      prod.id,
                                                    );
                                                  }
                                                });
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  prod.nome,
                                                  style: AppTypography
                                                      .bodyMedium
                                                      .copyWith(
                                                        fontWeight:
                                                            isSelected
                                                                ? FontWeight
                                                                    .w600
                                                                : FontWeight
                                                                    .w400,
                                                      ),
                                                ),
                                                Text(
                                                  '${prod.ativo ? 'Estoque: $estoque un' : 'Produto inativo'} â€¢ R\$ ${prod.preco.toStringAsFixed(2)}',
                                                  style: AppTypography.caption
                                                      .copyWith(
                                                        color:
                                                            AppColors
                                                                .textTertiary,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (isSelected) ...[
                                            IconButton(
                                              tooltip: 'Diminuir',
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed:
                                                  selecionados[prod.id]! > 1
                                                      ? () {
                                                        final novo =
                                                            (selecionados[prod
                                                                        .id]! -
                                                                    1)
                                                                .toInt();
                                                        setDialogState(() {
                                                          selecionados[prod
                                                                  .id] =
                                                              novo.toDouble();
                                                          controladores[prod.id]
                                                              ?.text = '$novo';
                                                        });
                                                      }
                                                      : null,
                                              icon: const Icon(
                                                Icons
                                                    .remove_circle_outline_rounded,
                                              ),
                                            ),
                                            SizedBox(
                                              width: 52,
                                              child: TextField(
                                                controller:
                                                    controladores[prod.id],
                                                keyboardType:
                                                    TextInputType.number,
                                                textAlign: TextAlign.center,
                                                style: AppTypography.bodyMedium
                                                    .copyWith(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                decoration:
                                                    const InputDecoration(
                                                      isDense: true,
                                                      contentPadding:
                                                          EdgeInsets.symmetric(
                                                            vertical: 8,
                                                            horizontal: 4,
                                                          ),
                                                    ),
                                                onChanged: (value) {
                                                  final quantidade =
                                                      double.tryParse(
                                                        value.replaceAll(
                                                          ',',
                                                          '.',
                                                        ),
                                                      );
                                                  if (quantidade != null &&
                                                      quantidade >= 1 &&
                                                      quantidade <= estoque) {
                                                    selecionados[prod.id] =
                                                        quantidade;
                                                  }
                                                },
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Aumentar',
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed:
                                                  selecionados[prod.id]! <
                                                          estoque
                                                      ? () {
                                                        final novo =
                                                            (selecionados[prod
                                                                        .id]! +
                                                                    1)
                                                                .toInt();
                                                        setDialogState(() {
                                                          selecionados[prod
                                                                  .id] =
                                                              novo.toDouble();
                                                          controladores[prod.id]
                                                              ?.text = '$novo';
                                                        });
                                                      }
                                                      : null,
                                              icon: const Icon(
                                                Icons
                                                    .add_circle_outline_rounded,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ];
                            }),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.sm,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: const Text('Cancelar'),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            ElevatedButton.icon(
                              onPressed:
                                  produtosVisiveis.isEmpty &&
                                          existingItens.isEmpty
                                      ? null
                                      : () => Navigator.of(ctx).pop(true),
                              icon: const Icon(Icons.check_rounded, size: 18),
                              label: Text('Salvar (${selecionados.length})'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.moduleCardapio,
                                foregroundColor: AppColors.textOnPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
    );

    for (final c in controladores.values) {
      c.dispose();
    }

    if (result == true && mounted) {
      try {
        await ref
            .read(cardapioRepositoryProvider)
            .salvarItensCardapio(widget.cardapio.id, selecionados);

        ref.invalidate(cardapioItensProvider(widget.cardapio.id));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'CardÃ¡pio atualizado com ${selecionados.length} itens',
              ),
              backgroundColor: AppColors.moduleCardapio,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(userErrorMessage(e)),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _removeItem(ItensCardapioData item) async {
    final confirm = await PremiumDialog.show(
      context: context,
      title: 'Remover Item',
      message: 'Deseja remover este item do cardÃ¡pio?',
      confirmLabel: 'Remover',
      icon: Icons.remove_circle_outline_rounded,
      confirmColor: AppColors.error,
    );
    if (confirm == true && mounted) {
      try {
        await ref
            .read(cardapioRepositoryProvider)
            .removeItemFromCardapio(item.id);
        ref.invalidate(cardapioItensProvider(widget.cardapio.id));
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(userErrorMessage(e)),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }
}

