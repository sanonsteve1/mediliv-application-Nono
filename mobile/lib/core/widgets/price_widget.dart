import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/utils/currency_format.dart';

class PriceWidget extends StatelessWidget {
  const PriceWidget({
    super.key,
    required this.price,
    this.oldPrice,
    this.fontSize = 14,
    this.oldPriceFontSize = 12,
    this.color = AppColors.primary,
  });

  final double price;
  final double? oldPrice;
  final double fontSize;
  final double oldPriceFontSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            formatFcfa(price),
            style: GoogleFonts.poppins(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
        if (oldPrice != null && oldPrice! > price) ...[
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              formatFcfa(oldPrice!),
              style: GoogleFonts.poppins(
                fontSize: oldPriceFontSize,
                color: AppColors.textSecondary,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
