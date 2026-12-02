import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/features/loyalty_feature.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/loyalty/presentation/providers/loyalty_provider.dart';
import 'package:mediliv/features/loyalty/presentation/widgets/loyalty_widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class LoyaltyCardPage extends ConsumerStatefulWidget {
  const LoyaltyCardPage({super.key});

  @override
  ConsumerState<LoyaltyCardPage> createState() => _LoyaltyCardPageState();
}

class _LoyaltyCardPageState extends ConsumerState<LoyaltyCardPage> {
  final _cardKey = GlobalKey();
  bool _sharing = false;

  Future<void> _shareCard() async {
    setState(() => _sharing = true);
    try {
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return;
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/mediliv_carte_fidelite_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes.buffer.asUint8List());
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Ma carte de fidélité Mediliv',
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de préparer l’image de la carte.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  void _showHelp() {
    final earning = loyaltyRewardsEnabled
        ? 'Gagnez des points sur vos commandes éligibles, puis échangez-les '
            'contre des récompenses.'
        : 'Gagnez des points sur vos commandes éligibles. L’échange contre '
            'des récompenses n’est pas encore ouvert : vos points restent '
            'acquis.';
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
              'Comment fonctionne la fidélité ?',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 17),
            ),
            const SizedBox(height: 10),
            Text(
              'Présentez votre QR code en magasin pour être identifié. '
              'Le code ne contient aucune information personnelle : uniquement un jeton sécurisé vérifié côté serveur.\n\n$earning',
              style: GoogleFonts.poppins(height: 1.45),
            ),
          ],
        ),
      ),
    );
  }

  void _enlargeQr(String payload) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Mon QR code',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                'Présentez ce code au personnel autorisé.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              LoyaltyQrCodeWidget(payload: payload, size: 240),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Fermer',
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(loyaltyAccountProvider);
    final level = ref.watch(loyaltyLevelProvider);
    final qr = ref.watch(loyaltyQrProvider);
    final config = ref.watch(loyaltyConfigProvider);
    final next = config.nextLevelAfter(level);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Ma carte de fidélité',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: 'Aide',
            onPressed: _showHelp,
            icon: const Icon(Icons.help_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          LoyaltyCardWidget(
            cardKey: _cardKey,
            account: account,
            levelName: level.name,
            qrPayload: qr.qrPayload,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _enlargeQr(qr.qrPayload),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Agrandir mon QR code'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PrimaryButton(
                  label: 'Télécharger ma carte',
                  height: 48,
                  isLoading: _sharing,
                  onPressed: _shareCard,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () {
              ref.read(loyaltyProvider.notifier).rotateQr();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Votre jeton QR a été renouvelé. L’ancien code n’est plus valide.',
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Renouveler mon QR code'),
          ),
          const SizedBox(height: 8),
          LoyaltyProgressWidget(
            currentLevel: level,
            nextLevel: next,
            lifetimePoints: account.totalEarnedPoints,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              // Récompenses fermées : pas d'entrée vers le catalogue.
              if (loyaltyRewardsEnabled) ...[
                Expanded(
                  child: _QuickLink(
                    icon: Icons.card_giftcard_rounded,
                    label: 'Récompenses',
                    onTap: () => context.push(AppRoutes.loyaltyRewards),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: _QuickLink(
                  icon: Icons.history_rounded,
                  label: 'Historique',
                  onTap: () => context.push(AppRoutes.loyaltyHistory),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Niveaux du programme',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Les seuils et avantages sont configurables depuis le back-office.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          LoyaltyLevelWidget(
            levels: config.levels,
            currentLevelId: level.id,
          ),
        ],
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
