import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/design/responsive_layout.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/shared/widgets/app_dialog.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:bar_manager/features/despesas/presentation/controllers/despesa_controller.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'package:bar_manager/features/caixa/presentation/controllers/caixa_controller.dart';
import 'package:intl/intl.dart';

enum _DateFilter { hoje, semana, mes, personalizado }

class DespesasPage extends ConsumerStatefulWidget {
  const DespesasPage({super.key});

  @override
  ConsumerState<DespesasPage> createState() => _DespesasPageState();
}

class _DespesasPageState extends ConsumerState<DespesasPage> {
  _DateFilter _dateFilter = _DateFilter.hoje;
  DateTimeRange? _customRange;
  String _searchQuery = '';

  static const _moduleColor = AppColors.moduleDespesas;

  String get _diaBase {
    final caixa = ref.read(caixaAbertoProvider).valueOrNull;
    return caixa?.dataAbertura.substring(0, 10) ??
        AppDateUtils.formatStorage(DateTime.now());
  }

  String get _dateInicio {
    final now = DateTime.now();
    switch (_dateFilter) {
      case _DateFilter.hoje:
        return _diaBase;
      case _DateFilter.semana:
        final monday = now.subtract(Duration(days: now.weekday - 1));
        return AppDateUtils.formatStorage(monday);
      case _DateFilter.mes:
        return AppDateUtils.formatStorage(DateTime(now.year, now.month, 1));
      case _DateFilter.personalizado:
        return AppDateUtils.formatStorage(_customRange!.start);
    }
  }

  String get _dateFim {
    final now = DateTime.now();
    switch (_dateFilter) {
      case _DateFilter.hoje:
        return _diaBase;
      case _DateFilter.semana:
        final sunday = now.add(Duration(days: 7 - now.weekday));
        return AppDateUtils.formatStorage(sunday);
      case _DateFilter.mes:
        final lastDay = DateTime(now.year, now.month + 1, 0);
        return AppDateUtils.formatStorage(lastDay);
      case _DateFilter.personalizado:
        return AppDateUtils.formatStorage(_customRange!.end);
    }
  }

  ({String inicio, String fim}) get _periodParams => (
    inicio: _dateInicio,
    fim: _dateFim,
  );

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
    );

    final despesasAsync = ref.watch(despesasByPeriodProvider(_periodParams));
    final padding = context.responsivePadding;

    return AppShell(
      title: 'Despesas',
      floatingActionButton: PremiumFAB(
        color: _moduleColor,
        icon: Icons.attach_money_rounded,
        semanticLabel: 'Nova despesa',
        onPressed: () => _openForm(context),
      ),
      body: Column(
        children: [
          _buildHeader(context),
          const SizedBox(height: AppSpacing.xxl),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: despesasAsync.when(
              loading: () => _buildSummaryPlaceholder(),
              error:
                  (_, __) => _buildSummaryPlaceholder(),
              data: (despesas) {
                final total = despesas.fold<double>(
                  0,
                  (sum, d) => sum + d.valor,
                );
                final fixas = despesas.where(
                  (d) => d.tipo == DespesaTipo.fixa.value,
                );
                final variaveis = despesas.where(
                  (d) => d.tipo == DespesaTipo.variavel.value,
                );
                final fixasTotal = fixas.fold<double>(
                  0,
                  (sum, d) => sum + d.valor,
                );
                final variaveisTotal = variaveis.fold<double>(
                  0,
                  (sum, d) => sum + d.valor,
                );
                final fixasCount = fixas.length;
                final variaveisCount = variaveis.length;
                return Row(
                  children: [
                    Expanded(
                      child: _buildSummaryMetric(
                        'Total',
                        currencyFormat.format(total),
                        Icons.attach_money_rounded,
                        _moduleColor,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _buildSummaryMetric(
                        'Fixas',
                        '$fixasCount / ${currencyFormat.format(fixasTotal)}',
                        Icons.lock_rounded,
                        AppColors.warning,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _buildSummaryMetric(
                        'VariÃ¡veis',
                        '$variaveisCount / ${currencyFormat.format(variaveisTotal)}',
                        Icons.autorenew_rounded,
                        AppColors.info,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: PremiumSearchField(
              hintText: 'Buscar despesa por descriÃ§Ã£o...',
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _buildDateFilters(),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: despesasAsync.when(
              loading:
                  () => const LoadingView(message: 'Carregando despesas...'),
              error:
                  (e, _) => EmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Erro ao carregar',
                    message: 'NÃ£o foi possÃ­vel carregar as despesas.',
                    actionLabel: 'Tentar novamente',
                    actionIcon: Icons.refresh_rounded,
                    onAction: () => ref.invalidate(
                      despesasByPeriodProvider(_periodParams),
                    ),
                  ),
              data: (despesas) => _buildDespesasList(despesas, currencyFormat),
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
            color: _moduleColor.withValues(alpha: 0.12),
            borderRadius: AppRadius.cardBorder,
          ),
          child: const Icon(
            Icons.attach_money_rounded,
            color: AppColors.moduleDespesas,
            size: 22,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Despesas', style: AppTypography.pageTitle),
              Text(
                'Controle de gastos fixos e variÃ¡veis',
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

  Widget _buildSummaryMetric(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadius.smallWidget),
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const Spacer(),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.statSmall.copyWith(color: color),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          title,
          style: AppTypography.auxiliary,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildSummaryPlaceholder() {
    return Row(
      children: [
        Expanded(child: _buildSummaryMetric('Total', '...', Icons.attach_money_rounded, _moduleColor)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: _buildSummaryMetric('Fixas', '...', Icons.lock_rounded, AppColors.warning)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: _buildSummaryMetric('VariÃ¡veis', '...', Icons.autorenew_rounded, AppColors.info)),
      ],
    );
  }

  Widget _buildDateFilters() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.responsivePadding),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            PremiumChip(
              label: 'Dia atual',
              icon: Icons.today_rounded,
              isSelected: _dateFilter == _DateFilter.hoje,
              selectedColor: _moduleColor,
              onTap: () => setState(() => _dateFilter = _DateFilter.hoje),
            ),
            const SizedBox(width: AppSpacing.sm),
            PremiumChip(
              label: 'Semana',
              icon: Icons.view_week_rounded,
              isSelected: _dateFilter == _DateFilter.semana,
              selectedColor: _moduleColor,
              onTap: () => setState(() => _dateFilter = _DateFilter.semana),
            ),
            const SizedBox(width: AppSpacing.sm),
            PremiumChip(
              label: 'MÃªs',
              icon: Icons.calendar_month_rounded,
              isSelected: _dateFilter == _DateFilter.mes,
              selectedColor: _moduleColor,
              onTap: () => setState(() => _dateFilter = _DateFilter.mes),
            ),
            const SizedBox(width: AppSpacing.sm),
            PremiumChip(
              label:
                  _dateFilter == _DateFilter.personalizado &&
                          _customRange != null
                      ? '${AppDateUtils.formatMonthDay(_customRange!.start)} - ${AppDateUtils.formatMonthDay(_customRange!.end)}'
                      : 'Personalizado',
              icon: Icons.date_range_rounded,
              isSelected: _dateFilter == _DateFilter.personalizado,
              selectedColor: _moduleColor,
              onTap: _pickCustomRange,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _customRange,
      locale: const Locale('pt', 'BR'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: _moduleColor),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        _customRange = picked;
        _dateFilter = _DateFilter.personalizado;
      });
    }
  }

  Widget _buildDespesasList(
    List<Despesa> despesas,
    NumberFormat currencyFormat,
  ) {
    final filtered =
        despesas.where((d) {
          if (_searchQuery.isNotEmpty &&
              !d.descricao.toLowerCase().contains(_searchQuery) &&
              !(d.observacoes ?? '').toLowerCase().contains(_searchQuery)) {
            return false;
          }
          return true;
        }).toList();

    filtered.sort((a, b) => b.data.compareTo(a.data));

    if (filtered.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'Nenhuma despesa encontrada',
        message:
            _dateFilter == _DateFilter.hoje
                ? 'Nenhuma despesa registrada neste dia operacional.'
                : 'Nenhuma despesa no perÃ­odo selecionado.',
        actionLabel: 'Nova Despesa',
        actionIcon: Icons.add_rounded,
        onAction: () => _openForm(context),
      );
    }

    final padding = context.responsivePadding;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(despesasByPeriodProvider(_periodParams));
      },
      color: _moduleColor,
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(
          padding,
          0,
          padding,
          AppSpacing.huge + 52,
        ),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final despesa = filtered[index];
          return _buildDespesaCard(despesa, currencyFormat);
        },
      ),
    );
  }

  Widget _buildDespesaCard(Despesa despesa, NumberFormat currencyFormat) {
    final tipo = DespesaTipo.fromString(despesa.tipo);
    final isFixa = tipo == DespesaTipo.fixa;
    final tipoColor = isFixa ? AppColors.warning : AppColors.info;
    final dataFormatada =
        despesa.data.length >= 16
            ? AppDateUtils.fromStorageToDateTimeBR(despesa.data)
            : despesa.data;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Dismissible(
        key: Key('despesa-${despesa.id}'),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: AppSpacing.xl),
          decoration: BoxDecoration(
            gradient: AppGradients.error,
            borderRadius: AppRadius.cardBorder,
          ),
          child: const Icon(
            Icons.delete_outline_rounded,
            color: AppColors.textOnPrimary,
            size: 24,
          ),
        ),
        confirmDismiss: (_) => _confirmDelete(despesa),
        child: PremiumCard(
          margin: EdgeInsets.zero,
          padding: AppSpacing.cardPadding,
          borderRadius: AppRadius.card,
          onTap: () => _openForm(context, despesa: despesa),
          glowOnHover: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: tipoColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.smallWidget),
                ),
                alignment: Alignment.center,
                child: Icon(
                  isFixa ? Icons.lock_rounded : Icons.autorenew_rounded,
                  size: 18,
                  color: tipoColor,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      despesa.descricao,
                      style: context.typography.titleMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    ],
                  ),
                ),
              ],
            ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      dataFormatada,
                      style: context.typography.caption,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      currencyFormat.format(despesa.valor),
                      style: AppTypography.currencySmall.copyWith(
                        color: tipoColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (despesa.observacoes != null &&
                  despesa.observacoes!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  despesa.observacoes!,
                  style: context.typography.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildActionButton(
                    icon: Icons.edit_rounded,
                    color: AppColors.info,
                    onTap: () => _openForm(context, despesa: despesa),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _buildActionButton(
                    icon: Icons.delete_outline_rounded,
                    color: AppColors.error,
                    onTap: () => _confirmDelete(despesa),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openForm(BuildContext context, {Despesa? despesa}) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DespesaFormPage(
          despesa: despesa,
          moduleColor: _moduleColor,
        ),
      ),
    );
    if (result == true && mounted) {
      ref.invalidate(despesasByPeriodProvider(_periodParams));
    }
  }

  Future<bool?> _confirmDelete(Despesa despesa) async {
    final confirm = await PremiumDialog.show(
      context: context,
      title: 'Excluir Despesa',
      message:
          'Deseja excluir "${despesa.descricao}"? Esta aÃ§Ã£o nÃ£o pode ser desfeita.',
      confirmLabel: 'Excluir',
      icon: Icons.delete_outline_rounded,
      confirmColor: AppColors.error,
      isDanger: true,
    );
    if (confirm == true && mounted) {
      try {
        await ref.read(despesaRepositoryProvider).deleteDespesa(despesa.id);
        ref.invalidate(despesasByPeriodProvider(_periodParams));
        if (mounted) {
          AnimatedSnackBar.show(
            context: context,
            message: 'Despesa excluÃ­da',
            icon: Icons.check_circle_rounded,
            color: AppColors.success,
          );
        }
        return true;
      } catch (e) {
        if (mounted) {
          ErrorDialog.show(context, message: '$e');
        }
        return false;
      }
    }
    return false;
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.smallWidget),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.smallWidget),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}

// ===== DESPESA FORM PAGE =====

class DespesaFormPage extends ConsumerStatefulWidget {
  final Despesa? despesa;
  final Color moduleColor;

  const DespesaFormPage({
    super.key,
    this.despesa,
    required this.moduleColor,
  });

  @override
  ConsumerState<DespesaFormPage> createState() => _DespesaFormPageState();
}

class _DespesaFormPageState extends ConsumerState<DespesaFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _descricaoController;
  late final TextEditingController _valorController;
  late final TextEditingController _observacoesController;
  late DespesaTipo _tipo;
  late DateTime _dataSelecionada;
  bool _isSaving = false;

  bool get _isEditing => widget.despesa != null;
  Color get _moduleColor => widget.moduleColor;

  @override
  void initState() {
    super.initState();
    _descricaoController = TextEditingController(
      text: widget.despesa?.descricao ?? '',
    );
    _valorController = TextEditingController(
      text:
          widget.despesa != null
              ? widget.despesa!.valor.toStringAsFixed(2).replaceAll('.', ',')
              : '',
    );
    _observacoesController = TextEditingController(
      text: widget.despesa?.observacoes ?? '',
    );
    _tipo =
        widget.despesa != null
            ? DespesaTipo.fromString(widget.despesa!.tipo)
            : DespesaTipo.variavel;
    if (widget.despesa != null && widget.despesa!.data.length >= 16) {
      _dataSelecionada =
          AppDateUtils.tryParseStorageDateTime(widget.despesa!.data) ??
          DateTime.now();
    } else {
      _dataSelecionada = DateTime.now();
    }
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    _valorController.dispose();
    _observacoesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: _isEditing ? 'Editar Despesa' : 'Nova Despesa',
      automaticallyImplyLeading: true,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PremiumTextField(
                label: 'DescriÃ§Ã£o',
                hint: 'Ex: Aluguel, Energia, GÃ¡s...',
                controller: _descricaoController,
                prefixIcon: Icons.description_rounded,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Campo obrigatÃ³rio';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Tipo', style: AppTypography.auxiliary),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: PremiumChip(
                      label: 'Fixa',
                      icon: Icons.lock_rounded,
                      isSelected: _tipo == DespesaTipo.fixa,
                      selectedColor: AppColors.warning,
                      onTap: () => setState(() => _tipo = DespesaTipo.fixa),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: PremiumChip(
                      label: 'VariÃ¡vel',
                      icon: Icons.autorenew_rounded,
                      isSelected: _tipo == DespesaTipo.variavel,
                      selectedColor: AppColors.info,
                      onTap: () => setState(() => _tipo = DespesaTipo.variavel),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              PremiumTextField(
                label: 'Valor',
                hint: '0,00',
                controller: _valorController,
                prefixIcon: Icons.attach_money_rounded,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Campo obrigatÃ³rio';
                  }
                  final parsed = double.tryParse(v.replaceAll(',', '.'));
                  if (parsed == null || parsed <= 0) {
                    return 'Valor invÃ¡lido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Data', style: AppTypography.auxiliary),
              const SizedBox(height: AppSpacing.sm),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: context.themeSurfaceSecondary,
                    borderRadius: AppRadius.inputBorder,
                    border: Border.all(
                      color: context.themeBorderSubtle,
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: AppSpacing.iconMd,
                        color: context.themeTextTertiary,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        AppDateUtils.formatDateTimeBR(_dataSelecionada),
                        style: context.typography.bodyMedium.copyWith(
                          color: context.themeTextPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PremiumTextField(
                label: 'ObservaÃ§Ãµes (opcional)',
                hint: 'Detalhes adicionais...',
                controller: _observacoesController,
                prefixIcon: Icons.notes_rounded,
                maxLines: 3,
              ),
              const SizedBox(height: AppSpacing.xxxl),
              SizedBox(
                width: double.infinity,
                child: PremiumButton(
                  label:
                      _isEditing ? 'Salvar AlteraÃ§Ãµes' : 'Cadastrar Despesa',
                  icon: Icons.save_rounded,
                  isLoading: _isSaving,
                  customColor: _moduleColor,
                  onPressed: _save,
                ),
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
      initialDate: _dataSelecionada,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      locale: const Locale('pt', 'BR'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: _moduleColor),
          ),
          child: child!,
        );
      },
    );
    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_dataSelecionada),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: Theme.of(
                context,
              ).colorScheme.copyWith(primary: _moduleColor),
            ),
            child: child!,
          );
        },
      );
      if (mounted) {
        setState(() {
          if (time != null) {
            _dataSelecionada = DateTime(
              date.year,
              date.month,
              date.day,
              time.hour,
              time.minute,
            );
          } else {
            _dataSelecionada = DateTime(
              date.year,
              date.month,
              date.day,
              _dataSelecionada.hour,
              _dataSelecionada.minute,
            );
          }
        });
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final repo = ref.read(despesaRepositoryProvider);
      final dataStr = AppDateUtils.formatStorageDateTime(_dataSelecionada);
      final valor = double.parse(_valorController.text.replaceAll(',', '.'));
      final obs =
          _observacoesController.text.trim().isEmpty
              ? null
              : _observacoesController.text.trim();

      if (_isEditing) {
        await repo.updateDespesa(
          widget.despesa!.id,
          data: dataStr,
          tipo: _tipo.value,
          descricao: _descricaoController.text.trim(),
          valor: valor,
          observacoes: obs,
        );
      } else {
        await repo.createDespesa(
          data: dataStr,
          tipo: _tipo.value,
          descricao: _descricaoController.text.trim(),
          valor: valor,
          observacoes: obs,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
      AnimatedSnackBar.show(
        context: context,
        message:
            _isEditing
                ? 'Despesa atualizada com sucesso!'
                : 'Despesa cadastrada com sucesso!',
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

