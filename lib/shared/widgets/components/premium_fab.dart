import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class PremiumFAB extends StatefulWidget {
  final VoidCallback? onPressed;
  final List<FABAction>? actions;
  final Color? color;
  final IconData icon;
  final String semanticLabel;

  const PremiumFAB({
    super.key,
    this.onPressed,
    this.actions,
    this.color,
    this.icon = Icons.add_rounded,
    this.semanticLabel = 'AÃ§Ã£o principal',
  });

  @override
  State<PremiumFAB> createState() => _PremiumFABState();
}

class _PremiumFABState extends State<PremiumFAB>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final hasActions = widget.actions != null && widget.actions!.isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_isExpanded && hasActions) ...[
          ...widget.actions!.asMap().entries.map((entry) {
            return AnimatedSlide(
              duration: Duration(milliseconds: (200 + entry.key * 50)),
              curve: AppAnimation.easeOutQuart,
              offset: _isExpanded ? Offset.zero : const Offset(0, 0.3),
              child: AnimatedOpacity(
                duration: Duration(milliseconds: (150 + entry.key * 50)),
                opacity: _isExpanded ? 1.0 : 0.0,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _isExpanded = false);
                      entry.value.onTap();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: context.themeCardElevated,
                        borderRadius: AppRadius.chipBorder,
                        border: Border.all(color: context.themeBorderSubtle),
                        boxShadow: AppShadows.cardNormal,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            entry.value.icon,
                            size: AppSpacing.iconSm,
                            color:
                                entry.value.color ?? context.themeTextPrimary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            entry.value.label,
                            style: AppTypography.auxiliary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: AppSpacing.sm),
        ],
        AnimatedScale(
          scale: _isHovered ? 1.08 : 1.0,
          duration: AppAnimation.hover,
          curve: AppAnimation.easeOutQuart,
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: Semantics(
              button: true,
              label: widget.semanticLabel,
              expanded: hasActions ? _isExpanded : null,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (hasActions) {
                    setState(() => _isExpanded = !_isExpanded);
                  } else {
                    widget.onPressed?.call();
                  }
                },
                child: Container(
                width: AppSpacing.fabSize,
                height: AppSpacing.fabSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      widget.color ?? AppColors.primary,
                      (widget.color ?? AppColors.primary).withValues(
                        alpha: 0.85,
                      ),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (widget.color ?? AppColors.primary).withValues(
                        alpha: 0.3,
                      ),
                      blurRadius: 16,
                      spreadRadius: 0,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: AnimatedRotation(
                  duration: AppAnimation.medium,
                  curve: AppAnimation.easeOutQuart,
                  turns: _isExpanded ? 0.125 : 0.0,
                  child: Icon(
                    widget.icon,
                    color: AppColors.textOnPrimary,
                    size: AppSpacing.iconLg,
                  ),
                ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class FABAction {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  const FABAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.color,
  });
}

