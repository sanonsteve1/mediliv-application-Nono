import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mediliv/core/network/api_exception.dart';
import 'package:mediliv/core/network/media_url.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/core/network/user_facing_message.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/admin/data/admin_schema.dart';
import 'package:mediliv/features/admin/presentation/providers/admin_providers.dart';
import 'package:mediliv/features/admin/presentation/widgets/admin_option_sheet.dart';
import 'package:mediliv/features/admin/presentation/widgets/admin_widgets.dart';

/// Le serveur répond 500 sur une contrainte (doublon, lien existant) : on
/// l'explique au lieu d'annoncer une panne.
String adminWriteError(Object error, {required String refused}) {
  if (error is ApiException && error.statusCode == 500) return refused;
  return userFacingMessage(error);
}

/// Création ou modification d'une fiche. Se ferme en renvoyant le message
/// de confirmation à afficher.
class AdminFormPage extends ConsumerStatefulWidget {
  const AdminFormPage({super.key, required this.resource, this.original});

  final AdminResource resource;
  final AdminJson? original;

  @override
  ConsumerState<AdminFormPage> createState() => _AdminFormPageState();
}

class _AdminFormPageState extends ConsumerState<AdminFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _controllers = <String, TextEditingController>{};
  final _values = <String, Object?>{};
  late final AdminJson _defaults;
  bool _saving = false;
  bool _passwordVisible = false;

  AdminSpec get _spec => adminSpecs[widget.resource]!;
  bool get _creating => widget.original == null;

  late final List<AdminField> _fields;

  /// Photos choisies, pas encore envoyées.
  final _picked = <String, _PickedImage>{};

  static bool _isTyped(AdminFieldType type) =>
      type != AdminFieldType.toggle &&
      type != AdminFieldType.choice &&
      type != AdminFieldType.lookup &&
      type != AdminFieldType.image;

  @override
  void initState() {
    super.initState();
    // Un administrateur ne désactive pas son propre compte.
    final ownId = ref.read(sessionProvider).valueOrNull?.userId;
    final isSelf = widget.resource == AdminResource.utilisateurs &&
        !_creating &&
        _spec.idOf(widget.original!) == ownId;
    _fields = _spec.fields.where((field) {
      if (field.createOnly && !_creating) return false;
      return !(isSelf && field.key == 'statut');
    }).toList();
    _defaults = _creating
        ? (_spec.createDefaults?.call() ?? <String, dynamic>{})
        : <String, dynamic>{};
    for (final field in _fields) {
      if (_isTyped(field.type)) {
        _controllers[field.key] = TextEditingController(
          text: _initialText(field),
        );
      } else {
        _values[field.key] = _initialValue(field);
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _initialText(AdminField field) {
    final original = widget.original;
    if (original == null) {
      return (_defaults[field.key] ?? field.initial ?? '').toString();
    }
    final raw = adminText(original, field.key);
    switch (field.type) {
      case AdminFieldType.password:
        return '';
      case AdminFieldType.money:
        final value = original[field.key];
        return value is num ? value.round().toString() : '';
      case AdminFieldType.date:
        return raw.isEmpty ? '' : adminDate(raw);
      case AdminFieldType.time:
        return adminTime(raw);
      default:
        return raw;
    }
  }

  Object? _initialValue(AdminField field) {
    final original = widget.original;
    if (field.type == AdminFieldType.toggle) {
      final value = original?[field.key];
      return value is bool ? value : (field.initial as bool? ?? false);
    }
    if (field.type == AdminFieldType.image) {
      // Chemin enregistré, chaîne vide s'il n'y a pas de photo.
      return original == null ? '' : adminText(original, field.key);
    }
    if (original == null) return field.initial as String?;
    final raw = adminText(original, field.key);
    if (raw.isEmpty) return null;
    return field.type == AdminFieldType.choice ? raw.toUpperCase() : raw;
  }

  // -------------------------------------------------------------------------
  // Conversion des valeurs
  // -------------------------------------------------------------------------

  static final _datePattern = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$');
  static final _timePattern = RegExp(r'^(\d{2}):(\d{2})$');

  static String? _isoDate(String text) {
    final match = _datePattern.firstMatch(text);
    if (match == null) return null;
    final day = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final year = int.parse(match.group(3)!);
    final date = DateTime(year, month, day);
    if (date.day != day || date.month != month || year < 2000) return null;
    return '${match.group(3)}-${match.group(2)}-${match.group(1)}';
  }

  static String? _isoTime(String text) {
    final match = _timePattern.firstMatch(text);
    if (match == null) return null;
    if (int.parse(match.group(1)!) > 23 || int.parse(match.group(2)!) > 59) {
      return null;
    }
    return '$text:00';
  }

  /// Valeur telle qu'attendue par l'API. `null` : rien à envoyer.
  Object? _bodyValue(AdminField field) {
    if (!_isTyped(field.type)) return _values[field.key];
    final text = _controllers[field.key]!.text.trim();
    switch (field.type) {
      case AdminFieldType.money:
        return int.tryParse(text);
      case AdminFieldType.date:
        return _isoDate(text);
      case AdminFieldType.time:
        return _isoTime(text);
      case AdminFieldType.password:
        return text.isEmpty ? null : text;
      default:
        return text;
    }
  }

  /// Valeur d'origine, dans le même format que [_bodyValue].
  Object? _originalValue(AdminField field) {
    final original = widget.original!;
    final raw = adminText(original, field.key);
    switch (field.type) {
      case AdminFieldType.toggle:
        final value = original[field.key];
        return value is bool ? value : null;
      case AdminFieldType.money:
        final value = original[field.key];
        return value is num ? value.round() : null;
      case AdminFieldType.date:
        return raw.isEmpty ? null : raw.split('T').first;
      case AdminFieldType.time:
        return raw.isEmpty ? null : '${adminTime(raw)}:00';
      case AdminFieldType.choice:
        return raw.isEmpty ? null : raw.toUpperCase();
      case AdminFieldType.password:
        return null;
      case AdminFieldType.lookup:
        return raw.isEmpty ? null : raw;
      default:
        return raw;
    }
  }

  String? _validate(AdminField field, String? input) {
    final text = (input ?? '').trim();
    final required = field.required || (field.requiredOnCreate && _creating);
    if (text.isEmpty) return required ? 'Champ obligatoire' : null;
    switch (field.type) {
      case AdminFieldType.money:
        final amount = int.tryParse(text);
        return amount == null || amount < 0 ? 'Montant invalide' : null;
      case AdminFieldType.phone:
        final digits = text.replaceAll(RegExp(r'\D'), '');
        return digits.length < 8 ? 'Numéro trop court' : null;
      case AdminFieldType.email:
        return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)
            ? null
            : 'Adresse invalide';
      case AdminFieldType.password:
        return text.length < 6 ? '6 caractères minimum' : null;
      case AdminFieldType.date:
        return _isoDate(text) == null ? 'Date invalide (JJ/MM/AAAA)' : null;
      case AdminFieldType.time:
        return _isoTime(text) == null ? 'Heure invalide (HH:MM)' : null;
      default:
        return null;
    }
  }

  // -------------------------------------------------------------------------
  // Enregistrement
  // -------------------------------------------------------------------------

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      _snack('Corrigez les champs signalés en rouge.');
      return;
    }

    final sent = _fields.where((field) => !field.virtual).toList();
    final values = <String, dynamic>{
      for (final field in sent) field.key: _bodyValue(field),
    };
    final problem = _spec.validate?.call(values);
    if (problem != null) {
      _snack(problem);
      return;
    }

    final repository = ref.read(adminRepositoryProvider);

    // Les photos partent d'abord : la fiche enregistre ensuite leur chemin.
    final photos = sent.where((field) => _picked.containsKey(field.key));
    if (photos.isNotEmpty) {
      setState(() => _saving = true);
      try {
        for (final field in photos.toList()) {
          final photo = _picked[field.key]!;
          final url = await repository.uploadImage(photo.bytes, photo.filename);
          // Mémorisé : un nouvel essai ne renvoie pas la photo.
          _values[field.key] = url;
          _picked.remove(field.key);
          values[field.key] = url;
        }
      } catch (error) {
        if (!mounted) return;
        setState(() => _saving = false);
        _snack('La photo n’a pas pu être envoyée. ${userFacingMessage(error)}');
        return;
      }
      if (!mounted) return;
    }

    var body = <String, dynamic>{};
    if (_creating) {
      body.addAll(_defaults);
      for (final field in sent) {
        final value = values[field.key];
        if (value == null || (value is String && value.isEmpty)) continue;
        body[field.key] = value;
      }
    } else {
      for (final field in sent) {
        final value = values[field.key];
        // Le serveur ignore les valeurs nulles : un champ vidé ne s'efface
        // que s'il est textuel (chaîne vide).
        if (value == null || value == _originalValue(field)) continue;
        body[field.key] = value;
      }
      if (body.isEmpty) {
        Navigator.of(context).pop();
        return;
      }
      body[_spec.idField] = widget.original![_spec.idField];
    }
    body = _spec.prepare?.call(body, widget.original) ?? body;

    setState(() => _saving = true);
    var message = _creating ? 'Fiche créée.' : 'Modifications enregistrées.';
    try {
      if (_creating) {
        final created = await repository.create(_spec, body);
        final role = _values['nomRole'];
        if (widget.resource == AdminResource.utilisateurs &&
            role is String &&
            role != 'CLIENT') {
          try {
            await repository.assignRole(_spec.idOf(created), role);
          } catch (_) {
            message = 'Compte créé en tant que client : le rôle n’a pas pu '
                'être attribué. Réessayez depuis « Gérer les rôles ».';
          }
        }
      } else {
        await repository.update(_spec, body);
      }
      ref.invalidate(adminFetchProvider(_spec.listPath));
      if (widget.resource == AdminResource.utilisateurs) {
        ref.invalidate(adminFetchProvider(adminUserRolesPath));
      }
      if (mounted) Navigator.of(context).pop(message);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack(
        adminWriteError(
          error,
          refused: 'Enregistrement refusé par le serveur. Vérifiez qu’une '
              'fiche identique (référence, téléphone…) n’existe pas déjà.',
        ),
      );
    }
  }

  // -------------------------------------------------------------------------
  // Interface
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final dataset = ref.watch(adminDatasetProvider(widget.resource));
    final AdminLookups lookups = dataset.valueOrNull?.lookups ?? const {};

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Retour',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(_creating ? _spec.newTitle : _spec.editTitle),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            for (final field in _fields) ...[
              _FieldLabel(
                label: field.label,
                required:
                    field.required || (field.requiredOnCreate && _creating),
              ),
              const SizedBox(height: 6),
              _buildField(field, lookups, dataset.isLoading),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            12 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: PrimaryButton(
            label: _creating ? 'Créer' : 'Enregistrer',
            isLoading: _saving,
            onPressed: _save,
          ),
        ),
      ),
    );
  }

  Widget _buildField(AdminField field, AdminLookups lookups, bool loading) {
    switch (field.type) {
      case AdminFieldType.toggle:
        final value = _values[field.key] == true;
        return AdminSurface(
          radius: 14,
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
          onTap: () => setState(() => _values[field.key] = !value),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value ? 'Oui' : 'Non',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Switch(
                value: value,
                activeTrackColor: AppColors.primary,
                onChanged: (next) => setState(() => _values[field.key] = next),
              ),
            ],
          ),
        );
      case AdminFieldType.choice:
        return _picker(field, field.options);
      case AdminFieldType.lookup:
        final labels = lookups[field.lookup] ?? const <String, String>{};
        final options = [
          for (final entry in labels.entries)
            AdminOption(entry.key, entry.value),
        ]..sort(
            (a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()),
          );
        return _picker(field, options, loading: loading && options.isEmpty);
      case AdminFieldType.image:
        return _imageField(field);
      default:
        return _textField(field);
    }
  }

  static const _imageExtensions = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'};

  /// Le serveur valide le format d'après l'extension du nom de fichier.
  static String _imageFilename(XFile file) {
    final dot = file.name.lastIndexOf('.');
    var extension = dot < 0 ? '' : file.name.substring(dot + 1).toLowerCase();
    if (!_imageExtensions.contains(extension)) {
      final mime = (file.mimeType ?? '').toLowerCase();
      final subtype = mime.startsWith('image/') ? mime.substring(6) : '';
      extension = _imageExtensions.contains(subtype) ? subtype : 'jpg';
    }
    return 'photo.$extension';
  }

  Future<void> _pickImage(AdminField field) async {
    try {
      // Redimensionnée avant envoi : inutile de stocker 12 mégapixels.
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 82,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 8 * 1024 * 1024) {
        _snack('Photo trop lourde (8 Mo maximum).');
        return;
      }
      setState(() {
        _picked[field.key] = _PickedImage(bytes, _imageFilename(file));
      });
    } catch (_) {
      if (mounted) _snack('Impossible d’ouvrir la galerie de photos.');
    }
  }

  Widget _imageField(AdminField field) {
    final picked = _picked[field.key];
    final url = mediaUrl(_values[field.key] as String?);
    final hasImage = picked != null || url != null;
    const placeholder = Icon(
      Icons.camera_alt_outlined,
      color: AppColors.primary,
      size: 30,
    );

    final Widget preview;
    if (picked != null) {
      preview = Image.memory(picked.bytes, fit: BoxFit.cover);
    } else if (url != null) {
      preview = Image.network(
        url,
        fit: BoxFit.cover,
        cacheWidth: 288,
        errorBuilder: (_, __, ___) => placeholder,
      );
    } else {
      preview = placeholder;
    }

    return AdminSurface(
      radius: 20,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: hasImage ? 'Changer la photo' : 'Choisir une photo',
            child: InkWell(
              onTap: _saving ? null : () => _pickImage(field),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 96,
                height: 96,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0x1425332D)),
                ),
                child: preview,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  picked != null
                      ? 'Nouvelle photo, envoyée à l’enregistrement.'
                      : hasImage
                          ? 'Photo affichée dans la boutique.'
                          : 'Aucune photo. Les clients voient une icône.',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 4,
                  children: [
                    TextButton(
                      onPressed: _saving ? null : () => _pickImage(field),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: Text(hasImage ? 'Changer' : 'Choisir une photo'),
                    ),
                    if (hasImage)
                      TextButton(
                        onPressed: _saving
                            ? null
                            : () => setState(() {
                                  _picked.remove(field.key);
                                  _values[field.key] = '';
                                }),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.alert,
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        child: const Text('Retirer'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _textField(AdminField field) {
    final password = field.type == AdminFieldType.password;
    return TextFormField(
      controller: _controllers[field.key],
      validator: (value) => _validate(field, value),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      obscureText: password && !_passwordVisible,
      maxLines: field.type == AdminFieldType.multiline ? 3 : 1,
      textCapitalization: field.type == AdminFieldType.text ||
              field.type == AdminFieldType.multiline
          ? TextCapitalization.sentences
          : TextCapitalization.none,
      keyboardType: switch (field.type) {
        AdminFieldType.money ||
        AdminFieldType.date ||
        AdminFieldType.time =>
          TextInputType.number,
        AdminFieldType.phone => TextInputType.phone,
        AdminFieldType.email => TextInputType.emailAddress,
        AdminFieldType.multiline => TextInputType.multiline,
        _ => TextInputType.text,
      },
      inputFormatters: switch (field.type) {
        AdminFieldType.money => [FilteringTextInputFormatter.digitsOnly],
        AdminFieldType.date => [const _MaskFormatter('##/##/####')],
        AdminFieldType.time => [const _MaskFormatter('##:##')],
        AdminFieldType.phone => [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
          ],
        _ => null,
      },
      style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: switch (field.type) {
          AdminFieldType.date => 'JJ/MM/AAAA',
          AdminFieldType.time => 'HH:MM',
          AdminFieldType.password when !_creating =>
            'Laisser vide pour le conserver',
          _ => field.hint,
        },
        suffixIcon: password
            ? TextButton(
                onPressed: () =>
                    setState(() => _passwordVisible = !_passwordVisible),
                child: Text(_passwordVisible ? 'Masquer' : 'Afficher'),
              )
            : null,
      ),
    );
  }

  Widget _picker(
    AdminField field,
    List<AdminOption> options, {
    bool loading = false,
  }) {
    final selected = _values[field.key] as String?;
    String? label;
    for (final option in options) {
      if (option.value == selected) label = option.label;
    }
    final empty = options.isEmpty && !loading;

    return FormField<String>(
      key: ValueKey('${field.key}-$selected'),
      initialValue: selected,
      validator: (value) =>
          field.required && (value == null || value.isEmpty)
              ? 'Champ obligatoire'
              : null,
      builder: (state) {
        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: options.isEmpty
              ? null
              : () async {
                  FocusScope.of(context).unfocus();
                  final picked = await showAdminOptionSheet(
                    context,
                    title: field.label,
                    options: options,
                    selected: selected,
                  );
                  if (picked == null || !mounted) return;
                  setState(() => _values[field.key] = picked);
                },
          child: InputDecorator(
            isEmpty: label == null,
            decoration: InputDecoration(
              hintText: loading
                  ? 'Chargement…'
                  : empty
                      ? 'Aucun choix disponible'
                      : 'Choisir',
              errorText: state.errorText,
              suffixIcon: const Icon(
                Icons.arrow_drop_down,
                color: AppColors.textSecondary,
              ),
            ),
            child: label == null
                ? null
                : Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _PickedImage {
  const _PickedImage(this.bytes, this.filename);

  final Uint8List bytes;
  final String filename;
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, required this.required});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: label,
        children: [
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: AppColors.alert),
            ),
        ],
      ),
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }
}

/// Saisie guidée : `##/##/####` insère les séparateurs au fil des chiffres.
class _MaskFormatter extends TextInputFormatter {
  const _MaskFormatter(this.mask);

  final String mask;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    var used = 0;
    for (var i = 0; i < mask.length && used < digits.length; i++) {
      buffer.write(mask[i] == '#' ? digits[used++] : mask[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
