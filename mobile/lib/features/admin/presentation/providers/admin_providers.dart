import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/features/admin/data/admin_repository.dart';
import 'package:mediliv/features/admin/data/admin_schema.dart';

const adminRolesPath = '/role/lister';
const adminUserRolesPath = '/utilisateur-role/lister';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(ref.watch(apiClientProvider));
});

/// Une liste brute par chemin : partagée entre les écrans et les références.
final adminFetchProvider =
    FutureProvider.autoDispose.family<List<AdminJson>, String>((ref, path) {
  return ref.watch(adminRepositoryProvider).list(path);
});

class AdminDataset {
  const AdminDataset({required this.rows, required this.lookups});

  final List<AdminJson> rows;
  final AdminLookups lookups;
}

final adminDatasetProvider = FutureProvider.autoDispose
    .family<AdminDataset, AdminResource>((ref, resource) async {
  final spec = adminSpecs[resource]!;
  final rows = [...await ref.watch(adminFetchProvider(spec.listPath).future)];

  final sortKey = spec.sortKey;
  if (sortKey != null) {
    rows.sort((a, b) {
      final order = sortKey(a).compareTo(sortKey(b));
      return spec.descending ? -order : order;
    });
  }

  // Une référence indisponible ne doit pas empêcher d'afficher la liste.
  Future<List<AdminJson>> optional(String path) async {
    try {
      return await ref.watch(adminFetchProvider(path).future);
    } catch (_) {
      return const [];
    }
  }

  final lookups = <String, Map<String, String>>{};
  for (final lookup in spec.lookups) {
    final labels = <String, String>{};
    for (final row in await optional(lookup.path)) {
      final id = adminText(row, lookup.idField);
      if (id.isEmpty) continue;
      final label = lookup.labelFields
          .map((field) => adminText(row, field))
          .where((part) => part.isNotEmpty)
          .join(' ');
      labels[id] = label.isEmpty ? adminText(row, 'telephone') : label;
    }
    lookups[lookup.key] = labels;
  }

  if (resource == AdminResource.utilisateurs) {
    final roleNames = {
      for (final role in await optional(adminRolesPath))
        adminText(role, 'idRole'): adminText(role, 'nomRole'),
    };
    final byUser = <String, List<String>>{};
    for (final link in await optional(adminUserRolesPath)) {
      final name = roleNames[adminText(link, 'idRole')];
      if (name == null || name.isEmpty) continue;
      byUser
          .putIfAbsent(adminText(link, 'idUtilisateur'), () => [])
          .add(adminRoleLabels[name] ?? name);
    }
    lookups['roles'] = {
      for (final entry in byUser.entries)
        entry.key: (entry.value..sort()).join(', '),
    };
  }

  return AdminDataset(rows: rows, lookups: lookups);
});
