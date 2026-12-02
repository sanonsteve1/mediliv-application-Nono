import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';

class CheckoutStepper extends StatelessWidget {
  const CheckoutStepper({
    super.key,
    required this.currentStep,
  });

  /// 0 = Panier, 1 = Livraison, 2 = Paiement
  final int currentStep;

  static const _labels = ['Panier', 'Livraison', 'Paiement'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_labels.length * 2 - 1, (index) {
        if (index.isOdd) {
          final leftStep = index ~/ 2;
          final active = currentStep > leftStep;
          return Expanded(
            child: Container(
              height: 2,
              color: active ? AppColors.primary : AppColors.border,
            ),
          );
        }

        final step = index ~/ 2;
        final isActive = step <= currentStep;
        final isCurrent = step == currentStep;

        return Column(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : AppColors.white,
                border: Border.all(
                  color: isActive ? AppColors.primary : AppColors.border,
                  width: 1.5,
                ),
                shape: BoxShape.circle,
              ),
              child: Text(
                '${step + 1}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isActive ? AppColors.white : AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _labels[step],
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        );
      }),
    );
  }
}
