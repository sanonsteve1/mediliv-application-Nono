import 'package:flutter/material.dart';

class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;

  static const all = ProductCategory(
    id: 'all',
    label: 'Tout',
    icon: Icons.apps_rounded,
  );

  static const List<ProductCategory> catalogFilters = [
    all,
    ProductCategory(id: 'hygiene', label: 'Hygiène', icon: Icons.soap_outlined),
    ProductCategory(id: 'beaute', label: 'Beauté', icon: Icons.spa_outlined),
    ProductCategory(id: 'bebe', label: 'Bébé', icon: Icons.child_care_outlined),
    ProductCategory(
      id: 'complements',
      label: 'Compléments',
      icon: Icons.medication_outlined,
    ),
    ProductCategory(
      id: 'materiel',
      label: 'Matériel médical',
      icon: Icons.medical_services_outlined,
    ),
    ProductCategory(
      id: 'bienetre',
      label: 'Bien-être',
      icon: Icons.self_improvement_outlined,
    ),
  ];

  static IconData iconFor(String label) {
    final name = label.toLowerCase();
    if (name.contains('bébé') || name.contains('bebe')) {
      return Icons.child_care_outlined;
    }
    if (name.contains('bucco') || name.contains('dent')) {
      return Icons.health_and_safety_outlined;
    }
    if (name.contains('hygiène') || name.contains('hygiene')) {
      return Icons.soap_outlined;
    }
    if (name.contains('peau') || name.contains('beauté') || name.contains('beaute')) {
      return Icons.spa_outlined;
    }
    if (name.contains('intime')) return Icons.favorite_border_rounded;
    if (name.contains('complément') || name.contains('complement')) {
      return Icons.medication_outlined;
    }
    if (name.contains('matériel') || name.contains('materiel')) {
      return Icons.medical_services_outlined;
    }
    return Icons.category_outlined;
  }

  static const List<ProductCategory> homeCategories = [
    ProductCategory(
      id: 'hygiene',
      label: 'Hygiène et soins',
      icon: Icons.soap_outlined,
    ),
    ProductCategory(id: 'beaute', label: 'Beauté', icon: Icons.spa_outlined),
    ProductCategory(
      id: 'bebe',
      label: 'Bébé et maman',
      icon: Icons.child_care_outlined,
    ),
    ProductCategory(
      id: 'complements',
      label: 'Compléments alimentaires',
      icon: Icons.medication_outlined,
    ),
    ProductCategory(
      id: 'materiel',
      label: 'Matériel médical',
      icon: Icons.medical_services_outlined,
    ),
    ProductCategory(
      id: 'bienetre',
      label: 'Bien-être',
      icon: Icons.self_improvement_outlined,
    ),
  ];
}
