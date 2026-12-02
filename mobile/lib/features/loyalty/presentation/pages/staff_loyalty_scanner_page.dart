import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/widgets/custom_text_field.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/loyalty/domain/models/loyalty_models.dart';
import 'package:mediliv/features/loyalty/presentation/providers/loyalty_provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Espace personnel autorisé - identification via jeton QR opaque.
class StaffLoyaltyScannerPage extends ConsumerStatefulWidget {
  const StaffLoyaltyScannerPage({super.key});

  @override
  ConsumerState<StaffLoyaltyScannerPage> createState() =>
      _StaffLoyaltyScannerPageState();
}

class _StaffLoyaltyScannerPageState
    extends ConsumerState<StaffLoyaltyScannerPage> {
  final _manualController = TextEditingController();
  final _saleRefController = TextEditingController();
  final _pointsController = TextEditingController();
  LoyaltyAccount? _identified;
  String? _error;
  bool _torch = false;
  final _scannerController = MobileScannerController();

  @override
  void dispose() {
    _manualController.dispose();
    _saleRefController.dispose();
    _pointsController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  void _resolve(String payload) {
    final account = ref.read(loyaltyProvider.notifier).resolveQr(payload.trim());
    setState(() {
      if (account == null) {
        _identified = null;
        _error =
            'Votre QR code n’a pas pu être vérifié. Veuillez réessayer.';
      } else {
        _identified = account;
        _error = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final level = ref.watch(loyaltyLevelProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Scanner fidélité',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Espace réservé au personnel autorisé. '
              'Le crédit de points exige une référence de vente validée. '
              'Aucun ajout libre de points n’est autorisé.',
              style: GoogleFonts.poppins(fontSize: 12, height: 1.4),
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 240,
              child: Stack(
                children: [
                  MobileScanner(
                    controller: _scannerController,
                    onDetect: (capture) {
                      final barcodes = capture.barcodes;
                      if (barcodes.isEmpty) return;
                      final raw = barcodes.first.rawValue;
                      if (raw == null || raw.isEmpty) return;
                      _resolve(raw);
                    },
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                      ),
                      onPressed: () {
                        setState(() => _torch = !_torch);
                        _scannerController.toggleTorch();
                      },
                      icon: Icon(
                        _torch ? Icons.flash_on : Icons.flash_off,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Ou saisir le jeton manuellement',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _manualController,
                  decoration: InputDecoration(
                    hintText: 'mediliv://loyalty/v1/...',
                    filled: true,
                    fillColor: AppColors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  final qr = ref.read(loyaltyQrProvider);
                  _manualController.text = qr.qrPayload;
                  _resolve(qr.qrPayload);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Démo'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Vérifier le jeton',
            onPressed: () => _resolve(_manualController.text),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: GoogleFonts.poppins(color: AppColors.alert),
            ),
          ],
          if (_identified != null) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Compte identifié',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text('Membre : ${_identified!.memberDisplayName}'),
                  Text('Numéro : ${_identified!.memberNumber}'),
                  Text('Niveau : ${level.name}'),
                  Text('Solde : ${_identified!.availablePoints} points'),
                  Text('En attente : ${_identified!.pendingPoints} points'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Enregistrer une opération autorisée',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            CustomTextField(
              label: 'Référence de vente / commande',
              controller: _saleRefController,
              hint: 'Obligatoire pour créditer des points',
            ),
            const SizedBox(height: 10),
            CustomTextField(
              label: 'Points à créditer',
              controller: _pointsController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Créditer les points',
              onPressed: () {
                try {
                  final pts = int.tryParse(_pointsController.text.trim()) ?? 0;
                  ref.read(loyaltyProvider.notifier).staffCredit(
                        saleReference: _saleRefController.text.trim(),
                        points: pts,
                      );
                  setState(() {
                    _identified = ref.read(loyaltyAccountProvider);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Points crédités avec succès.'),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        e.toString().replaceFirst('Bad state: ', ''),
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
