import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/utils/date_format_fr.dart';
import 'package:mediliv/core/widgets/custom_text_field.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/appointments/data/appointment_slot_service.dart';
import 'package:mediliv/features/appointments/domain/models/appointment_slot.dart';
import 'package:mediliv/features/appointments/presentation/providers/appointments_provider.dart';

class AppointmentReschedulePage extends ConsumerStatefulWidget {
  const AppointmentReschedulePage({super.key, required this.appointmentId});

  final String appointmentId;

  @override
  ConsumerState<AppointmentReschedulePage> createState() =>
      _AppointmentReschedulePageState();
}

class _AppointmentReschedulePageState
    extends ConsumerState<AppointmentReschedulePage> {
  int _step = 0;
  DateTime? _selectedDate;
  AppointmentSlot? _selectedSlot;
  late final TextEditingController _reason;
  bool _confirmed = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final apt = ref.read(appointmentByIdProvider(widget.appointmentId));
    _reason = TextEditingController(text: apt?.reason ?? '');
    if (apt != null) {
      _selectedDate = DateTime(
        apt.appointmentDate.year,
        apt.appointmentDate.month,
        apt.appointmentDate.day,
      );
    }
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  bool get _canNext {
    switch (_step) {
      case 0:
        return _selectedDate != null;
      case 1:
        return _selectedSlot != null && _selectedSlot!.isAvailable;
      case 2:
        return _reason.text.trim().length >= 3 && _confirmed;
      default:
        return false;
    }
  }

  Future<void> _submit() async {
    if (_selectedSlot == null) return;
    setState(() => _submitting = true);
    try {
      final updated = await ref.read(appointmentsProvider.notifier).reschedule(
            appointmentId: widget.appointmentId,
            date: _selectedSlot!.date,
            startTime: _selectedSlot!.startTime,
            endTime: _selectedSlot!.endTime,
            reason: _reason.text.trim(),
          );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text(
            'Rendez-vous modifié',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
          ),
          content: Text(
            'Votre demande de report a été enregistrée pour le '
            '${formatDateFr(updated.appointmentDate)} à ${updated.startTime}.\n\n'
            'Référence : ${updated.reference}\n'
            'Statut : En attente de confirmation par l’établissement.',
            style: GoogleFonts.poppins(fontSize: 14, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.go(AppRoutes.appointments);
              },
              child: const Text('Voir mes rendez-vous'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Bad state: ', '')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final apt = ref.watch(appointmentByIdProvider(widget.appointmentId));

    if (apt == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Modifier le rendez-vous')),
        body: const Center(child: Text('Rendez-vous introuvable.')),
      );
    }

    if (!apt.canModify) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'Modifier le rendez-vous',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Ce rendez-vous ne peut plus être modifié '
              '(terminé, annulé ou refusé).',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(),
            ),
          ),
        ),
      );
    }

    final titles = [
      'Choisir la nouvelle date',
      'Choisir la nouvelle heure',
      'Confirmer la modification',
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Modifier le rendez-vous',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Étape ${_step + 1} sur 3 - ${titles[_step]}',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (_step + 1) / 3,
                  color: AppColors.primary,
                  backgroundColor: AppColors.primaryLight,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        apt.specialistName,
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${apt.specialty} · ${apt.establishmentName}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        'Actuel : ${formatDateFr(apt.appointmentDate)} · ${apt.startTime}',
                        style: GoogleFonts.poppins(fontSize: 12),
                      ),
                      Text(
                        'Référence : ${apt.reference}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _buildStep(apt.specialistId, apt.id),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(
                children: [
                  if (_step > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _submitting
                            ? null
                            : () => setState(() => _step -= 1),
                        child: const Text('Retour'),
                      ),
                    ),
                  if (_step > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: PrimaryButton(
                      label: _step == 2
                          ? 'Confirmer la modification'
                          : 'Continuer',
                      isLoading: _submitting,
                      isEnabled: _canNext,
                      onPressed: !_canNext
                          ? null
                          : () {
                              if (_step < 2) {
                                setState(() => _step += 1);
                              } else {
                                _submit();
                              }
                            },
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

  Widget _buildStep(String specialistId, String appointmentId) {
    switch (_step) {
      case 0:
        final slotsAsync = ref.watch(appointmentSlotsProvider(specialistId));
        if (slotsAsync.isLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (slotsAsync.hasError) {
          return _SlotsMessage(
            message: 'Impossible de charger les disponibilités.',
            onRetry: () =>
                ref.invalidate(appointmentSlotsProvider(specialistId)),
          );
        }
        final available =
            AppointmentSlotService.availableDates(slotsAsync.value ?? const []);
        if (available.isEmpty) {
          return const _SlotsMessage(
            message:
                'Aucune disponibilité n’est renseignée pour ce spécialiste.',
          );
        }
        final now = DateTime.now();
        final first = DateTime(now.year, now.month, now.day);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sélectionnez une nouvelle date',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Les jours passés ou indisponibles ne peuvent pas être sélectionnés.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            CalendarDatePicker(
              initialDate: _selectedDate != null &&
                      available.contains(_selectedDate!)
                  ? _selectedDate!
                  : (available.isNotEmpty
                      ? available.first
                      : first.add(const Duration(days: 1))),
              firstDate: first,
              lastDate: first.add(const Duration(days: 30)),
              selectableDayPredicate: (day) {
                final key = DateTime(day.year, day.month, day.day);
                if (key.isBefore(first)) return false;
                return available.contains(key);
              },
              onDateChanged: (d) {
                setState(() {
                  _selectedDate = DateTime(d.year, d.month, d.day);
                  _selectedSlot = null;
                });
              },
            ),
          ],
        );
      case 1:
        final day = _selectedDate!;
        final slots = AppointmentSlotService.slotsOnDate(
          ref.watch(appointmentSlotsProvider(specialistId)).value ?? const [],
          day,
        );
        final notifier = ref.read(appointmentsProvider.notifier);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Créneaux du ${formatDateFr(day)}',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: slots.map((slot) {
                final taken = !slot.isAvailable ||
                    notifier.isSlotTaken(
                      specialistId,
                      slot.date,
                      slot.startTime,
                      excludingAppointmentId: appointmentId,
                    );
                final selected = _selectedSlot?.id == slot.id;
                return ChoiceChip(
                  label: Text(slot.startTime),
                  selected: selected,
                  onSelected: taken
                      ? null
                      : (_) => setState(() => _selectedSlot = slot),
                  selectedColor: AppColors.primaryLight,
                  disabledColor: AppColors.divider,
                  labelStyle: GoogleFonts.poppins(
                    color: taken
                        ? AppColors.textSecondary
                        : selected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Text(
              'Les créneaux grisés sont déjà réservés ou indisponibles.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RecapRow(
              label: 'Nouvelle date',
              value: formatDateFr(_selectedSlot!.date),
            ),
            _RecapRow(label: 'Nouvelle heure', value: _selectedSlot!.startTime),
            const SizedBox(height: 8),
            CustomTextField(
              label: 'Motif (modifiable)',
              controller: _reason,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Text(
              'Après confirmation, le rendez-vous repasse en attente de validation par l’établissement.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            CheckboxListTile(
              value: _confirmed,
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primary,
              title: Text(
                'Je confirme la modification de mon rendez-vous.',
                style: GoogleFonts.poppins(fontSize: 13),
              ),
              onChanged: (v) => setState(() => _confirmed = v ?? false),
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

class _SlotsMessage extends StatelessWidget {
  const _SlotsMessage({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ],
      ),
    );
  }
}

class _RecapRow extends StatelessWidget {
  const _RecapRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
