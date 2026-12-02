import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/network/user_facing_message.dart';
import 'package:mediliv/core/utils/maps_launcher.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/health_centers/domain/models/health_center.dart';
import 'package:mediliv/features/health_centers/presentation/providers/health_centers_provider.dart';
import 'package:mediliv/features/maps/domain/itinerary_destination.dart';

class HealthCentersPage extends ConsumerStatefulWidget {
  const HealthCentersPage({super.key});

  @override
  ConsumerState<HealthCentersPage> createState() => _HealthCentersPageState();
}

class _HealthCentersPageState extends ConsumerState<HealthCentersPage> {
  final _query = TextEditingController();
  final _city = TextEditingController();
  final _district = TextEditingController();
  bool _locating = false;

  @override
  void dispose() {
    _query.dispose();
    _city.dispose();
    _district.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final search = ref.watch(healthCenterSearchProvider);
    final items = ref.watch(healthCentersListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Établissements de santé',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: search.viewMode == HealthCenterViewMode.liste
                ? 'Vue sur carte'
                : 'Vue en liste',
            onPressed: () {
              ref.read(healthCenterSearchProvider.notifier).setViewMode(
                    search.viewMode == HealthCenterViewMode.liste
                        ? HealthCenterViewMode.carte
                        : HealthCenterViewMode.liste,
                  );
            },
            icon: Icon(
              search.viewMode == HealthCenterViewMode.liste
                  ? Icons.map_outlined
                  : Icons.list_alt_rounded,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trouvez une clinique ou un hôpital près de vous.',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Les services d’urgence ne sont affichés que s’ils sont vérifiés.',
                    style: GoogleFonts.poppins(fontSize: 11),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _query,
                  decoration: _dec('Nom de l’établissement'),
                  onChanged: (v) {
                    ref.read(healthCenterSearchProvider.notifier).setFilters(
                          search.filters.copyWith(query: v),
                        );
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _city,
                        decoration: _dec('Ville'),
                        onChanged: (v) {
                          ref
                              .read(healthCenterSearchProvider.notifier)
                              .setFilters(search.filters.copyWith(city: v));
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _district,
                        decoration: _dec('Quartier'),
                        onChanged: (v) {
                          ref
                              .read(healthCenterSearchProvider.notifier)
                              .setFilters(
                                search.filters.copyWith(district: v),
                              );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _locating
                      ? null
                      : () async {
                          setState(() => _locating = true);
                          await ref
                              .read(healthCenterSearchProvider.notifier)
                              .locate();
                          if (mounted) setState(() => _locating = false);
                        },
                  icon: const Icon(Icons.my_location_rounded),
                  label: Text(_locating ? 'Localisation...' : 'Me localiser'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                  ),
                ),
                if (search.locationMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      search.locationMessage!,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: HealthCenterType.values.map((t) {
                      final selected = search.filters.type == t;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(t.labelFr),
                          selected: selected,
                          onSelected: (_) {
                            ref
                                .read(healthCenterSearchProvider.notifier)
                                .setFilters(search.filters.copyWith(type: t));
                          },
                          selectedColor: AppColors.primaryLight,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: items.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    userFacingMessage(
                      error,
                      fallback: 'Impossible de charger les établissements.',
                    ),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(color: AppColors.alert),
                  ),
                ),
              ),
              data: (list) {
                if (search.viewMode == HealthCenterViewMode.carte) {
                  return _MapView(items: list);
                }
                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      'Aucun établissement trouvé.',
                      style: GoogleFonts.poppins(),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _CenterCard(item: list[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _dec(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.white,
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    );
  }
}

class _MapView extends StatelessWidget {
  const _MapView({required this.items});

  final List<HealthCenterListItem> items;

  @override
  Widget build(BuildContext context) {
    final withCoords = items
        .where((i) => i.center.latitude != null && i.center.longitude != null)
        .toList();
    final center = withCoords.isNotEmpty
        ? LatLng(withCoords.first.center.latitude!, withCoords.first.center.longitude!)
        : const LatLng(12.3714, -1.5197);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: FlutterMap(
          options: MapOptions(
            initialCenter: center,
            initialZoom: 12,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.mediliv.app',
            ),
            MarkerLayer(
              markers: withCoords
                  .map(
                    (item) => Marker(
                      point: LatLng(
                        item.center.latitude!,
                        item.center.longitude!,
                      ),
                      width: 40,
                      height: 40,
                      child: GestureDetector(
                        onTap: () => _showCenterSheet(context, item),
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: AppColors.primary,
                          size: 36,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterCard extends StatelessWidget {
  const _CenterCard({required this.item});

  final HealthCenterListItem item;

  @override
  Widget build(BuildContext context) {
    final c = item.center;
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
          Text(
            c.name,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          Text(
            c.type.singularFr,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.secondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '${c.address}, ${c.district}, ${c.city}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          Text('Tél. ${c.phoneNumber}', style: GoogleFonts.poppins(fontSize: 12)),
          if (item.distanceKm != null)
            Text(
              'Distance estimée : ${item.distanceKm!.toStringAsFixed(1)} km',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.primary,
              ),
            ),
          if (c.services.isNotEmpty)
            Text(
              'Services : ${c.services.join(', ')}',
              style: GoogleFonts.poppins(fontSize: 12),
            ),
          if (c.openingHours != null)
            Text(
              'Horaires : ${c.openingHours}',
              style: GoogleFonts.poppins(fontSize: 12),
            ),
          if (c.hasEmergencyService == true)
            Text(
              'Service d’urgence : information vérifiée - disponible',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            )
          else if (c.hasEmergencyService == false)
            Text(
              'Service d’urgence : non indiqué pour cet établissement',
              style: GoogleFonts.poppins(fontSize: 12),
            )
          else
            Text(
              'Service d’urgence : information non vérifiée',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          Wrap(
            children: [
              TextButton(
                onPressed: () => openPhoneDialer(c.phoneNumber),
                child: const Text('Appeler'),
              ),
              TextButton(
                onPressed: () => _showCenterSheet(context, item),
                child: const Text('Voir les détails'),
              ),
              TextButton(
                onPressed: () {
                  if (c.latitude == null || c.longitude == null) {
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
                      name: c.name,
                      latitude: c.latitude!,
                      longitude: c.longitude!,
                      address: '${c.address}, ${c.district}, ${c.city}',
                      kindLabel: c.type.singularFr,
                    ),
                  );
                },
                child: const Text('Voir l’itinéraire'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void _showCenterSheet(BuildContext context, HealthCenterListItem item) {
  final c = item.center;
  showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            c.name,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
          ),
          Text(c.type.singularFr),
          Text('${c.address}, ${c.district}, ${c.city}'),
          Text('Téléphone : ${c.phoneNumber}'),
          if (c.latitude != null && c.longitude != null)
            Text(
              'Coordonnées : ${c.latitude!.toStringAsFixed(4)}, ${c.longitude!.toStringAsFixed(4)}',
            ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Fermer',
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
    ),
  );
}
