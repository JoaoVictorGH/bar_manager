import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/design/responsive_layout.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/shared/widgets/app_logo.dart';
import 'package:bar_manager/core/constants/app_info.dart';
import 'package:bar_manager/core/config/establishment_config.dart';

class SobrePage extends ConsumerWidget {
  const SobrePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final establishmentConfig = ref.watch(establishmentConfigProvider);

    return AppShell(
      title: 'Sobre',
      body: ListView(
        padding: EdgeInsets.all(context.responsivePadding),
        children: [
          const SizedBox(height: AppSpacing.lg),
          const Center(child: AppLogo(height: 88)),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: Text(
              establishmentConfig.name,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: context.themeTextPrimary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Center(
            child: Text(
              'VersÃ£o ${AppInfo.versionLabel}',
              style: TextStyle(fontSize: 13, color: context.themeTextSecondary),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildInfoCard(
            context,
            icon: Icons.offline_bolt_outlined,
            title: 'Funciona sem internet',
            description:
                'Pedidos, estoque, caixa e relatÃ³rios ficam disponÃ­veis no prÃ³prio aparelho.',
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildInfoCard(
            context,
            icon: Icons.backup_outlined,
            title: 'Proteja seus dados',
            description:
                'Os dados sÃ£o locais. Exporte um backup regularmente em Mais â€º Backup.',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
  }) {
    return PremiumCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: AppSpacing.borderRadiusSm,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 22, color: AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.themeTextPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: context.themeTextSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

