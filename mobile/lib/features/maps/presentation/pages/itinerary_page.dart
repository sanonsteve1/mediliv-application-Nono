import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/services/location_service.dart';
import 'package:mediliv/core/services/routing_service.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/maps/domain/itinerary_destination.dart';

class ItineraryPage extends StatefulWidget {
  const ItineraryPage({super.key, required this.destination});

  final ItineraryDestination destination;

  @override
  State<ItineraryPage> createState() => _ItineraryPageState();
}

class _ItineraryPageState extends State<ItineraryPage> {
  static const _arrivalRadiusMeters = 35.0;

  final _mapController = MapController();
  LatLng? _origin;
  RouteResult? _route;
  String? _message;
  bool _loadingLocation = false;
  bool _loadingRoute = false;
  bool _atDestination = false;

  LatLng get _destination =>
      LatLng(widget.destination.latitude, widget.destination.longitude);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _locateAndRoute());
  }

  Future<void> _locateAndRoute() async {
    setState(() {
      _loadingLocation = true;
      _message = null;
    });

    final result = await locationService.getCurrentPosition();
    if (!mounted) return;

    if (!result.hasPosition) {
      setState(() {
        _loadingLocation = false;
        _origin = null;
        _route = null;
        _message = result.errorMessage ??
            'Autorisez la localisation pour calculer l’itinéraire dans Mediliv.';
      });
      return;
    }

    final origin = LatLng(
      result.position!.latitude,
      result.position!.longitude,
    );
    setState(() {
      _origin = origin;
      _loadingLocation = false;
    });
    await _computeRoute(origin);
  }

  Future<void> _computeRoute(LatLng origin) async {
    final directDistance = const Distance().as(
      LengthUnit.Meter,
      origin,
      _destination,
    );
    if (directDistance <= _arrivalRadiusMeters) {
      setState(() {
        _route = RouteResult(
          points: [_destination],
          distanceMeters: directDistance,
          durationSeconds: 0,
        );
        _atDestination = true;
        _loadingRoute = false;
        _message = 'Vous êtes arrivé à destination.';
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _mapController.move(_destination, 17);
      });
      return;
    }

    setState(() {
      _loadingRoute = true;
      _atDestination = false;
      _message = null;
    });
    try {
      final route = await routingService.fetchDrivingRoute(
        from: origin,
        to: _destination,
      );
      if (!mounted) return;
      setState(() {
        _route = route;
        _loadingRoute = false;
      });
      _fitBounds(origin, _destination, route.points);
    } catch (e) {
      if (!mounted) return;
      // Repli : ligne droite si le calcul réseau échoue.
      final fallback = RouteResult(
        points: [origin, _destination],
        distanceMeters: const Distance().as(
          LengthUnit.Meter,
          origin,
          _destination,
        ),
        durationSeconds: 0,
      );
      setState(() {
        _route = fallback;
        _loadingRoute = false;
        _message =
            'Itinéraire approximatif affiché (ligne directe). '
            'Le calcul détaillé n’a pas pu être obtenu.';
      });
      _fitBounds(origin, _destination, fallback.points);
    }
  }

  void _fitBounds(LatLng a, LatLng b, List<LatLng> points) {
    final all = [...points, a, b];
    if (all.isEmpty) return;
    var minLat = all.first.latitude;
    var maxLat = all.first.latitude;
    var minLng = all.first.longitude;
    var maxLng = all.first.longitude;
    for (final p in all) {
      minLat = minLat < p.latitude ? minLat : p.latitude;
      maxLat = maxLat > p.latitude ? maxLat : p.latitude;
      minLng = minLng < p.longitude ? minLng : p.longitude;
      maxLng = maxLng > p.longitude ? maxLng : p.longitude;
    }
    final bounds = LatLngBounds(
      LatLng(minLat, minLng),
      LatLng(maxLat, maxLng),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: bounds,
            padding: const EdgeInsets.fromLTRB(40, 40, 40, 160),
          ),
        );
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    final dest = widget.destination;
    final center = _origin ?? _destination;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Itinéraire',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: center,
                    initialZoom: 13,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}@2x.png',
                      subdomains: const ['a', 'b', 'c', 'd'],
                      userAgentPackageName: 'com.example.mediliv_projet',
                      retinaMode: true,
                    ),
                    if (_atDestination)
                      CircleLayer(
                        circles: [
                          CircleMarker(
                            point: _destination,
                            radius: 34,
                            color: AppColors.primary.withValues(alpha: .16),
                            borderColor:
                                AppColors.primary.withValues(alpha: .35),
                            borderStrokeWidth: 2,
                          ),
                        ],
                      ),
                    if (_route != null && _route!.points.length >= 2)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: _route!.points,
                            color: AppColors.primary,
                            strokeWidth: 5,
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        if (_origin != null && !_atDestination)
                          Marker(
                            point: _origin!,
                            width: 44,
                            height: 44,
                            child: const Icon(
                              Icons.person_pin_circle_rounded,
                              color: AppColors.secondary,
                              size: 40,
                            ),
                          ),
                        Marker(
                          point: _destination,
                          width: 44,
                          height: 44,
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
                if (_loadingLocation || _loadingRoute)
                  const Positioned(
                    top: 12,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text('Calcul de l’itinéraire...'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dest.name,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    dest.kindLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (dest.address != null)
                    Text(
                      dest.address!,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  const SizedBox(height: 10),
                  if (_route != null)
                    Row(
                      children: [
                        _InfoChip(
                          icon: _atDestination
                              ? Icons.check_circle_outline_rounded
                              : Icons.straighten_rounded,
                          label: _atDestination
                              ? 'Sur place'
                              : _route!.distanceLabelFr,
                        ),
                        const SizedBox(width: 8),
                        if (_route!.durationSeconds > 0)
                          _InfoChip(
                            icon: Icons.schedule_rounded,
                            label: _route!.durationLabelFr,
                          ),
                      ],
                    ),
                  if (_message != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _message!,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (_origin == null)
                    PrimaryButton(
                      label: 'Me localiser pour l’itinéraire',
                      isLoading: _loadingLocation,
                      onPressed: _locateAndRoute,
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: (_loadingLocation || _loadingRoute)
                          ? null
                          : _locateAndRoute,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Actualiser ma position'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        minimumSize: const Size.fromHeight(48),
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
