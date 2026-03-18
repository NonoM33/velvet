import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:velvet/core/extensions/date_extensions.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';
import 'package:velvet/core/widgets/ai_badge.dart';
import 'package:velvet/features/search/domain/entities/train_search.dart';

class TrainResultCard extends StatelessWidget {
  const TrainResultCard({
    super.key,
    required this.result,
    required this.index,
    this.onTap,
  });

  final TrainResult result;
  final int index;
  final VoidCallback? onTap;

  Color get _priceColor {
    if (result.price < 40) return AppColors.priceCheap;
    if (result.price <= 70) return AppColors.priceMedium;
    return AppColors.priceExpensive;
  }

  Color get _punctualityColor {
    if (result.punctualityScore >= 0.90) return AppColors.success;
    if (result.punctualityScore >= 0.70) return AppColors.warning;
    return AppColors.error;
  }

  Color get _availabilityColor {
    switch (result.availabilityLabel) {
      case 'Très disponible':
        return AppColors.success;
      case 'Quelques places':
        return AppColors.warning;
      default:
        return AppColors.error;
    }
  }

  double get _availabilityRatio {
    if (result.availableSeats > 100) return 1.0;
    if (result.availableSeats > 40) return 0.65;
    if (result.availableSeats > 10) return 0.35;
    return 0.12;
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = result.isAIRecommended
        ? AppColors.velvetLilac.withValues(alpha: 0.55)
        : AppColors.surfaceBorder;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: result.isAIRecommended ? 1.5 : 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
            if (result.isAIRecommended)
              BoxShadow(
                color: AppColors.velvetLilac.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // AI recommended badge
              if (result.isAIRecommended) ...[
                Row(
                  children: [
                    const AiBadge(label: 'Meilleur choix IA', animate: false),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Meilleur rapport qualité-prix',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.success,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                const Gap(12),
              ],

              // Times row
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Departure time
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        result.departureTime.time,
                        style: AppTypography.headlineLarge.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                        ),
                      ),
                      Text(
                        _shortenStation(result.departureStation),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                      ),
                    ],
                  ),

                  // Duration + line
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          result.travelDuration.travelDuration,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textMuted,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const Gap(4),
                        Row(
                          children: [
                            const SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                height: 1.5,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.surfaceBorder,
                                      AppColors.textMuted,
                                      AppColors.surfaceBorder,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              child: Icon(
                                Icons.train_rounded,
                                size: 13,
                                color: AppColors.textMuted,
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 1.5,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.surfaceBorder,
                                      AppColors.textMuted,
                                      AppColors.surfaceBorder,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Arrival time
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        result.arrivalTime.time,
                        style: AppTypography.headlineLarge.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                        ),
                      ),
                      Text(
                        _shortenStation(result.arrivalStation),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                      ),
                    ],
                  ),
                ],
              ),

              const Gap(14),

              // Availability bar + price row
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Availability label
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: _availabilityColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const Gap(5),
                            Text(
                              result.availabilityLabel,
                              style: AppTypography.caption.copyWith(
                                color: _availabilityColor,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        const Gap(5),
                        // Progress bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _availabilityRatio,
                            minHeight: 4,
                            backgroundColor: AppColors.surfaceBorder,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _availabilityColor,
                            ),
                          ),
                        ),
                        const Gap(6),
                        // Punctuality score
                        Row(
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 11,
                              color: _punctualityColor,
                            ),
                            const Gap(3),
                            Text(
                              'Ponctualité : ${(result.punctualityScore * 100).toStringAsFixed(0)}%',
                              style: AppTypography.caption.copyWith(
                                color: _punctualityColor,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const Gap(16),

                  // Price
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${result.price.toInt()}€',
                        style: AppTypography.priceMedium.copyWith(
                          color: _priceColor,
                          fontSize: 26,
                        ),
                      ),
                      Text(
                        'par voyageur',
                        style: AppTypography.caption.copyWith(fontSize: 9),
                      ),
                      if (result.priceTrend != PriceTrend.stable) ...[
                        const Gap(4),
                        _PriceTrendBadge(trend: result.priceTrend),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: index * 60))
        .fadeIn(duration: 400.ms, curve: Curves.easeOut)
        .slideY(
          begin: 0.08,
          end: 0,
          duration: 400.ms,
          curve: Curves.easeOutCubic,
        );
  }

  String _shortenStation(String name) {
    // Abbreviate for compact display
    return name.replaceAll('Montparnasse', 'Mtparnasse');
  }
}

class _PriceTrendBadge extends StatelessWidget {
  const _PriceTrendBadge({required this.trend});
  final PriceTrend trend;

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (trend) {
      case PriceTrend.rising:
        color = AppColors.warning;
        label = '↑ En hausse';
      case PriceTrend.falling:
        color = AppColors.success;
        label = '↓ Prix bas';
      case PriceTrend.lastSeats:
        color = AppColors.error;
        label = '🔥 Dernières';
      case PriceTrend.stable:
        return const SizedBox.shrink();
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Text(
        label,
        style: AppTypography.overline.copyWith(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
    );
  }
}
