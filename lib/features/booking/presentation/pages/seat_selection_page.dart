import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';
import 'package:velvet/core/widgets/velvet_button.dart';
import 'package:velvet/features/booking/domain/entities/booking.dart';
import 'package:velvet/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:velvet/features/booking/presentation/widgets/seat_widget.dart';

class SeatSelectionPage extends StatefulWidget {
  const SeatSelectionPage({
    super.key,
    this.trainId = 'tgv-8543',
  });

  final String trainId;

  @override
  State<SeatSelectionPage> createState() => _SeatSelectionPageState();
}

class _SeatSelectionPageState extends State<SeatSelectionPage> {
  @override
  void initState() {
    super.initState();
    // Kick off wagon map loading on first frame so the BlocProvider from the
    // ShellRoute is already in the widget tree when we dispatch the event.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context
            .read<BookingBloc>()
            .add(SeatSelectionStarted(trainId: widget.trainId));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const _SeatSelectionView();
  }
}

class _SeatSelectionView extends StatelessWidget {
  const _SeatSelectionView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BookingBloc, BookingState>(
      listener: (context, state) {
        if (state is BookingInProgress) {
          context.push('/booking/summary');
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.surfaceDark,
          appBar: _buildAppBar(context),
          body: _buildBody(context, state),
          bottomNavigationBar: _buildBottomBar(context, state),
        );
      },
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surfaceDark,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Choix du siège', style: AppTypography.headlineSmall),
          Text(
            'Paris → Bordeaux',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
      titleSpacing: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => context.pop(),
      ),
    );
  }

  Widget _buildBody(BuildContext context, BookingState state) {
    if (state is WagonMapLoading) {
      return _SeatMapSkeleton();
    }
    if (state is WagonMapLoaded) {
      return _SeatMapContent(state: state);
    }
    if (state is BookingError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppColors.error,
              ),
              const Gap(16),
              Text(state.message, style: AppTypography.bodyMedium),
              const Gap(24),
              VelvetButton(
                label: 'Réessayer',
                onPressed: () => context
                    .read<BookingBloc>()
                    .add(const SeatSelectionStarted(trainId: 'tgv-8543')),
              ),
            ],
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildBottomBar(BuildContext context, BookingState state) {
    if (state is! WagonMapLoaded) return const SizedBox.shrink();

    final seat = state.selectedSeat;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        border: const Border(
          top: BorderSide(color: AppColors.surfaceBorder, width: 1),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      child: Row(
        children: [
          Expanded(
            child: seat != null
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Siège ${seat.seatNumber}',
                        style: AppTypography.headlineSmall,
                      ),
                      Text(
                        '${seat.isWindow ? 'Fenêtre' : 'Couloir'} · Wagon ${seat.wagon}',
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  )
                    .animate()
                    .fadeIn(duration: 200.ms)
                    .slideX(begin: -0.1, curve: Curves.easeOut)
                : Text(
                    'Sélectionnez un siège',
                    style: AppTypography.bodyMedium,
                  ),
          ),
          const Gap(16),
          VelvetButton(
            label: 'Confirmer →',
            style: VelvetButtonStyle.lilac,
            onPressed: seat != null
                ? () => context
                    .read<BookingBloc>()
                    .add(const BookingConfirmed())
                : null,
            width: 140,
            height: 50,
          ),
        ],
      ),
    );
  }
}

// ── Seat map content ──────────────────────────────────────────────────────────

class _SeatMapContent extends StatelessWidget {
  const _SeatMapContent({required this.state});

  final WagonMapLoaded state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Wagon tabs
        _WagonTabBar(
          wagonCount: state.wagons.length,
          selectedIndex: state.selectedWagon,
          onWagonSelected: (i) =>
              context.read<BookingBloc>().add(WagonChanged(wagonIndex: i)),
        ),

        // Scrollable content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Gap(16),

                // AI suggestion banner
                _AISuggestionBanner(wagons: state.wagons),

                // Filters
                _SeatFilters(activeFilters: state.activeFilters),
                const Gap(20),

                // Wagon visualization
                _WagonVisualization(state: state),
                const Gap(16),

                // Legend
                const _SeatLegend(),
                const Gap(100),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Wagon tab bar ─────────────────────────────────────────────────────────────

class _WagonTabBar extends StatelessWidget {
  const _WagonTabBar({
    required this.wagonCount,
    required this.selectedIndex,
    required this.onWagonSelected,
  });

  final int wagonCount;
  final int selectedIndex;
  final ValueChanged<int> onWagonSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        border: Border(
          bottom: BorderSide(color: AppColors.surfaceBorder, width: 1),
        ),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: wagonCount,
        itemBuilder: (context, i) {
          final isSelected = i == selectedIndex;
          return GestureDetector(
            onTap: () => onWagonSelected(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.velvetLilac.withValues(alpha: 0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppColors.velvetLilac.withValues(alpha: 0.5)
                      : AppColors.surfaceBorder,
                  width: 1,
                ),
              ),
              child: Text(
                'Wagon ${i + 1}',
                style: AppTypography.labelMedium.copyWith(
                  color: isSelected
                      ? AppColors.velvetLilac
                      : AppColors.textMuted,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── AI suggestion banner ──────────────────────────────────────────────────────

class _AISuggestionBanner extends StatelessWidget {
  const _AISuggestionBanner({required this.wagons});

  final List<List<Seat>> wagons;

  Seat? get _aiSeat {
    for (final wagon in wagons) {
      for (final seat in wagon) {
        if (seat.isAISuggested && !seat.isOccupied) return seat;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final seat = _aiSeat;
    if (seat == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.velvetLilac.withValues(alpha: 0.15),
            AppColors.velvetLilac.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.velvetLilac.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Text(
            '✦',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.velvetLilac,
            ),
          ),
          const Gap(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Votre siège habituel',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.velvetLilac,
                  ),
                ),
                Text(
                  'Siège ${seat.seatNumber} — disponible',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.velvetLilac.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<BookingBloc>().add(SeatSelected(seat: seat));
              // Switch to wagon 2 (index 1)
              context
                  .read<BookingBloc>()
                  .add(const WagonChanged(wagonIndex: 1));
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.velvetLilac,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            ),
            child: Text(
              'Choisir ${seat.seatNumber}',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.velvetLilac,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, delay: 200.ms)
        .slideY(begin: -0.1, curve: Curves.easeOut);
  }
}

// ── Seat filters ──────────────────────────────────────────────────────────────

class _SeatFilters extends StatelessWidget {
  const _SeatFilters({required this.activeFilters});

  final Set<SeatFilter> activeFilters;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Filtres :',
          style: AppTypography.bodySmall,
        ),
        const Gap(10),
        _FilterChip(
          label: 'Fenêtre',
          icon: Icons.window_rounded,
          isActive: activeFilters.contains(SeatFilter.window),
          onTap: () => context
              .read<BookingBloc>()
              .add(const SeatFilterToggled(filter: SeatFilter.window)),
        ),
        const Gap(8),
        _FilterChip(
          label: 'Couloir',
          icon: Icons.swap_horiz_rounded,
          isActive: activeFilters.contains(SeatFilter.aisle),
          onTap: () => context
              .read<BookingBloc>()
              .add(const SeatFilterToggled(filter: SeatFilter.aisle)),
        ),
        const Gap(8),
        _FilterChip(
          label: 'USB',
          icon: Icons.usb_rounded,
          isActive: activeFilters.contains(SeatFilter.usb),
          onTap: () => context
              .read<BookingBloc>()
              .add(const SeatFilterToggled(filter: SeatFilter.usb)),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.velvetLilac.withValues(alpha: 0.15)
              : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? AppColors.velvetLilac.withValues(alpha: 0.5)
                : AppColors.surfaceBorder,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: isActive ? AppColors.velvetLilac : AppColors.textMuted,
            ),
            const Gap(4),
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: isActive ? AppColors.velvetLilac : AppColors.textMuted,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Wagon visualization ───────────────────────────────────────────────────────

class _WagonVisualization extends StatelessWidget {
  const _WagonVisualization({required this.state});

  final WagonMapLoaded state;

  @override
  Widget build(BuildContext context) {
    final seats = state.currentWagonSeats;

    // Seats are ordered A, B, C, D per row, 15 rows = 60 seats
    // Layout: [A][B] aisle [C][D] with row number on the left
    const rows = 15;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceBorder, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Column header labels
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                const SizedBox(width: 28), // row number space
                _ColLabel('A'),
                const Gap(4),
                _ColLabel('B'),
                const SizedBox(width: 20), // aisle
                _ColLabel('C'),
                const Gap(4),
                _ColLabel('D'),
              ],
            ),
          ),
          // Rows
          ...List.generate(rows, (rowIndex) {
            final row = rowIndex + 1;
            final rowSeats = seats.where((s) {
              final num = int.tryParse(
                    s.seatNumber.substring(0, s.seatNumber.length - 1),
                  ) ??
                  0;
              return num == row;
            }).toList()
              ..sort((a, b) => a.seatNumber.compareTo(b.seatNumber));

            if (rowSeats.length != 4) return const SizedBox.shrink();

            final seatA = rowSeats[0];
            final seatB = rowSeats[1];
            final seatC = rowSeats[2];
            final seatD = rowSeats[3];

            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  // Row number
                  SizedBox(
                    width: 28,
                    child: Text(
                      '$row',
                      style: AppTypography.labelSmall.copyWith(fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  // Seat A (window)
                  _buildSeat(context, seatA, state),
                  const Gap(4),
                  // Seat B (aisle)
                  _buildSeat(context, seatB, state),
                  // Aisle
                  const SizedBox(width: 20),
                  // Seat C (aisle)
                  _buildSeat(context, seatC, state),
                  const Gap(4),
                  // Seat D (window)
                  _buildSeat(context, seatD, state),
                ],
              ),
            );
          }),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms, delay: 100.ms);
  }

  Widget _buildSeat(
    BuildContext context,
    Seat seat,
    WagonMapLoaded state,
  ) {
    final isSelected = state.selectedSeat == seat;
    final isDimmed =
        state.activeFilters.isNotEmpty && !state.seatMatchesFilters(seat);

    return SeatWidget(
      seat: seat,
      isSelected: isSelected,
      isDimmed: isDimmed && !isSelected,
      onTap: () => context.read<BookingBloc>().add(SeatSelected(seat: seat)),
    );
  }
}

class _ColLabel extends StatelessWidget {
  const _ColLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(fontSize: 10),
        textAlign: TextAlign.center,
      ),
    );
  }
}

// ── Legend ────────────────────────────────────────────────────────────────────

class _SeatLegend extends StatelessWidget {
  const _SeatLegend();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _LegendItem(
          color: AppColors.surfaceCard,
          borderColor: AppColors.surfaceBorder,
          label: 'Libre',
        ),
        const Gap(16),
        _LegendItem(
          color: AppColors.surfaceCardHigh,
          borderColor: AppColors.surfaceBorder.withValues(alpha: 0.5),
          label: 'Occupé',
          hasCircle: true,
        ),
        const Gap(16),
        _LegendItem(
          color: AppColors.velvetLilac,
          borderColor: AppColors.velvetLilac,
          label: 'Sélectionné',
          hasCheck: true,
        ),
        const Gap(16),
        _LegendItem(
          color: AppColors.velvetLilac.withValues(alpha: 0.08),
          borderColor: AppColors.velvetLilac.withValues(alpha: 0.7),
          label: 'Habituel',
          hasStar: true,
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.borderColor,
    required this.label,
    this.hasCircle = false,
    this.hasCheck = false,
    this.hasStar = false,
  });

  final Color color;
  final Color borderColor;
  final String label;
  final bool hasCircle;
  final bool hasCheck;
  final bool hasStar;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Center(
            child: hasCheck
                ? const Icon(Icons.check_rounded,
                    size: 10, color: AppColors.deepForest)
                : hasStar
                    ? Text('✦',
                        style: TextStyle(
                            fontSize: 8, color: AppColors.velvetLilac))
                    : hasCircle
                        ? Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: AppColors.textMuted.withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                            ),
                          )
                        : null,
          ),
        ),
        const Gap(4),
        Text(label, style: AppTypography.bodySmall.copyWith(fontSize: 10)),
      ],
    );
  }
}

// ── Skeleton loader ───────────────────────────────────────────────────────────

class _SeatMapSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceCard,
      highlightColor: AppColors.surfaceCardHigh,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tabs skeleton
            Row(
              children: List.generate(
                5,
                (i) => Container(
                  width: 80,
                  height: 32,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
            const Gap(16),
            // Banner skeleton
            Container(
              height: 64,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            const Gap(16),
            // Seat grid skeleton
            Container(
              height: 340,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
