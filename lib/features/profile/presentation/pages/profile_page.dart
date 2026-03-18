import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';
import 'package:velvet/core/widgets/velvet_card.dart';
import 'package:velvet/features/profile/domain/entities/profile.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const _mockProfile = UserProfile(
    id: 'USR-001',
    firstName: 'Lucas',
    lastName: 'Martin',
    email: 'lucas.martin@email.com',
    loyaltyPoints: 2400,
    loyaltyLevel: 'silver',
    totalTrips: 12,
    totalKm: 2340,
    totalCO2Saved: 42.0,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceDark,
      body: SafeArea(
        child: _ProfileView(profile: _mockProfile),
      ),
    );
  }
}

// ── Profile View ──────────────────────────────────────────────────────────────

class _ProfileView extends StatelessWidget {
  const _ProfileView({required this.profile});
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              // Avatar + identity
              _ProfileHeader(profile: profile),
              const Gap(24),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    // Loyalty card
                    _LoyaltyCard(profile: profile),
                    const Gap(16),

                    // Stats row
                    _StatsRow(profile: profile),
                    const Gap(24),

                    // AI Bilan mensuel
                    _AIBilanCard(profile: profile),
                    const Gap(24),

                    // Preferences
                    _SectionLabel(label: 'Mes préférences'),
                    const Gap(8),
                    _SettingsGroup(
                      tiles: [
                        _SettingsTile(
                          label: 'Siège favori',
                          value: 'Fenêtre',
                          icon: Icons.event_seat_outlined,
                        ),
                        _SettingsTile(
                          label: 'Classe',
                          value: '2ème',
                          icon: Icons.star_border_rounded,
                        ),
                        _SettingsTile(
                          label: 'Notifications',
                          value: 'Activées',
                          icon: Icons.notifications_outlined,
                          valueColor: AppColors.success,
                        ),
                      ],
                    ),
                    const Gap(24),

                    // Settings
                    _SectionLabel(label: 'Paramètres'),
                    const Gap(8),
                    _SettingsGroup(
                      tiles: [
                        _SettingsTile(
                          label: 'Thème',
                          value: 'Sombre',
                          icon: Icons.dark_mode_outlined,
                        ),
                        _SettingsTile(
                          label: 'Langue',
                          value: 'Français',
                          icon: Icons.language_rounded,
                        ),
                        _SettingsTile(
                          label: 'Données & confidentialité',
                          icon: Icons.shield_outlined,
                          showChevron: true,
                          onTap: () {},
                        ),
                        _SettingsTile(
                          label: 'Aide & support',
                          icon: Icons.help_outline_rounded,
                          showChevron: true,
                          onTap: () {},
                        ),
                      ],
                    ),
                    const Gap(28),

                    // Logout
                    _LogoutButton(),
                    const Gap(40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Profile Header ────────────────────────────────────────────────────────────

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 8),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Glow radial discret derrière l'avatar
          Positioned(
            top: 0,
            child: Container(
              width: 220,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.velvetLilac.withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          Column(
            children: [
              // Avatar
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surfaceCard,
                  border: Border.all(
                    color: AppColors.velvetLilac.withValues(alpha: 0.45),
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.velvetLilac.withValues(alpha: 0.18),
                      blurRadius: 28,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    profile.initials,
                    style: AppTypography.headlineLarge.copyWith(
                      color: AppColors.textPrimary,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .scale(
                    begin: const Offset(0.8, 0.8),
                    end: const Offset(1.0, 1.0),
                    duration: 500.ms,
                    curve: Curves.easeOutBack,
                  ),
              const Gap(16),
              Text(
                profile.fullName,
                style: AppTypography.headlineMedium,
              )
                  .animate()
                  .fadeIn(delay: 100.ms, duration: 400.ms)
                  .slideY(begin: 0.1, end: 0),
              const Gap(4),
              Text(
                profile.email,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              )
                  .animate()
                  .fadeIn(delay: 150.ms, duration: 400.ms)
                  .slideY(begin: 0.1, end: 0),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Loyalty Card ──────────────────────────────────────────────────────────────

class _LoyaltyCard extends StatefulWidget {
  const _LoyaltyCard({required this.profile});
  final UserProfile profile;

  @override
  State<_LoyaltyCard> createState() => _LoyaltyCardState();
}

class _LoyaltyCardState extends State<_LoyaltyCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _progressAnim = Tween<double>(
      begin: 0.0,
      end: widget.profile.progressToNextLevel.clamp(0.0, 1.0),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    Future.delayed(300.ms, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    final isGold = profile.loyaltyLevel == 'gold';

    return VelvetCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'FIDÉLITÉ VELVET',
                style: AppTypography.overline.copyWith(
                  letterSpacing: 2,
                ),
              ),
              // Level badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: profile.levelColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: profile.levelColor.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: profile.levelColor,
                      ),
                    ),
                    const Gap(5),
                    Text(
                      'Niveau ${profile.levelLabel}',
                      style: AppTypography.labelSmall.copyWith(
                        color: profile.levelColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Gap(20),

          // Points + progress
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                profile.loyaltyPoints.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]} '),
                style: AppTypography.priceLarge.copyWith(
                  color: profile.levelColor,
                  letterSpacing: -0.5,
                ),
              )
                  .animate()
                  .fadeIn(delay: 200.ms, duration: 400.ms)
                  .scale(
                    begin: const Offset(0.8, 0.8),
                    end: const Offset(1.0, 1.0),
                    delay: 200.ms,
                    duration: 400.ms,
                    curve: Curves.easeOutBack,
                  ),
              const Gap(6),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'pts',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const Spacer(),
              if (!isGold)
                Text(
                  '${profile.pointsToNextLevel} pts pour ${profile.nextLevelLabel} →',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
          const Gap(12),

          if (!isGold) ...[
            // Progress track
            AnimatedBuilder(
              animation: _progressAnim,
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
                      widthFactor: _progressAnim.value,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.surfaceCardHigh,
                              AppColors.velvetLilac,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  AppColors.velvetLilac.withValues(alpha: 0.35),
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
            const Gap(8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  profile.levelLabel,
                  style: AppTypography.caption.copyWith(
                    color: profile.levelColor,
                  ),
                ),
                Text(
                  profile.nextLevelLabel,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.velvetLilac,
                  ),
                ),
              ],
            ),
          ] else
            Center(
              child: Text(
                '🏆 Niveau maximum atteint',
                style: AppTypography.caption.copyWith(
                  color: const Color(0xFFD4A853),
                ),
              ),
            ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 100.ms, duration: 400.ms)
        .slideY(begin: 0.1, end: 0);
  }
}

// ── Stats Row ─────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.profile});
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return VelvetCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _StatBox(
              value: profile.totalTrips.toString(),
              label: 'voyages',
            ),
          ),
          Container(width: 1, height: 40, color: AppColors.surfaceBorder),
          Expanded(
            child: _StatBox(
              value: _formatKm(profile.totalKm),
              label: 'kilomètres',
            ),
          ),
          Container(width: 1, height: 40, color: AppColors.surfaceBorder),
          Expanded(
            child: _StatBox(
              value: '${profile.totalCO2Saved.toStringAsFixed(0)} kg',
              label: 'CO₂ économisé',
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 150.ms, duration: 400.ms)
        .slideY(begin: 0.1, end: 0);
  }

  String _formatKm(double km) {
    if (km >= 1000) {
      return '${(km / 1000).toStringAsFixed(1)} k';
    }
    return km.toStringAsFixed(0);
  }
}

class _StatBox extends StatefulWidget {
  const _StatBox({required this.value, required this.label});
  final String value;
  final String label;

  @override
  State<_StatBox> createState() => _StatBoxState();
}

class _StatBoxState extends State<_StatBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    Future.delayed(250.ms, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: Column(
        children: [
          Text(
            widget.value,
            style: AppTypography.displaySmall.copyWith(fontSize: 22),
            textAlign: TextAlign.center,
          ),
          const Gap(3),
          Text(
            widget.label,
            style: AppTypography.bodySmall.copyWith(fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ── AI Bilan Card ─────────────────────────────────────────────────────────────

class _AIBilanCard extends StatelessWidget {
  const _AIBilanCard({required this.profile});
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              '✦',
              style: TextStyle(color: AppColors.velvetLilac, fontSize: 13),
            ),
            const Gap(7),
            Text(
              'Bilan IA · Mars 2026',
              style: AppTypography.headlineSmall.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const Gap(12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.velvetLilac.withValues(alpha: 0.10),
                AppColors.forestGreen.withValues(alpha: 0.08),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.velvetLilac.withValues(alpha: 0.20),
            ),
          ),
          child: Column(
            children: [
              // Top stats row
              Row(
                children: [
                  _BilanStat(
                    value: '4',
                    label: 'Voyages',
                    icon: Icons.train_rounded,
                    color: AppColors.velvetLilac,
                  ),
                  _BilanStat(
                    value: '234 kg',
                    label: 'CO₂ économisé',
                    icon: Icons.eco_rounded,
                    color: AppColors.success,
                  ),
                  _BilanStat(
                    value: '87€',
                    label: 'Économisés',
                    icon: Icons.savings_rounded,
                    color: AppColors.priceCheap,
                  ),
                ],
              ),
              const Gap(16),
              // Divider
              Container(height: 1, color: AppColors.surfaceBorder),
              const Gap(14),
              // Insight text
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 14,
                    color: AppColors.velvetLilac,
                  ),
                  const Gap(8),
                  Expanded(
                    child: Text(
                      "Vous voyagez principalement le vendredi. Réservez 7j à l'avance pour économiser en moyenne 23% sur vos prochains trajets.",
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(12),
              // Punctuality score
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Score ponctualité Velvet',
                          style: AppTypography.caption.copyWith(fontSize: 10),
                        ),
                        const Gap(4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: const LinearProgressIndicator(
                            value: 0.94,
                            minHeight: 5,
                            backgroundColor: AppColors.surfaceCardHigh,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.success,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(12),
                  Text(
                    '94%',
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    )
        .animate()
        .fadeIn(duration: 450.ms, delay: 100.ms)
        .slideY(begin: 0.08, end: 0);
  }
}

class _BilanStat extends StatelessWidget {
  const _BilanStat({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 17),
          ),
          const Gap(6),
          Text(
            value,
            style: AppTypography.labelLarge.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: AppTypography.caption.copyWith(fontSize: 9),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ── Settings ──────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        label,
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.textMuted,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.tiles});
  final List<_SettingsTile> tiles;

  @override
  Widget build(BuildContext context) {
    return VelvetCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: tiles.asMap().entries.map((entry) {
          final isLast = entry.key == tiles.length - 1;
          return Column(
            children: [
              entry.value,
              if (!isLast)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(
                    height: 1,
                    color: AppColors.surfaceBorder,
                  ),
                ),
            ],
          );
        }).toList(),
      ),
    )
        .animate()
        .fadeIn(delay: 200.ms, duration: 400.ms)
        .slideY(begin: 0.08, end: 0);
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.label,
    required this.icon,
    this.value,
    this.valueColor,
    this.showChevron = false,
    this.onTap,
  });
  final String label;
  final IconData icon;
  final String? value;
  final Color? valueColor;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap?.call();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 18, color: AppColors.textSecondary),
              const Gap(12),
              Expanded(
                child: Text(label, style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                )),
              ),
              if (value != null)
                Text(
                  value!,
                  style: AppTypography.labelSmall.copyWith(
                    color: valueColor ?? AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (showChevron) ...[
                const Gap(4),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Logout Button ─────────────────────────────────────────────────────────────

class _LogoutButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        _showLogoutSheet(context);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.error.withValues(alpha: 0.2),
          ),
        ),
        child: Center(
          child: Text(
            'Se déconnecter',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.error,
              fontSize: 15,
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: 350.ms, duration: 400.ms)
        .slideY(begin: 0.1, end: 0);
  }

  void _showLogoutSheet(BuildContext context) {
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
            const Gap(24),
            const Icon(
              Icons.logout_rounded,
              size: 40,
              color: AppColors.error,
            ),
            const Gap(16),
            Text('Se déconnecter ?', style: AppTypography.headlineSmall),
            const Gap(8),
            Text(
              'Vous serez redirigé vers la page de connexion.',
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const Gap(28),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.surfaceBorder),
                      ),
                      child: Center(
                        child: Text(
                          'Annuler',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/');
                    },
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.error.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Déconnecter',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
