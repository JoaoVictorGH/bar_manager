import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/shared/services/user_error_message.dart';

class AnimatedSnackBar {
  static void show({
    required BuildContext context,
    required String message,
    IconData? icon,
    Color? color,
    VoidCallback? onAction,
    String? actionLabel,
  }) {
    final overlay = Overlay.of(context);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder:
          (_) => _SnackBarWidget(
            message:
                color == AppColors.error
                    ? sanitizeUserErrorMessage(message)
                    : message,
            icon: icon,
            color: color ?? AppColors.success,
            onAction: onAction,
            actionLabel: actionLabel,
            onDismiss: () => entry.remove(),
          ),
    );
    overlay.insert(entry);
  }
}

class _SnackBarWidget extends StatefulWidget {
  final String message;
  final IconData? icon;
  final Color color;
  final VoidCallback? onAction;
  final String? actionLabel;
  final VoidCallback onDismiss;

  const _SnackBarWidget({
    required this.message,
    this.icon,
    required this.color,
    this.onAction,
    this.actionLabel,
    required this.onDismiss,
  });

  @override
  State<_SnackBarWidget> createState() => _SnackBarWidgetState();
}

class _SnackBarWidgetState extends State<_SnackBarWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppAnimation.slow);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: AppAnimation.easeOutQuart),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: AppAnimation.easeOut),
    );
    _controller.forward();
    Future.delayed(const Duration(milliseconds: 2600), _dismiss);
  }

  Future<void> _dismiss() async {
    if (_isDismissing || !mounted) return;
    _isDismissing = true;
    await _controller.reverse();
    if (mounted) widget.onDismiss();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final navigationSafeBottom = media.padding.bottom + 88;
    final keyboardSafeBottom = media.viewInsets.bottom + AppSpacing.md;
    final bottom =
        keyboardSafeBottom > navigationSafeBottom
            ? keyboardSafeBottom
            : navigationSafeBottom;
    return Positioned(
      bottom: bottom,
      left: AppSpacing.lg,
      right: AppSpacing.lg,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SlideTransition(
            position: _slideAnim,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Material(
                color: Colors.transparent,
                child: Semantics(
                  liveRegion: true,
                  child: InkWell(
                    onTap: _dismiss,
                    borderRadius: BorderRadius.circular(AppRadius.smallWidget),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          AppRadius.smallWidget,
                        ),
                        color: context.themeCardElevated,
                        border: Border.all(color: context.themeBorderSubtle),
                        boxShadow: AppShadows.cardElevated,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: widget.color.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              widget.icon ?? Icons.check_rounded,
                              size: 19,
                              color: widget.color,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              widget.message,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodyMedium.copyWith(
                                color: context.themeTextPrimary,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                          if (widget.actionLabel != null &&
                              widget.onAction != null) ...[
                            const SizedBox(width: AppSpacing.sm),
                            TextButton(
                              onPressed: () {
                                widget.onAction!();
                                _dismiss();
                              },
                              child: Text(
                                widget.actionLabel!,
                                style: AppTypography.labelMedium.copyWith(
                                  color: widget.color,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

