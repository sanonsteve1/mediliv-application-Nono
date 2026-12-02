import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/network/user_facing_message.dart';
import 'package:mediliv/core/utils/date_format_fr.dart';
import 'package:go_router/go_router.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/utils/maps_launcher.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/maps/domain/itinerary_destination.dart';
import 'package:mediliv/features/pharmacies/domain/models/pharmacy.dart';
import 'package:mediliv/features/pharmacies/presentation/providers/pharmacies_provider.dart';

class PharmaciesOnDutyPage extends ConsumerStatefulWidget {
  const PharmaciesOnDutyPage({super.key});

  @override
  ConsumerState<PharmaciesOnDutyPage> createState() =>
      _PharmaciesOnDutyPageState();
}

class _PharmaciesOnDutyPageState extends ConsumerState<PharmaciesOnDutyPage> {
  final _city = TextEditingController();
  final _district = TextEditingController();
  bool _locating = false;

  @override
  void dispose() {
    _city.dispose();
    _district.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    await ref.read(pharmacySearchProvider.notifier).locate();
    if (mounted) setState(() => _locating = false);
  }

  void _applyFilters() {
    final current = ref.read(pharmacySearchProvider).filters;
    ref.read(pharmacySearchProvider.notifier).setFilters(
          current.copyWith(
            city: _city.text.trim(),
            district: _district.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final search = ref.watch(pharmacySearchProvider);
    final list = ref.watch(pharmacyDutyListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Pharmacies de garde',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            'Trouvez une pharmacie de garde près de vous.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF6E8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE8C98A)),
            ),
            child: Text(
              'Les gardes affichées proviennent du serveur Mediliv. '
              'Vérifiez toujours le statut de validation avant de vous déplacer.',
              style: GoogleFonts.poppins(fontSize: 12, height: 1.4),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _city,
            decoration: _decoration('Ville'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _district,
            decoration: _decoration('Quartier'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Rechercher',
                  height: 48,
                  onPressed: _applyFilters,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _locating ? null : _locate,
                  icon: _locating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded),
                  label: const Text('Me localiser'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size.fromHeight(48),
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (search.locationMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              search.locationMessage!,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('À proximité'),
                selected: search.filters.nearbyOnly,
                onSelected: (v) {
                  ref.read(pharmacySearchProvider.notifier).setFilters(
                        search.filters.copyWith(nearbyOnly: v),
                      );
                },
              ),
              FilterChip(
                label: const Text('De garde actuellement'),
                selected: search.filters.onDutyNow,
                onSelected: (v) {
                  ref.read(pharmacySearchProvider.notifier).setFilters(
                        search.filters.copyWith(onDutyNow: v),
                      );
                },
              ),
              FilterChip(
                label: const Text('Ouverture de nuit'),
                selected: search.filters.nightOnly,
                onSelected: (v) {
                  ref.read(pharmacySearchProvider.notifier).setFilters(
                        search.filters.copyWith(nightOnly: v),
                      );
                },
              ),
              FilterChip(
                label: const Text('Jours fériés'),
                selected: search.filters.holidayOnly,
                onSelected: (v) {
                  ref.read(pharmacySearchProvider.notifier).setFilters(
                        search.filters.copyWith(holidayOnly: v),
                      );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!search.dutySourceAvailable)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Les informations de garde ne sont pas encore disponibles pour cette zone.',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.alert,
                ),
              ),
            ),
          list.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(
                userFacingMessage(
                  error,
                  fallback: 'Impossible de charger les pharmacies.',
                ),
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: AppColors.alert),
              ),
            ),
            data: (items) {
              if (items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      const Icon(Icons.local_pharmacy_outlined, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        'Aucune pharmacie correspondant à votre recherche.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: items.map((item) => _PharmacyCard(item: item)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    );
  }
}

class _PharmacyCard extends StatelessWidget {
  const _PharmacyCard({required this.item});

  final PharmacyDutyView item;

  @override
  Widget build(BuildContext context) {
    final p = item.pharmacy;
    final d = item.duty;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            p.name,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          Text(
            '${p.address}, ${p.district}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            'Tél. ${p.phoneNumber}',
            style: GoogleFonts.poppins(fontSize: 12),
          ),
          if (item.distanceKm != null)
            Text(
              'Distance estimée : ${item.distanceKm!.toStringAsFixed(1)} km',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.primary,
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Horaires de garde : '
            '${formatDateTimeFr(d.startDate)} → ${formatDateTimeFr(d.endDate)}',
            style: GoogleFonts.poppins(fontSize: 12),
          ),
          Text(
            'Période de validité : jusqu’au ${formatDateTimeFr(d.endDate)}',
            style: GoogleFonts.poppins(fontSize: 12),
          ),
          Text(
            'Source : ${d.source}',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            'Vérifié le : ${formatDateTimeFr(d.verifiedAt)}',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              d.status.labelFr,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => openPhoneDialer(p.phoneNumber),
                child: const Text('Appeler'),
              ),
              TextButton(
                onPressed: () {
                  if (p.latitude == null || p.longitude == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Coordonnées indisponibles.'),
                      ),
                    );
                    return;
                  }
                  context.push(
                    AppRoutes.itinerary,
                    extra: ItineraryDestination(
                      name: p.name,
                      latitude: p.latitude!,
                      longitude: p.longitude!,
                      address: '${p.address}, ${p.district}, ${p.city}',
                      kindLabel: 'Pharmacie',
                    ),
                  );
                },
                child: const Text('Voir l’itinéraire'),
              ),
              TextButton(
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    builder: (ctx) => Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('${p.address}, ${p.city}'),
                          Text('Quartier : ${p.district}'),
                          Text('Téléphone : ${p.phoneNumber}'),
                          Text('Statut : ${d.status.labelFr}'),
                          Text('Source : ${d.source}'),
                        ],
                      ),
                    ),
                  );
                },
                child: const Text('Voir les détails'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
