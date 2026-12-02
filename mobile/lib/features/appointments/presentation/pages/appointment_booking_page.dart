import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/core/utils/currency_format.dart';
import 'package:mediliv/core/utils/date_format_fr.dart';
import 'package:mediliv/core/widgets/custom_text_field.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/appointments/data/appointment_slot_service.dart';
import 'package:mediliv/features/appointments/domain/models/appointment_slot.dart';
import 'package:mediliv/features/appointments/presentation/providers/appointments_provider.dart';
import 'package:mediliv/features/home/presentation/providers/home_provider.dart';
import 'package:mediliv/features/specialists/presentation/providers/specialists_provider.dart';

const _motifsConsultation = [
  'Consultation générale',
  'Suivi',
  'Premier rendez-vous',
  'Autre (préciser)',
];

class AppointmentBookingPage extends ConsumerStatefulWidget {
  const AppointmentBookingPage({super.key, required this.specialistId});

  final String specialistId;

  @override
  ConsumerState<AppointmentBookingPage> createState() =>
      _AppointmentBookingPageState();
}

class _AppointmentBookingPageState
    extends ConsumerState<AppointmentBookingPage> {
  int _step = 0;
  String? _motif;
  final _motifCustom = TextEditingController();
  DateTime? _selectedDate;
  AppointmentSlot? _selectedSlot;
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _phone;
  bool _confirmed = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(userSessionProvider);
    _firstName = TextEditingController(text: user.firstName);
    _lastName = TextEditingController(text: user.lastName);
    _phone = TextEditingController(text: user.phone);
  }

  @override
  void dispose() {
    _motifCustom.dispose();
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    super.dispose();
  }

  String get _reason {
    if (_motif == 'Autre (préciser)') {
      return _motifCustom.text.trim();
    }
    return _motif ?? '';
  }

  bool get _canNext {
    switch (_step) {
      case 0:
        if (_motif == null) return false;
        if (_motif == 'Autre (préciser)') {
          return _motifCustom.text.trim().length >= 3;
        }
        return true;
      case 1:
        return _selectedDate != null;
      case 2:
        return _selectedSlot != null && _selectedSlot!.isAvailable;
      case 3:
        return _firstName.text.trim().isNotEmpty &&
            _lastName.text.trim().isNotEmpty &&
            _phone.text.trim().length >= 8;
      case 4:
        return _confirmed;
      default:
        return false;
    }
  }

  Future<void> _submit() async {
    final specialist =
        ref.read(specialistByIdProvider(widget.specialistId));
    if (specialist == null || _selectedSlot == null) return;

    setState(() => _submitting = true);
    try {
      final session = await ref.read(sessionProvider.future);
      if (session == null) {
        throw StateError('Connectez-vous pour prendre un rendez-vous.');
      }
      final apt = await ref.read(appointmentsProvider.notifier).book(
            specialist: specialist,
            date: _selectedSlot!.date,
            startTime: _selectedSlot!.startTime,
            endTime: _selectedSlot!.endTime,
            reason: _reason,
            userId: session.userId,
            patientFirstName: _firstName.text.trim(),
            patientLastName: _lastName.text.trim(),
            patientPhone: _phone.text.trim(),
          );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text(
            'Rendez-vous enregistré',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
          ),
          content: Text(
            'Votre demande a été enregistrée sous la référence ${apt.reference}. '
            'Elle est en attente de confirmation par l’établissement.',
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
    final specialist =
        ref.watch(specialistByIdProvider(widget.specialistId));
    if (specialist == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Réservation')),
        body: const Center(child: Text('Spécialiste introuvable.')),
      );
    }

    final titles = [
      'Motif de la consultation',
      'Choisir la date',
      'Choisir l’heure',
      'Informations du patient',
      'Récapitulatif',
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Prise de rendez-vous',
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
                  'Étape ${_step + 1} sur 5 - ${titles[_step]}',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (_step + 1) / 5,
                  color: AppColors.primary,
                  backgroundColor: AppColors.primaryLight,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 8),
                Text(
                  specialist.fullName,
                  style: GoogleFonts.poppins(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _buildStep(),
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
                      label: _step == 4
                          ? 'Confirmer mon rendez-vous'
                          : 'Continuer',
                      isLoading: _submitting,
                      isEnabled: _canNext,
                      onPressed: !_canNext
                          ? null
                          : () {
                              if (_step < 4) {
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

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Motif de la consultation',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Ne saisissez pas d’informations médicales détaillées inutiles à la réservation.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            ..._motifsConsultation.map(
              (m) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  _motif == m
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: AppColors.primary,
                ),
                title: Text(m, style: GoogleFonts.poppins(fontSize: 14)),
                onTap: () => setState(() => _motif = m),
              ),
            ),
            if (_motif == 'Autre (préciser)')
              CustomTextField(
                label: 'Description courte',
                controller: _motifCustom,
                hint: 'Ex. Contrôle de routine',
                onChanged: (_) => setState(() {}),
              ),
          ],
        );
      case 1:
        final slotsAsync =
            ref.watch(appointmentSlotsProvider(widget.specialistId));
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
                ref.invalidate(appointmentSlotsProvider(widget.specialistId)),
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
              'Sélectionnez un jour disponible',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Les jours indisponibles ne peuvent pas être sélectionnés.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            CalendarDatePicker(
              initialDate: _selectedDate ??
                  (available.isNotEmpty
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
      case 2:
        final day = _selectedDate!;
        final slots = AppointmentSlotService.slotsOnDate(
          ref.watch(appointmentSlotsProvider(widget.specialistId)).value ??
              const [],
          day,
        );
        final notifier = ref.watch(appointmentsProvider.notifier);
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
                      widget.specialistId,
                      slot.date,
                      slot.startTime,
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
      case 3:
        return Column(
          children: [
            CustomTextField(
              label: 'Prénom',
              controller: _firstName,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            CustomTextField(
              label: 'Nom',
              controller: _lastName,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            CustomTextField(
              label: 'Téléphone',
              controller: _phone,
              keyboardType: TextInputType.phone,
              onChanged: (_) => setState(() {}),
            ),
          ],
        );
      case 4:
        final specialist =
            ref.watch(specialistByIdProvider(widget.specialistId))!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RecapRow(label: 'Spécialiste', value: specialist.fullName),
            _RecapRow(label: 'Spécialité', value: specialist.specialty),
            _RecapRow(
              label: 'Établissement',
              value: specialist.establishmentName,
            ),
            _RecapRow(
              label: 'Date',
              value: formatDateFr(_selectedSlot!.date),
            ),
            _RecapRow(label: 'Heure', value: _selectedSlot!.startTime),
            _RecapRow(label: 'Motif', value: _reason),
            if (specialist.consultationPrice != null)
              _RecapRow(
                label: 'Tarif',
                value: formatFcfa(specialist.consultationPrice!),
              ),
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _confirmed,
              activeColor: AppColors.primary,
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Je confirme les informations de mon rendez-vous.',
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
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
