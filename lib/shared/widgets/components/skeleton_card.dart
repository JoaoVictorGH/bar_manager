import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class SkeletonCard extends StatefulWidget {
  final double? height;
  final double? width;
  final bool hasIcon;
  final bool hasLines;
  final int lineCount;

  const SkeletonCard({
    super.key,
    this.height,
    this.width,
    this.hasIcon = true,
    this.hasLines = true,
    this.lineCount = 2,
  });

  @override
  State<SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<SkeletonCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return Container(
          height: widget.height ?? AppSpacing.cardMinHeight,
          width: widget.width ?? double.infinity,
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            color: context.themeCard,
            border: Border.all(color: context.themeBorderSubtle),
          ),
          child: Row(
            children: [
              if (widget.hasIcon)
                _buildShimmerBox(48, 48, AppRadius.smallWidget),
              if (widget.hasIcon) const SizedBox(width: AppSpacing.md),
              if (widget.hasLines)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(widget.lineCount, (i) {
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i < widget.lineCount - 1 ? AppSpacing.sm : 0,
                        ),
                        child: _buildShimmerBox(
                          double.infinity,
                          12,
                          AppSpacing.radiusXs,
                          widthFraction: i == 0 ? 0.7 : 0.4,
                        ),
                      );
                    }),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShimmerBox(
    double w,
    double h,
    double radius, {
    double widthFraction = 1.0,
  }) {
    return Container(
      width: w == double.infinity ? null : w,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            AppColors.shimmer.withValues(alpha: 0.3 + _animation.value * 0.3),
            AppColors.shimmer.withValues(alpha: 0.6 + _animation.value * 0.3),
            AppColors.shimmer.withValues(alpha: 0.3 + _animation.value * 0.3),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }
}

