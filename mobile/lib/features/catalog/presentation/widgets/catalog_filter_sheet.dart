import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/catalog/presentation/providers/catalog_provider.dart';

Future<void> showCatalogFilterSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => const _CatalogFilterSheet(),
  );
}

class _CatalogFilterSheet extends ConsumerStatefulWidget {
  const _CatalogFilterSheet();

  @override
  ConsumerState<_CatalogFilterSheet> createState() =>
      _CatalogFilterSheetState();
}

class _CatalogFilterSheetState extends ConsumerState<_CatalogFilterSheet> {
  late CatalogSort _sort;
  late bool _availableOnly;
  late bool _promotionsOnly;
  late RangeValues _priceRange;
  late double _sliderMax;

  @override
  void initState() {
    super.initState();
    final filter = ref.read(catalogFilterProvider);
    final products = (ref.read(productsProvider).value ?? const [])
        .where(
          (product) =>
              product.categoryId == filter.categoryId ||
              product.category == filter.categoryId,
        )
        .toList();
    final highest = products.fold<double>(
      0,
      (maxPrice, product) => product.price > maxPrice ? product.price : maxPrice,
    );
    _sliderMax = highest <= 0 ? 20000 : ((highest / 1000).ceil() * 1000).toDouble();
    _sort = filter.sort;
    _availableOnly = filter.availableOnly;
    _promotionsOnly = filter.promotionsOnly;
    final min = (filter.minPrice ?? 0).clamp(0, _sliderMax).toDouble();
    final max = (filter.maxPrice ?? _sliderMax).clamp(0, _sliderMax).toDouble();
    _priceRange = RangeValues(min, max < min ? _sliderMax : max);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        20 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Filtrer et trier',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Fourchette de prix',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          RangeSlider(
            values: _priceRange,
            min: 0,
            max: _sliderMax,
            divisions: (_sliderMax / 500).round().clamp(1, 80),
            activeColor: AppColors.primary,
            labels: RangeLabels(
              '${_priceRange.start.round()}',
              '${_priceRange.end.round()}',
            ),
            onChanged: (values) => setState(() => _priceRange = values),
          ),
          Text(
            '${_priceRange.start.round()} - ${_priceRange.end.round()} FCFA',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Disponibilité uniquement',
              style: GoogleFonts.poppins(fontSize: 14),
            ),
            value: _availableOnly,
            activeTrackColor: AppColors.primary,
            onChanged: (value) => setState(() => _availableOnly = value),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Promotions uniquement',
              style: GoogleFonts.poppins(fontSize: 14),
            ),
            value: _promotionsOnly,
            activeTrackColor: AppColors.primary,
            onChanged: (value) => setState(() => _promotionsOnly = value),
          ),
          const SizedBox(height: 8),
          Text(
            'Trier par',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _sortChip('Popularité', CatalogSort.popularity),
              _sortChip('Prix croissant', CatalogSort.priceAsc),
              _sortChip('Prix décroissant', CatalogSort.priceDesc),
              _sortChip('Nouveautés', CatalogSort.newest),
            ],
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Appliquer',
            onPressed: () {
              final fullRange =
                  _priceRange.start <= 0 && _priceRange.end >= _sliderMax;
              ref.read(catalogFilterProvider.notifier).applySheetFilters(
                    minPrice: fullRange ? null : _priceRange.start,
                    maxPrice: fullRange ? null : _priceRange.end,
                    availableOnly: _availableOnly,
                    promotionsOnly: _promotionsOnly,
                    sort: _sort,
                  );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  Widget _sortChip(String label, CatalogSort value) {
    final selected = _sort == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _sort = value),
      selectedColor: AppColors.primary,
      labelStyle: GoogleFonts.poppins(
        fontSize: 12,
        color: selected ? AppColors.white : AppColors.textPrimary,
      ),
      backgroundColor: AppColors.primaryLight,
      checkmarkColor: AppColors.white,
    );
  }
}
