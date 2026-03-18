import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/widgets/velvet_button.dart';

// ── Slide data model ──────────────────────────────────────────────────────────

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.illustrationBuilder,
    required this.title,
    required this.subtitle,
  });

  final WidgetBuilder illustrationBuilder;
  final String title;
  final String subtitle;
}

// ── Illustration painters & widgets ──────────────────────────────────────────

class _TGVIllustration extends StatelessWidget {
  const _TGVIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow ring
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.velvetLilac.withValues(alpha: 0.15),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          // Inner circle
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1A3D2A),
                  AppColors.forestGreen,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.velvetLilac.withValues(alpha: 0.20),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
                BoxShadow(
                  color: AppColors.deepForest.withValues(alpha: 0.6),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
              border: Border.all(
                color: AppColors.velvetLilac.withValues(alpha: 0.25),
                width: 1.5,
              ),
            ),
            child: CustomPaint(
              painter: _TGVPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class _TGVPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.velvetLilac
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final cy = size.height / 2;

    // TGV body — elongated aerodynamic shape
    final bodyPath = Path();
    // Main body rectangle
    bodyPath.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: 80, height: 22),
        const Radius.circular(4),
      ),
    );
    canvas.drawPath(bodyPath, paint);

    // Nose cone (pointed front)
    final nosePath = Path();
    nosePath.moveTo(cx + 40, cy - 11);
    nosePath.lineTo(cx + 58, cy);
    nosePath.lineTo(cx + 40, cy + 11);
    nosePath.close();
    canvas.drawPath(nosePath, paint);

    // Rear cab
    final rearPath = Path();
    rearPath.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - 55, cy - 9, 15, 18),
        const Radius.circular(3),
      ),
    );
    canvas.drawPath(rearPath, paint);

    // Windows stripe
    final windowPaint = Paint()
      ..color = AppColors.deepForest.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx + 5, cy - 2), width: 60, height: 6),
        const Radius.circular(2),
      ),
      windowPaint,
    );

    // Wheels
    final wheelPaint = Paint()
      ..color = AppColors.velvetLilac.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    for (final xPos in [cx - 28.0, cx - 6.0, cx + 16.0, cx + 34.0]) {
      canvas.drawCircle(Offset(xPos, cy + 14), 5, wheelPaint);
    }

    // Speed lines
    final linePaint = Paint()
      ..color = AppColors.velvetLilac.withValues(alpha: 0.3)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < 3; i++) {
      final y = cy - 6 + (i * 5.0);
      final length = 16.0 - (i * 3);
      canvas.drawLine(
        Offset(cx - 56 - length, y),
        Offset(cx - 56, y),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(_TGVPainter oldDelegate) => false;
}

class _SparkleIllustration extends StatelessWidget {
  const _SparkleIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.velvetLilac.withValues(alpha: 0.12),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          // Inner circle
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF2A1F3D),
                  Color(0xFF1A1430),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.velvetLilac.withValues(alpha: 0.25),
                  blurRadius: 35,
                  spreadRadius: 3,
                ),
              ],
              border: Border.all(
                color: AppColors.velvetLilac.withValues(alpha: 0.30),
                width: 1.5,
              ),
            ),
            child: CustomPaint(
              painter: _SparklePainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    void drawStar(Offset center, double outerR, double innerR, Color color) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      final path = Path();
      const points = 4;
      for (var i = 0; i < points * 2; i++) {
        final radius = i.isEven ? outerR : innerR;
        final angle = (i * math.pi) / points - math.pi / 2;
        final x = center.dx + radius * math.cos(angle);
        final y = center.dy + radius * math.sin(angle);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }

    // Central large sparkle
    drawStar(
      Offset(cx, cy),
      28,
      10,
      AppColors.velvetLilac,
    );

    // Smaller sparkles orbiting
    drawStar(
      Offset(cx + 32, cy - 22),
      10,
      4,
      AppColors.velvetLilac.withValues(alpha: 0.7),
    );
    drawStar(
      Offset(cx - 30, cy - 18),
      7,
      3,
      AppColors.velvetLilac.withValues(alpha: 0.5),
    );
    drawStar(
      Offset(cx + 18, cy + 30),
      6,
      2,
      AppColors.velvetLilac.withValues(alpha: 0.4),
    );

    // Dot constellation
    final dotPaint = Paint()
      ..color = AppColors.velvetLilac.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(cx - 36, cy + 20), 2.5, dotPaint);
    canvas.drawCircle(Offset(cx + 38, cy + 14), 2, dotPaint);
    canvas.drawCircle(Offset(cx - 20, cy + 36), 1.5, dotPaint);
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) => false;
}

class _ShieldIllustration extends StatelessWidget {
  const _ShieldIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.success.withValues(alpha: 0.10),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          // Inner circle
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0E2E1E),
                  Color(0xFF061810),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.success.withValues(alpha: 0.20),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
              ],
              border: Border.all(
                color: AppColors.success.withValues(alpha: 0.25),
                width: 1.5,
              ),
            ),
            child: CustomPaint(
              painter: _ShieldPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    final shieldPaint = Paint()
      ..color = AppColors.success.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    // Shield shape
    final shieldPath = Path();
    shieldPath.moveTo(cx, cy - 30);
    shieldPath.lineTo(cx + 24, cy - 20);
    shieldPath.lineTo(cx + 24, cy + 2);
    shieldPath.quadraticBezierTo(cx + 24, cy + 18, cx, cy + 30);
    shieldPath.quadraticBezierTo(cx - 24, cy + 18, cx - 24, cy + 2);
    shieldPath.lineTo(cx - 24, cy - 20);
    shieldPath.close();
    canvas.drawPath(shieldPath, shieldPaint);

    // Inner shield highlight
    final highlightPaint = Paint()
      ..color = AppColors.deepForest.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    final innerPath = Path();
    innerPath.moveTo(cx, cy - 22);
    innerPath.lineTo(cx + 16, cy - 14);
    innerPath.lineTo(cx + 16, cy + 2);
    innerPath.quadraticBezierTo(cx + 16, cy + 14, cx, cy + 22);
    innerPath.quadraticBezierTo(cx - 16, cy + 14, cx - 16, cy + 2);
    innerPath.lineTo(cx - 16, cy - 14);
    innerPath.close();
    canvas.drawPath(innerPath, highlightPaint);

    // Checkmark
    final checkPaint = Paint()
      ..color = AppColors.deepForest
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final checkPath = Path();
    checkPath.moveTo(cx - 10, cy);
    checkPath.lineTo(cx - 3, cy + 8);
    checkPath.lineTo(cx + 11, cy - 8);
    canvas.drawPath(checkPath, checkPaint);
  }

  @override
  bool shouldRepaint(_ShieldPainter oldDelegate) => false;
}

// ── Main OnboardingPage ───────────────────────────────────────────────────────

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late final PageController _pageController;
  int _currentPage = 0;

  late final List<_OnboardingSlide> _slides;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    _slides = [
      _OnboardingSlide(
        illustrationBuilder: (_) => const _TGVIllustration(),
        title: 'Réservez\nen 3 taps',
        subtitle:
            'Trouvez, choisissez, payez.\nSans friction, sans formulaire interminable.',
      ),
      _OnboardingSlide(
        illustrationBuilder: (_) => const _SparkleIllustration(),
        title: "L'IA travaille\npour vous",
        subtitle:
            'Prix intelligents, sièges mémorisés,\nalertes avant les autres.',
      ),
      _OnboardingSlide(
        illustrationBuilder: (_) => const _ShieldIllustration(),
        title: 'Zéro\nsurprise',
        subtitle:
            'Rebooking en 1 tap, remboursement\nautomatique. On s\'occupe de tout.',
      ),
    ];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
  }

  void _goToNextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated background
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _backgroundColors[_currentPage],
              ),
            ),
          ),

          // Skip button — always visible top right
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 12, right: 20),
                child: AnimatedOpacity(
                  opacity: _currentPage < _slides.length - 1 ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: TextButton(
                    onPressed: _currentPage < _slides.length - 1
                        ? () => context.go('/login')
                        : null,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    child: Text(
                      'Passer',
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Page view
          PageView.builder(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            itemCount: _slides.length,
            itemBuilder: (context, index) {
              return _OnboardingSlideView(
                slide: _slides[index],
                pageController: _pageController,
                slideIndex: index,
                currentPage: _currentPage,
              );
            },
          ),

          // Bottom controls overlay
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: _BottomControls(
                currentPage: _currentPage,
                totalPages: _slides.length,
                pageController: _pageController,
                onNext: _goToNextPage,
                onStart: () => context.go('/login'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const List<List<Color>> _backgroundColors = [
    [AppColors.forestGreen, AppColors.deepForest],
    [Color(0xFF1A1030), Color(0xFF0A0818)],
    [Color(0xFF0A2018), AppColors.deepForest],
  ];
}

// ── Single slide view with parallax ─────────────────────────────────────────

class _OnboardingSlideView extends StatelessWidget {
  const _OnboardingSlideView({
    required this.slide,
    required this.pageController,
    required this.slideIndex,
    required this.currentPage,
  });

  final _OnboardingSlide slide;
  final PageController pageController;
  final int slideIndex;
  final int currentPage;

  @override
  Widget build(BuildContext context) {
    final isActive = currentPage == slideIndex;

    return Column(
      children: [
        // Illustration area — top 45%
        Expanded(
          flex: 45,
          child: _ParallaxIllustration(
            pageController: pageController,
            slideIndex: slideIndex,
            child: slide.illustrationBuilder(context),
          ),
        ),

        // Text content — bottom 55%
        Expanded(
          flex: 55,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(32, 8, 32, 140),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: isActive
                      ? Text(
                          slide.title,
                          key: ValueKey('title_$slideIndex'),
                          style: GoogleFonts.dmSerifDisplay(
                            fontSize: 44,
                            fontWeight: FontWeight.w400,
                            height: 1.12,
                            letterSpacing: -1.0,
                            color: AppColors.textPrimary,
                          ),
                        )
                          .animate(key: ValueKey('title_anim_$slideIndex'))
                          .fadeIn(
                            duration: 500.ms,
                            curve: Curves.easeOut,
                          )
                          .slideX(
                            begin: 0.3,
                            end: 0.0,
                            duration: 500.ms,
                            curve: Curves.easeOutCubic,
                          )
                      : const SizedBox.shrink(),
                ),

                const SizedBox(height: 16),

                // Subtitle
                if (isActive)
                  Text(
                    slide.subtitle,
                    style: GoogleFonts.dmSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      height: 1.6,
                      color: AppColors.textSecondary,
                    ),
                  )
                      .animate(key: ValueKey('subtitle_anim_$slideIndex'))
                      .fadeIn(
                        delay: 100.ms,
                        duration: 500.ms,
                        curve: Curves.easeOut,
                      ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Parallax illustration container ─────────────────────────────────────────

class _ParallaxIllustration extends StatefulWidget {
  const _ParallaxIllustration({
    required this.pageController,
    required this.slideIndex,
    required this.child,
  });

  final PageController pageController;
  final int slideIndex;
  final Widget child;

  @override
  State<_ParallaxIllustration> createState() => _ParallaxIllustrationState();
}

class _ParallaxIllustrationState extends State<_ParallaxIllustration> {
  double _parallaxOffset = 0.0;

  @override
  void initState() {
    super.initState();
    widget.pageController.addListener(_onPageScroll);
  }

  @override
  void dispose() {
    widget.pageController.removeListener(_onPageScroll);
    super.dispose();
  }

  void _onPageScroll() {
    if (!widget.pageController.hasClients) return;
    final page = widget.pageController.page ?? 0.0;
    final delta = (page - widget.slideIndex) * 40.0;
    if (mounted) {
      setState(() => _parallaxOffset = delta);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, _parallaxOffset),
      child: Center(child: widget.child),
    );
  }
}

// ── Bottom controls ──────────────────────────────────────────────────────────

class _BottomControls extends StatelessWidget {
  const _BottomControls({
    required this.currentPage,
    required this.totalPages,
    required this.pageController,
    required this.onNext,
    required this.onStart,
  });

  final int currentPage;
  final int totalPages;
  final PageController pageController;
  final VoidCallback onNext;
  final VoidCallback onStart;

  bool get _isLastPage => currentPage == totalPages - 1;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Page indicator
          SmoothPageIndicator(
            controller: pageController,
            count: totalPages,
            effect: WormEffect(
              dotHeight: 8,
              dotWidth: 8,
              activeDotColor: AppColors.velvetLilac,
              dotColor: Colors.white.withValues(alpha: 0.25),
              spacing: 10,
            ),
          ),

          const SizedBox(height: 28),

          // CTA Button
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: _isLastPage
                ? VelvetButton(
                    key: const ValueKey('start_btn'),
                    label: 'Commencer',
                    onPressed: onStart,
                    width: double.infinity,
                    trailingIcon: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  )
                : _OutlinedNextButton(
                    key: const ValueKey('next_btn'),
                    onPressed: onNext,
                  ),
          ),
        ],
      ),
    );
  }
}

class _OutlinedNextButton extends StatefulWidget {
  const _OutlinedNextButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_OutlinedNextButton> createState() => _OutlinedNextButtonState();
}

class _OutlinedNextButtonState extends State<_OutlinedNextButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      reverseDuration: const Duration(milliseconds: 150),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _pressController.forward(),
      onTapUp: (_) {
        _pressController.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _pressController.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnim,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnim.value,
          child: child,
        ),
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.velvetLilac.withValues(alpha: 0.45),
                width: 1.5,
              ),
              color: AppColors.velvetLilac.withValues(alpha: 0.08),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Suivant',
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.velvetLilac,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.velvetLilac,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
