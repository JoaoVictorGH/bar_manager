import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';

class PremiumDialog {
  static Future<bool?> show({
    required BuildContext context,
    required String title,
    required String message,
    String confirmLabel = 'Confirmar',
    String cancelLabel = 'Cancelar',
    IconData icon = Icons.help_outline_rounded,
    Color? confirmColor,
    bool isDanger = false,
    bool showCancelButton = true,
  }) {
    return showDialog<bool>(
      context: context,
      builder:
          (ctx) => Dialog(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            child: _PremiumDialogContent(
              title: title,
              message: message,
              confirmLabel: confirmLabel,
              cancelLabel: cancelLabel,
              icon: icon,
              confirmColor: confirmColor,
              isDanger: isDanger,
              showCancelButton: showCancelButton,
            ),
          ),
    );
  }
}

class _PremiumDialogContent extends StatefulWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final IconData icon;
  final Color? confirmColor;
  final bool isDanger;
  final bool showCancelButton;

  const _PremiumDialogContent({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.icon,
    this.confirmColor,
    this.isDanger = false,
    this.showCancelButton = true,
  });

  @override
  State<_PremiumDialogContent> createState() => _PremiumDialogContentState();
}

class _PremiumDialogContentState extends State<_PremiumDialogContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppAnimation.dialog,
    );
    _scaleAnim = CurvedAnimation(
      parent: _controller,
      curve: AppAnimation.easeOutBack,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: FadeTransition(
        opacity: _scaleAnim,
        child: Container(
          padding: AppSpacing.cardPaddingXxl,
          decoration: BoxDecoration(
            borderRadius: AppRadius.dialogBorder,
            color: context.themeCard,
            border: Border.all(color: context.themeBorderSubtle),
            boxShadow: AppShadows.cardElevated,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppSpacing.massive,
                height: AppSpacing.massive,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (widget.confirmColor ?? AppColors.primary).withValues(
                    alpha: 0.12,
                  ),
                ),
                child: Icon(
                  widget.icon,
                  size: 28,
                  color: widget.confirmColor ?? AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(widget.title, style: context.typography.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(
                widget.message,
                style: context.typography.bodyMedium.copyWith(
                  color: context.themeTextSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxl),
              Row(
                children: [
                  if (widget.showCancelButton) ...[
                    Expanded(
                      child: PremiumButton(
                        label: widget.cancelLabel,
                        variant: PremiumButtonVariant.secondary,
                        isSmall: true,
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    child: PremiumButton(
                      label: widget.confirmLabel,
                      variant:
                          widget.isDanger
                              ? PremiumButtonVariant.danger
                              : PremiumButtonVariant.primary,
                      isSmall: true,
                      customColor: widget.confirmColor,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

