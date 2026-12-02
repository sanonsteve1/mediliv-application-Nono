import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_assets.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/onboarding/presentation/widgets/benefit_item.dart';
import 'package:mediliv/features/onboarding/presentation/widgets/onboarding_page_indicator.dart';

/// Contenu d'une page d'onboarding (extensible).
class OnboardingSlide {
  const OnboardingSlide({
    required this.title,
    required this.description,
    required this.illustrationAsset,
    required this.benefits,
  });

  final String title;
  final String description;
  final String illustrationAsset;
  final List<BenefitItem> benefits;
}

/// Écran de bienvenue / onboarding Mediliv.
class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final _pageController = PageController();
  int _currentIndex = 0;

  late final List<OnboardingSlide> _slides = [
    const OnboardingSlide(
      title: 'La santé à portée de main',
      description:
          'Commandez vos produits de parapharmacie, prenez rendez-vous avec '
          'des spécialistes et trouvez rapidement les pharmacies et centres '
          'de santé près de vous.',
      illustrationAsset: AppAssets.welcomeIllustration,
      benefits: [
        BenefitItem(
          icon: Icons.shopping_bag_outlined,
          title: 'Produits de parapharmacie',
          description: 'Vos essentiels santé en quelques clics.',
        ),
        BenefitItem(
          icon: Icons.calendar_month_outlined,
          title: 'Rendez-vous médicaux',
          description: 'Trouvez un spécialiste et réservez facilement.',
        ),
        BenefitItem(
          icon: Icons.location_on_outlined,
          title: 'Santé à proximité',
          description:
              'Localisez les pharmacies de garde et les établissements de santé.',
        ),
      ],
    ),
  ];

  void _goToAuth() => context.push(AppRoutes.auth);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final footer = _WelcomeFooter(
              length: _slides.length,
              currentIndex: _currentIndex,
              bottomInset: bottomInset,
              onContinue: _goToAuth,
            );
            final slides = PageView.builder(
              controller: _pageController,
              itemCount: _slides.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) {
                return _OnboardingSlideView(slide: _slides[index]);
              },
            );

            // Au premier cadrage Chrome, la surface peut mesurer 1 px.
            if (constraints.maxHeight < 520) {
              return SingleChildScrollView(
                child: Column(
                  children: [
                    ..._slides.map(
                      (slide) => _OnboardingSlideView(
                        slide: slide,
                        scrollable: false,
                      ),
                    ),
                    footer,
                  ],
                ),
              );
            }

            return Column(
              children: [
                Expanded(child: slides),
                footer,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WelcomeFooter extends StatelessWidget {
  const _WelcomeFooter({
    required this.length,
    required this.currentIndex,
    required this.bottomInset,
    required this.onContinue,
  });

  final int length;
  final int currentIndex;
  final double bottomInset;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 8, 24, 16 + bottomInset * 0.2),
      child: Column(
        children: [
          OnboardingPageIndicator(
            length: length,
            currentIndex: currentIndex,
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Commencer',
            onPressed: onContinue,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onContinue,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
            ),
            child: const Text("J'ai déjà un compte"),
          ),
        ],
      ),
    );
  }
}

class _OnboardingSlideView extends StatelessWidget {
  const _OnboardingSlideView({
    required this.slide,
    this.scrollable = true,
  });

  final OnboardingSlide slide;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Image.asset(
              slide.illustrationAsset,
              height: MediaQuery.sizeOf(context).height * 0.22,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            slide.description,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          ...slide.benefits.map(
            (benefit) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: benefit,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );

    if (!scrollable) return content;
    return SingleChildScrollView(child: content);
  }
}
