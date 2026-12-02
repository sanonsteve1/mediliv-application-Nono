import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/utils/date_format_fr.dart';
import 'package:mediliv/core/utils/maps_launcher.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/appointments/domain/models/appointment.dart';
import 'package:mediliv/features/appointments/domain/models/appointment_status.dart';
import 'package:mediliv/features/appointments/presentation/providers/appointments_provider.dart';
import 'package:mediliv/features/specialists/presentation/providers/specialists_provider.dart';

class AppointmentsPage extends ConsumerWidget {
  const AppointmentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(appointmentTabProvider);
    final list = ref.watch(filteredAppointmentsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mes rendez-vous',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Retrouvez et gérez vos consultations.',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () => context.push(AppRoutes.specialists),
                    icon: const Icon(Icons.search_rounded, size: 18),
                    label: const Text('Trouver un spécialiste'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: AppointmentTab.values.map((t) {
                      final selected = t == tab;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Center(child: Text(t.labelFr)),
                            selected: selected,
                            onSelected: (_) => ref
                                .read(appointmentTabProvider.notifier)
                                .state = t,
                            selectedColor: AppColors.primaryLight,
                            labelStyle: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: list.isEmpty
                  ? _EmptyAppointments(
                      onFind: () => context.push(AppRoutes.specialists),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) =>
                          _AppointmentCard(appointment: list[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyAppointments extends StatelessWidget {
  const _EmptyAppointments({required this.onFind});

  final VoidCallback onFind;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.event_busy_rounded,
              size: 52,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 14),
            Text(
              'Aucun rendez-vous prévu',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Trouvez un spécialiste et réservez votre prochaine consultation.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Trouver un spécialiste',
              onPressed: onFind,
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentCard extends ConsumerWidget {
  const _AppointmentCard({required this.appointment});

  final Appointment appointment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = appointment;
    final canModify = a.canModify;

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
              Expanded(
                child: Text(
                  a.specialistName,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: a.status.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  a.status.labelFr,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: a.status.color,
                  ),
                ),
              ),
            ],
          ),
          Text(
            a.specialty,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.secondary,
            ),
          ),
          Text(
            a.establishmentName,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${formatDateFr(a.appointmentDate)} · ${a.startTime}',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            'Motif : ${a.reason}',
            style: GoogleFonts.poppins(fontSize: 12),
          ),
          Text(
            'Référence : ${a.reference}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              TextButton(
                onPressed: () => _showDetails(context, a),
                child: const Text('Voir les détails'),
              ),
              if (canModify)
                TextButton(
                  onPressed: () =>
                      context.push(AppRoutes.appointmentReschedule(a.id)),
                  child: const Text('Modifier le rendez-vous'),
                ),
              if (canModify)
                TextButton(
                  onPressed: () {
                    showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(
                          'Annuler le rendez-vous',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                        ),
                        content: Text(
                          'Voulez-vous vraiment annuler ce rendez-vous ?',
                          style: GoogleFonts.poppins(),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Non'),
                          ),
                          TextButton(
                            onPressed: () async {
                              Navigator.pop(ctx);
                              await ref
                                  .read(appointmentsProvider.notifier)
                                  .cancel(a.id);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Rendez-vous annulé.'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.alert,
                            ),
                            child: const Text('Oui, annuler'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('Annuler'),
                ),
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Ajoutez manuellement : ${formatDateFr(a.appointmentDate)} à ${a.startTime} - ${a.specialistName}',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: const Text('Ajouter au calendrier'),
              ),
              TextButton(
                onPressed: () async {
                  final sp =
                      ref.read(specialistByIdProvider(a.specialistId));
                  final phone = sp?.phoneNumber;
                  if (phone == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Aucun numéro renseigné.'),
                      ),
                    );
                    return;
                  }
                  await openPhoneDialer(phone);
                },
                child: const Text('Contacter l’établissement'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDetails(BuildContext context, Appointment a) {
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
              'Détails du rendez-vous',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 12),
            Text('Référence : ${a.reference}'),
            Text('Statut : ${a.status.labelFr}'),
            Text('Spécialiste : ${a.specialistName}'),
            Text('Spécialité : ${a.specialty}'),
            Text('Établissement : ${a.establishmentName}'),
            Text('Date : ${formatDateFr(a.appointmentDate)}'),
            Text('Heure : ${a.startTime} – ${a.endTime}'),
            Text('Motif : ${a.reason}'),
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
}
