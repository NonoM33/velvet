import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';

class AiBadge extends StatelessWidget {
  const AiBadge({
    super.key,
    this.label = 'IA',
    this.animate = true,
  });

  final String label;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    Widget badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.velvetLilac.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.velvetLilac.withValues(alpha: 0.40),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '✦',
            style: TextStyle(
              fontSize: 10,
              color: AppColors.velvetLilac,
              height: 1.2,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.velvetLilac,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    if (animate) {
      badge = badge
          .animate()
          .fadeIn(duration: 350.ms, curve: Curves.easeOut)
          .scale(
            begin: const Offset(0.82, 0.82),
            end: const Offset(1.0, 1.0),
            duration: 350.ms,
            curve: Curves.easeOutBack,
          );
    }

    return badge;
  }
}
