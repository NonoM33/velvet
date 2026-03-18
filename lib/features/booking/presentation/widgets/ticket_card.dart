import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';
import 'package:velvet/features/booking/domain/entities/booking.dart';

class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
    required this.booking,
    this.passengerName = 'Lucas Martin',
    this.glassmorphism = false,
  });

  final Booking booking;
  final String passengerName;

  /// When true uses a white-translucent glassmorphism style
  /// (for use on the confirmation gradient background).
  final bool glassmorphism;

  @override
  Widget build(BuildContext context) {
    if (glassmorphism) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.20),
                width: 1,
              ),
            ),
            child: _TicketContent(
              booking: booking,
              passengerName: passengerName,
              glassmorphism: true,
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.gradientCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: _TicketContent(
        booking: booking,
        passengerName: passengerName,
        glassmorphism: false,
      ),
    );
  }
}

class _TicketContent extends StatelessWidget {
  const _TicketContent({
    required this.booking,
    required this.passengerName,
    required this.glassmorphism,
  });

  final Booking booking;
  final String passengerName;
  final bool glassmorphism;

  Color get _textPrimary =>
      glassmorphism ? Colors.white : AppColors.textPrimary;

  Color get _textSecondary =>
      glassmorphism ? Colors.white70 : AppColors.textSecondary;

  Color get _textMuted =>
      glassmorphism ? Colors.white54 : AppColors.textMuted;

  @override
  Widget build(BuildContext context) {
    final departure = DateFormat('HH:mm').format(booking.departureTime);
    final arrival = DateFormat('HH:mm').format(booking.arrivalTime);
    final duration = booking.travelDuration;
    final durationStr =
        '${duration.inHours}h${(duration.inMinutes % 60).toString().padLeft(2, '0')}';
    final dateStr = DateFormat('EEEE d MMMM yyyy', 'fr_FR')
        .format(booking.departureTime)
        .replaceFirstMapped(
          RegExp(r'^.'),
          (m) => m.group(0)!.toUpperCase(),
        );

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            children: [
              _VelvetLogoMark(color: _textPrimary),
              const Gap(10),
              Text(
                'VELVET',
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.5,
                  color: _textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                booking.trainNumber,
                style: AppTypography.labelMedium.copyWith(
                  color: _textMuted,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const Gap(20),

          // Times
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    departure,
                    style: GoogleFonts.dmSerifDisplay(
                      fontSize: 32,
                      color: _textPrimary,
                      height: 1.0,
                    ),
                  ),
                  const Gap(2),
                  Text(
                    booking.departureStation,
                    style: AppTypography.bodySmall.copyWith(color: _textSecondary),
                  ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      Text(
                        durationStr,
                        style: AppTypography.labelSmall.copyWith(
                          color: _textMuted,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Gap(4),
                      _DurationLine(color: _textMuted),
                    ],
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    arrival,
                    style: GoogleFonts.dmSerifDisplay(
                      fontSize: 32,
                      color: _textPrimary,
                      height: 1.0,
                    ),
                  ),
                  const Gap(2),
                  Text(
                    booking.arrivalStation,
                    style: AppTypography.bodySmall.copyWith(color: _textSecondary),
                    textAlign: TextAlign.end,
                  ),
                ],
              ),
            ],
          ),
          const Gap(16),

          // Seat + date + passenger info
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: glassmorphism
                  ? Colors.white.withValues(alpha: 0.08)
                  : AppColors.surfaceCardHigh,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.airline_seat_recline_normal_rounded,
                  size: 14,
                  color: _textMuted,
                ),
                const Gap(6),
                Text(
                  'Wagon ${booking.selectedSeat.wagon} · Siège ${booking.selectedSeat.seatNumber}',
                  style: AppTypography.labelMedium.copyWith(color: _textSecondary),
                ),
                if (booking.selectedSeat.isWindow) ...[
                  const Gap(6),
                  Text(
                    '· Fenêtre',
                    style: AppTypography.labelMedium.copyWith(color: _textMuted),
                  ),
                ],
              ],
            ),
          ),
          const Gap(8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateStr,
                  style: AppTypography.bodySmall.copyWith(color: _textMuted),
                ),
                const Gap(2),
                Text(
                  passengerName,
                  style: AppTypography.labelLarge.copyWith(color: _textSecondary),
                ),
              ],
            ),
          ),
          const Gap(20),

          // Dashed divider
          _DashedDivider(color: _textMuted.withValues(alpha: 0.4)),
          const Gap(20),

          // QR Code placeholder
          Center(
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: glassmorphism
                    ? Colors.white.withValues(alpha: 0.12)
                    : AppColors.surfaceCardHigh,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: glassmorphism
                      ? Colors.white.withValues(alpha: 0.25)
                      : AppColors.surfaceBorder,
                  width: 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.qr_code_rounded,
                    size: 64,
                    color: _textMuted.withValues(alpha: 0.6),
                  ),
                  const Gap(4),
                  Text(
                    'QR Code',
                    style: AppTypography.labelSmall.copyWith(
                      color: _textMuted.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Gap(20),

          // Dashed divider
          _DashedDivider(color: _textMuted.withValues(alpha: 0.4)),
          const Gap(16),

          // Booking reference
          Center(
            child: Text(
              booking.bookingReference,
              style: GoogleFonts.dmMono(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: 2,
                color: _textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VelvetLogoMark extends StatelessWidget {
  const _VelvetLogoMark({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
      ),
      child: Center(
        child: Text(
          'V',
          style: GoogleFonts.dmSerifDisplay(
            fontSize: 13,
            color: color,
            height: 1,
          ),
        ),
      ),
    );
  }
}

class _DurationLine extends StatelessWidget {
  const _DurationLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 1.5),
          ),
        ),
        Expanded(
          child: Container(height: 1, color: color.withValues(alpha: 0.4)),
        ),
        Icon(Icons.arrow_forward_rounded, size: 10, color: color),
      ],
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 1),
      painter: _DashedLinePainter(color: color),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    const dashWidth = 8.0;
    const dashSpace = 5.0;
    var startX = 0.0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + dashWidth, 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
