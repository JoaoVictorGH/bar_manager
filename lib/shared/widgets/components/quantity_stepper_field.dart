import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bar_manager/core/design/design_system.dart';

/// Controle de quantidade reutilizÃ¡vel com botÃµes `-` / `+` e campo numÃ©rico
/// editÃ¡vel inline, acessÃ­vel para fontes de atÃ© 150%.
class QuantityStepperField extends StatefulWidget {
  const QuantityStepperField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max,
    this.enabled = true,
    this.isLoading = false,
    this.accentColor,
    this.onRemoveAtMin,
    this.decreaseTooltip,
    this.increaseTooltip,
  });

  final int value;
  final int min;
  final int? max;
  final bool enabled;
  final bool isLoading;
  final Color? accentColor;
  final ValueChanged<int> onChanged;
  final VoidCallback? onRemoveAtMin;
  final String? decreaseTooltip;
  final String? increaseTooltip;

  @override
  State<QuantityStepperField> createState() => _QuantityStepperFieldState();
}

class _QuantityStepperFieldState extends State<QuantityStepperField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.value}');
    _focusNode = FocusNode()..addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant QuantityStepperField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_focusNode.hasFocus) {
      _controller.text = '${widget.value}';
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    } else {
      _commitText(_controller.text);
    }
  }

  void _commitText(String raw) {
    final parsed = int.tryParse(raw.trim());
    if (parsed == null) {
      _controller.text = '${widget.value}';
      return;
    }
    var clamped = parsed;
    if (clamped < widget.min) clamped = widget.min;
    if (widget.max != null && clamped > widget.max!) clamped = widget.max!;
    if (clamped != widget.value) {
      widget.onChanged(clamped);
    }
    if (_controller.text != '$clamped') {
      _controller.text = '$clamped';
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accentColor ?? Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface =
        isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.black.withValues(alpha: 0.04);
    final border =
        isDark
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.black.withValues(alpha: 0.12);

    final canDecrease =
        widget.enabled &&
        !widget.isLoading &&
        (widget.value > widget.min || widget.onRemoveAtMin != null);
    final canIncrease =
        widget.enabled &&
        !widget.isLoading &&
        (widget.max == null || widget.value < widget.max!);

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppRadius.smallWidget),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperIconButton(
            icon:
                widget.value <= widget.min && widget.onRemoveAtMin != null
                    ? Icons.delete_outline_rounded
                    : Icons.remove_rounded,
            tooltip: widget.decreaseTooltip ?? 'Diminuir quantidade',
            color:
                widget.value <= widget.min && widget.onRemoveAtMin != null
                    ? AppColors.error
                    : accent,
            onPressed:
                canDecrease
                    ? () {
                      _focusNode.unfocus();
                      if (widget.value <= widget.min &&
                          widget.onRemoveAtMin != null) {
                        widget.onRemoveAtMin!();
                      } else {
                        final next = (widget.value - 1).clamp(
                          widget.min,
                          widget.max ?? widget.value,
                        );
                        widget.onChanged(next);
                      }
                    }
                    : null,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, maxWidth: 64),
            child:
                widget.isLoading
                    ? const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                    : TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      enabled: widget.enabled && !widget.isLoading,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 4,
                        ),
                      ),
                      onSubmitted: _commitText,
                    ),
          ),
          _StepperIconButton(
            icon: Icons.add_rounded,
            tooltip: widget.increaseTooltip ?? 'Aumentar quantidade',
            color: accent,
            onPressed:
                canIncrease
                    ? () {
                      _focusNode.unfocus();
                      final next = widget.value + 1;
                      if (widget.max == null || next <= widget.max!) {
                        widget.onChanged(next);
                      }
                    }
                    : null,
          ),
        ],
      ),
    );
  }
}

class _StepperIconButton extends StatelessWidget {
  const _StepperIconButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 20),
      color: onPressed != null ? color : Theme.of(context).disabledColor,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }
}

