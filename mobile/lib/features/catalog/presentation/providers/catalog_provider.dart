import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/features/catalog/data/repositories/api_product_repository.dart';
import 'package:mediliv/features/catalog/domain/models/product.dart';
import 'package:mediliv/features/catalog/domain/models/product_category.dart';
import 'package:mediliv/features/catalog/domain/repositories/product_repository.dart';

enum CatalogSort {
  popularity,
  priceAsc,
  priceDesc,
  newest,
}

class CatalogFilterState {
  const CatalogFilterState({
    this.query = '',
    this.categoryId = 'all',
    this.sort = CatalogSort.popularity,
    this.minPrice,
    this.maxPrice,
    this.availableOnly = false,
    this.promotionsOnly = false,
  });

  final String query;
  final String categoryId;
  final CatalogSort sort;
  final double? minPrice;
  final double? maxPrice;
  final bool availableOnly;
  final bool promotionsOnly;

  CatalogFilterState copyWith({
    String? query,
    String? categoryId,
    CatalogSort? sort,
    double? minPrice,
    double? maxPrice,
    bool? availableOnly,
    bool? promotionsOnly,
    bool clearPrice = false,
  }) {
    return CatalogFilterState(
      query: query ?? this.query,
      categoryId: categoryId ?? this.categoryId,
      sort: sort ?? this.sort,
      minPrice: clearPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearPrice ? null : (maxPrice ?? this.maxPrice),
      availableOnly: availableOnly ?? this.availableOnly,
      promotionsOnly: promotionsOnly ?? this.promotionsOnly,
    );
  }
}

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ApiProductRepository(ref.watch(apiClientProvider));
});

final productsProvider = FutureProvider<List<Product>>((ref) {
  return ref.watch(productRepositoryProvider).getProducts();
});

final productByIdProvider =
    FutureProvider.family<Product?, String>((ref, id) {
  return ref.watch(productRepositoryProvider).getProductById(id);
});

/// Catégories réellement présentes dans le catalogue, pas la liste figée.
final catalogCategoriesProvider = Provider<List<ProductCategory>>((ref) {
  final products = ref.watch(productsProvider).value ?? const <Product>[];
  final byId = <String, String>{};
  for (final product in products) {
    if (product.categoryId.isEmpty) continue;
    byId[product.categoryId] = product.category;
  }
  final categories = byId.entries
      .map(
        (entry) => ProductCategory(
          id: entry.key,
          label: entry.value,
          icon: ProductCategory.iconFor(entry.value),
        ),
      )
      .toList()
    ..sort((a, b) => a.label.compareTo(b.label));
  return [ProductCategory.all, ...categories];
});

final catalogFilterProvider =
    StateNotifierProvider<CatalogFilterNotifier, CatalogFilterState>((ref) {
  return CatalogFilterNotifier();
});

class CatalogFilterNotifier extends StateNotifier<CatalogFilterState> {
  CatalogFilterNotifier() : super(const CatalogFilterState());

  void setQuery(String query) => state = state.copyWith(query: query);

  void setCategory(String categoryId) {
    if (categoryId == 'all') {
      state = state.copyWith(
        categoryId: categoryId,
        clearPrice: true,
        availableOnly: false,
        promotionsOnly: false,
      );
      return;
    }
    state = state.copyWith(categoryId: categoryId);
  }

  void setSort(CatalogSort sort) => state = state.copyWith(sort: sort);

  void applySheetFilters({
    double? minPrice,
    double? maxPrice,
    required bool availableOnly,
    required bool promotionsOnly,
    required CatalogSort sort,
  }) {
    state = state.copyWith(
      minPrice: minPrice,
      maxPrice: maxPrice,
      availableOnly: availableOnly,
      promotionsOnly: promotionsOnly,
      sort: sort,
      clearPrice: minPrice == null && maxPrice == null,
    );
  }

  void reset() => state = const CatalogFilterState();
}

final filteredProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  final filter = ref.watch(catalogFilterProvider);

  return productsAsync.whenData((products) {
    var list = products.where((product) {
      final q = _fold(filter.query.trim());
      final matchesQuery = q.isEmpty ||
          _fold(product.name).contains(q) ||
          _fold(product.category).contains(q) ||
          _fold(product.brand ?? '').contains(q);

      final matchesCategory = filter.categoryId == 'all' ||
          product.categoryId == filter.categoryId ||
          product.category == filter.categoryId;

      final matchesMin =
          filter.minPrice == null || product.price >= filter.minPrice!;
      final matchesMax =
          filter.maxPrice == null || product.price <= filter.maxPrice!;

      final matchesAvailability =
          !filter.availableOnly || (product.isAvailable && product.stock > 0);
      final matchesPromo = !filter.promotionsOnly || product.isPromotion;

      return matchesQuery &&
          matchesCategory &&
          matchesMin &&
          matchesMax &&
          matchesAvailability &&
          matchesPromo;
    }).toList();

    switch (filter.sort) {
      case CatalogSort.popularity:
        list.sort((a, b) {
          final byPopular = (b.isPopular ? 1 : 0).compareTo(a.isPopular ? 1 : 0);
          if (byPopular != 0) return byPopular;
          return a.name.compareTo(b.name);
        });
      case CatalogSort.priceAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
      case CatalogSort.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
      case CatalogSort.newest:
        list = list.reversed.toList();
    }

    return list;
  });
});

final popularProductsProvider = Provider<List<Product>>((ref) {
  return ref.watch(productsProvider).maybeWhen(
        data: (products) {
          final popular =
              products.where((product) => product.isPopular).toList();
          if (popular.isNotEmpty) return popular;
          return products;
        },
        orElse: () => const [],
      );
});

String _fold(String value) {
  const replacements = {
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ä': 'a',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'ö': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
    'œ': 'oe',
    'æ': 'ae',
  };
  final buffer = StringBuffer();
  for (final char in value.toLowerCase().split('')) {
    buffer.write(replacements[char] ?? char);
  }
  return buffer.toString();
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, Set<String>>((ref) {
  return FavoritesNotifier();
});

class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier() : super({});

  void toggle(String productId) {
    if (state.contains(productId)) {
      state = {...state}..remove(productId);
    } else {
      state = {...state, productId};
    }
  }

  bool contains(String productId) => state.contains(productId);
}
