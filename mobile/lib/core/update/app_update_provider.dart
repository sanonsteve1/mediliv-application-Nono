import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/router/root_navigator_key.dart';
import 'package:mediliv/core/update/app_update_service.dart';
import 'package:mediliv/core/update/web_reload_stub.dart'
    if (dart.library.html) 'package:mediliv/core/update/web_reload_web.dart';

final appUpdateServiceProvider = Provider<AppUpdateService>((ref) {
  return AppUpdateService();
});

/// Démarre la recherche de mise à jour dès que le shell est monté.
final appUpdateProvider = Provider<void>((ref) {
  final service = ref.watch(appUpdateServiceProvider);
  Future.microtask(() async {
    final result = await service.checkAndApply();
    await _handleResult(service, result);
  });
});

Future<void> _handleResult(
  AppUpdateService service,
  AppUpdateResult result,
) async {
  switch (result.outcome) {
    case AppUpdateOutcome.none:
      return;
    case AppUpdateOutcome.webReloaded:
      reloadWebApp();
      return;
    case AppUpdateOutcome.patchReady:
      _snack(result.message ?? 'Mise à jour prête. Redémarrez Mediliv.');
      return;
    case AppUpdateOutcome.storeRecommended:
      _snack(
        result.message ?? 'Nouvelle version disponible.',
        actionLabel: result.storeUrl == null ? null : 'Mettre à jour',
        onAction: result.storeUrl == null
            ? null
            : () => service.openStore(result.storeUrl),
      );
      return;
    case AppUpdateOutcome.storeRequired:
      final context = rootNavigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Mise à jour requise'),
          content: Text(
            result.message ??
                'Cette version de Mediliv doit être mise à jour.',
          ),
          actions: [
            if (result.storeUrl != null)
              TextButton(
                onPressed: () => service.openStore(result.storeUrl),
                child: const Text('Mettre à jour'),
              ),
          ],
        ),
      );
  }
}

void _snack(
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final context = rootNavigatorKey.currentContext;
  if (context == null || !context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textPrimary,
      action: actionLabel == null || onAction == null
          ? null
          : SnackBarAction(
              label: actionLabel,
              textColor: AppColors.secondary,
              onPressed: onAction,
            ),
    ),
  );
}
