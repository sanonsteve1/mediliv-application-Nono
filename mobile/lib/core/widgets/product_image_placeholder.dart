import 'package:flutter/material.dart';
import 'package:mediliv/core/constants/app_colors.dart';

/// Visuel d'un produit : sa photo si elle existe, sinon une icône de
/// catégorie.
class ProductImagePlaceholder extends StatelessWidget {
  const ProductImagePlaceholder({
    super.key,
    required this.category,
    this.imageUrl,
    this.size = 72,
    this.borderRadius = 16,
  });

  final String category;

  /// Adresse complète de la photo (voir `mediaUrl`).
  final String? imageUrl;
  final double size;
  final double borderRadius;

  IconData get _icon {
    switch (category) {
      case 'beaute':
        return Icons.spa_outlined;
      case 'bebe':
        return Icons.child_care_outlined;
      case 'complements':
        return Icons.medication_outlined;
      case 'materiel':
        return Icons.medical_services_outlined;
      case 'bienetre':
        return Icons.self_improvement_outlined;
      default:
        return Icons.shopping_bag_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final icon = Icon(_icon, color: AppColors.primary, size: size * 0.38);
    final url = imageUrl;
    final radius = BorderRadius.circular(borderRadius);

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: radius,
      ),
      // Le contour reste au-dessus de la photo pour marquer ses bords.
      foregroundDecoration: url == null
          ? null
          : BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: const Color(0x1425332D)),
            ),
      child: url == null
          ? icon
          : Image.network(
              url,
              fit: BoxFit.cover,
              // Décodage à la taille d'affichage : pas de photo 1200 px en
              // mémoire pour une vignette.
              cacheWidth: (size * 3).round(),
              errorBuilder: (_, __, ___) => icon,
              frameBuilder: (_, child, frame, loadedSync) {
                if (loadedSync) return child;
                return AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: child,
                );
              },
            ),
    );
  }
}
