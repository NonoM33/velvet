import 'dart:async';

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

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  int _selectedCardIndex = 0;
  int _secondsLeft = 525; // 08:45
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft > 0) _secondsLeft--;
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _timerDisplay {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  bool get _isUrgent => _secondsLeft < 120;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BookingBloc, BookingState>(
      listener: (context, state) {
        if (state is BookingSuccess) {
          context.go('/booking/confirmation');
        }
      },
      builder: (context, state) {
        Seat? seat;
        if (state is BookingInProgress) seat = state.pendingSeat;

        final price =
            seat?.type == SeatType.first ? 89.00 : 45.00;
        final isProcessing = state is! BookingInProgress &&
            state is! WagonMapLoaded &&
            state is! BookingError;

        return Scaffold(
          backgroundColor: AppColors.surfaceDark,
          appBar: AppBar(
            backgroundColor: AppColors.surfaceDark,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Paiement', style: AppTypography.headlineSmall),
                Row(
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 12,
                      color:
                          _isUrgent ? AppColors.warning : AppColors.textMuted,
                    ),
                    const Gap(4),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 300),
                      style: AppTypography.bodySmall.copyWith(
                        color: _isUrgent
                            ? AppColors.warning
                            : AppColors.textMuted,
                        fontSize: 11,
                      ),
                      child: Text(
                        'Votre sélection expire dans $_timerDisplay',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            titleSpacing: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.pop(),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(title: 'Payer avec'),
                const Gap(12),
                _QuickPayButtons(price: price),
                const Gap(24),
                _SectionTitle(title: 'Cartes enregistrées'),
                const Gap(12),
                _SavedCards(
                  selectedIndex: _selectedCardIndex,
                  onSelect: (i) =>
                      setState(() => _selectedCardIndex = i),
                ),
                const Gap(16),
                _AddCardButton(),
                const Gap(24),
                const _SecurityBadge(),
                const Gap(100),
              ],
            ),
          ),
          bottomNavigationBar: _PaymentBottomBar(
            price: price,
            isProcessing: isProcessing,
            onPay: () =>
                context.read<BookingBloc>().add(const PaymentSubmitted()),
          ),
        );
      },
    );
  }
}

// ── Section title ─────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTypography.labelLarge.copyWith(
        color: AppColors.textMuted,
        letterSpacing: 0.5,
      ),
    );
  }
}

// ── Quick pay buttons ─────────────────────────────────────────────────────────

class _QuickPayButtons extends StatelessWidget {
  const _QuickPayButtons({required this.price});

  final double price;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickPayTile(
            icon: Icons.apple,
            label: 'Apple Pay',
            color: Colors.black,
            onTap: () {},
          ),
        ),
        const Gap(12),
        Expanded(
          child: _QuickPayTile(
            icon: Icons.g_mobiledata_rounded,
            label: 'Google Pay',
            color: const Color(0xFF4285F4),
            onTap: () {},
          ),
        ),
      ],
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05);
  }
}

class _QuickPayTile extends StatelessWidget {
  const _QuickPayTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const Gap(6),
            Text(
              label,
              style: AppTypography.labelLarge.copyWith(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Saved cards ───────────────────────────────────────────────────────────────

class _CardData {
  const _CardData({
    required this.type,
    required this.last4,
    required this.expiry,
  });

  final String type;
  final String last4;
  final String expiry;
}

const _mockCards = [
  _CardData(type: 'Visa', last4: '4291', expiry: '08/27'),
  _CardData(type: 'Mastercard', last4: '8104', expiry: '03/26'),
];

class _SavedCards extends StatelessWidget {
  const _SavedCards({
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(_mockCards.length, (i) {
        final card = _mockCards[i];
        final isSelected = i == selectedIndex;

        return GestureDetector(
          onTap: () => onSelect(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: EdgeInsets.only(
                bottom: i < _mockCards.length - 1 ? 10 : 0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.velvetLilac.withValues(alpha: 0.08)
                  : AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? AppColors.velvetLilac.withValues(alpha: 0.5)
                    : AppColors.surfaceBorder,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCardHigh,
                    borderRadius: BorderRadius.circular(6),
                    border:
                        Border.all(color: AppColors.surfaceBorder),
                  ),
                  child: Center(
                    child: Text(
                      card.type == 'Visa' ? 'VISA' : 'MC',
                      style: AppTypography.labelSmall.copyWith(
                        color: card.type == 'Visa'
                            ? const Color(0xFF1A1F71)
                            : const Color(0xFFEB001B),
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                const Gap(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${card.type} •••• ${card.last4}',
                        style: AppTypography.labelLarge,
                      ),
                      Text(
                        'Expire ${card.expiry}',
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? AppColors.velvetLilac
                        : Colors.transparent,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.velvetLilac
                          : AppColors.surfaceBorder,
                      width: 1.5,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(
                          Icons.check_rounded,
                          size: 12,
                          color: AppColors.deepForest,
                        )
                      : null,
                ),
              ],
            ),
          ),
        )
            .animate()
            .fadeIn(duration: 300.ms, delay: (i * 80).ms)
            .slideX(begin: 0.05, curve: Curves.easeOut);
      }),
    );
  }
}

// ── Add card button ───────────────────────────────────────────────────────────

class _AddCardButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.surfaceBorder,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surfaceCardHigh,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
            const Gap(14),
            Text(
              'Ajouter une carte',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Security badge ────────────────────────────────────────────────────────────

class _SecurityBadge extends StatelessWidget {
  const _SecurityBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.success.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.lock_outline_rounded,
            size: 14,
            color: AppColors.success,
          ),
          const Gap(8),
          Text(
            'Paiement sécurisé SSL · PCI DSS',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.success,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bottom bar ────────────────────────────────────────────────────────────────

class _PaymentBottomBar extends StatelessWidget {
  const _PaymentBottomBar({
    required this.price,
    required this.isProcessing,
    required this.onPay,
  });

  final double price;
  final bool isProcessing;
  final VoidCallback onPay;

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
      child: VelvetButton(
        label:
            'Confirmer — ${price.toStringAsFixed(2).replaceAll('.', ',')} €',
        style: VelvetButtonStyle.primary,
        isLoading: isProcessing,
        onPressed: onPay,
        width: double.infinity,
      ),
    );
  }
}
