import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/core/network/token_storage.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(tokenStorage: ref.watch(tokenStorageProvider));
});
