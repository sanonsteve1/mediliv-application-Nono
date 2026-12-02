import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_assets.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';

class _BannerSlide {
  const _BannerSlide({
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onTapRoute,
    required this.gradient,
  });

  final String title;
  final String subtitle;
  final String ctaLabel;
  final String onTapRoute;
  final List<Color> gradient;
}

/// Carrousel promotionnel automatique de l'accueil Mediliv.
class HomeBannerCarousel extends StatefulWidget {
  const HomeBannerCarousel({super.key});

  @override
  State<HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<HomeBannerCarousel> {
  static const _autoPlayDuration = Duration(seconds: 4);

  final _pageController = PageController(viewportFraction: 1);
  int _currentIndex = 0;
  Timer? _timer;

  static const _slides = [
    _BannerSlide(
      title: 'Des spécialistes près de vous',
      subtitle:
          'Réservez un rendez-vous rapidement, près de chez vous.',
      ctaLabel: 'Découvrir nos services',
      onTapRoute: AppRoutes.specialists,
      gradient: [AppColors.primary, AppColors.secondary],
    ),
    _BannerSlide(
      title: 'Prenez soin de vous, simplement',
      subtitle:
          'Retrouvez vos essentiels santé et bien-être en quelques clics.',
      ctaLabel: 'Découvrir la boutique',
      onTapRoute: AppRoutes.catalog,
      gradient: [AppColors.secondary, AppColors.primary],
    ),
    _BannerSlide(
      title: 'Pharmacies de garde',
      subtitle:
          'Localisez rapidement une pharmacie ouverte près de chez vous.',
      ctaLabel: 'Voir les pharmacies',
      onTapRoute: AppRoutes.pharmaciesOnDuty,
      gradient: [Color(0xFF0F7A56), AppColors.secondary],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _timer?.cancel();
    _timer = Timer.periodic(_autoPlayDuration, (_) {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_currentIndex + 1) % _slides.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _pauseAutoPlayTemporarily() {
    _timer?.cancel();
    Future<void>.delayed(const Duration(seconds: 6), () {
      if (mounted) _startAutoPlay();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 178,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _slides.length,
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
            },
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: _BannerCard(
                  slide: _slides[index],
                  onPointerDown: _pauseAutoPlayTemporarily,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_slides.length, (index) {
            final isActive = index == _currentIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: isActive ? 18 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : AppColors.border,
                borderRadius: BorderRadius.circular(8),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({
    required this.slide,
    required this.onPointerDown,
  });

  final _BannerSlide slide;
  final VoidCallback onPointerDown;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => onPointerDown(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: slide.gradient,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.18),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    slide.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Text(
                      slide.subtitle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        height: 1.4,
                        color: AppColors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () {
                      final route = slide.onTapRoute;
                      if (route == AppRoutes.catalog ||
                          route == AppRoutes.appointments ||
                          route == AppRoutes.home) {
                        context.go(route);
                      } else {
                        context.push(route);
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          slide.ctaLabel,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_rounded, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                AppAssets.logo,
                width: 92,
                height: 92,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Conservé pour compatibilité d'import éventuel.
@Deprecated('Utiliser HomeBannerCarousel')
class HomeBanner extends StatelessWidget {
  const HomeBanner({super.key});

  @override
  Widget build(BuildContext context) => const HomeBannerCarousel();
}
