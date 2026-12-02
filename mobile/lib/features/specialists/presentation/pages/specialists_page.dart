import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/utils/currency_format.dart';
import 'package:mediliv/core/widgets/app_search_bar.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/specialists/domain/models/specialist.dart';
import 'package:mediliv/features/specialists/presentation/providers/specialists_provider.dart';

class SpecialistsPage extends ConsumerStatefulWidget {
  const SpecialistsPage({super.key});

  @override
  ConsumerState<SpecialistsPage> createState() => _SpecialistsPageState();
}

class _SpecialistsPageState extends ConsumerState<SpecialistsPage> {
  final _searchController = TextEditingController();
  final _cityController = TextEditingController();
  final _districtController = TextEditingController();
  final _establishmentController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _establishmentController.dispose();
    super.dispose();
  }

  void _openFilters() {
    final current = ref.read(specialistFiltersProvider);
    final specialtyNames = ref.read(specialtiesProvider).valueOrNull ?? [];
    _cityController.text = current.city ?? '';
    _districtController.text = current.district ?? '';
    _establishmentController.text = current.establishment ?? '';
    var remoteOnly = current.remoteOnly;
    String? specialty = current.specialty;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                20 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Filtres de recherche',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Spécialité', style: _labelStyle),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Toutes'),
                          selected: specialty == null,
                          onSelected: (_) => setModal(() => specialty = null),
                        ),
                        ...specialtyNames.map(
                          (s) => ChoiceChip(
                            label: Text(s),
                            selected: specialty == s,
                            onSelected: (_) => setModal(() => specialty = s),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Ville', style: _labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _cityController,
                      decoration: _fieldDecoration(hint: 'Ex. Ouagadougou'),
                    ),
                    const SizedBox(height: 12),
                    Text('Quartier', style: _labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _districtController,
                      decoration: _fieldDecoration(hint: 'Ex. Ouaga 2000'),
                    ),
                    const SizedBox(height: 12),
                    Text('Établissement', style: _labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _establishmentController,
                      decoration: _fieldDecoration(hint: 'Nom de l’établissement'),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Consultation à distance uniquement',
                        style: GoogleFonts.poppins(fontSize: 14),
                      ),
                      subtitle: Text(
                        'Uniquement si le service est proposé',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      value: remoteOnly,
                      activeThumbColor: AppColors.primary,
                      onChanged: (v) => setModal(() => remoteOnly = v),
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(
                      label: 'Appliquer les filtres',
                      onPressed: () {
                        ref.read(specialistFiltersProvider.notifier).state =
                            SpecialistFilters(
                          query: _searchController.text,
                          specialty: specialty,
                          city: _cityController.text.trim().isEmpty
                              ? null
                              : _cityController.text.trim(),
                          district: _districtController.text.trim().isEmpty
                              ? null
                              : _districtController.text.trim(),
                          establishment:
                              _establishmentController.text.trim().isEmpty
                                  ? null
                                  : _establishmentController.text.trim(),
                          remoteOnly: remoteOnly,
                        );
                        Navigator.pop(ctx);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  TextStyle get _labelStyle => GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  InputDecoration _fieldDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final asyncList = ref.watch(specialistsAsyncProvider);
    final filters = ref.watch(specialistFiltersProvider);
    final specialtyNames = ref.watch(specialtiesProvider).valueOrNull ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
        ),
        title: Text(
          'Trouver un spécialiste',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Prenez rendez-vous avec un professionnel de santé.',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: AppSearchBar(
                          controller: _searchController,
                          hintText: 'Rechercher un spécialiste...',
                          onChanged: (v) {
                            ref.read(specialistFiltersProvider.notifier).state =
                                filters.copyWith(query: v);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                        ),
                        onPressed: _openFilters,
                        icon: const Icon(Icons.tune_rounded),
                        tooltip: 'Filtres',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: specialtyNames.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final isAll = index == 0;
                        final label =
                            isAll ? 'Toutes' : specialtyNames[index - 1];
                        final selected = isAll
                            ? filters.specialty == null
                            : filters.specialty == specialtyNames[index - 1];
                        return ChoiceChip(
                          label: Text(label),
                          selected: selected,
                          onSelected: (_) {
                            ref.read(specialistFiltersProvider.notifier).state =
                                filters.copyWith(
                              specialty: isAll
                                  ? null
                                  : specialtyNames[index - 1],
                              clearSpecialty: isAll,
                            );
                          },
                          selectedColor: AppColors.primaryLight,
                          labelStyle: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: selected
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                          side: BorderSide(
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                          backgroundColor: AppColors.white,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: asyncList.when(
                loading: () => const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: AppColors.primary),
                      SizedBox(height: 12),
                      Text('Chargement des spécialistes...'),
                    ],
                  ),
                ),
                error: (_, __) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.alert),
                        const SizedBox(height: 12),
                        Text(
                          'La recherche a échoué. Veuillez réessayer.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(),
                        ),
                        const SizedBox(height: 16),
                        PrimaryButton(
                          label: 'Réessayer',
                          onPressed: () => ref.invalidate(specialistsAsyncProvider),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (list) {
                  if (list.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.search_off_rounded,
                              size: 48,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Aucun spécialiste trouvé',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Modifiez vos filtres ou élargissez votre recherche.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        _SpecialistCard(specialist: list[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecialistCard extends StatelessWidget {
  const _SpecialistCard({required this.specialist});

  final Specialist specialist;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.primaryLight,
                child: Text(
                  specialist.initials,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      specialist.fullName,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      specialist.specialty,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      specialist.establishmentName,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${specialist.city} · ${specialist.district}',
            style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            specialist.availabilityLabel,
            style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textPrimary),
          ),
          if (specialist.consultationPrice != null) ...[
            const SizedBox(height: 4),
            Text(
              'Tarif indicatif : ${formatFcfa(specialist.consultationPrice!)}',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () =>
                  context.push(AppRoutes.specialistDetail(specialist.id)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Voir le profil',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
