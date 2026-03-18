import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:velvet/core/theme/app_colors.dart';

class VelvetCard extends StatelessWidget {
  const VelvetCard({
    super.key,
    required this.child,
    this.frostedGlass = false,
    this.gradient,
    this.padding,
    this.borderRadius = 20.0,
    this.borderColor,
    this.borderWidth = 1.0,
    this.backgroundColor,
    this.onTap,
    this.shadows,
  });

  final Widget child;
  final bool frostedGlass;
  final Gradient? gradient;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final Color? borderColor;
  final double borderWidth;
  final Color? backgroundColor;
  final VoidCallback? onTap;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final effectiveBorderRadius = BorderRadius.circular(borderRadius);
    final effectiveBorderColor = borderColor ?? AppColors.surfaceBorder;

    Widget card = Container(
      decoration: BoxDecoration(
        color: frostedGlass ? null : (backgroundColor ?? AppColors.surfaceCard),
        gradient: frostedGlass ? null : (gradient ?? AppColors.gradientCard),
        borderRadius: effectiveBorderRadius,
        border: Border.all(
          color: effectiveBorderColor,
          width: borderWidth,
        ),
        boxShadow: shadows ??
            [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
      ),
      child: padding != null
          ? Padding(padding: padding!, child: child)
          : child,
    );

    if (frostedGlass) {
      card = ClipRRect(
        borderRadius: effectiveBorderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceCard.withValues(alpha: 0.55),
              borderRadius: effectiveBorderRadius,
              border: Border.all(
                color: effectiveBorderColor,
                width: borderWidth,
              ),
            ),
            child: padding != null
                ? Padding(padding: padding!, child: child)
                : child,
          ),
        ),
      );
    }

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: card,
      );
    }
    return card;
  }
}
