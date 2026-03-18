import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:velvet/core/extensions/date_extensions.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';
import 'package:velvet/features/search/data/datasources/search_remote_datasource.dart';
import 'package:velvet/features/search/data/repositories/search_repository_impl.dart';
import 'package:velvet/features/search/domain/entities/train_search.dart';
import 'package:velvet/features/search/domain/usecases/get_recommendations_usecase.dart';
import 'package:velvet/features/search/domain/usecases/search_trains_usecase.dart';
import 'package:velvet/features/search/presentation/bloc/search_bloc.dart';
import 'package:velvet/features/search/presentation/widgets/train_result_card.dart';

// ─────────────────────────────────────────────────────────────────────────────

enum _SortFilter { price, time, comfort }

extension _SortFilterLabel on _SortFilter {
  String get label {
    switch (this) {
      case _SortFilter.price:
        return 'Prix';
      case _SortFilter.time:
        return 'Heure';
      case _SortFilter.comfort:
        return 'Classe';
    }
  }

  IconData get icon {
    switch (this) {
      case _SortFilter.price:
        return Icons.euro_rounded;
      case _SortFilter.time:
        return Icons.access_time_rounded;
      case _SortFilter.comfort:
        return Icons.airline_seat_recline_extra_rounded;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class SearchResultsPage extends StatelessWidget {
  const SearchResultsPage({super.key, this.query});

  final SearchQuery? query;

  @override
  Widget build(BuildContext context) {
    final effectiveQuery = query ??
        SearchQuery(
          departureStation: 'Paris Montparnasse',
          arrivalStation: 'Bordeaux Saint-Jean',
          date: DateTime.now(),
          passengers: 1,
        );

    final dataSource = SearchRemoteDataSource();
    final repository = SearchRepositoryImpl(remoteDataSource: dataSource);

    return BlocProvider(
      create: (_) => SearchBloc(
        searchTrainsUseCase: SearchTrainsUseCase(repository),
        getRecommendationsUseCase: GetRecommendationsUseCase(repository),
        repository: repository,
      )..add(SearchRequested(query: effectiveQuery)),
      child: _SearchResultsView(query: effectiveQuery),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _SearchResultsView extends StatefulWidget {
  const _SearchResultsView({required this.query});

  final SearchQuery query;

  @override
  State<_SearchResultsView> createState() => _SearchResultsViewState();
}

class _SearchResultsViewState extends State<_SearchResultsView> {
  _SortFilter _activeFilter = _SortFilter.price;

  List<TrainResult> _sortedResults(List<TrainResult> results) {
    final sorted = List<TrainResult>.from(results);
    switch (_activeFilter) {
      case _SortFilter.price:
        sorted.sort((a, b) => a.price.compareTo(b.price));
      case _SortFilter.time:
        sorted.sort(
          (a, b) => a.departureTime.compareTo(b.departureTime),
        );
      case _SortFilter.comfort:
        sorted.sort(
          (a, b) => b.punctualityScore.compareTo(a.punctualityScore),
        );
    }
    return sorted;
  }

  String get _routeLabel {
    final dep = widget.query.departureStation.split(' ').first;
    final arr = widget.query.arrivalStation.split(' ').first;
    return '$dep → $arr';
  }

  String get _dateLabel => widget.query.date.shortDate;

  String _aiInsight(List<TrainResult> results) {
    final minPrice =
        results.map((r) => r.price).reduce((a, b) => a < b ? a : b);
    final hasLastSeats =
        results.any((r) => r.priceTrend == PriceTrend.lastSeats);
    final hasRising =
        results.any((r) => r.priceTrend == PriceTrend.rising);

    if (hasLastSeats) {
      return 'Certains trains affichent complet — réservez vite';
    }
    if (hasRising) {
      return 'Prix en hausse sur ce trajet · Bonne période pour réserver';
    }
    if (minPrice < 35) {
      return 'Prix bas détectés · Meilleure semaine pour voyager';
    }
    return 'Prix stables · ${minPrice.toInt()}€ le billet le moins cher';
  }

  void _openQuickSearch(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _QuickSearchSheet(
        initialQuery: widget.query,
        onSearch: (newQuery) {
          Navigator.pop(context);
          context.go('/search-results', extra: newQuery);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.surfaceDark,
        body: Column(
          children: [
            // ── Slim custom app bar ──────────────────────────────────
            _SearchResultsAppBar(
              topPadding: topPadding,
              routeLabel: _routeLabel,
              dateLabel: _dateLabel,
              passengers: widget.query.passengers,
              onBack: () => context.go('/home'),
              onSearchTap: () => _openQuickSearch(context),
            ),

            // ── Filter chips intégrés ─────────────────────────────────
            _FilterChipsRow(
              activeFilter: _activeFilter,
              onFilterChanged: (f) {
                HapticFeedback.selectionClick();
                setState(() => _activeFilter = f);
              },
            ),

            // ── Results list ─────────────────────────────────────────
            Expanded(
              child: BlocBuilder<SearchBloc, SearchState>(
                builder: (context, state) {
                  if (state is SearchLoading) {
                    return const _ResultsShimmer();
                  }
                  if (state is SearchError) {
                    return _ErrorView(message: state.message);
                  }
                  if (state is SearchLoaded) {
                    final sorted = _sortedResults(state.results);
                    if (sorted.isEmpty) {
                      return const _EmptyView();
                    }
                    return _ResultsList(
                      results: sorted,
                      aiInsight: _aiInsight(sorted),
                    );
                  }
                  return const _ResultsShimmer();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── App bar + filtres intégrés ────────────────────────────────────────────────

class _SearchResultsAppBar extends StatelessWidget {
  const _SearchResultsAppBar({
    required this.topPadding,
    required this.routeLabel,
    required this.dateLabel,
    required this.passengers,
    required this.onBack,
    required this.onSearchTap,
  });

  final double topPadding;
  final String routeLabel;
  final String dateLabel;
  final int passengers;
  final VoidCallback onBack;
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(8, topPadding + 8, 16, 14),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        border: Border(
          bottom: BorderSide(color: AppColors.surfaceBorder, width: 1),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.textSecondary,
              size: 22,
            ),
          ),
          const Gap(4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  routeLabel,
                  style: AppTypography.headlineSmall.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const Gap(2),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 11, color: AppColors.textMuted),
                    const Gap(4),
                    Text(dateLabel, style: AppTypography.caption),
                    const Gap(10),
                    const Icon(Icons.person_outline_rounded,
                        size: 11, color: AppColors.textMuted),
                    const Gap(4),
                    Text('$passengers voy.', style: AppTypography.caption),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onSearchTap,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.surfaceBorder,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.search_rounded,
                  color: AppColors.textSecondary, size: 18),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

// ── Segmented filter control ──────────────────────────────────────────────────

class _FilterChipsRow extends StatelessWidget {
  const _FilterChipsRow({
    required this.activeFilter,
    required this.onFilterChanged,
  });

  final _SortFilter activeFilter;
  final ValueChanged<_SortFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceCard,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceBorder, width: 1),
        ),
        child: Row(
          children: _SortFilter.values.map((filter) {
            final isActive = filter == activeFilter;
            return Expanded(
              child: GestureDetector(
                onTap: () => onFilterChanged(filter),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.forestGreen
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        filter.icon,
                        size: 12,
                        color: isActive
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                      ),
                      const Gap(5),
                      Text(
                        filter.label,
                        style: AppTypography.labelMedium.copyWith(
                          color: isActive
                              ? AppColors.textPrimary
                              : AppColors.textMuted,
                          fontWeight: isActive
                              ? FontWeight.w600
                              : FontWeight.w400,
                          fontSize: 12,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms, delay: 80.ms);
  }
}

// ── Results list ──────────────────────────────────────────────────────────────

class _ResultsList extends StatelessWidget {
  const _ResultsList({required this.results, this.aiInsight});

  final List<TrainResult> results;
  final String? aiInsight;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      physics: const BouncingScrollPhysics(),
      itemCount: results.length + (aiInsight != null ? 1 : 0),
      separatorBuilder: (context, index) => const Gap(12),
      itemBuilder: (context, index) {
        if (aiInsight != null && index == 0) {
          return _AIInsightBanner(message: aiInsight!)
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(
                  begin: -0.1,
                  end: 0,
                  duration: 400.ms,
                  curve: Curves.easeOut);
        }
        final resultIndex = aiInsight != null ? index - 1 : index;
        return TrainResultCard(
          result: results[resultIndex],
          index: resultIndex,
          onTap: () => context.push(
            '/booking/seat-selection?trainId=${results[resultIndex].id}',
          ),
        );
      },
    );
  }
}

// ── AI insight banner ─────────────────────────────────────────────────────────

class _AIInsightBanner extends StatelessWidget {
  const _AIInsightBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            AppColors.velvetLilac.withValues(alpha: 0.12),
            AppColors.forestGreen.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.velvetLilac.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          const Text('✦',
              style: TextStyle(
                  color: AppColors.velvetLilac, fontSize: 12)),
          const Gap(8),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const Gap(4),
          const Icon(Icons.auto_awesome_rounded,
              size: 14, color: AppColors.velvetLilac),
        ],
      ),
    );
  }
}

// ── Loading shimmer ───────────────────────────────────────────────────────────

class _ResultsShimmer extends StatelessWidget {
  const _ResultsShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      separatorBuilder: (context, index) => const Gap(12),
      itemBuilder: (_, i) => _TrainCardSkeleton(index: i),
    );
  }
}

class _TrainCardSkeleton extends StatelessWidget {
  const _TrainCardSkeleton({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceCard,
      highlightColor: AppColors.surfaceCardHigh,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Times row skeleton
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SkeletonBox(width: 62, height: 22, radius: 6),
                    const Gap(4),
                    _SkeletonBox(width: 90, height: 10, radius: 4),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _SkeletonBox(width: 40, height: 10, radius: 4),
                        const Gap(6),
                        _SkeletonBox(
                            width: double.infinity, height: 3, radius: 2),
                      ],
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _SkeletonBox(width: 62, height: 22, radius: 6),
                    const Gap(4),
                    _SkeletonBox(width: 90, height: 10, radius: 4),
                  ],
                ),
              ],
            ),
            const Gap(14),
            // Bottom row skeleton
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SkeletonBox(width: 100, height: 10, radius: 4),
                      const Gap(6),
                      _SkeletonBox(
                          width: double.infinity, height: 4, radius: 2),
                      const Gap(6),
                      _SkeletonBox(width: 80, height: 10, radius: 4),
                    ],
                  ),
                ),
                const Gap(16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _SkeletonBox(width: 56, height: 28, radius: 6),
                    const Gap(4),
                    _SkeletonBox(width: 70, height: 10, radius: 4),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: index * 80))
        .fadeIn(duration: 400.ms);
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.width,
    required this.height,
    required this.radius,
  });
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width == double.infinity ? null : width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceCardHigh,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: const Icon(
                Icons.train_outlined,
                size: 32,
                color: AppColors.textMuted,
              ),
            ),
            const Gap(20),
            Text(
              'Aucun train disponible',
              style: AppTypography.headlineSmall.copyWith(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const Gap(8),
            Text(
              'Essayez une autre date ou un autre itinéraire pour trouver des disponibilités.',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(duration: 400.ms)
          .scale(
            begin: const Offset(0.92, 0.92),
            end: const Offset(1.0, 1.0),
            duration: 400.ms,
            curve: Curves.easeOutBack,
          ),
    );
  }
}

// ── Error state ───────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.25),
                ),
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 32,
                color: AppColors.error,
              ),
            ),
            const Gap(20),
            Text(
              'Une erreur est survenue',
              style: AppTypography.headlineSmall.copyWith(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const Gap(8),
            Text(
              message,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
            const Gap(24),
            GestureDetector(
              onTap: () => context.go('/home'),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: Text(
                  'Retour',
                  style: AppTypography.labelLarge.copyWith(fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(duration: 400.ms),
    );
  }
}

// ── Quick search sheet ────────────────────────────────────────────────────────

class _QuickSearchSheet extends StatefulWidget {
  const _QuickSearchSheet({
    required this.initialQuery,
    required this.onSearch,
  });
  final SearchQuery initialQuery;
  final ValueChanged<SearchQuery> onSearch;

  @override
  State<_QuickSearchSheet> createState() => _QuickSearchSheetState();
}

class _QuickSearchSheetState extends State<_QuickSearchSheet> {
  late String _departure;
  late String _arrival;
  late DateTime _date;
  late int _passengers;

  static const _velvetStations = [
    'Paris Montparnasse',
    'Bordeaux Saint-Jean',
    'Nantes',
    'Rennes',
    'Angers Saint-Laud',
    'La Rochelle Ville',
    'Limoges Bénédictins',
    'Poitiers',
  ];

  @override
  void initState() {
    super.initState();
    _departure = widget.initialQuery.departureStation;
    _arrival = widget.initialQuery.arrivalStation;
    _date = widget.initialQuery.date;
    _passengers = widget.initialQuery.passengers;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('fr', 'FR'),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.velvetLilac,
            onPrimary: AppColors.deepForest,
            surface: AppColors.surfaceCard,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickStation({required bool isDeparture}) async {
    HapticFeedback.selectionClick();
    final picked = await showDialog<String>(
      context: context,
      builder: (_) => _StationDialog(
        title: isDeparture ? 'Gare de départ' : 'Gare d\'arrivée',
        stations: _velvetStations,
        selected: isDeparture ? _departure : _arrival,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isDeparture) {
          _departure = picked;
        } else {
          _arrival = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      padding: EdgeInsets.fromLTRB(0, 0, 0, bottom + 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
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

          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Text('✦',
                    style: TextStyle(
                        color: AppColors.velvetLilac, fontSize: 12)),
                const Gap(8),
                Text(
                  'Nouvelle recherche',
                  style: AppTypography.headlineSmall.copyWith(fontSize: 16),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceBorder,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.close_rounded,
                        color: AppColors.textMuted, size: 16),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Fields
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: Column(
                children: [
                  // Departure
                  GestureDetector(
                    onTap: () => _pickStation(isDeparture: true),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.velvetLilac
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: const Icon(Icons.my_location_rounded,
                                color: AppColors.velvetLilac, size: 14),
                          ),
                          const Gap(12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Départ',
                                    style: AppTypography.overline
                                        .copyWith(fontSize: 9)),
                                const Gap(2),
                                Text(_departure,
                                    style: AppTypography.labelLarge
                                        .copyWith(fontSize: 14)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded,
                              color: AppColors.textMuted, size: 16),
                        ],
                      ),
                    ),
                  ),
                  Container(
                      height: 1,
                      color: AppColors.surfaceBorder,
                      margin:
                          const EdgeInsets.symmetric(horizontal: 16)),
                  // Arrival
                  GestureDetector(
                    onTap: () => _pickStation(isDeparture: false),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color:
                                  AppColors.success.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: const Icon(Icons.location_on_rounded,
                                color: AppColors.success, size: 14),
                          ),
                          const Gap(12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Arrivée',
                                    style: AppTypography.overline
                                        .copyWith(fontSize: 9)),
                                const Gap(2),
                                Text(_arrival,
                                    style: AppTypography.labelLarge
                                        .copyWith(fontSize: 14)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded,
                              color: AppColors.textMuted, size: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Date + passengers row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _pickDate,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 13),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceDark,
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: AppColors.surfaceBorder),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.calendar_today_rounded,
                              size: 13,
                              color: AppColors.textSecondary),
                          const Gap(7),
                          Text(_date.shortDate,
                              style: AppTypography.labelLarge
                                  .copyWith(fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ),
                const Gap(8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDark,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.surfaceBorder),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (_passengers > 1) {
                            setState(() => _passengers--);
                          }
                        },
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceBorder,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.remove_rounded,
                              size: 13,
                              color: AppColors.textSecondary),
                        ),
                      ),
                      const Gap(8),
                      Text(
                        '$_passengers voy.',
                        style: AppTypography.labelLarge
                            .copyWith(fontSize: 13),
                      ),
                      const Gap(8),
                      GestureDetector(
                        onTap: () {
                          if (_passengers < 9) {
                            setState(() => _passengers++);
                          }
                        },
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceBorder,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.add_rounded,
                              size: 13,
                              color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // CTA
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GestureDetector(
              onTap: () => widget.onSearch(SearchQuery(
                departureStation: _departure,
                arrivalStation: _arrival,
                date: _date,
                passengers: _passengers,
              )),
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF17532F), AppColors.forestGreen],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color:
                          AppColors.forestGreen.withValues(alpha: 0.40),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Rechercher',
                      style:
                          AppTypography.labelLarge.copyWith(fontSize: 15),
                    ),
                    const Gap(8),
                    const Icon(Icons.search_rounded,
                        color: AppColors.textPrimary, size: 18),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Station dialog ────────────────────────────────────────────────────────────

class _StationDialog extends StatelessWidget {
  const _StationDialog({
    required this.title,
    required this.stations,
    required this.selected,
  });
  final String title;
  final List<String> stations;
  final String selected;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surfaceCard,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTypography.headlineSmall),
            const Gap(16),
            ...stations.map((s) => GestureDetector(
                  onTap: () => Navigator.pop(context, s),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      color: s == selected
                          ? AppColors.forestGreen.withValues(alpha: 0.20)
                          : AppColors.surfaceDark,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: s == selected
                            ? AppColors.forestGreen
                            : AppColors.surfaceBorder,
                      ),
                    ),
                    child: Text(
                      s,
                      style: AppTypography.labelLarge.copyWith(
                        fontSize: 13,
                        color: s == selected
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
