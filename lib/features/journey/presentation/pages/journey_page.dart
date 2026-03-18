import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:velvet/core/extensions/date_extensions.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';
import 'package:velvet/core/widgets/ai_badge.dart';
import 'package:velvet/core/widgets/velvet_button.dart';
import 'package:velvet/core/widgets/velvet_card.dart';
import 'package:velvet/features/journey/domain/entities/live_journey.dart';

class JourneyPage extends StatelessWidget {
  const JourneyPage({super.key});

  // Simulate an active journey with mock data
  static LiveJourney _mockJourney() {
    final now = DateTime.now();
    return LiveJourney(
      trainId: 'TGV-8545',
      trainNumber: 'TGV 8545',
      departureStation: 'Paris Montparnasse',
      arrivalStation: 'Bordeaux Saint-Jean',
      departureTime: now.subtract(const Duration(hours: 1, minutes: 38)),
      scheduledArrival: now.add(const Duration(minutes: 25)),
      progressPercent: 0.45,
      estimatedArrival: now.add(const Duration(minutes: 39)),
      delayMinutes: 14,
      aiConfidence: 0.87,
      nextStation: '',
      wagonCrowds: const [
        WagonCrowd(wagon: 1, occupancyRate: 0.75),
        WagonCrowd(wagon: 2, occupancyRate: 0.50),
        WagonCrowd(wagon: 3, occupancyRate: 0.25),
        WagonCrowd(wagon: 4, occupancyRate: 0.95),
        WagonCrowd(wagon: 5, occupancyRate: 0.38),
      ],
      wifiStatus: WifiStatus.excellent,
      restaurationOpen: true,
      outletsAvailable: true,
    );
  }

  // Toggle this to test the empty state
  static const _hasActiveJourney = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceDark,
      body: SafeArea(
        child: _hasActiveJourney
            ? _ActiveJourneyView(journey: _mockJourney())
            : const _NoJourneyView(),
      ),
    );
  }
}

// ── No Journey View ───────────────────────────────────────────────────────────

class _NoJourneyView extends StatelessWidget {
  const _NoJourneyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🚄', style: TextStyle(fontSize: 72))
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .moveX(
                  begin: -6,
                  end: 6,
                  duration: 2400.ms,
                  curve: Curves.easeInOut,
                ),
            const Gap(28),
            Text(
              'Aucun voyage en cours',
              style: AppTypography.headlineMedium,
              textAlign: TextAlign.center,
            )
                .animate()
                .fadeIn(delay: 200.ms, duration: 400.ms)
                .slideY(begin: 0.15, end: 0),
            const Gap(10),
            Text(
              'Votre prochaine aventure commence bientôt',
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            )
                .animate()
                .fadeIn(delay: 300.ms, duration: 400.ms)
                .slideY(begin: 0.15, end: 0),
            const Gap(36),
            VelvetButton(
              label: 'Voir mes voyages',
              onPressed: () => context.go('/trips'),
              style: VelvetButtonStyle.lilac,
              width: 220,
              icon: const Icon(
                Icons.train_rounded,
                size: 16,
                color: AppColors.deepForest,
              ),
            )
                .animate()
                .fadeIn(delay: 400.ms, duration: 400.ms)
                .slideY(begin: 0.15, end: 0),
          ],
        ),
      ),
    );
  }
}

// ── Active Journey View ───────────────────────────────────────────────────────

class _ActiveJourneyView extends StatelessWidget {
  const _ActiveJourneyView({required this.journey});
  final LiveJourney journey;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Disruption banner (shows only when delay > 0)
                _DisruptionBanner(journey: journey),

                // Header
                _JourneyHeader(journey: journey),
                const Gap(24),

                // Progress bar
                _JourneyProgressBar(journey: journey),
                const Gap(24),

                // AI prediction card
                _AIPredictionCard(journey: journey),
                const Gap(24),

                // Dernier km card (shows when progress >= 0.40)
                _DernierKmCard(journey: journey),
                const Gap(24),

                // Next stop
                _NextStopSection(journey: journey),
                const Gap(24),

                // Crowd section
                _CrowdSection(journey: journey),
                const Gap(24),

                // Services
                _ServicesSection(journey: journey),
                const Gap(32),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Disruption Banner ─────────────────────────────────────────────────────────

class _DisruptionBanner extends StatelessWidget {
  const _DisruptionBanner({required this.journey});
  final LiveJourney journey;

  @override
  Widget build(BuildContext context) {
    if (journey.delayMinutes <= 0) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.warning,
              size: 18,
            ),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Retard de ${journey.delayMinutes} min',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const Gap(2),
                Text(
                  'Travaux entre Poitiers et Bordeaux',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.warning.withValues(alpha: 0.80),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const Gap(8),
          GestureDetector(
            onTap: () => _showAlternativesSheet(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.warning,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Alternatives',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.deepForest,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: -0.15, end: 0, duration: 400.ms, curve: Curves.easeOut);
  }

  void _showAlternativesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _AlternativesSheet(),
    );
  }
}

// ── Alternatives Sheet ────────────────────────────────────────────────────────

class _AlternativesSheet extends StatelessWidget {
  const _AlternativesSheet();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final trains = [
      _AltTrain(
        number: 'VLT 8547',
        departure: now.add(const Duration(minutes: 52)),
        arrival: now.add(const Duration(hours: 2, minutes: 57)),
        platform: '10',
        seats: 23,
        isRecommended: true,
      ),
      _AltTrain(
        number: 'VLT 8551',
        departure: now.add(const Duration(hours: 1, minutes: 18)),
        arrival: now.add(const Duration(hours: 3, minutes: 23)),
        platform: '7',
        seats: 61,
        isRecommended: false,
      ),
      _AltTrain(
        number: 'VLT 8559',
        departure: now.add(const Duration(hours: 2, minutes: 5)),
        arrival: now.add(const Duration(hours: 4, minutes: 10)),
        platform: '8',
        seats: 112,
        isRecommended: false,
      ),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.surfaceBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Text('⚡', style: TextStyle(fontSize: 16)),
                const Gap(8),
                Expanded(
                  child: Text(
                    'Trains alternatifs',
                    style: AppTypography.headlineSmall.copyWith(fontSize: 16),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceBorder,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textMuted,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Gap(4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Votre billet est échangeable sans frais',
              style: AppTypography.caption.copyWith(color: AppColors.success),
            ),
          ),
          const SizedBox(height: 16),
          ...trains.map((t) => _AltTrainTile(train: t)),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _AltTrain {
  const _AltTrain({
    required this.number,
    required this.departure,
    required this.arrival,
    required this.platform,
    required this.seats,
    required this.isRecommended,
  });
  final String number;
  final DateTime departure;
  final DateTime arrival;
  final String platform;
  final int seats;
  final bool isRecommended;
}

class _AltTrainTile extends StatelessWidget {
  const _AltTrainTile({required this.train});
  final _AltTrain train;

  String _fmt(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Échange vers ${train.number} effectué ✓',
              style: AppTypography.bodySmall,
            ),
            backgroundColor: AppColors.surfaceCard,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: train.isRecommended
              ? AppColors.velvetLilac.withValues(alpha: 0.08)
              : AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: train.isRecommended
                ? AppColors.velvetLilac.withValues(alpha: 0.35)
                : AppColors.surfaceBorder,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (train.isRecommended) ...[
                    Text(
                      "✦ Recommandé par l'IA",
                      style: AppTypography.overline.copyWith(
                        color: AppColors.velvetLilac,
                        fontSize: 9,
                      ),
                    ),
                    const Gap(4),
                  ],
                  Text(
                    '${_fmt(train.departure)} → ${_fmt(train.arrival)}',
                    style: AppTypography.labelLarge.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Gap(3),
                  Text(
                    '${train.number} · Quai ${train.platform} · ${train.seats} places',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: train.isRecommended
                    ? AppColors.velvetLilac
                    : AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: train.isRecommended
                      ? AppColors.velvetLilac
                      : AppColors.surfaceBorder,
                ),
              ),
              child: Text(
                'Choisir',
                style: AppTypography.labelSmall.copyWith(
                  color: train.isRecommended
                      ? AppColors.deepForest
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Dernier Km Card ───────────────────────────────────────────────────────────

class _DernierKmCard extends StatelessWidget {
  const _DernierKmCard({required this.journey});
  final LiveJourney journey;

  @override
  Widget build(BuildContext context) {
    if (journey.progressPercent < 0.40) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                size: 14,
                color: AppColors.velvetLilac,
              ),
              const Gap(6),
              Text(
                'DERNIER KILOMÈTRE · BORDEAUX',
                style: AppTypography.overline.copyWith(
                  color: AppColors.velvetLilac,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.velvetLilac.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '✦ IA',
                  style: AppTypography.overline.copyWith(
                    color: AppColors.velvetLilac,
                    fontSize: 9,
                  ),
                ),
              ),
            ],
          ),
          const Gap(14),
          Row(
            children: [
              Expanded(
                child: _LastKmOption(
                  emoji: '🚕',
                  title: 'Taxi / VTC',
                  subtitle: '~8 min · 12–18€',
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Redirection vers Uber...',
                        style: AppTypography.bodySmall,
                      ),
                      backgroundColor: AppColors.surfaceCard,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const Gap(10),
              Expanded(
                child: _LastKmOption(
                  emoji: '🚇',
                  title: 'Tramway',
                  subtitle: 'Ligne C · 3 min à pied',
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Itinéraire tram affiché',
                        style: AppTypography.bodySmall,
                      ),
                      backgroundColor: AppColors.surfaceCard,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 175.ms, duration: 400.ms)
        .slideY(begin: 0.1, end: 0);
  }
}

class _LastKmOption extends StatelessWidget {
  const _LastKmOption({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const Gap(10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.labelLarge.copyWith(fontSize: 13),
                  ),
                  Text(
                    subtitle,
                    style: AppTypography.caption.copyWith(fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Journey Header ────────────────────────────────────────────────────────────

class _JourneyHeader extends StatelessWidget {
  const _JourneyHeader({required this.journey});
  final LiveJourney journey;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.success,
                    ),
                  )
                      .animate(onPlay: (c) => c.repeat())
                      .scale(
                        begin: const Offset(1.0, 1.0),
                        end: const Offset(1.6, 1.6),
                        duration: 900.ms,
                      )
                      .then()
                      .scale(
                        begin: const Offset(1.6, 1.6),
                        end: const Offset(1.0, 1.0),
                        duration: 900.ms,
                      ),
                  const Gap(6),
                  Text(
                    'EN ROUTE',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const Gap(10),
        Text(
          '${journey.departureStation.split(' ').first} → ${journey.arrivalStation.split(' ').first}',
          style: AppTypography.displaySmall,
        ),
        const Gap(4),
        Text(
          journey.trainNumber,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
        ),
      ],
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: -0.1, end: 0, duration: 400.ms);
  }
}

// ── Progress Bar ──────────────────────────────────────────────────────────────

class _JourneyProgressBar extends StatefulWidget {
  const _JourneyProgressBar({required this.journey});
  final LiveJourney journey;

  @override
  State<_JourneyProgressBar> createState() => _JourneyProgressBarState();
}

class _JourneyProgressBarState extends State<_JourneyProgressBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _progressAnim = Tween<double>(
      begin: 0.0,
      end: widget.journey.progressPercent,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final journey = widget.journey;
    final pct = (journey.progressPercent * 100).round();

    return VelvetCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Station labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ProgressStation(
                name: journey.departureStation.split(' ').first,
                time: journey.departureTime.time,
                isStart: true,
              ),
              _ProgressStation(
                name: journey.arrivalStation.split(' ').first,
                time: journey.scheduledArrival.time,
                isStart: false,
              ),
            ],
          ),
          const Gap(16),

          // Progress track
          AnimatedBuilder(
            animation: _progressAnim,
            builder: (context, child) {
              return Column(
                children: [
                  SizedBox(
                    height: 26,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Background track — centré verticalement
                        Align(
                          alignment: Alignment.center,
                          child: Container(
                            height: 10,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCardHigh,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                        // Filled track — centré verticalement
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: _progressAnim.value,
                            child: Align(
                              alignment: Alignment.center,
                              child: Container(
                                height: 10,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppColors.forestGreen,
                                      AppColors.velvetLilac,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(5),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.velvetLilac
                                          .withValues(alpha: 0.4),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Indicateur train — centré sur l'axe Y, aligné sur la progression
                        Align(
                          alignment: Alignment(
                            (_progressAnim.value * 2 - 1).clamp(-1.0, 1.0),
                            0,
                          ),
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.velvetLilac,
                              border: Border.all(
                                color: AppColors.surfaceCard,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      AppColors.velvetLilac.withValues(alpha: 0.5),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Text(
                                '🚄',
                                style: TextStyle(fontSize: 11),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '$pct% du trajet',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.velvetLilac,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 100.ms, duration: 400.ms)
        .slideY(begin: 0.1, end: 0);
  }
}

class _ProgressStation extends StatelessWidget {
  const _ProgressStation({
    required this.name,
    required this.time,
    required this.isStart,
  });
  final String name;
  final String time;
  final bool isStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          isStart ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isStart)
              Icon(
                Icons.location_on_rounded,
                size: 11,
                color: AppColors.success,
              ),
            if (!isStart) const Gap(3),
            Text(
              name,
              style: AppTypography.labelLarge.copyWith(fontSize: 12),
            ),
            if (isStart) const Gap(3),
            if (isStart)
              Icon(
                Icons.radio_button_checked_rounded,
                size: 11,
                color: AppColors.velvetLilac,
              ),
          ],
        ),
        Text(
          time,
          style: AppTypography.caption,
        ),
      ],
    );
  }
}

// ── AI Prediction Card ────────────────────────────────────────────────────────

class _AIPredictionCard extends StatelessWidget {
  const _AIPredictionCard({required this.journey});
  final LiveJourney journey;

  Color get _confidenceColor {
    if (journey.aiConfidence >= 0.85) return AppColors.success;
    if (journey.aiConfidence >= 0.70) return AppColors.warning;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    final confidencePct = (journey.aiConfidence * 100).round();
    final delay = journey.delayMinutes;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.velvetLilac.withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.velvetLilac.withValues(alpha: 0.08),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Arrivée estimée',
                style: AppTypography.labelMedium.copyWith(
                  letterSpacing: 1.0,
                  color: AppColors.textMuted,
                ),
              ),
              const AiBadge(label: 'Prédiction IA'),
            ],
          ),
          const Gap(14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                journey.estimatedArrival.time,
                style: AppTypography.priceLarge.copyWith(
                  fontSize: 44,
                  color: _confidenceColor,
                ),
              )
                  .animate()
                  .fadeIn(delay: 200.ms, duration: 500.ms)
                  .scale(
                    begin: const Offset(0.85, 0.85),
                    end: const Offset(1.0, 1.0),
                    delay: 200.ms,
                    duration: 500.ms,
                    curve: Curves.easeOutBack,
                  ),
              const Gap(12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    delay == 0 ? 'À l\'heure' : '+${delay}min',
                    style: AppTypography.labelSmall.copyWith(
                      color: delay == 0 ? AppColors.success : AppColors.warning,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    'Confiance $confidencePct%',
                    style: AppTypography.caption.copyWith(
                      color: _confidenceColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Gap(12),
          Container(
            height: 4,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surfaceCardHigh,
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: journey.aiConfidence,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _confidenceColor.withValues(alpha: 0.6),
                      _confidenceColor,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 150.ms, duration: 450.ms)
        .slideY(begin: 0.1, end: 0);
  }
}

// ── Next Stop Section ─────────────────────────────────────────────────────────

class _NextStopSection extends StatelessWidget {
  const _NextStopSection({required this.journey});
  final LiveJourney journey;

  @override
  Widget build(BuildContext context) {
    final hasNextStop = journey.nextStation.isNotEmpty;

    return VelvetCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceCardHigh,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.surfaceBorder),
            ),
            child: const Center(
              child: Icon(
                Icons.location_on_outlined,
                size: 20,
                color: AppColors.velvetLilac,
              ),
            ),
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Prochain arrêt',
                  style: AppTypography.caption,
                ),
                const Gap(2),
                Text(
                  hasNextStop ? journey.nextStation : 'Arrivée directe',
                  style: AppTypography.labelLarge,
                ),
              ],
            ),
          ),
          if (!hasNextStop)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                'Sans arrêt',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.success,
                  fontSize: 10,
                ),
              ),
            ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 200.ms, duration: 400.ms)
        .slideY(begin: 0.1, end: 0);
  }
}

// ── Crowd Section ─────────────────────────────────────────────────────────────

class _CrowdSection extends StatelessWidget {
  const _CrowdSection({required this.journey});
  final LiveJourney journey;

  @override
  Widget build(BuildContext context) {
    return VelvetCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.people_outline_rounded,
                size: 15,
                color: AppColors.textMuted,
              ),
              const Gap(6),
              Text(
                'AFFLUENCE PAR WAGON',
                style: AppTypography.overline,
              ),
            ],
          ),
          const Gap(16),
          ...journey.wagonCrowds.asMap().entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _WagonCrowdRow(
                    crowd: entry.value,
                    animDelay: Duration(milliseconds: 60 * entry.key),
                  ),
                ),
              ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 250.ms, duration: 400.ms)
        .slideY(begin: 0.1, end: 0);
  }
}

class _WagonCrowdRow extends StatefulWidget {
  const _WagonCrowdRow({required this.crowd, required this.animDelay});
  final WagonCrowd crowd;
  final Duration animDelay;

  @override
  State<_WagonCrowdRow> createState() => _WagonCrowdRowState();
}

class _WagonCrowdRowState extends State<_WagonCrowdRow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _anim = Tween<double>(
      begin: 0.0,
      end: widget.crowd.occupancyRate,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    Future.delayed(widget.animDelay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _barColor(double rate) {
    if (rate < 0.5) return AppColors.success;
    if (rate < 0.8) return AppColors.warning;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    final rate = widget.crowd.occupancyRate;
    final pct = (rate * 100).round();
    final color = _barColor(rate);

    return Row(
      children: [
        SizedBox(
          width: 28,
          child: Text(
            'W${widget.crowd.wagon}',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ),
        const Gap(10),
        Expanded(
          child: AnimatedBuilder(
            animation: _anim,
            builder: (context, child) {
              return Stack(
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCardHigh,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: _anim.value,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.35),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const Gap(10),
        SizedBox(
          width: 36,
          child: Text(
            '$pct%',
            style: AppTypography.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

// ── Services Section ──────────────────────────────────────────────────────────

class _ServicesSection extends StatelessWidget {
  const _ServicesSection({required this.journey});
  final LiveJourney journey;

  @override
  Widget build(BuildContext context) {
    return VelvetCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.miscellaneous_services_outlined,
                size: 15,
                color: AppColors.textMuted,
              ),
              const Gap(6),
              Text(
                'SERVICES À BORD',
                style: AppTypography.overline,
              ),
            ],
          ),
          const Gap(16),
          _ServiceRow(
            emoji: '📶',
            label: 'Wifi',
            value: journey.wifiStatus.label,
            valueColor: _wifiColor(journey.wifiStatus),
          ),
          const Gap(12),
          _ServiceRow(
            emoji: '☕',
            label: 'Restauration',
            value: journey.restaurationOpen ? 'Ouverte' : 'Fermée',
            valueColor: journey.restaurationOpen
                ? AppColors.success
                : AppColors.textMuted,
          ),
          const Gap(12),
          _ServiceRow(
            emoji: '🔌',
            label: 'Prises',
            value: journey.outletsAvailable ? 'Disponibles' : 'Indisponibles',
            valueColor: journey.outletsAvailable
                ? AppColors.success
                : AppColors.textMuted,
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 300.ms, duration: 400.ms)
        .slideY(begin: 0.1, end: 0);
  }

  Color _wifiColor(WifiStatus status) {
    switch (status) {
      case WifiStatus.excellent:
        return AppColors.success;
      case WifiStatus.good:
        return AppColors.success;
      case WifiStatus.weak:
        return AppColors.warning;
      case WifiStatus.unavailable:
        return AppColors.error;
    }
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({
    required this.emoji,
    required this.label,
    required this.value,
    required this.valueColor,
  });
  final String emoji;
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const Gap(12),
        Text(label, style: AppTypography.bodySmall.copyWith(
          color: AppColors.textSecondary,
        )),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: valueColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: valueColor.withValues(alpha: 0.25),
            ),
          ),
          child: Text(
            value,
            style: AppTypography.labelSmall.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
