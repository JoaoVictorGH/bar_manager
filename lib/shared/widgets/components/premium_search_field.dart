import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class PremiumSearchField extends StatefulWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onFilter;
  final TextEditingController? controller;

  const PremiumSearchField({
    super.key,
    this.hintText = 'Pesquisar...',
    required this.onChanged,
    this.onFilter,
    this.controller,
  });

  @override
  State<PremiumSearchField> createState() => _PremiumSearchFieldState();
}

class _PremiumSearchFieldState extends State<PremiumSearchField> {
  late TextEditingController _controller;
  bool _hasFocus = false;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(() {
      if (_hasText != _controller.text.isNotEmpty) {
        setState(() => _hasText = _controller.text.isNotEmpty);
      }
    });
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppAnimation.medium,
      curve: AppAnimation.easeOutQuart,
      height: AppSpacing.inputHeight,
      decoration: BoxDecoration(
        borderRadius: AppRadius.searchBorder,
        color: context.themeSurface,
        border: Border.all(
          color: _hasFocus ? AppColors.primary : context.themeBorderSubtle,
          width: _hasFocus ? 1.5 : 0.5,
        ),
        boxShadow:
            _hasFocus
                ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    blurRadius: 12,
                    spreadRadius: 0,
                  ),
                ]
                : AppShadows.soft,
      ),
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.lg),
          Icon(
            Icons.search_rounded,
            size: AppSpacing.iconMd,
            color: _hasFocus ? AppColors.primary : context.themeTextTertiary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              controller: _controller,
              onChanged: widget.onChanged,
              style: AppTypography.bodyMedium.copyWith(
                color: context.themeTextPrimary,
              ),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: AppTypography.bodyMedium.copyWith(
                  color: context.themeTextTertiary,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onTap: () => setState(() => _hasFocus = true),
              onEditingComplete: () => FocusScope.of(context).unfocus(),
            ),
          ),
          if (_hasText)
            IconButton(
              icon: const Icon(Icons.clear_rounded, size: 18),
              color: context.themeTextTertiary,
              onPressed: () {
                _controller.clear();
                widget.onChanged('');
                setState(() => _hasText = false);
              },
            ),
          if (widget.onFilter != null) ...[
            Container(width: 1, height: 24, color: context.themeDivider),
            IconButton(
              icon: const Icon(Icons.tune_rounded, size: 18),
              color: context.themeTextSecondary,
              onPressed: widget.onFilter,
            ),
          ],
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
    );
  }
}

