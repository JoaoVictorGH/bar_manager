import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/design/responsive_layout.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/features/configuracoes/presentation/controllers/configuracao_controller.dart';
import 'package:bar_manager/core/config/app_config.dart';
import 'package:bar_manager/core/config/establishment_config.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:bar_manager/core/constants/app_info.dart';

class ConfiguracoesPage extends ConsumerStatefulWidget {
  const ConfiguracoesPage({super.key});

  @override
  ConsumerState<ConfiguracoesPage> createState() => _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends ConsumerState<ConfiguracoesPage> {
  bool _lembreteBackupSemanal = true;
  String _temaSelecao = 'sistema';
  bool _visualConfortavel = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(configuracaoControllerProvider.notifier).carregarConfiguracoes();
    });
  }

  String? _getConfig(String chave) {
    final state = ref.read(configuracaoControllerProvider);
    try {
      return state.configuracoes.firstWhere((c) => c.chave == chave).valor;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(configuracaoControllerProvider);

    final nome = _getConfig('nome_estabelecimento') ?? 'Meu Estabelecimento';
    final pixTelefone = _getConfig('pix_telefone') ?? '';
    final pixCidade = _getConfig('pix_cidade') ?? 'SAO PAULO';
    final temaAtual = _getConfig('tema') ?? 'sistema';
    if (_temaSelecao != temaAtual) {
      _temaSelecao = temaAtual;
    }
    _lembreteBackupSemanal =
        (_getConfig('lembrete_backup_semanal') ?? 'true') == 'true';
    _visualConfortavel =
        (_getConfig('visual_confortavel') ?? 'false') == 'true';

    return AppShell(
      title: 'ConfiguraÃ§Ãµes',
      body:
          state.isLoading
              ? const LoadingView()
              : state.error != null
              ? EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Erro ao carregar',
                message: state.error ?? 'Erro inesperado',
              )
              : RefreshIndicator(
                onRefresh:
                    () =>
                        ref
                            .read(configuracaoControllerProvider.notifier)
                            .carregarConfiguracoes(),
                child: ListView(
                  padding: EdgeInsets.all(context.responsivePadding),
                  children: [
                    _buildProfileSection(nome),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildPreferencesSection(),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildPixSection(pixTelefone, pixCidade),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildThemeSection(),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildSobreSection(),
                    const SizedBox(height: AppSpacing.huge),
                  ],
                ),
              ),
    );
  }

  Widget _buildProfileSection(String nome) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'Perfil',
          icon: Icons.person_rounded,
          color: AppColors.moduleConfiguracoes,
        ),
        const SizedBox(height: AppSpacing.md),
        PremiumCard(
          onTap: () => _editarNome(nome),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.moduleConfiguracoes.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(AppRadius.smallWidget),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  size: 28,
                  color: AppColors.moduleConfiguracoes,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nome, style: AppTypography.titleLarge),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Dados armazenados somente neste aparelho',
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'v${AppInfo.versionLabel}',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.edit_rounded,
                size: 18,
                color: context.themeTextTertiary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreferencesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'ProteÃ§Ã£o dos dados',
          icon: Icons.security_rounded,
          color: AppColors.moduleConfiguracoes,
        ),
        const SizedBox(height: AppSpacing.md),
        PremiumCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _buildSwitchTile(
                icon: Icons.visibility_rounded,
                title: 'Visual confortÃ¡vel',
                subtitle: 'Aumenta textos e o espaÃ§o dos controles',
                value: _visualConfortavel,
                onChanged: (value) async {
                  setState(() => _visualConfortavel = value);
                  await ref
                      .read(configuracaoControllerProvider.notifier)
                      .salvarConfiguracao(
                        'visual_confortavel',
                        value.toString(),
                      );
                  ref
                      .read(appConfigProvider.notifier)
                      .setComfortableView(value);
                },
              ),
              const Divider(height: 1),
              _buildSwitchTile(
                icon: Icons.backup_rounded,
                title: 'Lembrete semanal de backup',
                subtitle: 'Avisar quando o backup tiver sete dias ou mais',
                value: _lembreteBackupSemanal,
                onChanged: (value) async {
                  setState(() => _lembreteBackupSemanal = value);
                  await ref
                      .read(configuracaoControllerProvider.notifier)
                      .salvarConfiguracao(
                        'lembrete_backup_semanal',
                        value.toString(),
                      );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPixSection(String telefone, String cidade) {
    final configurado = telefone.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'Pix para cobranÃ§a',
          icon: Icons.pix_rounded,
          color: AppColors.success,
        ),
        const SizedBox(height: AppSpacing.md),
        PremiumCard(
          onTap: () => _editarPix(telefone, cidade),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(AppRadius.smallWidget),
                ),
                child: const Icon(
                  Icons.qr_code_2_rounded,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      configurado ? telefone : 'Telefone nÃ£o configurado',
                      style: AppTypography.titleMedium,
                    ),
                    Text(
                      configurado
                          ? 'QR Code com valor serÃ¡ exibido ao selecionar Pix.'
                          : 'Toque para informar o telefone com DDD.',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _editarNome(String nomeAtual) async {
    final controller = TextEditingController(text: nomeAtual);
    final salvo = await PremiumBottomSheet.show<bool>(
      context: context,
      title: 'Nome do estabelecimento',
      icon: Icons.storefront_rounded,
      color: AppColors.moduleConfiguracoes,
      height: .45,
      child: Builder(
        builder:
            (sheetContext) => Column(
              children: [
                PremiumTextField(
                  label: 'Nome exibido no aplicativo',
                  controller: controller,
                  prefixIcon: Icons.store_rounded,
                ),
                const SizedBox(height: AppSpacing.lg),
                PremiumButton(
                  label: 'Salvar nome',
                  icon: Icons.check_rounded,
                  onPressed: () async {
                    final nome = controller.text.trim();
                    if (nome.isEmpty) return;
                    await ref
                        .read(configuracaoRepositoryProvider)
                        .setConfiguracao('nome_estabelecimento', nome);
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop(true);
                    }
                  },
                ),
              ],
            ),
      ),
    );
    controller.dispose();
    if (salvo == true) {
      await ref
          .read(configuracaoControllerProvider.notifier)
          .carregarConfiguracoes();
    }
  }

  Future<void> _editarPix(String telefoneAtual, String cidadeAtual) async {
    final apenasDigitos = telefoneAtual.replaceAll(RegExp(r'\D'), '');
    final sufixoInicial =
        apenasDigitos.length >= 8
            ? apenasDigitos.substring(apenasDigitos.length - 8)
            : '';
    final textoInicial =
        sufixoInicial.length > 4
            ? '${sufixoInicial.substring(0, 4)}-${sufixoInicial.substring(4)}'
            : sufixoInicial;
    final telefoneController = TextEditingController(text: textoInicial);
    final cidadeController = TextEditingController(text: cidadeAtual);
    String? erro;
    final salvo = await PremiumBottomSheet.show<bool>(
      context: context,
      title: 'Configurar Pix por telefone',
      icon: Icons.pix_rounded,
      color: AppColors.success,
      height: .65,
      child: StatefulBuilder(
        builder:
            (sheetContext, setSheetState) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'O aplicativo apenas gera a cobranÃ§a. O recebimento continua acontecendo no banco do titular da chave.',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: telefoneController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [_PixTelefoneMaskFormatter()],
                  decoration: InputDecoration(
                    labelText: 'Telefone Pix',
                    hintText: 'XXXX-XXXX',
                    prefixText: '+55 (34) 9 ',
                    prefixStyle: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                    prefixIcon: const Icon(Icons.phone_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                PremiumTextField(
                  label: 'Cidade do recebedor',
                  hint: 'Ex.: SAO PAULO',
                  controller: cidadeController,
                  prefixIcon: Icons.location_city_rounded,
                ),
                if (erro != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    erro!,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                PremiumButton(
                  label: 'Salvar Pix',
                  icon: Icons.check_rounded,
                  customColor: AppColors.success,
                  onPressed: () async {
                    final digitos = telefoneController.text.replaceAll(
                      RegExp(r'\D'),
                      '',
                    );
                    final cidade = _normalizarCidade(cidadeController.text);
                    if (digitos.length != 8) {
                      setSheetState(
                        () =>
                            erro =
                                'Informe exatamente os 8 dÃ­gitos apÃ³s +55 (34) 9.',
                      );
                      return;
                    }
                    final telefone = '349$digitos';
                    if (cidade.isEmpty) {
                      setSheetState(
                        () => erro = 'Informe a cidade do recebedor.',
                      );
                      return;
                    }
                    final repository = ref.read(configuracaoRepositoryProvider);
                    await repository.setConfiguracao('pix_telefone', telefone);
                    await repository.setConfiguracao('pix_cidade', cidade);
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop(true);
                    }
                  },
                ),
              ],
            ),
      ),
    );
    telefoneController.dispose();
    cidadeController.dispose();
    if (salvo == true) {
      await ref
          .read(configuracaoControllerProvider.notifier)
          .carregarConfiguracoes();
    }
  }

  String _normalizarCidade(String valor) {
    const origem = 'ÃÃ€Ã‚ÃƒÃ„Ã‰ÃˆÃŠÃ‹ÃÃŒÃŽÃÃ“Ã’Ã”Ã•Ã–ÃšÃ™Ã›ÃœÃ‡';
    const destino = 'AAAAAEEEEIIIIOOOOOUUUUC';
    var resultado = valor.trim().toUpperCase();
    for (var i = 0; i < origem.length; i++) {
      resultado = resultado.replaceAll(origem[i], destino[i]);
    }
    final limpo = resultado.replaceAll(RegExp(r'[^A-Z0-9 ]'), '');
    return limpo.length <= 15 ? limpo : limpo.substring(0, 15);
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.moduleConfiguracoes.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.smallWidget),
              ),
              child: Icon(icon, size: 20, color: AppColors.moduleConfiguracoes),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(subtitle, style: AppTypography.caption),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            _buildSwitch(value, onChanged),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitch(bool value, ValueChanged<bool> onChanged) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: AppAnimation.medium,
        curve: AppAnimation.easeOutQuart,
        width: 48,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: AppRadius.chipBorder,
          gradient:
              value
                  ? LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      AppColors.moduleConfiguracoes,
                      AppColors.moduleConfiguracoes.withValues(alpha: 0.7),
                    ],
                  )
                  : null,
          color: value ? null : context.themeSurfaceTertiary,
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: AppAnimation.medium,
              curve: AppAnimation.easeOutQuart,
              left: value ? 22 : 2,
              top: 2,
              bottom: 2,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.textOnPrimary,
                  boxShadow: value ? AppShadows.soft : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeSection() {
    final opcoes = [
      ('escuro', Icons.dark_mode_rounded, 'Escuro'),
      ('claro', Icons.light_mode_rounded, 'Claro'),
      ('sistema', Icons.settings_suggest_rounded, 'Sistema'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'Tema',
          icon: Icons.palette_rounded,
          color: AppColors.moduleConfiguracoes,
        ),
        const SizedBox(height: AppSpacing.md),
        PremiumCard(
          child: Row(
            children:
                opcoes.map((opcao) {
                  final chave = opcao.$1;
                  final icone = opcao.$2;
                  final label = opcao.$3;
                  final isSelected = _temaSelecao == chave;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: chave == opcoes.first.$1 ? 0 : AppSpacing.sm,
                        right: chave == opcoes.last.$1 ? 0 : AppSpacing.sm,
                      ),
                      child: PremiumChip(
                        label: label,
                        icon: icone,
                        isSelected: isSelected,
                        selectedColor: AppColors.moduleConfiguracoes,
                        onTap: () => _onTemaChanged(chave),
                      ),
                    ),
                  );
                }).toList(),
          ),
        ),
      ],
    );
  }

  Future<void> _onTemaChanged(String valor) async {
    final temaConfig = _getConfig('tema');
    if (temaConfig == null) return;
    setState(() => _temaSelecao = valor);
    await ref
        .read(configuracaoRepositoryProvider)
        .setConfiguracao('tema', valor);
    ref.read(configuracaoControllerProvider.notifier).carregarConfiguracoes();
    final themeMode = switch (valor) {
      'claro' => ThemeMode.light,
      'escuro' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    ref.read(appConfigProvider.notifier).setThemeMode(themeMode);
    if (mounted) {
      AnimatedSnackBar.show(
        context: context,
        message:
            'Tema alterado para ${valor == 'claro'
                ? 'Claro'
                : valor == 'escuro'
                ? 'Escuro'
                : 'Sistema'}',
        icon: Icons.check_rounded,
        color: AppColors.success,
      );
    }
  }

  Widget _buildSobreSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
children: [
        SectionTitle(
          title: 'Sobre',
          icon: Icons.info_outline_rounded,
          color: AppColors.moduleConfiguracoes,
        ),
        const SizedBox(height: AppSpacing.md),
        PremiumCard(
          child: Column(
            children: [
              Consumer(
                builder: (context, ref, _) {
                  final establishmentConfig = ref.watch(establishmentConfigProvider);
                  return _buildInfoRow('Aplicativo', establishmentConfig.name);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              _buildInfoRow('VersÃ£o', AppInfo.versionLabel),
              const SizedBox(height: AppSpacing.md),
              _buildInfoRow('Desenvolvido por', 'Cezinha Tech'),
              const SizedBox(height: AppSpacing.md),
              _buildInfoRow('LicenÃ§a', 'Comercial'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            color: context.themeTextSecondary,
          ),
        ),
        Text(
          value,
          style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

class _PixTelefoneMaskFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final clamped = digits.length > 8 ? digits.substring(0, 8) : digits;
    final formatted =
        clamped.length > 4
            ? '${clamped.substring(0, 4)}-${clamped.substring(4)}'
            : clamped;
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

