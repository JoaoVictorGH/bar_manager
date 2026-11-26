import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

enum StatusType {
  emAndamento,
  finalizado,
  cancelado,
  esgotado,
  ativo,
  inativo,
  aberto,
  fechado,
  ec,
  m,
  preparando,
  pronto,
  entregue,
  custom,
}

class StatusBadge extends StatelessWidget {
  final StatusType type;
  final String? customLabel;
  final Color? customColor;
  final bool isPill;
  final bool compact;

  const StatusBadge({
    super.key,
    required this.type,
    this.customLabel,
    this.customColor,
    this.isPill = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final data = _getData(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: data.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(
          isPill ? AppRadius.full : AppRadius.smallWidget,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(data.icon, size: AppSpacing.iconXxs + 1, color: data.color),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: Text(
              data.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.captionBold.copyWith(
                color: data.color,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  _StatusData _getData(BuildContext context) {
    switch (type) {
      case StatusType.emAndamento:
        return _StatusData(
          AppColors.statusEmAndamento,
          'Em Andamento',
          Icons.pending_rounded,
        );
      case StatusType.finalizado:
        return _StatusData(
          AppColors.statusFinalizado,
          'Finalizado',
          Icons.check_circle_rounded,
        );
      case StatusType.cancelado:
        return _StatusData(
          AppColors.statusCancelado,
          'Cancelado',
          Icons.cancel_rounded,
        );
      case StatusType.esgotado:
        return _StatusData(
          AppColors.statusEsgotado,
          'Esgotado',
          Icons.warning_rounded,
        );
      case StatusType.ativo:
        return _StatusData(
          AppColors.success,
          'Ativo',
          Icons.check_circle_rounded,
        );
      case StatusType.inativo:
        return _StatusData(
          context.themeTextTertiary,
          'Inativo',
          Icons.cancel_rounded,
        );
      case StatusType.aberto:
        return _StatusData(
          AppColors.success,
          'Aberto',
          Icons.lock_open_rounded,
        );
      case StatusType.fechado:
        return _StatusData(
          context.themeTextTertiary,
          'Fechado',
          Icons.lock_rounded,
        );
      case StatusType.ec:
        return _StatusData(
          AppColors.primary,
          compact ? 'EC' : 'Edson Cesar',
          Icons.kebab_dining_rounded,
        );
      case StatusType.m:
        return _StatusData(
          AppColors.secondary,
          compact ? 'M' : 'MÃ¡rcia',
          Icons.egg_rounded,
        );
      case StatusType.preparando:
        return _StatusData(
          AppColors.statusPreparando,
          'Preparando',
          Icons.restaurant_rounded,
        );
      case StatusType.pronto:
        return _StatusData(
          AppColors.statusPronto,
          'Pronto',
          Icons.check_circle_rounded,
        );
      case StatusType.entregue:
        return _StatusData(
          AppColors.statusEntregue,
          'Entregue',
          Icons.delivery_dining_rounded,
        );
      case StatusType.custom:
        return _StatusData(
          customColor ?? context.themeTextTertiary,
          customLabel ?? '-',
          Icons.circle_rounded,
        );
    }
  }
}

class _StatusData {
  final Color color;
  final String label;
  final IconData icon;
  _StatusData(this.color, this.label, this.icon);
}

