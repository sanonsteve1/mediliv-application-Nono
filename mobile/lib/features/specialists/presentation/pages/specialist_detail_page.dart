import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/utils/currency_format.dart';
import 'package:mediliv/core/utils/maps_launcher.dart' show openPhoneDialer;
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/appointments/data/appointment_slot_service.dart';
import 'package:mediliv/features/appointments/domain/models/appointment_slot.dart';
import 'package:mediliv/features/appointments/presentation/providers/appointments_provider.dart';
import 'package:mediliv/features/specialists/presentation/providers/specialists_provider.dart';

class SpecialistDetailPage extends ConsumerWidget {
  const SpecialistDetailPage({super.key, required this.specialistId});

  final String specialistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final specialist = ref.watch(specialistByIdProvider(specialistId));
    final favIds = ref.watch(favoriteSpecialistIdsProvider);
    final isFav = favIds.contains(specialistId);

    if (specialist == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Spécialiste')),
        body: const Center(child: Text('Spécialiste introuvable.')),
      );
    }

    final slotsAsync = ref.watch(appointmentSlotsProvider(specialistId));
    final allSlots = slotsAsync.value ?? const <AppointmentSlot>[];
    final cutoff = DateTime.now().add(const Duration(days: 7));
    final slots = allSlots.where((s) => s.date.isBefore(cutoff)).toList();
    final availableDays = AppointmentSlotService.availableDates(allSlots);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Profil du spécialiste',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: isFav ? 'Retirer des favoris' : 'Ajouter aux favoris',
            onPressed: () =>
                ref.read(favoriteSpecialistIdsProvider.notifier).toggle(specialistId),
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? AppColors.alert : AppColors.textSecondary,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PrimaryButton(
                label: 'Prendre rendez-vous',
                onPressed: () => context.push(
                  AppRoutes.appointmentBooking(specialist.id),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () async {
                    final phone = specialist.phoneNumber;
                    if (phone == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Aucun contact d’établissement renseigné.',
                          ),
                        ),
                      );
                      return;
                    }
                    await openPhoneDialer(phone);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Contacter l’établissement',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: AppColors.primaryLight,
              child: Text(
                specialist.initials,
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            specialist.fullName,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            specialist.specialty,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 15,
              color: AppColors.secondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            specialist.establishmentName,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: AppColors.textSecondary),
          ),
          Text(
            '${specialist.city} · ${specialist.district}',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          _Section(
            title: 'Informations professionnelles',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  specialist.description.isEmpty
                      ? 'Aucune présentation renseignée.'
                      : specialist.description,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (specialist.qualifications.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Diplômes et qualifications',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  ...specialist.qualifications.map(
                    (q) => Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '• $q',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  'Langues parlées',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                Text(
                  specialist.languages.join(', '),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Adresse professionnelle',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                Text(
                  specialist.address,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (specialist.phoneNumber != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Contact autorisé : ${specialist.phoneNumber}',
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Disponibilités',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (slotsAsync.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (slotsAsync.hasError)
                  Text(
                    'Impossible de charger les disponibilités.',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  )
                else if (allSlots.isEmpty)
                  Text(
                    'Aucune disponibilité renseignée pour le moment.',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  )
                else
                  Text(
                    '${availableDays.length} jours avec au moins un créneau libre (prochains 14 jours).',
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),
                const SizedBox(height: 8),
                ...slots.take(8).map((slot) {
                  final day =
                      '${slot.date.day.toString().padLeft(2, '0')}/${slot.date.month.toString().padLeft(2, '0')}';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$day · ${slot.startTime} – ${slot.endTime}',
                            style: GoogleFonts.poppins(fontSize: 13),
                          ),
                        ),
                        Text(
                          slot.isAvailable ? 'Disponible' : 'Réservé',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: slot.isAvailable
                                ? AppColors.primary
                                : AppColors.alert,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Informations pratiques',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (specialist.consultationPrice != null)
                  Text(
                    'Tarif de consultation : ${formatFcfa(specialist.consultationPrice!)}',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  'Adresse : ${specialist.address}, ${specialist.district}, ${specialist.city}',
                  style: GoogleFonts.poppins(fontSize: 13),
                ),
                if (specialist.acceptsRemote) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Consultation à distance proposée (selon disponibilités).',
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'Itinéraire : coordonnées géographiques non renseignées pour cette fiche.',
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
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
