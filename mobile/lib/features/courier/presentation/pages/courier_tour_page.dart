import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/network/api_exception.dart';
import 'package:mediliv/core/network/user_facing_message.dart';
import 'package:mediliv/core/services/location_service.dart';
import 'package:mediliv/core/utils/currency_format.dart';
import 'package:mediliv/features/authentication/presentation/widgets/phone_countries.dart';
import 'package:mediliv/features/courier/domain/courier_tour.dart';
import 'package:mediliv/features/courier/presentation/providers/courier_provider.dart';
import 'package:mediliv/features/maps/domain/itinerary_destination.dart';
import 'package:url_launcher/url_launcher.dart';

class CourierTourPage extends ConsumerStatefulWidget {
  const CourierTourPage({super.key, required this.tourId});

  final String tourId;

  @override
  ConsumerState<CourierTourPage> createState() => _CourierTourPageState();
}

class _CourierTourPageState extends ConsumerState<CourierTourPage> {
  bool _busy = false;
  bool _cashCollected = true;

  CourierTour? _tour(List<CourierTour> tours) {
    for (final tour in tours) {
      if (tour.id == widget.tourId) return tour;
    }
    return null;
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      await ref.read(courierToursProvider.notifier).refresh();
    } on ApiException catch (error) {
      _snack(error.message);
    } catch (error) {
      _snack(
        userFacingMessage(
          error,
          fallback: 'Impossible de mettre à jour la course.',
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<({double lat, double lng})?> _position() async {
    final result = await locationService.getCurrentPosition();
    final position = result.position;
    if (position == null) {
      _snack(result.errorMessage ?? 'Position indisponible.');
      return null;
    }
    return (lat: position.latitude, lng: position.longitude);
  }

  void _openItinerary(CourierTour tour) {
    if (tour.latitude == null || tour.longitude == null) {
      _snack('Les coordonnées GPS de cette course ne sont pas disponibles.');
      return;
    }
    context.push(
      AppRoutes.itinerary,
      extra: ItineraryDestination(
        name: tour.clientName,
        latitude: tour.latitude!,
        longitude: tour.longitude!,
        address: _displayAddress(tour),
        kindLabel: 'Client',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tours = ref.watch(courierToursProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: tours.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 2.5,
          ),
        ),
        error: (error, _) => const Center(child: Text('Course indisponible.')),
        data: (items) {
          final tour = _tour(items);
          if (tour == null) {
            return const Center(
              child: Text('Cette course n’est plus disponible.'),
            );
          }
          return Column(
            children: [
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      pinned: true,
                      backgroundColor: AppColors.background,
                      surfaceTintColor: Colors.transparent,
                      title: Text(
                        'Course',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          _HeroPanel(tour: tour),
                          const SizedBox(height: 14),
                          _ProgressStrip(tour: tour),
                          const SizedBox(height: 14),
                          _DestinationPanel(
                            tour: tour,
                            onCall: tour.clientPhone.isEmpty
                                ? null
                                : () => launchUrl(
                                      Uri.parse('tel:${tour.clientPhone}'),
                                    ),
                            onRoute: () => _openItinerary(tour),
                          ),
                          const SizedBox(height: 14),
                          _PaymentPanel(tour: tour),
                          if (tour.cashOnDelivery &&
                              !tour.paid &&
                              tour.mine &&
                              !tour.history &&
                              tour.status == 'ARRIVE') ...[
                            const SizedBox(height: 14),
                            _CashCollectCard(
                              amount: tour.amount,
                              value: _cashCollected,
                              onChanged: (value) => setState(
                                () => _cashCollected = value ?? false,
                              ),
                            ),
                          ],
                          if (tour.mine && !tour.history && !_isPickup(tour)) ...[
                            const SizedBox(height: 14),
                            _SecondaryActions(
                              busy: _busy,
                              onAbsent: () => _run(
                                () => ref
                                    .read(apiCourierRepositoryProvider)
                                    .updateStatus(
                                      id: tour.id,
                                      status: 'ECHEC_ABSENT',
                                      comment: 'Client absent',
                                    ),
                              ),
                              onAddress: () => _run(
                                () => ref
                                    .read(apiCourierRepositoryProvider)
                                    .updateStatus(
                                      id: tour.id,
                                      status: 'ECHEC_ADRESSE',
                                      comment: 'Adresse introuvable',
                                    ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 88),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
              _BottomActionBar(
                busy: _busy,
                label: _primaryLabel(tour),
                subtitle: _primarySubtitle(tour),
                enabled: _primaryLabel(tour) != null,
                onPressed: _primaryLabel(tour) == null
                    ? null
                    : () => _runPrimary(tour),
              ),
            ],
          );
        },
      ),
    );
  }

  bool _isPickup(CourierTour tour) => !tour.mine;

  String? _primaryLabel(CourierTour tour) {
    if (tour.history) return null;
    if (!tour.mine) return 'Prendre en charge';
    switch (tour.status) {
      case 'PRISE_EN_CHARGE':
        return 'Je suis en route';
      case 'EN_ROUTE':
        return 'Je suis arrivé';
      case 'ARRIVE':
        return 'Confirmer la remise';
      default:
        return 'Continuer';
    }
  }

  String? _primarySubtitle(CourierTour tour) {
    if (tour.history) return 'Course clôturée';
    if (!tour.mine) return 'Accepter cette livraison';
    switch (tour.status) {
      case 'PRISE_EN_CHARGE':
        return 'Partir vers le client';
      case 'EN_ROUTE':
        return 'Signaler votre arrivée';
      case 'ARRIVE':
        return tour.cashOnDelivery && !tour.paid
            ? 'Remettre et encaisser'
            : 'Remettre la commande';
      default:
        return null;
    }
  }

  Future<void> _runPrimary(CourierTour tour) {
    final repo = ref.read(apiCourierRepositoryProvider);
    if (!tour.mine) {
      return _run(() => repo.take(tour.id));
    }
    if (tour.status == 'PRISE_EN_CHARGE') {
      return _run(() async {
        final position = await _position();
        if (position == null) return;
        await repo.updateStatus(
          id: tour.id,
          status: 'EN_ROUTE',
          latitude: position.lat,
          longitude: position.lng,
        );
      });
    }
    if (tour.status == 'EN_ROUTE') {
      return _run(() async {
        final position = await _position();
        if (position == null) return;
        await repo.updateStatus(
          id: tour.id,
          status: 'ARRIVE',
          latitude: position.lat,
          longitude: position.lng,
        );
      });
    }
    return _run(() async {
      final position = await _position();
      await repo.updateStatus(
        id: tour.id,
        status: 'LIVREE',
        latitude: position?.lat,
        longitude: position?.lng,
        cashCollected:
            tour.cashOnDelivery && !tour.paid ? _cashCollected : null,
      );
    });
  }
}

String _displayAddress(CourierTour tour) {
  final address = tour.address.trim();
  final district = tour.district.trim();
  final placeholder = address.isEmpty ||
      address.toLowerCase().contains('à confirmer') ||
      address.toLowerCase().contains('a confirmer');
  if (!placeholder) {
    return district.isEmpty ? address : '$address · $district';
  }
  if (district.isNotEmpty) return district;
  return 'Adresse à confirmer auprès du client';
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.tour});

  final CourierTour tour;

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(tour);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF14362C), Color(0xFF1F5A45)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3314362C),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -28,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white.withValues(alpha: .06),
              ),
            ),
          ),
          Positioned(
            left: -30,
            bottom: -40,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withValues(alpha: .12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tour.reference.isEmpty
                            ? 'COURSE MEDILIV'
                            : tour.reference,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: .6,
                          color: AppColors.white.withValues(alpha: .64),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        tour.statusLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: .14),
                        ),
                      ),
                      child: Text(
                        _initials(tour.clientName),
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tour.clientName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tour.clientPhone.isEmpty
                                ? 'Téléphone non renseigné'
                                : formatStoredPhone(tour.clientPhone),
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: AppColors.white.withValues(alpha: .72),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (!tour.paid) ...[
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: .08),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.payments_outlined,
                          size: 18,
                          color: AppColors.white.withValues(alpha: .8),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Montant à récupérer',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color:
                                      AppColors.white.withValues(alpha: .68),
                                ),
                              ),
                              Text(
                                formatFcfa(tour.amount),
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          tour.paymentLabel,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white.withValues(alpha: .75),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressStrip extends StatelessWidget {
  const _ProgressStrip({required this.tour});

  final CourierTour tour;

  @override
  Widget build(BuildContext context) {
    final steps = const [
      'Prise',
      'En route',
      'Arrivé',
      'Remis',
    ];
    final index = switch (tour.status) {
      'PRISE_EN_CHARGE' => 0,
      'EN_ROUTE' => 1,
      'ARRIVE' => 2,
      'LIVREE' => 3,
      _ => tour.mine ? 0 : -1,
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D17231E),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tour.history
                ? 'Course terminée'
                : tour.mine
                    ? 'Progression de la livraison'
                    : 'Course disponible',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0)
                  Expanded(
                    child: Container(
                      height: 3,
                      margin: const EdgeInsets.only(bottom: 18),
                      color: i <= index
                          ? AppColors.primary
                          : AppColors.divider,
                    ),
                  ),
                Column(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i <= index
                            ? AppColors.primary
                            : AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        i < index
                            ? Icons.check_rounded
                            : Icons.circle,
                        size: i < index ? 14 : 8,
                        color: i <= index
                            ? AppColors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      steps[i],
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight:
                            i == index ? FontWeight.w700 : FontWeight.w500,
                        color: i <= index
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _DestinationPanel extends StatelessWidget {
  const _DestinationPanel({
    required this.tour,
    required this.onCall,
    required this.onRoute,
  });

  final CourierTour tour;
  final VoidCallback? onCall;
  final VoidCallback onRoute;

  @override
  Widget build(BuildContext context) {
    final hasCoords = tour.latitude != null && tour.longitude != null;
    final address = _displayAddress(tour);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D17231E),
            blurRadius: 20,
            offset: Offset(0, 7),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasCoords)
            SizedBox(
              height: 148,
              child: Stack(
                children: [
                  FlutterMap(
                    options: MapOptions(
                      initialCenter: LatLng(tour.latitude!, tour.longitude!),
                      initialZoom: 15,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.none,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}@2x.png',
                        subdomains: const ['a', 'b', 'c', 'd'],
                        userAgentPackageName: 'com.example.mediliv_projet',
                        retinaMode: true,
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(tour.latitude!, tour.longitude!),
                            width: 42,
                            height: 42,
                            child: const Icon(
                              Icons.location_on_rounded,
                              color: AppColors.primary,
                              size: 40,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Material(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: onRoute,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.near_me_rounded,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Itinéraire',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFEAF7F1), Color(0xFFF7FBFA)],
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.map_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Aperçu carte indisponible pour cette course',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Destination',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  address,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (tour.district.isNotEmpty &&
                    !address.toLowerCase().contains(tour.district.toLowerCase()))
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Secteur : ${tour.district}',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (onCall != null)
                      Expanded(
                        child: _ActionChip(
                          icon: Icons.phone_outlined,
                          label: 'Appeler',
                          onTap: onCall!,
                        ),
                      ),
                    if (onCall != null) const SizedBox(width: 10),
                    Expanded(
                      child: _ActionChip(
                        icon: Icons.near_me_outlined,
                        label: 'Itinéraire',
                        filled: true,
                        onTap: onRoute,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentPanel extends StatelessWidget {
  const _PaymentPanel({required this.tour});

  final CourierTour tour;

  @override
  Widget build(BuildContext context) {
    final color = tour.paid
        ? AppColors.primary
        : tour.cashOnDelivery
            ? const Color(0xFFB66B10)
            : AppColors.alert;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D17231E),
            blurRadius: 20,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              tour.paid ? Icons.verified_rounded : Icons.payments_outlined,
              color: color,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tour.paid ? 'Paiement' : 'Montant à récupérer',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tour.paid ? 'Déjà réglé' : formatFcfa(tour.amount),
                  style: GoogleFonts.poppins(
                    fontSize: tour.paid ? 18 : 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              tour.paymentLabel,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CashCollectCard extends StatelessWidget {
  const _CashCollectCard({
    required this.amount,
    required this.value,
    required this.onChanged,
  });

  final double amount;
  final bool value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7EB),
        borderRadius: BorderRadius.circular(20),
      ),
      child: CheckboxListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        value: value,
        activeColor: AppColors.primary,
        title: Text(
          'Montant encaissé',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          formatFcfa(amount),
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            color: const Color(0xFF9A5A0A),
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}

class _SecondaryActions extends StatelessWidget {
  const _SecondaryActions({
    required this.busy,
    required this.onAbsent,
    required this.onAddress,
  });

  final bool busy;
  final VoidCallback onAbsent;
  final VoidCallback onAddress;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: busy ? null : onAbsent,
            icon: const Icon(Icons.person_off_outlined, size: 18),
            label: const Text('Absent'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.alert,
              side: BorderSide(color: AppColors.alert.withValues(alpha: .35)),
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: busy ? null : onAddress,
            icon: const Icon(Icons.wrong_location_outlined, size: 18),
            label: const Text('Adresse'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.alert,
              side: BorderSide(color: AppColors.alert.withValues(alpha: .35)),
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: filled
          ? FilledButton.icon(
              onPressed: onTap,
              icon: Icon(icon, size: 18),
              label: Text(label),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            )
          : OutlinedButton.icon(
              onPressed: onTap,
              icon: Icon(icon, size: 18),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  const _BottomActionBar({
    required this.busy,
    required this.label,
    required this.subtitle,
    required this.enabled,
    required this.onPressed,
  });

  final bool busy;
  final String? label;
  final String? subtitle;
  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      elevation: 12,
      shadowColor: const Color(0x2217231E),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: label == null
              ? Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        subtitle ?? 'Course terminée',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                )
              : SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    onPressed: (!enabled || busy) ? null : onPressed,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor:
                          AppColors.primary.withValues(alpha: .45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: AppColors.white,
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                label!,
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                              if (subtitle != null)
                                Text(
                                  subtitle!,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color:
                                        AppColors.white.withValues(alpha: .82),
                                  ),
                                ),
                            ],
                          ),
                  ),
                ),
        ),
      ),
    );
  }
}

Color _statusColor(CourierTour tour) {
  switch (tour.status) {
    case 'EN_ROUTE':
      return const Color(0xFF287BC1);
    case 'ARRIVE':
      return const Color(0xFF7658B7);
    case 'LIVREE':
      return AppColors.primary;
    case 'ECHEC_ABSENT':
    case 'ECHEC_ADRESSE':
      return AppColors.alert;
    case 'PRISE_EN_CHARGE':
      return const Color(0xFFB66B10);
    default:
      return AppColors.secondary;
  }
}

String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'CL';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}
