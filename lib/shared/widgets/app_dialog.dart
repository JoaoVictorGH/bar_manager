import 'package:flutter/material.dart';
import 'package:bar_manager/shared/services/user_error_message.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/shared/widgets/primary_button.dart';
import 'package:bar_manager/shared/widgets/secondary_button.dart';
import 'package:bar_manager/shared/widgets/danger_button.dart';

class ConfirmationDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final IconData? icon;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final Color? confirmColor;
  final bool isDanger;

  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel = 'Confirmar',
    this.cancelLabel = 'Cancelar',
    this.icon,
    this.onConfirm,
    this.onCancel,
    this.confirmColor,
    this.isDanger = false,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirmar',
    String cancelLabel = 'Cancelar',
    IconData? icon,
    Color? confirmColor,
    bool isDanger = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder:
          (ctx) => ConfirmationDialog(
            title: title,
            message: sanitizeUserErrorMessage(message),
            confirmLabel: confirmLabel,
            cancelLabel: cancelLabel,
            icon: icon,
            confirmColor: confirmColor,
            isDanger: isDanger,
            onConfirm: () => Navigator.of(ctx).pop(true),
            onCancel: () => Navigator.of(ctx).pop(false),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.themeCard,
      shape: RoundedRectangleBorder(borderRadius: AppSpacing.borderRadiusXl),
      titlePadding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
      ),
      contentPadding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.sm,
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      title: Row(
        children: [
          if (icon != null) ...[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: (confirmColor ?? AppColors.primary).withValues(
                  alpha: 0.1,
                ),
                borderRadius: AppSpacing.borderRadiusMd,
              ),
              child: Icon(
                icon,
                size: AppSpacing.iconMd,
                color: confirmColor ?? AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(child: Text(title, style: context.typography.titleMedium)),
        ],
      ),
      content: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Text(
          message,
          style: context.typography.bodyMedium.copyWith(
            color: context.themeTextSecondary,
          ),
        ),
      ),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SecondaryButton(
              label: cancelLabel,
              onPressed: onCancel ?? () => Navigator.of(context).pop(false),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (isDanger)
              DangerButton(label: confirmLabel, onPressed: onConfirm ?? () {})
            else
              PrimaryButton(
                label: confirmLabel,
                onPressed: onConfirm ?? () {},
                color: confirmColor,
              ),
          ],
        ),
      ],
    );
  }
}

class SuccessDialog extends StatelessWidget {
  final String title;
  final String message;
  final String buttonLabel;
  final VoidCallback? onDismiss;

  const SuccessDialog({
    super.key,
    this.title = 'Sucesso!',
    required this.message,
    this.buttonLabel = 'OK',
    this.onDismiss,
  });

  static Future<void> show(
    BuildContext context, {
    String title = 'Sucesso!',
    required String message,
    String buttonLabel = 'OK',
  }) {
    return showDialog<void>(
      context: context,
      builder:
          (ctx) => SuccessDialog(
            title: title,
            message: message,
            buttonLabel: buttonLabel,
            onDismiss: () => Navigator.of(ctx).pop(),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.themeCard,
      shape: RoundedRectangleBorder(borderRadius: AppSpacing.borderRadiusXl),
      contentPadding: const EdgeInsets.all(AppSpacing.lg),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: AppColors.gradientSuccess,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.success.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.check_rounded,
              size: 36,
              color: AppColors.textOnPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(title, style: context.typography.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: context.typography.bodyMedium.copyWith(
              color: context.themeTextSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(label: buttonLabel, onPressed: onDismiss),
          ),
        ],
      ),
    );
  }
}

class ErrorDialog extends StatelessWidget {
  final String title;
  final String message;
  final String buttonLabel;
  final VoidCallback? onDismiss;

  const ErrorDialog({
    super.key,
    this.title = 'Erro',
    required this.message,
    this.buttonLabel = 'OK',
    this.onDismiss,
  });

  static Future<void> show(
    BuildContext context, {
    String title = 'Erro',
    required String message,
    String buttonLabel = 'OK',
  }) {
    return showDialog<void>(
      context: context,
      builder:
          (ctx) => ErrorDialog(
            title: title,
            message: message,
            buttonLabel: buttonLabel,
            onDismiss: () => Navigator.of(ctx).pop(),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.themeCard,
      shape: RoundedRectangleBorder(borderRadius: AppSpacing.borderRadiusXl),
      contentPadding: const EdgeInsets.all(AppSpacing.lg),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: AppColors.gradientError,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.error.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.close_rounded,
              size: 36,
              color: AppColors.textOnPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(title, style: context.typography.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: context.typography.bodyMedium.copyWith(
              color: context.themeTextSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(label: buttonLabel, onPressed: onDismiss),
          ),
        ],
      ),
    );
  }
}

