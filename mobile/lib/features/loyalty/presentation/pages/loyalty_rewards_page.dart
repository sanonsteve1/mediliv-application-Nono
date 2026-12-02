import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/utils/currency_format.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/loyalty/domain/models/loyalty_models.dart';
import 'package:mediliv/features/loyalty/presentation/providers/loyalty_provider.dart';
import 'package:mediliv/features/loyalty/presentation/widgets/loyalty_widgets.dart';

class LoyaltyRewardsPage extends ConsumerWidget {
  const LoyaltyRewardsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(loyaltyAccountProvider);
    final level = ref.watch(loyaltyLevelProvider);
    final config = ref.watch(loyaltyConfigProvider);
    final rewards = ref.watch(loyaltyRewardsProvider);
    final next = config.nextLevelAfter(level);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Mes points et récompenses',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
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
                  'Mon solde de points',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                LoyaltyPointsWidget(points: account.availablePoints),
                const SizedBox(height: 12),
                _Stat('Points cumulés depuis l’inscription', account.totalEarnedPoints),
                _Stat('Points utilisés', account.totalRedeemedPoints),
                _Stat('Points en attente', account.pendingPoints),
                if (account.pointsExpiringSoon > 0)
                  _Stat(
                    'Points bientôt expirés',
                    account.pointsExpiringSoon,
                    highlight: true,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LoyaltyProgressWidget(
            currentLevel: level,
            nextLevel: next,
            lifetimePoints: account.totalEarnedPoints,
          ),
          const SizedBox(height: 18),
          Text(
            'Catalogue des récompenses',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            'Récompenses configurables depuis le back-office.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          if (rewards.isEmpty)
            Text(
              'Aucune récompense disponible pour le moment.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ...rewards.map(
            (reward) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LoyaltyRewardCard(
                reward: reward,
                canAfford: account.availablePoints >= reward.requiredPoints,
                onRedeem: () => _confirmRedeem(context, ref, account, reward),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmRedeem(
    BuildContext context,
    WidgetRef ref,
    LoyaltyAccount account,
    LoyaltyReward reward,
  ) {
    final remaining = account.availablePoints - reward.requiredPoints;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          20 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Confirmer l’échange',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 17),
            ),
            const SizedBox(height: 12),
            Text('Récompense : ${reward.name}'),
            Text('Points nécessaires : ${reward.requiredPoints}'),
            Text('Solde actuel : ${account.availablePoints}'),
            Text('Solde restant après échange : $remaining'),
            if (reward.rewardValue > 0)
              Text('Valeur indicative : ${formatFcfa(reward.rewardValue)}'),
            const SizedBox(height: 8),
            Text(
              'Conditions : ${reward.usageConditions}',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Confirmer l’échange',
              onPressed: () {
                try {
                  final redemption =
                      ref.read(loyaltyProvider.notifier).redeem(reward.id);
                  Navigator.pop(ctx);
                  showDialog<void>(
                    context: context,
                    builder: (dCtx) => AlertDialog(
                      title: Text(
                        'Récompense enregistrée',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                      ),
                      content: Text(
                        'Votre récompense a été enregistrée.\n'
                        'Code : ${redemption.redemptionCode}\n\n'
                        'Vous pourrez l’utiliser lors de votre prochaine commande.',
                        style: GoogleFonts.poppins(height: 1.4),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dCtx),
                          child: const Text('Fermer'),
                        ),
                      ],
                    ),
                  );
                } catch (e) {
                  Navigator.pop(ctx);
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
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, {this.highlight = false});

  final String label;
  final int value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: highlight ? AppColors.alert : AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            '$value',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              color: highlight ? AppColors.alert : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
