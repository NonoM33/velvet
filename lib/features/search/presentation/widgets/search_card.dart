import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:velvet/core/extensions/date_extensions.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';
import 'package:velvet/features/search/data/datasources/navitia_api_service.dart';
import 'package:velvet/features/search/domain/entities/train_search.dart';

// Gares Velvet disponibles
const _velvetStations = [
  Station(id: 'par', name: 'Paris Montparnasse', city: 'Paris', code: 'PAR'),
  Station(id: 'bdx', name: 'Bordeaux Saint-Jean', city: 'Bordeaux', code: 'BDX'),
  Station(id: 'nan', name: 'Nantes', city: 'Nantes', code: 'NAN'),
  Station(id: 'ren', name: 'Rennes', city: 'Rennes', code: 'REN'),
  Station(id: 'ang', name: 'Angers Saint-Laud', city: 'Angers', code: 'ANG'),
  Station(id: 'lrt', name: 'La Rochelle Ville', city: 'La Rochelle', code: 'LRT'),
  Station(id: 'lim', name: 'Limoges Bénédictins', city: 'Limoges', code: 'LIM'),
  Station(id: 'poi', name: 'Poitiers', city: 'Poitiers', code: 'POI'),
];

/// The primary search card shown on the home page.
///
/// Manages its own ephemeral state for station fields, date and passengers
/// but delegates the actual search dispatch to [onSearch].
class SearchCard extends StatefulWidget {
  const SearchCard({
    super.key,
    required this.onSearch,
    this.onStationTap,
    this.initialQuery,
  });

  final ValueChanged<SearchQuery> onSearch;

  /// Optional callback when a station field is focused (for autocomplete overlay).
  final void Function(String field)? onStationTap;

  final SearchQuery? initialQuery;

  @override
  State<SearchCard> createState() => _SearchCardState();
}

class _SearchCardState extends State<SearchCard>
    with SingleTickerProviderStateMixin {
  late String _departure;
  late String _arrival;
  late DateTime _date;
  late int _passengers;
  bool _isRoundTrip = false;
  DateTime? _returnDate;

  // Swap rotation
  late final AnimationController _swapController;
  late final Animation<double> _swapAngle;

  @override
  void initState() {
    super.initState();
    final q = widget.initialQuery;
    _departure = q?.departureStation ?? 'Paris Montparnasse';
    _arrival = q?.arrivalStation ?? 'Bordeaux Saint-Jean';
    _date = q?.date ?? DateTime.now();
    _passengers = q?.passengers ?? 1;
    _isRoundTrip = q?.isRoundTrip ?? false;
    _returnDate = q?.returnDate;

    _swapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _swapAngle = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _swapController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _swapController.dispose();
    super.dispose();
  }

  void _swap() {
    setState(() {
      final tmp = _departure;
      _departure = _arrival;
      _arrival = tmp;
    });
    _swapController.forward(from: 0);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('fr', 'FR'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.velvetLilac,
              onPrimary: AppColors.deepForest,
              surface: AppColors.surfaceCard,
              onSurface: AppColors.textPrimary,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: AppColors.surfaceCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _changePassengers(int delta) {
    final next = _passengers + delta;
    if (next < 1 || next > 9) return;
    setState(() => _passengers = next);
  }

  Future<void> _pickStation({required bool isDeparture}) async {
    HapticFeedback.selectionClick();
    final result = await showModalBottomSheet<Station>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _StationPickerSheet(
        title: isDeparture ? 'Gare de départ' : 'Gare d\'arrivée',
        excludeId: isDeparture ? null : _departure,
      ),
    );
    if (result != null) {
      setState(() {
        if (isDeparture) {
          _departure = result.name;
        } else {
          _arrival = result.name;
        }
      });
    }
  }

  Future<void> _pickReturnDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _returnDate ?? _date.add(const Duration(days: 3)),
      firstDate: _date,
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('fr', 'FR'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.velvetLilac,
              onPrimary: AppColors.deepForest,
              surface: AppColors.surfaceCard,
              onSurface: AppColors.textPrimary,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: AppColors.surfaceCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _returnDate = picked);
  }

  void _search() {
    widget.onSearch(
      SearchQuery(
        departureStation: _departure,
        arrivalStation: _arrival,
        date: _date,
        passengers: _passengers,
        isRoundTrip: _isRoundTrip,
        returnDate: _isRoundTrip ? _returnDate : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.30),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: AppColors.forestGreen.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Trip type toggle ──────────────────────────────────────────
          _TripTypeToggle(
            isRoundTrip: _isRoundTrip,
            onChanged: (val) => setState(() {
              _isRoundTrip = val;
              if (val && _returnDate == null) {
                _returnDate = _date.add(const Duration(days: 3));
              }
            }),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Divider(height: 1, color: AppColors.surfaceBorder),
          ),

          // ── Departure field ───────────────────────────────────────────
          _StationRow(
            icon: Icons.my_location_rounded,
            iconColor: AppColors.velvetLilac,
            label: 'Départ',
            value: _departure,
            onTap: () => _pickStation(isDeparture: true),
            trailing: _SwapButton(
              animation: _swapAngle,
              onTap: _swap,
            ),
          ),

          // Divider
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(height: 1, color: AppColors.surfaceBorder),
          ),

          // ── Arrival field ─────────────────────────────────────────────
          _StationRow(
            icon: Icons.location_on_rounded,
            iconColor: AppColors.success,
            label: 'Arrivée',
            value: _arrival,
            onTap: () => _pickStation(isDeparture: false),
          ),

          // Divider
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 1,
              color: AppColors.surfaceBorder,
            ),
          ),

          // ── Date + Passengers row ─────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            child: Row(
              children: [
                // Date chip
                Expanded(
                  child: _MetaChip(
                    icon: Icons.calendar_today_rounded,
                    label: _date.dayLabel,
                    onTap: _pickDate,
                  ),
                ),
                Container(
                  width: 1,
                  height: 28,
                  color: AppColors.surfaceBorder,
                ),
                // Passengers chip
                Expanded(
                  child: _PassengersChip(
                    passengers: _passengers,
                    onDecrement: () => _changePassengers(-1),
                    onIncrement: () => _changePassengers(1),
                  ),
                ),
              ],
            ),
          ),

          // Divider
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 1,
              color: AppColors.surfaceBorder,
            ),
          ),

          // ── Return date row (round trip only) ─────────────────────────
          if (_isRoundTrip) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(height: 1, color: AppColors.surfaceBorder),
            ),
            _ReturnDateRow(
              returnDate:
                  _returnDate ?? _date.add(const Duration(days: 3)),
              onTap: () => _pickReturnDate(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 1,
                color: AppColors.surfaceBorder,
              ),
            ),
          ],

          // ── Search CTA ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: _SearchButton(onTap: _search),
          ),
        ],
      ),
    );
  }
}

// ── Sub-widgets ──────────────────────────────────────────────────────────────

class _StationRow extends StatelessWidget {
  const _StationRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 16),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: AppTypography.overline.copyWith(
                      letterSpacing: 0.8,
                      fontSize: 9,
                    ),
                  ),
                  const Gap(2),
                  Text(
                    value,
                    style: AppTypography.labelLarge.copyWith(
                      fontSize: 15,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class _SwapButton extends StatelessWidget {
  const _SwapButton({required this.animation, required this.onTap});

  final Animation<double> animation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) => Transform.rotate(
          angle: animation.value * 3.14159,
          child: child,
        ),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.forestGreen,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.surfaceBorder,
              width: 1,
            ),
          ),
          child: const Icon(
            Icons.swap_vert_rounded,
            color: AppColors.textSecondary,
            size: 16,
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: AppColors.textSecondary),
            const Gap(7),
            Text(
              label,
              style: AppTypography.labelLarge.copyWith(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _PassengersChip extends StatelessWidget {
  const _PassengersChip({
    required this.passengers,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int passengers;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: onDecrement,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.surfaceBorder,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.remove_rounded,
                size: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const Gap(8),
          const Icon(
            Icons.person_outline_rounded,
            size: 14,
            color: AppColors.textSecondary,
          ),
          const Gap(5),
          Text(
            '$passengers voy.',
            style: AppTypography.labelLarge.copyWith(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const Gap(8),
          GestureDetector(
            onTap: onIncrement,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.surfaceBorder,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TripTypeToggle extends StatelessWidget {
  const _TripTypeToggle({required this.isRoundTrip, required this.onChanged});
  final bool isRoundTrip;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        children: [
          _TypePill(
            label: 'Aller simple',
            isActive: !isRoundTrip,
            onTap: () => onChanged(false),
          ),
          const Gap(8),
          _TypePill(
            label: 'Aller-retour',
            isActive: isRoundTrip,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _TypePill extends StatelessWidget {
  const _TypePill({
    required this.label,
    required this.isActive,
    required this.onTap,
  });
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppColors.forestGreen : AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? AppColors.forestGreen : AppColors.surfaceBorder,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            fontSize: 12,
            color: isActive ? AppColors.textPrimary : AppColors.textMuted,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }
}

class _ReturnDateRow extends StatelessWidget {
  const _ReturnDateRow({required this.returnDate, required this.onTap});
  final DateTime returnDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.velvetLilac.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.event_repeat_rounded,
                color: AppColors.velvetLilac,
                size: 16,
              ),
            ),
            const Gap(12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Retour',
                  style: AppTypography.overline.copyWith(
                    letterSpacing: 0.8,
                    fontSize: 9,
                  ),
                ),
                const Gap(2),
                Text(
                  returnDate.dayLabel,
                  style: AppTypography.labelLarge.copyWith(
                    fontSize: 15,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
            const Spacer(),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchButton extends StatefulWidget {
  const _SearchButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_SearchButton> createState() => _SearchButtonState();
}

// ── Station Picker Bottom Sheet ──────────────────────────────────────────────

class _StationPickerSheet extends StatefulWidget {
  const _StationPickerSheet({required this.title, this.excludeId});
  final String title;
  final String? excludeId;

  @override
  State<_StationPickerSheet> createState() => _StationPickerSheetState();
}

class _StationPickerSheetState extends State<_StationPickerSheet> {
  final _controller = TextEditingController();
  final _navitia = NavitiaApiService();

  List<Station> _filtered = _velvetStations;
  Timer? _debounce;
  bool _isSearching = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQuery(String q) {
    _debounce?.cancel();

    if (q.isEmpty) {
      setState(() {
        _filtered = _velvetStations;
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    _debounce = Timer(const Duration(milliseconds: 400), () async {
      try {
        final results = await _navitia.searchStations(q);
        if (!mounted) return;

        if (results.isNotEmpty) {
          setState(() {
            _filtered = results.map((ns) {
              final rawCode = ns.name
                  .replaceAll(RegExp(r'[^a-zA-Z]'), '');
              final code = rawCode.isEmpty
                  ? 'N/A'
                  : rawCode
                      .substring(0, rawCode.length.clamp(0, 3))
                      .toUpperCase();
              return Station(
                id: ns.id,
                name: ns.name,
                city: ns.cityName ?? ns.name,
                code: code,
              );
            }).toList();
            _isSearching = false;
          });
          return;
        }
      } catch (_) {
        // ignore, fall through to local filter
      }

      // Fallback: filter the static list
      if (!mounted) return;
      final lower = q.toLowerCase();
      setState(() {
        _filtered = _velvetStations
            .where((s) =>
                s.name.toLowerCase().contains(lower) ||
                s.city.toLowerCase().contains(lower))
            .toList();
        _isSearching = false;
      });
    });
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
      padding: EdgeInsets.fromLTRB(0, 0, 0, bottom),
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
                Text(widget.title, style: AppTypography.headlineSmall),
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

          // Search field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: TextField(
                controller: _controller,
                onChanged: _onQuery,
                autofocus: true,
                style: AppTypography.bodyLarge.copyWith(fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Rechercher une gare...',
                  hintStyle: AppTypography.bodyMedium,
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.textMuted, size: 18),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Loading indicator
          if (_isSearching)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.velvetLilac,
                  ),
                ),
              ),
            ),

          // Station list
          if (!_isSearching)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 16),
              itemCount: _filtered.length,
              itemBuilder: (context, i) {
                final station = _filtered[i];
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    Navigator.pop(context, station);
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.transparent,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceDark,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.surfaceBorder),
                          ),
                          child: const Icon(Icons.train_rounded,
                              color: AppColors.textMuted, size: 16),
                        ),
                        const Gap(14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(station.name,
                                  style: AppTypography.labelLarge
                                      .copyWith(fontSize: 14)),
                              Text(station.city,
                                  style: AppTypography.caption),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceDark,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.surfaceBorder),
                          ),
                          child: Text(station.code,
                              style: AppTypography.overline
                                  .copyWith(fontSize: 9)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchButtonState extends State<_SearchButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      reverseDuration: const Duration(milliseconds: 150),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF17532F), AppColors.forestGreen],
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.forestGreen.withValues(alpha: 0.40),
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
                style: AppTypography.labelLarge.copyWith(
                  fontSize: 15,
                  letterSpacing: 0.1,
                ),
              ),
              const Gap(8),
              const Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.textPrimary,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
