import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/core/network/media_url.dart';
import 'package:mediliv/features/catalog/domain/models/product.dart';
import 'package:mediliv/features/catalog/domain/repositories/product_repository.dart';

class ApiProductRepository implements ProductRepository {
  ApiProductRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Product>> getProducts() async {
    final results = await Future.wait([
      _api.get('/produit/lister', auth: false),
      _api.get('/categorie-produit/lister', auth: false),
      _api.get('/marque/lister', auth: false),
    ]);
    final data = results[0];
    if (data is! List) return const [];
    final categories = _nomsParId(results[1], 'idCategorie');
    final marques = _nomsParId(results[2], 'idMarque');
    return data
        .whereType<Map<String, dynamic>>()
        .map((json) => _mapProduit(json, categories: categories, marques: marques))
        .toList();
  }

  @override
  Future<Product?> getProductById(String id) async {
    final data = await _api.get('/produit/rechercher/$id', auth: false);
    if (data is! Map<String, dynamic>) return null;
    final results = await Future.wait([
      _api.get('/categorie-produit/lister', auth: false),
      _api.get('/marque/lister', auth: false),
    ]);
    return _mapProduit(
      data,
      categories: _nomsParId(results[0], 'idCategorie'),
      marques: _nomsParId(results[1], 'idMarque'),
    );
  }

  Map<String, String> _nomsParId(dynamic data, String idField) {
    if (data is! List) return const {};
    final noms = <String, String>{};
    for (final item in data.whereType<Map<String, dynamic>>()) {
      final id = item[idField]?.toString();
      final nom = item['nom']?.toString();
      if (id != null && nom != null && nom.isNotEmpty) noms[id] = nom;
    }
    return noms;
  }

  Product _mapProduit(
    Map<String, dynamic> json, {
    Map<String, String> categories = const {},
    Map<String, String> marques = const {},
  }) {
    final prix = json['prixVente'];
    final price = prix is num ? prix.toDouble() : 0.0;
    final actif = json['estActif'] == true;
    final categorieId = json['idCategorie']?.toString();
    final marqueId = json['idMarque']?.toString();

    return Product(
      id: json['idProduit']?.toString() ?? '',
      name: (json['nom'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      category: categories[categorieId] ?? 'Sans catégorie',
      categoryId: categorieId ?? '',
      brand: marques[marqueId] ?? marqueId,
      price: price,
      image: mediaUrl(json['imagePrincipale']?.toString()),
      stock: actif ? 1 : 0,
      composition: json['composition']?.toString(),
      usageTips: json['conseilsUtilisation']?.toString(),
      presentation: json['unite']?.toString(),
      isAvailable: actif,
      isPopular: actif,
      isPromotion: false,
    );
  }
}
