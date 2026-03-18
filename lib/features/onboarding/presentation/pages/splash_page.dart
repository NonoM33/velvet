import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:velvet/core/theme/app_colors.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _scheduleNavigation();
  }

  void _scheduleNavigation() {
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        context.go('/onboarding');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.forestGreen, AppColors.deepForest],
          ),
        ),
        child: Stack(
          children: [
            // Subtle ambient glow behind logo
            Positioned(
              top: MediaQuery.of(context).size.height * 0.3,
              left: MediaQuery.of(context).size.width * 0.1,
              right: MediaQuery.of(context).size.width * 0.1,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.velvetLilac.withValues(alpha: 0.08),
                      blurRadius: 120,
                      spreadRadius: 60,
                    ),
                  ],
                ),
              ),
            ),
            // Positioned.fill pour que SafeArea prenne toute la largeur du Stack
            Positioned.fill(
              child: SafeArea(
                child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Wordmark — padding left = letterSpacing pour compenser l'espace trailing
                  Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Text(
                      'VELVET',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.dmSerifDisplay(
                        fontSize: 52,
                        fontWeight: FontWeight.w400,
                        color: AppColors.ivory,
                        letterSpacing: 10,
                        height: 1.0,
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(
                        duration: 600.ms,
                        curve: Curves.easeOut,
                      )
                      .slideY(
                        begin: 0.3,
                        end: 0.0,
                        duration: 600.ms,
                        curve: Curves.easeOutCubic,
                      ),

                  const SizedBox(height: 20),

                  // Separator line
                  Container(
                    width: 80,
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.velvetLilac.withValues(alpha: 0.8),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(
                        delay: 350.ms,
                        duration: 500.ms,
                      )
                      .scaleX(
                        begin: 0.0,
                        end: 1.0,
                        delay: 350.ms,
                        duration: 600.ms,
                        curve: Curves.easeOutCubic,
                      ),

                  const SizedBox(height: 16),

                  // Tagline
                  Text(
                    'Le voyage réinventé',
                    style: GoogleFonts.dmSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.4,
                    ),
                  )
                      .animate()
                      .fadeIn(
                        delay: 600.ms,
                        duration: 400.ms,
                        curve: Curves.easeOut,
                      ),
                ],
              ),
            ),
            ),  // Positioned.fill
          ],
        ),
      ),
    );
  }
}
