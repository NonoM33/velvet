import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';
import 'package:velvet/features/booking/domain/entities/booking.dart';

class SeatWidget extends StatelessWidget {
  const SeatWidget({
    super.key,
    required this.seat,
    required this.isSelected,
    this.onTap,
    this.isDimmed = false,
  });

  final Seat seat;
  final bool isSelected;
  final VoidCallback? onTap;

  /// True when filters are active and this seat doesn't match.
  final bool isDimmed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: seat.isOccupied ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        width: 36,
        height: 36,
        decoration: _buildDecoration(),
        child: _buildContent(),
      )
          .animate(
            key: ValueKey('seat_${seat.seatNumber}_${seat.wagon}_$isSelected'),
            target: isSelected ? 1.0 : 0.0,
          )
          .scale(
            begin: const Offset(1.0, 1.0),
            end: const Offset(1.12, 1.12),
            duration: 200.ms,
            curve: Curves.easeOutBack,
          ),
    );
  }

  BoxDecoration _buildDecoration() {
    if (seat.isOccupied) {
      return BoxDecoration(
        color: AppColors.surfaceCardHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.surfaceBorder.withValues(alpha: 0.5),
          width: 1,
        ),
      );
    }

    if (isSelected) {
      return BoxDecoration(
        color: AppColors.velvetLilac,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: AppColors.velvetLilac.withValues(alpha: 0.45),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      );
    }

    if (seat.isAISuggested) {
      return BoxDecoration(
        color: AppColors.velvetLilac.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.velvetLilac.withValues(alpha: isDimmed ? 0.2 : 0.7),
          width: 1.5,
        ),
      );
    }

    return BoxDecoration(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(
        color: AppColors.surfaceBorder.withValues(alpha: isDimmed ? 0.3 : 1.0),
        width: 1,
      ),
    );
  }

  Widget _buildContent() {
    if (seat.isOccupied) {
      return Center(
        child: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: AppColors.textMuted.withValues(alpha: 0.5),
            shape: BoxShape.circle,
          ),
        ),
      );
    }

    if (isSelected) {
      return const Center(
        child: Icon(
          Icons.check_rounded,
          size: 18,
          color: AppColors.deepForest,
        ),
      );
    }

    if (seat.isAISuggested) {
      return Center(
        child: Text(
          '✦',
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.velvetLilac,
            fontSize: 12,
          ),
        ),
      );
    }

    // Show seat number in tiny text for readability
    return Center(
      child: Text(
        seat.seatNumber.substring(seat.seatNumber.length - 1),
        style: AppTypography.labelSmall.copyWith(
          fontSize: 9,
          color: isDimmed
              ? AppColors.textMuted.withValues(alpha: 0.3)
              : AppColors.textMuted,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

/// A shimmer placeholder for a single seat during loading.
class SeatShimmer extends StatelessWidget {
  const SeatShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.surfaceBorder, width: 1),
      ),
    );
  }
}
