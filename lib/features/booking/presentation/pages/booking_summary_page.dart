import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';
import 'package:velvet/core/widgets/velvet_button.dart';
import 'package:velvet/features/booking/domain/entities/booking.dart';
import 'package:velvet/features/booking/presentation/bloc/booking_bloc.dart';

class BookingSummaryPage extends StatelessWidget {
  const BookingSummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingBloc, BookingState>(
      builder: (context, state) {
        Seat? seat;
        String trainId = '';

        if (state is BookingInProgress) {
          seat = state.pendingSeat;
          trainId = state.trainId;
        }

        return Scaffold(
          backgroundColor: AppColors.surfaceDark,
          appBar: AppBar(
            backgroundColor: AppColors.surfaceDark,
            title: Text('Récapitulatif', style: AppTypography.headlineSmall),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.pop(),
            ),
          ),
          body: seat != null
              ? _SummaryContent(seat: seat, trainId: trainId)
              : const Center(
                  child: Text('Aucune sélection en cours.'),
                ),
          bottomNavigationBar: seat != null
              ? _SummaryBottomBar(seat: seat)
              : const SizedBox.shrink(),
        );
      },
    );
  }
}

class _SummaryContent extends StatelessWidget {
  const _SummaryContent({required this.seat, required this.trainId});

  final Seat seat;
  final String trainId;

  double get price => seat.type == SeatType.first ? 89.00 : 45.00;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _JourneyCard(seat: seat).animate().fadeIn(duration: 300.ms).slideY(
                begin: 0.05,
                curve: Curves.easeOut,
              ),
          const Gap(16),
          _PassengerCard().animate().fadeIn(duration: 300.ms, delay: 100.ms).slideY(
                begin: 0.05,
                curve: Curves.easeOut,
              ),
          const Gap(16),
          _PriceBreakdown(price: price).animate().fadeIn(
                duration: 300.ms,
                delay: 200.ms,
              ).slideY(begin: 0.05, curve: Curves.easeOut),
          const Gap(100),
        ],
      ),
    );
  }
}

// ── Journey card ──────────────────────────────────────────────────────────────

class _JourneyCard extends StatelessWidget {
  const _JourneyCard({required this.seat});

  final Seat seat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.gradientCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Train header
          Row(
            children: [
              _TrainBadge(),
              const Gap(10),
              Text(
                'TGV 8543',
                style: AppTypography.labelMedium,
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const Gap(5),
                    Text(
                      'Ponctualité 97 %',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.success,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Gap(20),

          // Time row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '07:15',
                    style: AppTypography.displaySmall,
                  ),
                  Text(
                    'Paris Montparnasse',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      Text(
                        '2h10',
                        style: AppTypography.labelSmall,
                        textAlign: TextAlign.center,
                      ),
                      const Gap(4),
                      Row(
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.textMuted,
                                width: 1.5,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 1,
                              color: AppColors.surfaceBorder,
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 12,
                            color: AppColors.textMuted,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '09:25',
                    style: AppTypography.displaySmall,
                  ),
                  Text(
                    'Bordeaux Saint-Jean',
                    style: AppTypography.bodySmall,
                    textAlign: TextAlign.end,
                  ),
                ],
              ),
            ],
          ),
          const Gap(16),

          // Seat info
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceCardHigh,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.airline_seat_recline_normal_rounded,
                  size: 16,
                  color: AppColors.textMuted,
                ),
                const Gap(8),
                Text(
                  'Wagon ${seat.wagon} · Siège ${seat.seatNumber}',
                  style: AppTypography.labelMedium,
                ),
                if (seat.isWindow) ...[
                  const Gap(4),
                  Text('· Fenêtre', style: AppTypography.bodySmall),
                ],
                if (seat.hasUSB) ...[
                  const Gap(4),
                  const Icon(Icons.usb_rounded,
                      size: 12, color: AppColors.textMuted),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrainBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: AppColors.velvetLilac.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.velvetLilac.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: Text(
          'V',
          style: AppTypography.headlineSmall.copyWith(
            color: AppColors.velvetLilac,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}

// ── Passenger card ────────────────────────────────────────────────────────────

class _PassengerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceBorder, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceCardHigh,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surfaceBorder, width: 1),
            ),
            child: const Center(
              child: Text(
                'LM',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Lucas Martin', style: AppTypography.labelLarge),
                Text(
                  'lucas@email.com',
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {},
            child: Text(
              'Modifier',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.velvetLilac,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Price breakdown ───────────────────────────────────────────────────────────

class _PriceBreakdown extends StatelessWidget {
  const _PriceBreakdown({required this.price});

  final double price;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceBorder, width: 1),
      ),
      child: Column(
        children: [
          _PriceLine(
            label: price >= 80
                ? 'Billet 1ère classe'
                : 'Billet 2ème classe',
            amount: price,
          ),
          const Gap(10),
          _PriceLine(label: 'Frais de service', amount: 0.00),
          const Gap(14),
          const Divider(color: AppColors.surfaceBorder, thickness: 1),
          const Gap(14),
          Row(
            children: [
              Text('Total TTC', style: AppTypography.headlineSmall),
              const Spacer(),
              Text(
                '${price.toStringAsFixed(2).replaceAll('.', ',')} €',
                style: AppTypography.priceMedium.copyWith(
                  color: AppColors.velvetLilac,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  const _PriceLine({required this.label, required this.amount});

  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppTypography.bodyMedium),
        const Spacer(),
        Text(
          '${amount.toStringAsFixed(2).replaceAll('.', ',')} €',
          style: AppTypography.labelLarge.copyWith(
            color: amount == 0 ? AppColors.textMuted : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ── Bottom bar ────────────────────────────────────────────────────────────────

class _SummaryBottomBar extends StatelessWidget {
  const _SummaryBottomBar({required this.seat});

  final Seat seat;

  double get price => seat.type == SeatType.first ? 89.00 : 45.00;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        border: Border(
          top: BorderSide(color: AppColors.surfaceBorder, width: 1),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VelvetButton(
            label:
                'Payer ${price.toStringAsFixed(2).replaceAll('.', ',')} € →',
            style: VelvetButtonStyle.primary,
            onPressed: () => context.push('/booking/payment'),
            width: double.infinity,
          ),
          const Gap(10),
          GestureDetector(
            onTap: () => context.push('/booking/payment'),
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
                    'Pay',
                    style: AppTypography.labelLarge.copyWith(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w300,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
