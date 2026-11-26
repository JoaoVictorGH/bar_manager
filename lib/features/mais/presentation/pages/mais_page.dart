import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';

class MaisPage extends StatelessWidget {
  const MaisPage({super.key});

  static const _groups = <_MoreGroup>[
    _MoreGroup('Cadastros', [
      _MoreItem(
        '/produtos',
        'Produtos',
        'PreÃ§os, custos e ficha tÃ©cnica',
        Icons.storefront_outlined,
        AppColors.moduleProdutos,
      ),
      _MoreItem(
        '/categorias',
        'Categorias',
        'OrganizaÃ§Ã£o e preÃ§o inicial',
        Icons.category_outlined,
        Color(0xFF6D5EBA),
      ),
      _MoreItem(
        '/insumos',
        'Insumos e custos',
        'Compras, vÃ­nculos e markup',
        Icons.calculate_outlined,
        AppColors.moduleInsumos,
      ),
    ]),
    _MoreGroup('OperaÃ§Ã£o e gestÃ£o', [
      _MoreItem(
        '/estoque',
        'Estoque',
        'Saldos, alertas e movimentaÃ§Ãµes',
        Icons.inventory_2_outlined,
        AppColors.moduleEstoque,
      ),
      _MoreItem(
        '/despesas',
        'Despesas',
        'Fixas, variÃ¡veis e resultados',
        Icons.payments_outlined,
        AppColors.moduleDespesas,
      ),
      _MoreItem(
        '/relatorios',
        'RelatÃ³rios',
        'DecisÃµes, previsÃ£o e exportaÃ§Ãµes',
        Icons.query_stats_rounded,
        AppColors.moduleRelatorios,
      ),
      _MoreItem(
        '/historico',
        'HistÃ³rico',
        'Resultados semanais e mensais',
        Icons.history_rounded,
        AppColors.moduleCaixa,
      ),
    ]),
    _MoreGroup('Aplicativo', [
      _MoreItem(
        '/backup',
        'Backup',
        'Exportar, compartilhar e restaurar',
        Icons.cloud_upload_outlined,
        Color(0xFF2879A7),
      ),
      _MoreItem(
        '/configuracoes',
        'ConfiguraÃ§Ãµes',
        'VisualizaÃ§Ã£o, Pix e preferÃªncias',
        Icons.tune_rounded,
        AppColors.moduleConfiguracoes,
      ),
      _MoreItem(
        '/sobre',
        'Sobre',
        'Identidade e versÃ£o do aplicativo',
        Icons.info_outline_rounded,
        AppColors.primary,
      ),
    ]),
  ];

  @override
  Widget build(BuildContext context) => AppShell(
    title: 'Mais',
    body: CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 18),
            child: Text(
              'Cadastros, gestÃ£o e preferÃªncias',
              style: context.typography.bodyMedium.copyWith(
                color: context.themeTextSecondary,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          sliver: SliverList.builder(
            itemCount: _groups.length,
            itemBuilder: (context, index) => _GroupView(group: _groups[index]),
          ),
        ),
      ],
    ),
  );
}

class _GroupView extends StatelessWidget {
  const _GroupView({required this.group});
  final _MoreGroup group;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(
            group.title,
            style: context.typography.labelLarge.copyWith(
              color: context.themeTextSecondary,
            ),
          ),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < group.items.length; i++) ...[
                _MoreTile(item: group.items[i]),
                if (i < group.items.length - 1)
                  const Divider(height: 1, indent: 68),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({required this.item});
  final _MoreItem item;
  @override
  Widget build(BuildContext context) => ListTile(
    minTileHeight: 64,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
    onTap: () => context.push(item.route),
    leading: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: item.color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(item.icon, color: item.color),
    ),
    title: Text(
      item.title,
      style: context.typography.titleSmall.copyWith(
        fontWeight: FontWeight.w700,
      ),
    ),
    subtitle: Text(
      item.subtitle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.typography.bodySmall,
    ),
    trailing: Icon(
      Icons.chevron_right_rounded,
      color: context.themeTextTertiary,
    ),
  );
}

class _MoreGroup {
  const _MoreGroup(this.title, this.items);
  final String title;
  final List<_MoreItem> items;
}

class _MoreItem {
  const _MoreItem(this.route, this.title, this.subtitle, this.icon, this.color);
  final String route, title, subtitle;
  final IconData icon;
  final Color color;
}

