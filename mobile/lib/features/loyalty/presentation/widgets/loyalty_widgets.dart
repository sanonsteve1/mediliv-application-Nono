import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/utils/date_format_fr.dart';
import 'package:mediliv/core/widgets/mediliv_logo.dart';
import 'package:mediliv/features/loyalty/domain/models/loyalty_enums.dart';
import 'package:mediliv/features/loyalty/domain/models/loyalty_models.dart';
import 'package:qr_flutter/qr_flutter.dart';

class LoyaltyPointsWidget extends StatelessWidget {
  const LoyaltyPointsWidget({
    super.key,
    required this.points,
    this.label = 'points disponibles',
    this.compact = false,
  });

  final int points;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          compact ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(
          _formatPoints(points),
          style: GoogleFonts.poppins(
            fontSize: compact ? 22 : 32,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: compact ? 12 : 13,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class LoyaltyProgressWidget extends StatelessWidget {
  const LoyaltyProgressWidget({
    super.key,
    required this.currentLevel,
    required this.nextLevel,
    required this.lifetimePoints,
  });

  final LoyaltyLevel currentLevel;
  final LoyaltyLevel? nextLevel;
  final int lifetimePoints;

  @override
  Widget build(BuildContext context) {
    final next = nextLevel;
    final progress = next == null
        ? 1.0
        : ((lifetimePoints - currentLevel.minimumThreshold) /
                (next.minimumThreshold - currentLevel.minimumThreshold))
            .clamp(0.0, 1.0);
    final remaining =
        next == null ? 0 : (next.minimumThreshold - lifetimePoints).clamp(0, 1 << 30);

    return Container(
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
            'Niveau actuel : ${currentLevel.name}',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
          ),
          if (next != null) ...[
            const SizedBox(height: 4),
            Text(
              'Prochain niveau : ${next.name}',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                color: AppColors.primary,
                backgroundColor: AppColors.primaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              remaining == 0
                  ? 'Vous avez atteint le seuil du niveau ${next.name}.'
                  : 'Il vous reste $remaining points pour atteindre le niveau ${next.name}.',
              style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Vous êtes au niveau le plus élevé actuellement configuré.',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class LoyaltyLevelWidget extends StatelessWidget {
  const LoyaltyLevelWidget({
    super.key,
    required this.levels,
    required this.currentLevelId,
  });

  final List<LoyaltyLevel> levels;
  final String currentLevelId;

  @override
  Widget build(BuildContext context) {
    final sorted = [...levels]..sort(
        (a, b) => a.minimumThreshold.compareTo(b.minimumThreshold),
      );
    return Column(
      children: sorted.map((level) {
        final isCurrent = level.id == currentLevelId;
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isCurrent ? AppColors.primaryLight : AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isCurrent ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    level.name,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (isCurrent) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Actuel',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Text(
                    'Seuil : ${level.minimumThreshold} pts',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ...level.benefits.map(
                (b) => Text(
                  '• $b',
                  style: GoogleFonts.poppins(fontSize: 12, height: 1.35),
                ),
              ),
              Text(
                'Bonus configuré : ×${level.bonusRate.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class LoyaltyQrCodeWidget extends StatelessWidget {
  const LoyaltyQrCodeWidget({
    super.key,
    required this.payload,
    this.size = 140,
  });

  final String payload;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: QrImageView(
        data: payload,
        size: size,
        backgroundColor: Colors.white,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Color(0xFF25332D),
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Color(0xFF25332D),
        ),
      ),
    );
  }
}

class LoyaltyCardWidget extends StatelessWidget {
  const LoyaltyCardWidget({
    super.key,
    required this.account,
    required this.levelName,
    required this.qrPayload,
    this.cardKey,
  });

  final LoyaltyAccount account;
  final String levelName;
  final String qrPayload;
  final GlobalKey? cardKey;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: cardKey,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F7A56),
              AppColors.primary,
              AppColors.secondary,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.28),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const MedilivLogo(
              variant: MedilivLogoVariant.full,
              markSize: 28,
              axis: Axis.horizontal,
            ),
            const SizedBox(height: 10),
            Text(
              'CARTE DE FIDÉLITÉ',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: Colors.white.withValues(alpha: 0.92),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Membre : ${account.memberDisplayName}',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Numéro : ${account.memberNumber}',
                        style: GoogleFonts.poppins(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        'Niveau : $levelName',
                        style: GoogleFonts.poppins(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '${_formatPoints(account.availablePoints)} POINTS',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                    ],
                  ),
                ),
                LoyaltyQrCodeWidget(payload: qrPayload, size: 96),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LoyaltyRewardCard extends StatelessWidget {
  const LoyaltyRewardCard({
    super.key,
    required this.reward,
    required this.onRedeem,
    required this.canAfford,
  });

  final LoyaltyReward reward;
  final VoidCallback onRedeem;
  final bool canAfford;

  @override
  Widget build(BuildContext context) {
    final status = reward.statusAt(DateTime.now());
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            reward.name,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
          ),
          Text(
            reward.rewardType.labelFr,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.secondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            reward.description,
            style: GoogleFonts.poppins(fontSize: 13, height: 1.35),
          ),
          const SizedBox(height: 8),
          Text(
            '${reward.requiredPoints} points nécessaires',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          Text(
            'Conditions : ${reward.usageConditions}',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            'Valable jusqu’au ${formatDateFr(reward.endDate)}',
            style: GoogleFonts.poppins(fontSize: 11),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: status == LoyaltyRewardStatus.disponible && canAfford
                  ? onRedeem
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.divider,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                !canAfford
                    ? 'Points insuffisants'
                    : status == LoyaltyRewardStatus.disponible
                        ? 'Échanger mes points'
                        : status.labelFr,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LoyaltyTransactionTile extends StatelessWidget {
  const LoyaltyTransactionTile({super.key, required this.transaction});

  final LoyaltyTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final credit = transaction.transactionType.isCredit &&
        transaction.transactionType != LoyaltyTransactionType.reverse;
    final pending =
        transaction.status == LoyaltyTransactionStatus.enAttente;
    final color = credit ? AppColors.primary : AppColors.alert;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              credit ? Icons.add_rounded : Icons.remove_rounded,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Text(
                  formatDateTimeFr(transaction.createdAt),
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (transaction.reference != null)
                  Text(
                    'Référence : ${transaction.reference}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                Text(
                  '${transaction.transactionType.labelFr} · ${transaction.status.labelFr}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: pending ? const Color(0xFFE8A317) : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${credit ? '+' : '-'}${transaction.points}',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

String _formatPoints(int points) {
  final digits = points.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final reverseIndex = digits.length - i;
    buffer.write(digits[i]);
    if (reverseIndex > 1 && reverseIndex % 3 == 1) {
      buffer.write('\u00A0');
    }
  }
  return buffer.toString();
}
