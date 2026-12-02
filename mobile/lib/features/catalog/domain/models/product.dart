/// Produit de parapharmacie (prêt pour une API Spring Boot).
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.categoryId = '',
    required this.price,
    required this.stock,
    this.brand,
    this.oldPrice,
    this.image,
    this.presentation,
    this.composition,
    this.usageTips,
    this.precautions,
    this.isAvailable = true,
    this.isPopular = false,
    this.isPromotion = false,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final String categoryId;
  final String? brand;
  final double price;
  final double? oldPrice;
  final String? image;
  final int stock;
  final String? presentation;
  final String? composition;
  final String? usageTips;
  final String? precautions;
  final bool isAvailable;
  final bool isPopular;
  final bool isPromotion;

  double get discountPercent {
    if (oldPrice == null || oldPrice! <= price) return 0;
    return ((oldPrice! - price) / oldPrice!) * 100;
  }

  Product copyWith({
    int? stock,
    bool? isAvailable,
  }) {
    return Product(
      id: id,
      name: name,
      description: description,
      category: category,
      categoryId: categoryId,
      brand: brand,
      price: price,
      oldPrice: oldPrice,
      image: image,
      stock: stock ?? this.stock,
      presentation: presentation,
      composition: composition,
      usageTips: usageTips,
      precautions: precautions,
      isAvailable: isAvailable ?? this.isAvailable,
      isPopular: isPopular,
      isPromotion: isPromotion,
    );
  }
}
