import 'package:flutter/material.dart';

abstract final class AppColors {
  // Brand
  static const forestGreen = Color(0xFF0C2D1E);
  static const deepForest = Color(0xFF061810);
  static const velvetLilac = Color(0xFFC4AAE8);
  static const lilacLight = Color(0xFFE8DDF7);
  static const lilacDark = Color(0xFF8B6DC4);

  // Surfaces — Dark Mode
  static const surfaceDark = Color(0xFF111614);
  static const surfaceCard = Color(0xFF1C2420);
  static const surfaceCardHigh = Color(0xFF263029);
  static const surfaceBorder = Color(0xFF3A4A42);

  // Surfaces — Light Mode
  static const ivory = Color(0xFFF8F6F1);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const surfaceCardLight = Color(0xFFF0EDE8);

  // Text
  static const textPrimary = Color(0xFFF5F5F5);
  static const textSecondary = Color(0xFFD4E4DC);
  static const textMuted = Color(0xFF9BBFB0);
  static const textDark = Color(0xFF1A1A1A);

  // Semantic
  static const success = Color(0xFF22C55E);
  static const successLight = Color(0xFFDCFCE7);
  static const warning = Color(0xFFF59E0B);
  static const warningLight = Color(0xFFFEF3C7);
  static const error = Color(0xFFEF4444);
  static const errorLight = Color(0xFFFEE2E2);
  static const info = Color(0xFF3B82F6);

  // Price heatmap
  static const priceCheap = Color(0xFF22C55E);
  static const priceMedium = Color(0xFFF59E0B);
  static const priceExpensive = Color(0xFFEF4444);

  // Gradients
  static const gradientForest = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [forestGreen, deepForest],
  );

  static const gradientCard = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [surfaceCard, Color(0xFF0D2219)],
  );

  static const gradientLilac = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [velvetLilac, lilacDark],
  );

  static const gradientHero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.6, 1.0],
    colors: [forestGreen, Color(0xFF0F2E1F), deepForest],
  );
}
