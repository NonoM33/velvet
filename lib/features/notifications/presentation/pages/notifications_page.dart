import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';

// ── Data model ────────────────────────────────────────────────────────────────

enum _NotifType { trip, price, ai, disruption }

class _Notification {
  const _Notification({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.time,
    this.isRead = false,
    this.tag,
  });
  final _NotifType type;
  final String title;
  final String subtitle;
  final String time;
  final bool isRead;
  final String? tag;
}

const _notifications = [
  _Notification(
    type: _NotifType.trip,
    title: 'Départ dans 2h · VLT 6003',
    subtitle:
        'Paris Montparnasse → Bordeaux Saint-Jean · Voiture 4, Siège 22A · Quai 8',
    time: 'Maintenant',
    tag: 'AUJOURD\'HUI',
  ),
  _Notification(
    type: _NotifType.price,
    title: 'Prix en baisse — Paris → Rennes',
    subtitle:
        'Le trajet est passé de 45€ à 29€. Plus que 3 jours à ce tarif.',
    time: 'Il y a 14 min',
  ),
  _Notification(
    type: _NotifType.ai,
    title: 'L\'IA a détecté votre prochain voyage',
    subtitle:
        'Vous voyagez souvent le vendredi vers Bordeaux. Réservez 7j à l\'avance pour économiser en moyenne 23%.',
    time: 'Il y a 1h',
  ),
  _Notification(
    type: _NotifType.disruption,
    title: 'Perturbation · Paris-Bordeaux',
    subtitle:
        'Retards de 10 à 20 min en raison de travaux. Votre train VLT 6003 n\'est pas impacté.',
    time: 'Il y a 2h',
    isRead: true,
  ),
  _Notification(
    type: _NotifType.price,
    title: '🔥 Dernières places — Bordeaux → Paris',
    subtitle:
        'Il ne reste que 4 places à 39€ pour dimanche 22 mars. Réservez maintenant !',
    time: 'Hier',
    isRead: true,
    tag: 'HIER',
  ),
  _Notification(
    type: _NotifType.ai,
    title: 'Prédiction IA · Prix en hausse',
    subtitle:
        'Les prix Paris-Bordeaux vont augmenter de ~18% la semaine prochaine. Bonne période pour réserver.',
    time: 'Hier',
    isRead: true,
  ),
  _Notification(
    type: _NotifType.trip,
    title: '🎉 Velvet Club — Statut Silver atteint',
    subtitle:
        'Félicitations ! Vous avez accumulé 1 250 points. Nouveaux avantages : accès salons, embarquement prioritaire.',
    time: 'Il y a 3 jours',
    isRead: true,
    tag: 'IL Y A 3 JOURS',
  ),
  _Notification(
    type: _NotifType.trip,
    title: 'Votre billet est prêt',
    subtitle:
        'TGV Paris → Bordeaux · Mardi 17 mars · 08:30 → 10:40 · Voiture 6, Siège 14D',
    time: 'Il y a 5 jours',
    isRead: true,
  ),
];

// ── Page ─────────────────────────────────────────────────────────────────────

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  int _activeTab = 0;
  static const _tabs = ['Toutes', 'Voyages', 'Prix', 'IA'];

  List<_Notification> get _filtered {
    if (_activeTab == 0) return _notifications;
    final types = [
      null,
      [_NotifType.trip],
      [_NotifType.price],
      [_NotifType.ai, _NotifType.disruption],
    ];
    return _notifications
        .where((n) => types[_activeTab]!.contains(n.type))
        .toList();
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
            // ── App bar ───────────────────────────────────────────────
            Container(
              padding: EdgeInsets.fromLTRB(8, topPadding + 8, 16, 14),
              decoration: const BoxDecoration(
                color: AppColors.surfaceCard,
                border: Border(
                  bottom:
                      BorderSide(color: AppColors.surfaceBorder, width: 1),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.go('/home'),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.textSecondary,
                      size: 22,
                    ),
                  ),
                  const Gap(4),
                  Expanded(
                    child: Text(
                      'Notifications',
                      style: AppTypography.headlineSmall.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.forestGreen.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${_notifications.where((n) => !n.isRead).length} nouvelles',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 300.ms),

            // ── Filter tabs ───────────────────────────────────────────
            Container(
              color: AppColors.surfaceCard,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Row(
                children: List.generate(_tabs.length, (i) {
                  final isActive = i == _activeTab;
                  return Padding(
                    padding: EdgeInsets.only(
                        right: i < _tabs.length - 1 ? 8 : 0),
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _activeTab = i);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.forestGreen
                              : AppColors.surfaceDark,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isActive
                                ? AppColors.forestGreen
                                : AppColors.surfaceBorder,
                          ),
                        ),
                        child: Text(
                          _tabs[i],
                          style: AppTypography.labelMedium.copyWith(
                            fontSize: 12,
                            color: isActive
                                ? AppColors.textPrimary
                                : AppColors.textMuted,
                            fontWeight: isActive
                                ? FontWeight.w600
                                : FontWeight.w400,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ).animate().fadeIn(duration: 300.ms, delay: 60.ms),

            // ── Notifications list ────────────────────────────────────
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(0, 8, 0, 100),
                physics: const BouncingScrollPhysics(),
                itemCount: _filtered.length,
                itemBuilder: (context, i) {
                  final notif = _filtered[i];
                  final showTag = notif.tag != null;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showTag)
                        Padding(
                          padding:
                              const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: Text(
                            notif.tag!,
                            style: AppTypography.overline.copyWith(
                              fontSize: 10,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      _NotificationCard(notif: notif, index: i),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Notification card ─────────────────────────────────────────────────────────

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notif, required this.index});
  final _Notification notif;
  final int index;

  Color get _iconBg {
    switch (notif.type) {
      case _NotifType.trip:
        return AppColors.forestGreen;
      case _NotifType.price:
        return const Color(0xFF1A2035);
      case _NotifType.ai:
        return const Color(0xFF1E1530);
      case _NotifType.disruption:
        return const Color(0xFF2B1A1A);
    }
  }

  Color get _iconColor {
    switch (notif.type) {
      case _NotifType.trip:
        return AppColors.velvetLilac;
      case _NotifType.price:
        return AppColors.priceCheap;
      case _NotifType.ai:
        return AppColors.velvetLilac;
      case _NotifType.disruption:
        return AppColors.warning;
    }
  }

  IconData get _icon {
    switch (notif.type) {
      case _NotifType.trip:
        return Icons.train_rounded;
      case _NotifType.price:
        return Icons.euro_rounded;
      case _NotifType.ai:
        return Icons.auto_awesome_rounded;
      case _NotifType.disruption:
        return Icons.warning_amber_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: notif.isRead
            ? AppColors.surfaceCard.withValues(alpha: 0.60)
            : AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: notif.isRead
              ? AppColors.surfaceBorder.withValues(alpha: 0.50)
              : AppColors.surfaceBorder,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_icon, color: _iconColor, size: 18),
          ),
          const Gap(12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notif.title,
                        style: AppTypography.labelLarge.copyWith(
                          fontSize: 13,
                          fontWeight: notif.isRead
                              ? FontWeight.w500
                              : FontWeight.w700,
                          color: notif.isRead
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ),
                    const Gap(8),
                    if (!notif.isRead)
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.velvetLilac,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const Gap(4),
                Text(
                  notif.subtitle,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12,
                    color: notif.isRead
                        ? AppColors.textMuted
                        : AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const Gap(6),
                Text(
                  notif.time,
                  style: AppTypography.caption.copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: index * 40))
        .fadeIn(duration: 350.ms, curve: Curves.easeOut)
        .slideX(
          begin: 0.04,
          end: 0,
          duration: 350.ms,
          curve: Curves.easeOut,
        );
  }
}
