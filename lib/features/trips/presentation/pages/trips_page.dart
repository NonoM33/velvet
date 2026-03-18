import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:velvet/core/extensions/date_extensions.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';
import 'package:velvet/core/widgets/velvet_button.dart';
import 'package:velvet/core/widgets/velvet_card.dart';
import 'package:velvet/features/trips/data/datasources/trips_datasource.dart';
import 'package:velvet/features/trips/domain/entities/trip.dart';
import 'package:velvet/features/trips/presentation/bloc/trips_bloc.dart';
import 'package:velvet/features/trips/presentation/bloc/trips_event.dart';
import 'package:velvet/features/trips/presentation/bloc/trips_state.dart';

class TripsPage extends StatelessWidget {
  const TripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TripsBloc(datasource: TripsMockDatasource())
        ..add(const TripsLoadRequested()),
      child: const _TripsView(),
    );
  }
}

class _TripsView extends StatefulWidget {
  const _TripsView();

  @override
  State<_TripsView> createState() => _TripsViewState();
}

class _TripsViewState extends State<_TripsView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceDark,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
              child: Text('Mes voyages', style: AppTypography.displaySmall)
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: -0.15, end: 0),
            ),
            const Gap(20),
            _TripsTabBar(controller: _tabController),
            const Gap(4),
            Expanded(
              child: BlocBuilder<TripsBloc, TripsState>(
                builder: (context, state) {
                  if (state is TripsLoading || state is TripsInitial) {
                    return const _TripsShimmer();
                  }
                  if (state is TripsError) {
                    return _TripsErrorView(message: state.message);
                  }
                  if (state is TripsLoaded) {
                    return TabBarView(
                      controller: _tabController,
                      children: [
                        _UpcomingTab(trips: state.upcoming),
                        _PastTab(trips: state.past),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Tab Bar ───────────────────────────────────────────────────────────────────

class _TripsTabBar extends StatelessWidget {
  const _TripsTabBar({required this.controller});
  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: TabBar(
          controller: controller,
          indicator: BoxDecoration(
            color: AppColors.surfaceCardHigh,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.velvetLilac.withValues(alpha: 0.35),
            ),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          labelStyle: AppTypography.labelLarge.copyWith(fontSize: 13),
          unselectedLabelStyle: AppTypography.labelLarge.copyWith(
            fontSize: 13,
            color: AppColors.textMuted,
          ),
          labelColor: AppColors.textPrimary,
          unselectedLabelColor: AppColors.textMuted,
          padding: const EdgeInsets.all(3),
          tabs: const [
            Tab(text: 'À venir'),
            Tab(text: 'Passés'),
          ],
        ),
      ),
    );
  }
}

// ── Upcoming Tab ──────────────────────────────────────────────────────────────

class _UpcomingTab extends StatelessWidget {
  const _UpcomingTab({required this.trips});
  final List<Trip> trips;

  @override
  Widget build(BuildContext context) {
    if (trips.isEmpty) {
      return const _EmptyUpcoming();
    }

    final now = DateTime.now();
    final featuredIndex = trips.indexWhere(
      (t) => t.departureTime.difference(now).inMinutes <= 180,
    );
    final featured = featuredIndex >= 0 ? trips[featuredIndex] : null;
    final regularTrips =
        featuredIndex >= 0 ? trips.where((t) => t != featured).toList() : trips;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      children: [
        if (featured != null) ...[
          _FeaturedTripCard(trip: featured),
          const Gap(20),
        ],
        if (regularTrips.isNotEmpty) ...[
          if (featured != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Prochains voyages',
                style: AppTypography.labelMedium.copyWith(
                  letterSpacing: 1.0,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ...regularTrips.asMap().entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _TripCard(trip: entry.value)
                      .animate()
                      .fadeIn(
                        delay: Duration(milliseconds: 80 * entry.key),
                        duration: 350.ms,
                      )
                      .slideY(begin: 0.12, end: 0),
                ),
              ),
        ],
      ],
    );
  }
}

// ── Past Tab ──────────────────────────────────────────────────────────────────

class _PastTab extends StatelessWidget {
  const _PastTab({required this.trips});
  final List<Trip> trips;

  @override
  Widget build(BuildContext context) {
    if (trips.isEmpty) {
      return Center(
        child: Text(
          'Aucun voyage passé',
          style: AppTypography.bodyMedium,
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      children: trips.asMap().entries.map(
        (entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _PastTripCard(trip: entry.value)
                .animate()
                .fadeIn(
                  delay: Duration(milliseconds: 60 * entry.key),
                  duration: 350.ms,
                )
                .slideY(begin: 0.10, end: 0),
          );
        },
      ).toList(),
    );
  }
}

// ── Featured Card ─────────────────────────────────────────────────────────────

class _FeaturedTripCard extends StatefulWidget {
  const _FeaturedTripCard({required this.trip});
  final Trip trip;

  @override
  State<_FeaturedTripCard> createState() => _FeaturedTripCardState();
}

class _FeaturedTripCardState extends State<_FeaturedTripCard> {
  late Timer _timer;
  late Duration _timeUntil;

  @override
  void initState() {
    super.initState();
    _timeUntil = widget.trip.departureTime.difference(DateTime.now());
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) {
        setState(() {
          _timeUntil = widget.trip.departureTime.difference(DateTime.now());
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _countdownLabel {
    if (_timeUntil.isNegative) return 'En cours';
    final h = _timeUntil.inHours;
    final m = _timeUntil.inMinutes.remainder(60);
    if (h == 0) return 'Dans ${m}min';
    if (m == 0) return 'Dans ${h}h';
    return 'Dans ${h}h${m.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    final duration = trip.duration;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        context.push('/trip/${trip.id}');
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.forestGreen, AppColors.deepForest],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.velvetLilac.withValues(alpha: 0.25),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepForest.withValues(alpha: 0.6),
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Countdown badge
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.velvetLilac.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.velvetLilac.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🚄', style: TextStyle(fontSize: 12)),
                        const Gap(6),
                        Text(
                          _countdownLabel,
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.velvetLilac,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      trip.status.label,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(20),

              // Departure station
              Text(
                trip.departureStation,
                style: AppTypography.headlineMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const Gap(12),

              // Route line
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    trip.departureTime.time,
                    style: AppTypography.priceLarge.copyWith(fontSize: 28),
                  ),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              height: 1,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.velvetLilac
                                        .withValues(alpha: 0.5),
                                    AppColors.velvetLilac,
                                    AppColors.velvetLilac
                                        .withValues(alpha: 0.5),
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.deepForest,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                duration.travelDuration,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.velvetLilac,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Gap(12),
                  Text(
                    trip.arrivalTime.time,
                    style: AppTypography.priceLarge.copyWith(fontSize: 28),
                  ),
                ],
              ),
              const Gap(12),

              // Arrival station
              Text(
                trip.arrivalStation,
                style: AppTypography.headlineMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const Gap(20),

              // Seat info
              Row(
                children: [
                  const Icon(
                    Icons.event_seat_outlined,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const Gap(6),
                  Text(
                    'Wagon ${trip.wagon} · Siège ${trip.seatNumber} · Fenêtre',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const Gap(20),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: VelvetButton(
                      label: 'Voir le billet',
                      onPressed: () => context.push('/trip/${trip.id}'),
                      height: 44,
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: VelvetButton(
                      label: 'Partager',
                      onPressed: () => HapticFeedback.lightImpact(),
                      style: VelvetButtonStyle.secondary,
                      height: 44,
                      icon: const Icon(
                        Icons.share_outlined,
                        size: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      )
          .animate()
          .fadeIn(duration: 500.ms, curve: Curves.easeOut)
          .slideY(begin: 0.08, end: 0, duration: 500.ms, curve: Curves.easeOut)
          .scale(
            begin: const Offset(0.97, 0.97),
            end: const Offset(1.0, 1.0),
            duration: 500.ms,
            curve: Curves.easeOut,
          ),
    );
  }
}

// ── Regular Trip Card ─────────────────────────────────────────────────────────

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip});
  final Trip trip;

  Color get _statusColor {
    switch (trip.status) {
      case TripStatus.confirmed:
        return AppColors.success;
      case TripStatus.delayed:
        return AppColors.warning;
      case TripStatus.cancelled:
        return AppColors.error;
      case TripStatus.completed:
        return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel =
        DateFormat('EEE d MMM', 'fr_FR').format(trip.departureTime);

    return VelvetCard(
      onTap: () {
        HapticFeedback.selectionClick();
        context.push('/trip/${trip.id}');
      },
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${dateLabel.substring(0, 1).toUpperCase()}${dateLabel.substring(1)} · ${trip.departureTime.time}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
                const Gap(6),
                Text(
                  '${trip.departureStation.split(' ').first} → ${trip.arrivalStation.split(' ').first}',
                  style: AppTypography.headlineSmall.copyWith(fontSize: 16),
                ),
                const Gap(6),
                Row(
                  children: [
                    const Icon(
                      Icons.event_seat_outlined,
                      size: 12,
                      color: AppColors.textMuted,
                    ),
                    const Gap(4),
                    Text(
                      'Wagon ${trip.wagon} · Siège ${trip.seatNumber}',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    trip.status.label,
                    style: AppTypography.labelSmall.copyWith(
                      color: _statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Gap(4),
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 13,
                    color: _statusColor,
                  ),
                ],
              ),
              const Gap(12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${trip.price.toStringAsFixed(2).replaceAll('.', ',')} €',
                    style: AppTypography.priceSmall.copyWith(fontSize: 14),
                  ),
                  const Gap(4),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 12,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Past Trip Card ────────────────────────────────────────────────────────────

class _PastTripCard extends StatelessWidget {
  const _PastTripCard({required this.trip});
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final dateLabel =
        DateFormat('EEE d MMM', 'fr_FR').format(trip.departureTime);

    return VelvetCard(
      onTap: () {
        HapticFeedback.selectionClick();
        context.push('/trip/${trip.id}');
      },
      padding: const EdgeInsets.all(18),
      backgroundColor: AppColors.surfaceCard.withValues(alpha: 0.7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${dateLabel.substring(0, 1).toUpperCase()}${dateLabel.substring(1)} · ${trip.departureTime.time}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                    const Gap(6),
                    Text(
                      '${trip.departureStation.split(' ').first} → ${trip.arrivalStation.split(' ').first}',
                      style: AppTypography.headlineSmall.copyWith(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Gap(6),
                    Text(
                      'Wagon ${trip.wagon} · Siège ${trip.seatNumber}',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Terminé',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  const Gap(12),
                  Text(
                    '${trip.price.toStringAsFixed(2).replaceAll('.', ',')} €',
                    style: AppTypography.priceSmall.copyWith(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Gap(14),
          Container(
            height: 1,
            color: AppColors.surfaceBorder,
          ),
          const Gap(12),
          GestureDetector(
            onTap: () => HapticFeedback.lightImpact(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.refresh_rounded,
                  size: 14,
                  color: AppColors.velvetLilac,
                ),
                const Gap(6),
                Text(
                  'Renouveler',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.velvetLilac,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(4),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 13,
                  color: AppColors.velvetLilac,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyUpcoming extends StatelessWidget {
  const _EmptyUpcoming();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceCardHigh,
                border: Border.all(color: AppColors.surfaceBorder, width: 2),
              ),
              child: const Center(
                child: Text('🚄', style: TextStyle(fontSize: 40)),
              ),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .moveY(
                  begin: 0,
                  end: -8,
                  duration: 2000.ms,
                  curve: Curves.easeInOut,
                ),
            const Gap(24),
            Text(
              'Aucun voyage à venir',
              style: AppTypography.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const Gap(8),
            Text(
              'Votre prochaine aventure\ncommence ici',
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const Gap(32),
            VelvetButton(
              label: 'Réserver mon premier voyage',
              onPressed: () => context.go('/home'),
              style: VelvetButtonStyle.lilac,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shimmer Loading ───────────────────────────────────────────────────────────

class _TripsShimmer extends StatelessWidget {
  const _TripsShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      children: [
        _ShimmerBox(height: 260, borderRadius: 24),
        const Gap(20),
        _ShimmerBox(height: 90),
        const Gap(12),
        _ShimmerBox(height: 90),
      ],
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({required this.height, this.borderRadius = 16});
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .shimmer(
          duration: 1200.ms,
          color: AppColors.surfaceCardHigh.withValues(alpha: 0.6),
        );
  }
}

// ── Error View ────────────────────────────────────────────────────────────────

class _TripsErrorView extends StatelessWidget {
  const _TripsErrorView({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.error, size: 48),
          const Gap(16),
          Text('Une erreur est survenue', style: AppTypography.headlineSmall),
          const Gap(8),
          Text(message,
              style: AppTypography.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
