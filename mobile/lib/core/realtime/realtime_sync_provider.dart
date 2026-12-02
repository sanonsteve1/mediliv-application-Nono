import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/core/realtime/realtime_sync_service.dart';

final realtimeSyncProvider = Provider<void>((ref) {
  final service = RealtimeSyncService(ref);
  ref.onDispose(() => service.dispose());
  ref.listen<AsyncValue<AuthSession?>>(sessionProvider, (previous, next) {
    next.whenData(service.onSession);
  });
  final current = ref.read(sessionProvider).valueOrNull;
  if (current != null) {
    service.onSession(current);
  }
});