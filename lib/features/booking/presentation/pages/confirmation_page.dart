import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';
import 'package:velvet/core/widgets/velvet_button.dart';
import 'package:velvet/features/booking/domain/entities/booking.dart';
import 'package:velvet/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:velvet/features/booking/presentation/widgets/ticket_card.dart';

class ConfirmationPage extends StatelessWidget {
  const ConfirmationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingBloc, BookingState>(
      builder: (context, state) {
        if (state is BookingSuccess) {
          return _ConfirmationView(booking: state.booking);
        }
        // Fallback — no booking in state (e.g. hot reload)
        return const _ConfirmationFallback();
      },
    );
  }
}

// ── Full confirmation view ────────────────────────────────────────────────────

class _ConfirmationView extends StatelessWidget {
  const _ConfirmationView({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.gradientForest,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const Gap(40),
                      // Animated checkmark
                      const _AnimatedSuccessCheck(),
                      const Gap(28),
                      // Headline
                      Text(
                        'Votre voyage est confirmé !',
                        style: GoogleFonts.dmSerifDisplay(
                          fontSize: 28,
                          color: AppColors.textPrimary,
                          height: 1.2,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      )
                          .animate()
                          .fadeIn(duration: 500.ms, delay: 900.ms)
                          .slideY(
                            begin: 0.1,
                            curve: Curves.easeOut,
                          ),
                      const Gap(8),
                      Text(
                        'Bon voyage, Lucas ✨',
                        style: AppTypography.headlineSmall.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w400,
                        ),
                        textAlign: TextAlign.center,
                      )
                          .animate()
                          .fadeIn(duration: 500.ms, delay: 1100.ms),
                      const Gap(36),
                      // Ticket card
                      TicketCard(
                        booking: booking,
                        passengerName: 'Lucas Martin',
                        glassmorphism: true,
                      )
                          .animate()
                          .fadeIn(duration: 500.ms, delay: 1300.ms)
                          .slideY(
                            begin: 0.15,
                            curve: Curves.easeOutCubic,
                          ),
                      const Gap(32),
                      // Carbon card
                      const _CarbonCard(),
                      const Gap(24),
                    ],
                  ),
                ),
              ),
              // Bottom buttons
              _ConfirmationBottomButtons()
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 1600.ms),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Animated success checkmark ────────────────────────────────────────────────

class _AnimatedSuccessCheck extends StatefulWidget {
  const _AnimatedSuccessCheck();

  @override
  State<_AnimatedSuccessCheck> createState() => _AnimatedSuccessCheckState();
}

class _AnimatedSuccessCheckState extends State<_AnimatedSuccessCheck>
    with TickerProviderStateMixin {
  late final AnimationController _circleController;
  late final AnimationController _checkController;
  late final AnimationController _bounceController;

  late final Animation<double> _circleProgress;
  late final Animation<double> _checkProgress;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();

    _circleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _circleProgress = CurvedAnimation(
      parent: _circleController,
      curve: Curves.easeInOut,
    );
    _checkProgress = CurvedAnimation(
      parent: _checkController,
      curve: Curves.easeOut,
    );
    _scale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );

    // Sequence: circle draws (0ms) → check appears (700ms) → bounce (1100ms)
    _circleController.forward();
    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (mounted) _checkController.forward();
    });
    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) _bounceController.forward();
    });
  }

  @override
  void dispose() {
    _circleController.dispose();
    _checkController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _circleProgress,
        _checkProgress,
        _scale,
      ]),
      builder: (context, _) {
        return Transform.scale(
          scale: _bounceController.isAnimating || _bounceController.isCompleted
              ? _scale.value
              : 1.0,
          child: SizedBox(
            width: 96,
            height: 96,
            child: CustomPaint(
              painter: _SuccessCheckPainter(
                circleProgress: _circleProgress.value,
                checkProgress: _checkProgress.value,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SuccessCheckPainter extends CustomPainter {
  const _SuccessCheckPainter({
    required this.circleProgress,
    required this.checkProgress,
  });

  final double circleProgress;
  final double checkProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    // Background circle
    final bgPaint = Paint()
      ..color = AppColors.success.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    // Animated circle stroke
    final circlePaint = Paint()
      ..color = AppColors.success
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // start from top
      2 * math.pi * circleProgress,
      false,
      circlePaint,
    );

    // Animated check mark
    if (checkProgress > 0) {
      final checkPaint = Paint()
        ..color = AppColors.success
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      // Check path: two segments
      // First segment: down-left (25% of path)
      // Second segment: up-right (75% of path)
      final p1 = Offset(size.width * 0.27, size.height * 0.50);
      final p2 = Offset(size.width * 0.44, size.height * 0.66);
      final p3 = Offset(size.width * 0.73, size.height * 0.36);

      final totalLength = (p2 - p1).distance + (p3 - p2).distance;
      final seg1Length = (p2 - p1).distance;
      final drawn = checkProgress * totalLength;

      final path = Path();
      path.moveTo(p1.dx, p1.dy);

      if (drawn <= seg1Length) {
        final t = drawn / seg1Length;
        path.lineTo(
          p1.dx + (p2.dx - p1.dx) * t,
          p1.dy + (p2.dy - p1.dy) * t,
        );
      } else {
        path.lineTo(p2.dx, p2.dy);
        final remaining = drawn - seg1Length;
        final seg2Length = (p3 - p2).distance;
        final t = (remaining / seg2Length).clamp(0.0, 1.0);
        path.lineTo(
          p2.dx + (p3.dx - p2.dx) * t,
          p2.dy + (p3.dy - p2.dy) * t,
        );
      }

      canvas.drawPath(path, checkPaint);
    }
  }

  @override
  bool shouldRepaint(_SuccessCheckPainter oldDelegate) =>
      oldDelegate.circleProgress != circleProgress ||
      oldDelegate.checkProgress != checkProgress;
}

// ── Carbon tracker card ───────────────────────────────────────────────────────

class _CarbonCard extends StatelessWidget {
  const _CarbonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.success.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🌿', style: TextStyle(fontSize: 16)),
              const Gap(8),
              Text(
                'Impact environnemental',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const Gap(14),
          Row(
            children: [
              _CarbonStat(value: '34 kg', label: 'CO₂ vs voiture', icon: '🚗'),
              _CarbonStat(value: '5×', label: "moins qu'avion", icon: '✈️'),
              _CarbonStat(value: '≈ 2', label: 'arbres sauvés', icon: '🌱'),
            ],
          ),
          const Gap(12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              "En choisissant Velvet, vous avez économisé l'équivalent de 340 km en voiture.",
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.success.withValues(alpha: 0.90),
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 500.ms, delay: 1800.ms)
        .slideY(begin: 0.1, end: 0, duration: 500.ms, curve: Curves.easeOut);
  }
}

class _CarbonStat extends StatelessWidget {
  const _CarbonStat({
    required this.value,
    required this.label,
    required this.icon,
  });
  final String value;
  final String label;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const Gap(4),
          Text(
            value,
            style: AppTypography.headlineSmall.copyWith(
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: AppTypography.caption.copyWith(fontSize: 9),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ── Bottom buttons ────────────────────────────────────────────────────────────

class _ConfirmationBottomButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.deepForest.withValues(alpha: 0.6),
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.08),
            width: 1,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Apple Wallet button
          GestureDetector(
            onTap: () {},
            child: Container(
              width: double.infinity,
              height: 54,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.apple, color: Colors.white, size: 20),
                  const Gap(8),
                  Text(
                    'Ajouter à Apple Wallet',
                    style: GoogleFonts.dmSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Gap(10),
          // See trips button
          GestureDetector(
            onTap: () => context.go('/trips'),
            child: Container(
              width: double.infinity,
              height: 54,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Text(
                  'Voir mes voyages',
                  style: AppTypography.labelLarge.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Fallback (no booking state) ───────────────────────────────────────────────

class _ConfirmationFallback extends StatelessWidget {
  const _ConfirmationFallback();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
                size: 80,
              ),
              const Gap(24),
              Text(
                'Réservation confirmée !',
                style: AppTypography.headlineLarge,
                textAlign: TextAlign.center,
              ),
              const Gap(12),
              Text(
                'Votre billet est disponible dans Mes Voyages.',
                style: AppTypography.bodyLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const Gap(48),
              VelvetButton(
                label: 'Voir mes voyages',
                onPressed: () => context.go('/trips'),
                width: double.infinity,
              ),
              const Gap(12),
              VelvetButton(
                label: "Retour à l'accueil",
                onPressed: () => context.go('/home'),
                style: VelvetButtonStyle.ghost,
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
