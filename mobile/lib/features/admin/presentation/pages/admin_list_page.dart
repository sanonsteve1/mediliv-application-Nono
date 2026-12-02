import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/network/media_url.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/core/network/user_facing_message.dart';
import 'package:mediliv/core/widgets/app_search_bar.dart';
import 'package:mediliv/features/admin/data/admin_schema.dart';
import 'package:mediliv/features/admin/presentation/pages/admin_form_page.dart';
import 'package:mediliv/features/admin/presentation/providers/admin_providers.dart';
import 'package:mediliv/features/admin/presentation/widgets/admin_user_roles_sheet.dart';
import 'package:mediliv/features/admin/presentation/widgets/admin_widgets.dart';

enum _RowAction { edit, status, roles, delete }

/// Liste d'une ressource avec recherche, filtre par statut et actions CRUD.
class AdminListPage extends ConsumerStatefulWidget {
  const AdminListPage({
    super.key,
    required this.resource,
    this.embedded = false,
  });

  final AdminResource resource;

  /// Affichée dans un onglet du shell : pas de barre de retour.
  final bool embedded;

  @override
  ConsumerState<AdminListPage> createState() => _AdminListPageState();
}

class _AdminListPageState extends ConsumerState<AdminListPage> {
  final _search = TextEditingController();
  String _query = '';
  String? _statusFilter;
  bool _busy = false;

  AdminSpec get _spec => adminSpecs[widget.resource]!;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _refresh() async {
    ref.invalidate(adminFetchProvider(_spec.listPath));
    for (final lookup in _spec.lookups) {
      ref.invalidate(adminFetchProvider(lookup.path));
    }
    try {
      await ref.read(adminDatasetProvider(widget.resource).future);
    } catch (_) {
      // L'état d'erreur est affiché par la liste.
    }
  }

  Future<void> _openForm([AdminJson? original]) async {
    final message = await Navigator.of(context, rootNavigator: true).push<String>(
      MaterialPageRoute(
        builder: (_) => AdminFormPage(
          resource: widget.resource,
          original: original,
        ),
      ),
    );
    if (message != null) _snack(message);
  }

  /// Exécute une écriture, recharge la liste et annonce le résultat.
  Future<void> _run(
    Future<void> Function() action, {
    required String success,
    required String refused,
  }) async {
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(adminFetchProvider(_spec.listPath));
      _snack(success);
    } catch (error) {
      _snack(adminWriteError(error, refused: refused));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changeStatus(AdminJson row, String value) {
    final status = _spec.status!;
    return _run(
      () => ref.read(adminRepositoryProvider).update(_spec, {
        _spec.idField: row[_spec.idField],
        ...status.patch(value, row),
      }),
      success: 'Statut mis à jour.',
      refused: 'Changement de statut refusé par le serveur.',
    );
  }

  Future<void> _delete(AdminJson row, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.white,
        title: Text(
          'Supprimer cette fiche ?',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        content: Text(
          '« $title » sera supprimé définitivement.',
          style: GoogleFonts.poppins(
            fontSize: 14,
            height: 1.45,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.alert),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _run(
      () => ref.read(adminRepositoryProvider).delete(_spec, _spec.idOf(row)),
      success: 'Fiche supprimée.',
      refused: 'Suppression refusée par le serveur. Cet élément est sans '
          'doute encore lié à d’autres données.',
    );
  }

  Future<void> _openDetails(AdminJson row, AdminLookups lookups) async {
    final spec = _spec;
    final ownId = ref.read(sessionProvider).valueOrNull?.userId;
    // On ne se désactive pas et on ne se supprime pas soi-même.
    final isSelf = widget.resource == AdminResource.utilisateurs &&
        spec.idOf(row) == ownId;
    final title = spec.titleOf(row, lookups);

    final result = await showModalBottomSheet<(_RowAction, String?)>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _DetailSheet(
        spec: spec,
        row: row,
        lookups: lookups,
        isSelf: isSelf,
      ),
    );
    if (result == null || !mounted) return;

    switch (result.$1) {
      case _RowAction.edit:
        await _openForm(row);
      case _RowAction.status:
        await _changeStatus(row, result.$2!);
      case _RowAction.delete:
        await _delete(row, title);
      case _RowAction.roles:
        await showAdminUserRolesSheet(
          context,
          userId: spec.idOf(row),
          userName: title,
          isSelf: isSelf,
        );
    }
  }

  List<AdminJson> _visible(AdminDataset data) {
    final spec = _spec;
    final needle = _query.toLowerCase();
    return data.rows.where((row) {
      if (_statusFilter != null &&
          spec.status?.valueOf(row) != _statusFilter) {
        return false;
      }
      if (needle.isEmpty) return true;
      final haystack = [
        spec.titleOf(row, data.lookups),
        spec.subtitleOf(row, data.lookups),
        spec.status?.optionOf(row).label ?? '',
      ].join(' ').toLowerCase();
      return haystack.contains(needle);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final spec = _spec;
    final dataset = ref.watch(adminDatasetProvider(widget.resource));
    final data = dataset.valueOrNull;
    final total = data?.rows.length ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.embedded
          ? null
          : AppBar(
              leading: IconButton(
                tooltip: 'Retour',
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              title: Text(spec.title),
            ),
      floatingActionButton: spec.canCreate
          ? FloatingActionButton.extended(
              onPressed: _openForm,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              elevation: 2,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                'Ajouter',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            )
          : null,
      body: SafeArea(
        top: widget.embedded,
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.embedded)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Text(
                  spec.title,
                  style: GoogleFonts.poppins(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 12),
              child: Text(
                data == null
                    ? 'Chargement…'
                    : '$total ${total > 1 ? spec.title.toLowerCase() : spec.singular}',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AppSearchBar(
                controller: _search,
                hintText: spec.searchHint,
                onChanged: (value) => setState(() => _query = value.trim()),
              ),
            ),
            if (spec.status != null && data != null && data.rows.isNotEmpty)
              _StatusFilters(
                status: spec.status!,
                rows: data.rows,
                selected: _statusFilter,
                onSelected: (value) => setState(() => _statusFilter = value),
              )
            else
              const SizedBox(height: 12),
            SizedBox(
              height: 2,
              child: _busy || (dataset.isLoading && data != null)
                  ? const LinearProgressIndicator(
                      minHeight: 2,
                      color: AppColors.primary,
                      backgroundColor: AppColors.primaryLight,
                    )
                  : null,
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _refresh,
                child: dataset.when(
                  skipLoadingOnReload: true,
                  skipLoadingOnRefresh: true,
                  loading: () => const _SkeletonList(),
                  error: (error, _) => AdminMessage(
                    icon: Icons.cloud_off_outlined,
                    title: 'Chargement impossible',
                    detail: userFacingMessage(error),
                    actionLabel: 'Réessayer',
                    onAction: _refresh,
                  ),
                  data: (data) {
                    if (data.rows.isEmpty) {
                      return AdminMessage(
                        icon: spec.icon,
                        title: spec.emptyHint,
                        detail: spec.canCreate
                            ? 'Ajoutez la première fiche pour commencer.'
                            : null,
                        actionLabel: spec.canCreate ? 'Ajouter' : null,
                        onAction: spec.canCreate ? _openForm : null,
                      );
                    }
                    final visible = _visible(data);
                    if (visible.isEmpty) {
                      return const AdminMessage(
                        icon: Icons.search_off_rounded,
                        title: 'Aucun résultat',
                        detail: 'Modifiez la recherche ou le filtre.',
                      );
                    }
                    return ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        20,
                        10,
                        20,
                        spec.canCreate ? 96 : 24,
                      ),
                      itemCount: visible.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final row = visible[index];
                        return _RecordCard(
                          spec: spec,
                          row: row,
                          lookups: data.lookups,
                          onTap: () => _openDetails(row, data.lookups),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusFilters extends StatelessWidget {
  const _StatusFilters({
    required this.status,
    required this.rows,
    required this.selected,
    required this.onSelected,
  });

  final AdminStatus status;
  final List<AdminJson> rows;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{};
    for (final row in rows) {
      counts.update(status.valueOf(row), (count) => count + 1, ifAbsent: () => 1);
    }
    final options = status.options
        .where((option) => (counts[option.value] ?? 0) > 0)
        .toList();

    return SizedBox(
      height: 60,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        children: [
          _FilterChip(
            label: 'Tous',
            count: rows.length,
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final option in options)
            _FilterChip(
              label: option.label,
              count: counts[option.value] ?? 0,
              selected: selected == option.value,
              onTap: () => onSelected(option.value),
            ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppColors.white : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: selected ? AppColors.primary : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: adminNumberStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? AppColors.white.withValues(alpha: 0.8)
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Leading extends StatelessWidget {
  const _Leading({
    required this.spec,
    required this.row,
    required this.title,
    this.size = 44,
  });

  final AdminSpec spec;
  final AdminJson row;
  final String title;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (spec.resource != AdminResource.utilisateurs) {
      final badge = AdminIconBadge(
        icon: spec.icon,
        color: spec.accent,
        size: size,
      );
      final url = mediaUrl(spec.imageOf?.call(row));
      if (url == null) return badge;
      return Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0x1425332D)),
        ),
        child: Image.network(
          url,
          fit: BoxFit.cover,
          cacheWidth: (size * 3).round(),
          errorBuilder: (_, __, ___) => badge,
        ),
      );
    }
    final initials = title
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word[0].toUpperCase())
        .join();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: spec.accent.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Text(
        initials.isEmpty ? '?' : initials,
        style: GoogleFonts.poppins(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w700,
          color: spec.accent,
        ),
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.spec,
    required this.row,
    required this.lookups,
    required this.onTap,
  });

  final AdminSpec spec;
  final AdminJson row;
  final AdminLookups lookups;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = spec.titleOf(row, lookups);
    final subtitle = spec.subtitleOf(row, lookups);
    final amount = spec.amountOf?.call(row) ?? '';
    final status = spec.status;

    return AdminSurface(
      onTap: onTap,
      child: Row(
        children: [
          _Leading(spec: spec, row: row, title: title),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                if (status != null || amount.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (status != null)
                        AdminStatusPill(option: status.optionOf(row)),
                      const Spacer(),
                      if (amount.isNotEmpty)
                        Text(amount, style: adminNumberStyle(fontSize: 13.5)),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.border,
            size: 22,
          ),
        ],
      ),
    );
  }
}

class _DetailSheet extends StatelessWidget {
  const _DetailSheet({
    required this.spec,
    required this.row,
    required this.lookups,
    required this.isSelf,
  });

  final AdminSpec spec;
  final AdminJson row;
  final AdminLookups lookups;
  final bool isSelf;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final title = spec.titleOf(row, lookups);
    final subtitle = spec.subtitleOf(row, lookups);
    final status = spec.status;
    final details = spec
        .detailsOf(row, lookups)
        .where((line) => line.$2.isNotEmpty)
        .toList();
    final next = isSelf || status == null
        ? const <AdminOption>[]
        : status.nextOptions(row);
    final isUser = spec.resource == AdminResource.utilisateurs;

    void close(_RowAction action, [String? value]) =>
        Navigator.of(context).pop((action, value));

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.86),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + media.padding.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AdminSheetHandle(),
            Row(
              children: [
                _Leading(spec: spec, row: row, title: title, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.25,
                        ),
                      ),
                      if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (status != null) ...[
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: AdminStatusPill(option: status.optionOf(row)),
              ),
            ],
            if (details.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    for (final line in details)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 112,
                              child: Text(
                                line.$1,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                line.$2,
                                style: adminNumberStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (next.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                'Changer le statut',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in next)
                    OutlinedButton(
                      onPressed: () => close(_RowAction.status, option.value),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: option.tone.color,
                        minimumSize: const Size(0, 44),
                        side: BorderSide(
                          color: option.tone.color.withValues(alpha: 0.4),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(option.label),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            if (spec.canEdit)
              FilledButton(
                onPressed: () => close(_RowAction.edit),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Modifier'),
              ),
            if (isUser) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => close(_RowAction.roles),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(50),
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Gérer les rôles'),
              ),
            ],
            const SizedBox(height: 4),
            if (isSelf)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'C’est votre compte : il ne peut être ni désactivé ni '
                  'supprimé d’ici.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else
              TextButton.icon(
                onPressed: () => close(_RowAction.delete),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.alert,
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                label: const Text('Supprimer'),
              ),
          ],
        ),
      ),
    );
  }
}

/// Fantômes de cartes pendant le premier chargement.
class _SkeletonList extends StatelessWidget {
  const _SkeletonList();

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: AppColors.divider,
            borderRadius: BorderRadius.circular(6),
          ),
        );

    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) => AdminSurface(
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bar(150, 12),
                const SizedBox(height: 8),
                bar(100, 10),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
