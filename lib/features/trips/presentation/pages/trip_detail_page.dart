import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:velvet/core/extensions/date_extensions.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';
import 'package:velvet/core/widgets/velvet_button.dart';
import 'package:velvet/core/widgets/velvet_card.dart';
import 'package:velvet/features/trips/data/datasources/trips_datasource.dart';
import 'package:velvet/features/trips/domain/entities/trip.dart';

class TripDetailPage extends StatefulWidget {
  const TripDetailPage({super.key, required this.tripId});
  final String tripId;

  @override
  State<TripDetailPage> createState() => _TripDetailPageState();
}

class _TripDetailPageState extends State<TripDetailPage> {
  Trip? _trip;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTrip();
  }

  Future<void> _loadTrip() async {
    final trips = await TripsMockDatasource().getTrips();
    final trip = trips.where((t) => t.id == widget.tripId).firstOrNull;
    if (mounted) {
      setState(() {
        _trip = trip;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceDark,
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.velvetLilac),
            )
          : _trip == null
              ? _NotFoundView(onBack: () => context.pop())
              : _TripDetailView(trip: _trip!),
    );
  }
}

// ── Detail View ───────────────────────────────────────────────────────────────

class _TripDetailView extends StatelessWidget {
  const _TripDetailView({required this.trip});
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
    final isUpcoming = trip.isUpcoming;

    return CustomScrollView(
      slivers: [
        // ── Header SliverAppBar ──────────────────────────────────────────
        SliverAppBar(
          expandedHeight: 220,
          pinned: true,
          backgroundColor: AppColors.surfaceDark,
          leading: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              onPressed: () => context.pop(),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.forestGreen, AppColors.surfaceDark],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 56, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Text(
                            trip.trainNumber,
                            style: AppTypography.overline.copyWith(
                              color: AppColors.velvetLilac,
                              letterSpacing: 2,
                            ),
                          ),
                          const Spacer(),
                          _StatusBadge(
                            label: trip.status.label,
                            color: _statusColor,
                          ),
                        ],
                      ),
                      const Gap(8),
                      Text(
                        '${trip.departureStation.split(' ').first} → ${trip.arrivalStation.split(' ').first}',
                        style: AppTypography.displaySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // ── Body ──────────────────────────────────────────────────────────
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Live status banner (upcoming only)
              if (isUpcoming) ...[
                _LiveStatusBanner(trip: trip),
                const Gap(20),
              ],

              // Timeline section
              _TimelineSection(trip: trip),
              const Gap(20),

              // Ticket card
              _TicketCard(trip: trip),
              const Gap(20),

              // QR Code section
              _QRCodeSection(trip: trip),
              const Gap(28),

              // Action buttons
              _ActionButtons(trip: trip),
              const Gap(16),
            ]),
          ),
        ),
      ],
    );
  }
}

// ── Status Badge ──────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ── Live Status Banner ────────────────────────────────────────────────────────

class _LiveStatusBanner extends StatelessWidget {
  const _LiveStatusBanner({required this.trip});
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final isOnTime = trip.status != TripStatus.delayed;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isOnTime
            ? AppColors.success.withValues(alpha: 0.08)
            : AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isOnTime
              ? AppColors.success.withValues(alpha: 0.3)
              : AppColors.warning.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isOnTime ? AppColors.success : AppColors.warning,
            ),
          )
              .animate(onPlay: (c) => c.repeat())
              .scale(
                begin: const Offset(1.0, 1.0),
                end: const Offset(1.5, 1.5),
                duration: 1000.ms,
              )
              .then()
              .scale(
                begin: const Offset(1.5, 1.5),
                end: const Offset(1.0, 1.0),
                duration: 1000.ms,
              ),
          const Gap(10),
          Text(
            isOnTime
                ? 'Votre train est à l\'heure'
                : 'Votre train est retardé',
            style: AppTypography.bodySmall.copyWith(
              color: isOnTime ? AppColors.success : AppColors.warning,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.1, end: 0, duration: 400.ms);
  }
}

// ── Timeline Section ──────────────────────────────────────────────────────────

class _TimelineSection extends StatelessWidget {
  const _TimelineSection({required this.trip});
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return VelvetCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Itinéraire',
            style: AppTypography.labelMedium.copyWith(
              letterSpacing: 1.0,
              color: AppColors.textMuted,
            ),
          ),
          const Gap(16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline column
              SizedBox(
                width: 40,
                child: Column(
                  children: [
                    _TimelineDot(color: AppColors.velvetLilac, large: true),
                    Container(
                      width: 2,
                      height: 60,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.velvetLilac,
                            AppColors.surfaceBorder,
                          ],
                        ),
                      ),
                    ),
                    _TimelineDot(color: AppColors.success, large: true),
                  ],
                ),
              ),
              const Gap(16),
              // Stations column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StationRow(
                      name: trip.departureStation,
                      time: trip.departureTime.time,
                      date: trip.departureTime.dayLabel,
                    ),
                    const SizedBox(height: 36),
                    _StationRow(
                      name: trip.arrivalStation,
                      time: trip.arrivalTime.time,
                      date: trip.arrivalTime.dayLabel,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Gap(16),
          Divider(color: AppColors.surfaceBorder, height: 1),
          const Gap(12),
          Row(
            children: [
              _InfoChip(
                icon: Icons.access_time_rounded,
                label: trip.duration.travelDuration,
              ),
              const Gap(8),
              _InfoChip(
                icon: Icons.train_rounded,
                label: trip.trainNumber,
              ),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 100.ms, duration: 400.ms)
        .slideY(begin: 0.1, end: 0);
  }
}

class _TimelineDot extends StatelessWidget {
  const _TimelineDot({required this.color, this.large = false});
  final Color color;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final size = large ? 14.0 : 8.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}

class _StationRow extends StatelessWidget {
  const _StationRow({
    required this.name,
    required this.time,
    required this.date,
  });
  final String name;
  final String time;
  final String date;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AppTypography.labelLarge),
              const Gap(2),
              Text(date, style: AppTypography.caption),
            ],
          ),
        ),
        Text(
          time,
          style: AppTypography.priceMedium.copyWith(fontSize: 20),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceCardHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.textMuted),
          const Gap(5),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Ticket Card ───────────────────────────────────────────────────────────────

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.trip});
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surfaceCard, Color(0xFF0D2219)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.velvetLilac.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top portion
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'BILLET VELVET',
                      style: AppTypography.overline.copyWith(
                        color: AppColors.velvetLilac,
                        letterSpacing: 2.5,
                      ),
                    ),
                    Text(
                      trip.trainNumber,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const Gap(14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trip.departureTime.time,
                            style: AppTypography.priceLarge,
                          ),
                          Text(
                            trip.departureStation,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          trip.duration.travelDuration,
                          style: AppTypography.caption,
                        ),
                        const Gap(4),
                        Container(
                          width: 60,
                          height: 1,
                          color: AppColors.surfaceBorder,
                        ),
                        const Gap(4),
                        const Icon(
                          Icons.train_rounded,
                          size: 16,
                          color: AppColors.velvetLilac,
                        ),
                      ],
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            trip.arrivalTime.time,
                            style: AppTypography.priceLarge,
                          ),
                          Text(
                            trip.arrivalStation,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.end,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Perforation divider
          Row(
            children: [
              _Notch(left: true),
              Expanded(
                child: Row(
                  children: List.generate(
                    28,
                    (i) => Expanded(
                      child: Container(
                        height: 1,
                        color: i.isEven
                            ? AppColors.surfaceBorder
                            : Colors.transparent,
                      ),
                    ),
                  ),
                ),
              ),
              _Notch(left: false),
            ],
          ),

          // Bottom portion
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                _TicketDetail(
                  label: 'WAGON',
                  value: trip.wagon.toString().padLeft(2, '0'),
                ),
                const Gap(24),
                _TicketDetail(
                  label: 'SIÈGE',
                  value: trip.seatNumber,
                ),
                const Gap(24),
                _TicketDetail(
                  label: 'CLASSE',
                  value: '2ème',
                ),
                const Spacer(),
                _TicketDetail(
                  label: 'PRIX',
                  value:
                      '${trip.price.toStringAsFixed(2).replaceAll('.', ',')} €',
                  valueStyle: AppTypography.priceSmall.copyWith(
                    color: AppColors.velvetLilac,
                  ),
                ),
              ],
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

class _Notch extends StatelessWidget {
  const _Notch({required this.left});
  final bool left;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(left ? -1 : 1, 0),
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surfaceDark,
        ),
      ),
    );
  }
}

class _TicketDetail extends StatelessWidget {
  const _TicketDetail({
    required this.label,
    required this.value,
    this.valueStyle,
  });
  final String label;
  final String value;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.overline.copyWith(fontSize: 9),
        ),
        const Gap(3),
        Text(
          value,
          style: valueStyle ??
              AppTypography.headlineSmall.copyWith(fontSize: 17),
        ),
      ],
    );
  }
}

// ── QR Code Section ───────────────────────────────────────────────────────────

class _QRCodeSection extends StatelessWidget {
  const _QRCodeSection({required this.trip});
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return VelvetCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'QR Code',
                style: AppTypography.labelMedium.copyWith(
                  letterSpacing: 1.0,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                trip.id,
                style: AppTypography.caption,
              ),
            ],
          ),
          const Gap(16),
          Center(
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.velvetLilac.withValues(alpha: 0.15),
                    blurRadius: 24,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: _QRCodeWidget(data: trip.qrCodeData),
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
          ),
          const Gap(16),
          Center(
            child: Text(
              'Présentez ce QR code au contrôleur',
              style: AppTypography.caption,
              textAlign: TextAlign.center,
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

class _QRCodeWidget extends StatelessWidget {
  const _QRCodeWidget({required this.data});
  final String data;

  @override
  Widget build(BuildContext context) {
    // Render a stylized placeholder QR pattern
    return CustomPaint(
      painter: _QRPainter(data: data),
    );
  }
}

class _QRPainter extends CustomPainter {
  const _QRPainter({required this.data});
  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF1A1A1A);
    const modules = 21;
    final moduleSize = size.width / modules;

    // Generate a pseudo-random but deterministic pattern from data
    final hash = data.codeUnits.fold(0, (a, b) => a ^ b);

    // Draw finder patterns (corners)
    _drawFinder(canvas, paint, 0, 0, moduleSize);
    _drawFinder(canvas, paint, modules - 7, 0, moduleSize);
    _drawFinder(canvas, paint, 0, modules - 7, moduleSize);

    // Draw data modules
    for (int row = 0; row < modules; row++) {
      for (int col = 0; col < modules; col++) {
        if (_isFinderRegion(row, col, modules)) continue;
        final seed = (row * modules + col + hash) % 7;
        if (seed < 4) {
          canvas.drawRect(
            Rect.fromLTWH(
              col * moduleSize + 1,
              row * moduleSize + 1,
              moduleSize - 2,
              moduleSize - 2,
            ),
            paint,
          );
        }
      }
    }
  }

  void _drawFinder(Canvas canvas, Paint paint, int col, int row, double ms) {
    // Outer square
    canvas.drawRect(
      Rect.fromLTWH(col * ms, row * ms, 7 * ms, 7 * ms),
      paint,
    );
    // Inner white
    final whitePaint = Paint()..color = Colors.white;
    canvas.drawRect(
      Rect.fromLTWH(col * ms + ms, row * ms + ms, 5 * ms, 5 * ms),
      whitePaint,
    );
    // Inner dark
    canvas.drawRect(
      Rect.fromLTWH(col * ms + 2 * ms, row * ms + 2 * ms, 3 * ms, 3 * ms),
      paint,
    );
  }

  bool _isFinderRegion(int row, int col, int modules) {
    if (row < 8 && col < 8) return true;
    if (row < 8 && col >= modules - 8) return true;
    if (row >= modules - 8 && col < 8) return true;
    return false;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Action Buttons ────────────────────────────────────────────────────────────

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({required this.trip});
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (trip.isUpcoming) ...[
          VelvetButton(
            label: 'Modifier siège',
            onPressed: () => HapticFeedback.lightImpact(),
            style: VelvetButtonStyle.secondary,
            width: double.infinity,
            icon: const Icon(
              Icons.event_seat_outlined,
              size: 16,
              color: AppColors.textPrimary,
            ),
          ),
          const Gap(12),
        ],
        VelvetButton(
          label: 'Partager le billet',
          onPressed: () => HapticFeedback.lightImpact(),
          style: VelvetButtonStyle.lilac,
          width: double.infinity,
          icon: const Icon(
            Icons.share_outlined,
            size: 16,
            color: AppColors.deepForest,
          ),
        ),
        if (trip.isUpcoming) ...[
          const Gap(12),
          VelvetButton(
            label: 'Annuler le voyage',
            onPressed: () => _confirmCancel(context),
            style: VelvetButtonStyle.ghost,
            width: double.infinity,
          ),
        ],
      ],
    )
        .animate()
        .fadeIn(delay: 300.ms, duration: 400.ms)
        .slideY(begin: 0.1, end: 0);
  }

  void _confirmCancel(BuildContext context) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Gap(20),
            Text('Annuler ce voyage ?', style: AppTypography.headlineSmall),
            const Gap(8),
            Text(
              'Cette action est irréversible.',
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const Gap(24),
            VelvetButton(
              label: 'Oui, annuler',
              onPressed: () => Navigator.pop(context),
              width: double.infinity,
              style: VelvetButtonStyle.ghost,
            ),
            const Gap(10),
            VelvetButton(
              label: 'Garder mon voyage',
              onPressed: () => Navigator.pop(context),
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Not Found ─────────────────────────────────────────────────────────────────

class _NotFoundView extends StatelessWidget {
  const _NotFoundView({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded,
              color: AppColors.textMuted, size: 64),
          const Gap(16),
          Text('Voyage introuvable', style: AppTypography.headlineMedium),
          const Gap(24),
          VelvetButton(
            label: 'Retour',
            onPressed: onBack,
            style: VelvetButtonStyle.secondary,
          ),
        ],
      ),
    );
  }
}
