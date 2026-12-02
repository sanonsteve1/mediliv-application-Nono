import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_assets.dart';
import 'package:mediliv/core/constants/app_colors.dart';

enum MedilivLogoVariant {
  /// Symbole seul.
  mark,

  /// Symbole + nom typographique.
  full,

  /// Bannière complète (personnage + MEDIliv).
  banner,
}

/// Logo Mediliv réutilisable (symbole médical + typographie).
class MedilivLogo extends StatelessWidget {
  const MedilivLogo({
    super.key,
    this.variant = MedilivLogoVariant.full,
    this.markSize = 72,
    this.showSlogan = false,
    this.axis = Axis.vertical,
  });

  final MedilivLogoVariant variant;
  final double markSize;
  final bool showSlogan;
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    if (variant == MedilivLogoVariant.banner) {
      return Image.asset(
        AppAssets.brandBanner,
        height: markSize,
        fit: BoxFit.contain,
      );
    }

    final mark = Image.asset(
      AppAssets.logo,
      width: markSize,
      height: markSize,
      fit: BoxFit.contain,
    );

    if (variant == MedilivLogoVariant.mark) {
      return mark;
    }

    final wordmark = _Wordmark(fontSize: markSize * 0.36);

    final children = <Widget>[
      mark,
      SizedBox(
        width: axis == Axis.horizontal ? 12 : 0,
        height: axis == Axis.vertical ? 10 : 0,
      ),
      wordmark,
      if (showSlogan) ...[
        const SizedBox(height: 8),
        Text(
          'Votre santé, notre priorité.',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    ];

    if (axis == Axis.horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          const SizedBox(width: 12),
          wordmark,
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.fontSize});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Medi',
            style: GoogleFonts.poppins(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.4,
            ),
          ),
          TextSpan(
            text: 'liv',
            style: GoogleFonts.poppins(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
              letterSpacing: -0.4,
            ),
          ),
        ],
      ),
    );
  }
}
