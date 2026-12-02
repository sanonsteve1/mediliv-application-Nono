import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/network/user_facing_message.dart';
import 'package:mediliv/features/admin/data/admin_schema.dart';
import 'package:mediliv/features/admin/presentation/providers/admin_providers.dart';
import 'package:mediliv/features/admin/presentation/widgets/admin_widgets.dart';

const _roleHints = {
  'CLIENT': 'Commande et prend rendez-vous dans l’application.',
  'EMPLOYE': 'Prépare les commandes et assure les livraisons.',
  'ADMIN': 'Accède à l’espace de pilotage et gère les données.',
  'SPECIALISTE': 'Reçoit les patients en consultation.',
};

/// Attribution et retrait des rôles d'un compte.
Future<void> showAdminUserRolesSheet(
  BuildContext context, {
  required String userId,
  required String userName,
  required bool isSelf,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => _RolesSheet(
      userId: userId,
      userName: userName,
      isSelf: isSelf,
    ),
  );
}

class _RolesSheet extends ConsumerStatefulWidget {
  const _RolesSheet({
    required this.userId,
    required this.userName,
    required this.isSelf,
  });

  final String userId;
  final String userName;
  final bool isSelf;

  @override
  ConsumerState<_RolesSheet> createState() => _RolesSheetState();
}

class _RolesSheetState extends ConsumerState<_RolesSheet> {
  /// Rôle en cours d'écriture.
  String? _pending;
  String? _error;

  Future<void> _toggle(AdminJson role, bool grant) async {
    final roleId = adminText(role, 'idRole');
    final repository = ref.read(adminRepositoryProvider);
    setState(() {
      _pending = roleId;
      _error = null;
    });
    try {
      if (grant) {
        await repository.assignRole(widget.userId, adminText(role, 'nomRole'));
      } else {
        await repository.removeRole(widget.userId, roleId);
      }
      ref.invalidate(adminFetchProvider(adminUserRolesPath));
      await ref.read(adminFetchProvider(adminUserRolesPath).future);
    } catch (error) {
      if (mounted) setState(() => _error = userFacingMessage(error));
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final roles = ref.watch(adminFetchProvider(adminRolesPath));
    final links = ref.watch(adminFetchProvider(adminUserRolesPath));

    final allRoles = roles.valueOrNull ?? const <AdminJson>[];
    final granted = {
      for (final link in links.valueOrNull ?? const <AdminJson>[])
        if (adminText(link, 'idUtilisateur') == widget.userId)
          adminText(link, 'idRole'),
    };
    final loading = (roles.isLoading && !roles.hasValue) ||
        (links.isLoading && !links.hasValue);
    final failure = roles.hasError && !roles.hasValue
        ? roles.error
        : links.hasError && !links.hasValue
            ? links.error
            : null;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.8),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + media.padding.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AdminSheetHandle(),
            Text(
              'Rôles',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              widget.userName,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            if (loading)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else if (failure != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  userFacingMessage(failure),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else
              for (final role in allRoles)
                _roleRow(role, granted),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: AppColors.alert,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                minimumSize: const Size.fromHeight(48),
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Fermer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roleRow(AdminJson role, Set<String> granted) {
    final roleId = adminText(role, 'idRole');
    final name = adminText(role, 'nomRole').toUpperCase();
    final active = granted.contains(roleId);

    // Garde-fous : on ne retire pas son propre accès admin, et un compte
    // garde toujours au moins un rôle.
    String? lock;
    if (active && widget.isSelf && name == 'ADMIN') {
      lock = 'Vous ne pouvez pas retirer votre propre accès.';
    } else if (active && granted.length == 1) {
      lock = 'Un compte doit garder au moins un rôle.';
    }
    final enabled = _pending == null && lock == null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  adminRoleLabels[name] ?? name,
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  lock ?? _roleHints[name] ?? '',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 60,
            height: 48,
            child: _pending == roleId
                ? const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppColors.primary,
                      ),
                    ),
                  )
                : Switch(
                    value: active,
                    activeTrackColor: AppColors.primary,
                    onChanged:
                        enabled ? (next) => _toggle(role, next) : null,
                  ),
          ),
        ],
      ),
    );
  }
}
