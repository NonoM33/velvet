import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:velvet/core/extensions/date_extensions.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';
import 'package:velvet/features/search/data/datasources/search_remote_datasource.dart';
import 'package:velvet/features/search/data/repositories/search_repository_impl.dart';
import 'package:velvet/features/search/domain/entities/train_search.dart';
import 'package:velvet/features/search/domain/usecases/get_recommendations_usecase.dart';
import 'package:velvet/features/search/domain/usecases/search_trains_usecase.dart';
import 'package:velvet/features/search/presentation/bloc/search_bloc.dart';
import 'package:velvet/features/search/presentation/widgets/recommendation_card.dart';
import 'package:velvet/features/search/presentation/widgets/search_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final dataSource = SearchRemoteDataSource();
    final repository = SearchRepositoryImpl(remoteDataSource: dataSource);

    return BlocProvider(
      create: (_) => SearchBloc(
        searchTrainsUseCase: SearchTrainsUseCase(repository),
        getRecommendationsUseCase: GetRecommendationsUseCase(repository),
        repository: repository,
      )..add(const RecommendationsRequested()),
      child: const _HomeView(),
    );
  }
}

// ── Main view ─────────────────────────────────────────────────────────────────

class _HomeView extends StatelessWidget {
  const _HomeView();

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bonjour';
    if (hour < 18) return 'Bon après-midi';
    return 'Bonsoir';
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.surfaceDark,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            // ── Header ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, topPadding + 20, 20, 0),
                child: _HomeHeader(greeting: _greeting()),
              ),
            ),

            // ── Smart contextual card ────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: _SmartContextualCard(
                  onTap: () {
                    final hour = DateTime.now().hour;
                    final String departure;
                    final String arrival;
                    if (hour >= 6 && hour < 10) {
                      departure = 'Paris Montparnasse';
                      arrival = 'Bordeaux Saint-Jean';
                    } else {
                      departure = 'Bordeaux Saint-Jean';
                      arrival = 'Paris Montparnasse';
                    }
                    context.push(
                      '/search-results',
                      extra: SearchQuery(
                        departureStation: departure,
                        arrivalStation: arrival,
                        date: DateTime.now(),
                        passengers: 1,
                      ),
                    );
                  },
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 150.ms)
                  .slideY(begin: 0.08, end: 0, duration: 400.ms),
            ),

            // ── Search card ──────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                child: SearchCard(
                  onSearch: (query) => context.push('/search-results', extra: query),
                ),
              )
                  .animate()
                  .fadeIn(
                    duration: 500.ms,
                    delay: 80.ms,
                    curve: Curves.easeOut,
                  )
                  .slideY(
                    begin: 0.12,
                    end: 0,
                    duration: 550.ms,
                    delay: 80.ms,
                    curve: Curves.easeOutBack,
                  ),
            ),

            // ── AI Recommendations section header ───────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
                child: const _SectionHeader(
                  sparkle: true,
                  title: 'Recommandé par l\'IA',
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 200.ms),
            ),

            // ── AI Recommendations horizontal list ──────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: BlocBuilder<SearchBloc, SearchState>(
                  builder: (context, state) {
                    if (state is RecommendationsLoaded) {
                      return _RecommendationsRow(
                        recommendations: state.recommendations,
                        onCardTap: (rec) {
                          final query = SearchQuery(
                            departureStation: rec.departureStation,
                            arrivalStation: rec.arrivalStation,
                            date: rec.suggestedDate,
                            passengers: 1,
                          );
                          context.push('/search-results', extra: query);
                        },
                      );
                    }
                    // Loading / error → shimmer
                    return const _RecommendationsShimmerRow();
                  },
                ),
              ),
            ),

            // ── Favourite routes section header ──────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
                child: const _SectionHeader(
                  sparkle: false,
                  title: 'Vos trajets favoris',
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 250.ms),
            ),

            // ── Favourite route cards ────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              sliver: SliverList.list(
                children: const [
                  _FavouriteRouteCard(
                    departure: 'Paris Montparnasse',
                    arrival: 'Bordeaux Saint-Jean',
                    index: 0,
                  ),
                  Gap(10),
                  _FavouriteRouteCard(
                    departure: 'Paris Montparnasse',
                    arrival: 'Rennes',
                    index: 1,
                  ),
                ],
              ),
            ),

            // ── Promotion banner ─────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                child: const _PromoBanner(),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 450.ms),
            ),

            // ── Bottom padding (nav bar clearance) ───────────────────
            const SliverToBoxAdapter(child: Gap(120)),
          ],
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.greeting});

  final String greeting;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date overline
              Text(
                DateTime.now().fullDate.toUpperCase(),
                style: AppTypography.overline,
              ).animate().fadeIn(duration: 400.ms, delay: 30.ms),

              const Gap(5),

              // Greeting
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '$greeting, ',
                      style: AppTypography.displaySmall.copyWith(fontSize: 27),
                    ),
                    TextSpan(
                      text: 'Lucas ',
                      style: AppTypography.displaySmall.copyWith(
                        fontSize: 27,
                        color: AppColors.velvetLilac,
                      ),
                    ),
                    const TextSpan(
                      text: '👋',
                      style: TextStyle(fontSize: 24),
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: 500.ms, delay: 60.ms)
                  .slideY(
                    begin: 0.08,
                    end: 0,
                    duration: 450.ms,
                    delay: 60.ms,
                    curve: Curves.easeOut,
                  ),

              const Gap(4),

              Text(
                'Où allez-vous ?',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 120.ms),
            ],
          ),
        ),

        const Gap(12),
        const _NotificationBell(),
      ],
    );
  }
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/notifications'),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: AppColors.surfaceBorder, width: 1),
            ),
            child: const Icon(
              Icons.notifications_outlined,
              color: AppColors.textSecondary,
              size: 20,
            ),
          ),
          // Red notification dot
          Positioned(
            top: 9,
            right: 10,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.surfaceDark,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, delay: 160.ms)
        .scale(
          begin: const Offset(0.8, 0.8),
          end: const Offset(1.0, 1.0),
          duration: 400.ms,
          delay: 160.ms,
          curve: Curves.easeOutBack,
        );
  }
}

// ── Section header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.sparkle = false});

  final String title;
  final bool sparkle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (sparkle) ...[
          const Text(
            '✦',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.velvetLilac,
              height: 1,
            ),
          ),
          const Gap(7),
        ],
        Text(
          title,
          style: AppTypography.headlineSmall.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// ── Recommendations ───────────────────────────────────────────────────────────

class _RecommendationsRow extends StatelessWidget {
  const _RecommendationsRow({
    required this.recommendations,
    required this.onCardTap,
  });

  final List<AIRecommendation> recommendations;
  final ValueChanged<AIRecommendation> onCardTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 148,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: recommendations.length,
        separatorBuilder: (context, index) => const Gap(12),
        itemBuilder: (context, i) => RecommendationCard(
          recommendation: recommendations[i],
          index: i,
          onTap: () => onCardTap(recommendations[i]),
        ),
      ),
    );
  }
}

class _RecommendationsShimmerRow extends StatelessWidget {
  const _RecommendationsShimmerRow();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 148,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 3,
        separatorBuilder: (context, index) => const Gap(12),
        itemBuilder: (context, i) => RecommendationCardShimmer(index: i),
      ),
    );
  }
}

// ── Favourite route card ──────────────────────────────────────────────────────

class _FavouriteRouteCard extends StatelessWidget {
  const _FavouriteRouteCard({
    required this.departure,
    required this.arrival,
    required this.index,
  });

  final String departure;
  final String arrival;
  final int index;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push(
          '/search-results',
          extra: SearchQuery(
            departureStation: departure,
            arrivalStation: arrival,
            date: DateTime.now(),
            passengers: 1,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.surfaceBorder, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.forestGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.bookmark_rounded,
                color: AppColors.velvetLilac,
                size: 18,
              ),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$departure → $arrival',
                    style: AppTypography.labelLarge.copyWith(
                      fontSize: 14,
                      letterSpacing: -0.1,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Gap(2),
                  Text(
                    'Trajet fréquent',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: 300 + index * 60))
        .fadeIn(duration: 400.ms, curve: Curves.easeOut)
        .slideX(
          begin: -0.04,
          end: 0,
          duration: 400.ms,
          curve: Curves.easeOut,
        );
  }
}

// ── Smart contextual card ─────────────────────────────────────────────────────

class _SmartContextualCard extends StatelessWidget {
  const _SmartContextualCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final bool isMorning = hour >= 6 && hour < 10;
    final bool isEvening = hour >= 16 && hour < 20;

    if (!isMorning && !isEvening) return const SizedBox.shrink();

    final route = isMorning ? 'Paris → Bordeaux' : 'Bordeaux → Paris';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              AppColors.forestGreen.withValues(alpha: 0.15),
              AppColors.velvetLilac.withValues(alpha: 0.08),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.velvetLilac.withValues(alpha: 0.20),
          ),
        ),
        child: Row(
          children: [
            // Left content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        '✦',
                        style: TextStyle(
                          color: AppColors.velvetLilac,
                          fontSize: 10,
                          height: 1,
                        ),
                      ),
                      const Gap(5),
                      Text(
                        'TRAJET SUGGÉRÉ PAR L\'IA',
                        style: AppTypography.overline.copyWith(
                          color: AppColors.velvetLilac,
                          fontSize: 9,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                  const Gap(5),
                  Text(
                    route,
                    style: AppTypography.labelLarge.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const Gap(3),
                  Text(
                    'Dès 29€ · 2h10 de trajet',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Gap(12),
            // Right action button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.success,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Réserver',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.deepForest,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Promo banner ──────────────────────────────────────────────────────────────

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A0E30), AppColors.forestGreen],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.velvetLilac.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.velvetLilac.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'OFFRE LIMITÉE',
                    style: AppTypography.overline.copyWith(
                      color: AppColors.velvetLilac,
                      letterSpacing: 1.2,
                      fontSize: 9,
                    ),
                  ),
                ),
                const Gap(8),
                Text(
                  '−20% sur le week-end',
                  style: AppTypography.headlineSmall.copyWith(fontSize: 16),
                ),
                const Gap(4),
                Text(
                  'Valable jusqu\'au 23 mars',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.velvetLilac.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.local_offer_rounded,
              color: AppColors.velvetLilac,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}
