import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class PremiumTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;
  final TextInputType? keyboardType;
  final bool obscureText;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final int maxLines;

  const PremiumTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.keyboardType,
    this.obscureText = false,
    this.validator,
    this.onChanged,
    this.maxLines = 1,
  });

  @override
  State<PremiumTextField> createState() => _PremiumTextFieldState();
}

class _PremiumTextFieldState extends State<PremiumTextField> {
  bool _hasFocus = false;
  bool _obscured = false;
  bool _preparedCurrentFocus = false;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  bool get _isNumericInput =>
      widget.keyboardType != null &&
      widget.keyboardType!.index == TextInputType.number.index;

  void _prepareNumericValue() {
    if (!_isNumericInput || _preparedCurrentFocus) return;
    _preparedCurrentFocus = true;
    final controller = widget.controller;
    if (controller == null || controller.text.isEmpty) return;
    final normalized = controller.text
        .trim()
        .replaceAll(RegExp(r'[^0-9,.-]'), '')
        .replaceAll(',', '.');
    final value = double.tryParse(normalized);
    if (value == 0) {
      controller.clear();
    } else {
      controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: controller.text.length,
      );
    }
  }

  void _handleFocusChange() {
    if (!mounted) return;
    setState(() => _hasFocus = _focusNode.hasFocus);
    if (_focusNode.hasFocus) {
      _prepareNumericValue();
    } else {
      _preparedCurrentFocus = false;
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: context.typography.auxiliary.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        AnimatedContainer(
          duration: AppAnimation.medium,
          curve: AppAnimation.easeOutQuart,
          decoration: BoxDecoration(
            borderRadius: AppRadius.inputBorder,
            color: context.themeSurfaceSecondary,
            border: Border.all(
              color: _hasFocus ? AppColors.primary : context.themeBorderSubtle,
              width: _hasFocus ? 1.5 : 0.5,
            ),
            boxShadow:
                _hasFocus
                    ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        blurRadius: 12,
                      ),
                    ]
                    : null,
          ),
          child: TextFormField(
            focusNode: _focusNode,
            controller: widget.controller,
            obscureText: _obscured,
            keyboardType: widget.keyboardType,
            validator: widget.validator,
            onChanged: widget.onChanged,
            onTap: _prepareNumericValue,
            maxLines: widget.maxLines,
            style: context.typography.bodyMedium.copyWith(
              color: context.themeTextPrimary,
            ),
            onEditingComplete: () => FocusScope.of(context).unfocus(),
            decoration: InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              hintText: widget.hint,
              hintStyle: context.typography.bodyMedium.copyWith(
                color: context.themeTextTertiary,
              ),
              prefixIcon:
                  widget.prefixIcon != null
                      ? Icon(
                        widget.prefixIcon,
                        size: AppSpacing.iconMd,
                        color: context.themeTextTertiary,
                      )
                      : null,
              suffixIcon:
                  widget.obscureText
                      ? IconButton(
                        icon: Icon(
                          _obscured
                              ? Icons.visibility_rounded
                              : Icons.visibility_off_rounded,
                          size: AppSpacing.iconMd,
                        ),
                        color: context.themeTextTertiary,
                        onPressed: () => setState(() => _obscured = !_obscured),
                      )
                      : widget.suffixIcon != null
                      ? IconButton(
                        icon: Icon(widget.suffixIcon, size: AppSpacing.iconMd),
                        color: context.themeTextTertiary,
                        onPressed: widget.onSuffixTap,
                      )
                      : null,
            ),
          ),
        ),
      ],
    );
  }
}

