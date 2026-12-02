import 'package:flutter/material.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/utils/currency_format.dart';

typedef AdminJson = Map<String, dynamic>;

/// Libellés résolus par clé de référence : `lookups['utilisateur'][id]`.
typedef AdminLookups = Map<String, Map<String, String>>;

enum AdminResource {
  commandes,
  paiements,
  livraisons,
  rendezVous,
  produits,
  pharmacies,
  utilisateurs,
}

enum AdminTone { success, warning, danger, info, neutral }

extension AdminToneColor on AdminTone {
  Color get color {
    switch (this) {
      case AdminTone.success:
        return AppColors.primary;
      case AdminTone.warning:
        return const Color(0xFFB66B10);
      case AdminTone.danger:
        return AppColors.alert;
      case AdminTone.info:
        return const Color(0xFF287BC1);
      case AdminTone.neutral:
        return AppColors.textSecondary;
    }
  }
}

class AdminOption {
  const AdminOption(this.value, this.label, [this.tone = AdminTone.neutral]);

  final String value;
  final String label;
  final AdminTone tone;
}

/// Liste de référence (catégories, clients, commandes…) chargée depuis l'API.
class AdminLookup {
  const AdminLookup({
    required this.key,
    required this.path,
    required this.idField,
    required this.labelFields,
  });

  final String key;
  final String path;
  final String idField;
  final List<String> labelFields;
}

enum AdminFieldType {
  text,
  multiline,
  phone,
  email,
  password,
  money,
  toggle,
  choice,
  lookup,
  date,
  time,

  /// Photo choisie dans la galerie, envoyée à l'enregistrement.
  image,
}

class AdminField {
  const AdminField({
    required this.key,
    required this.label,
    this.type = AdminFieldType.text,
    this.required = false,
    this.requiredOnCreate = false,
    this.options = const [],
    this.lookup,
    this.initial,
    this.hint,
    this.createOnly = false,
    this.virtual = false,
  });

  final String key;
  final String label;
  final AdminFieldType type;
  final bool required;
  final bool requiredOnCreate;
  final List<AdminOption> options;

  /// Clé d'un [AdminLookup] déclaré par la ressource.
  final String? lookup;
  final Object? initial;
  final String? hint;

  /// Affiché uniquement à la création.
  final bool createOnly;

  /// Jamais envoyé dans le corps : traité après l'enregistrement.
  final bool virtual;
}

class AdminStatus {
  const AdminStatus({
    required this.field,
    required this.options,
    this.transitions,
    this.boolean = false,
    this.aliases = const {},
    this.extra,
  });

  final String field;
  final List<AdminOption> options;

  /// Statuts atteignables depuis un statut. `null` : tous les autres.
  final Map<String, List<String>>? transitions;

  /// Le champ est un booléen (`true` = ACTIF).
  final bool boolean;
  final Map<String, String> aliases;

  /// Champs à écrire en même temps que le statut (dates de suivi…).
  final AdminJson Function(String value, AdminJson current)? extra;

  String valueOf(AdminJson json) {
    if (boolean) return json[field] == false ? 'INACTIF' : 'ACTIF';
    final raw = (json[field] ?? '').toString().trim().toUpperCase();
    return aliases[raw] ?? raw;
  }

  AdminOption optionOf(AdminJson json) {
    final value = valueOf(json);
    for (final option in options) {
      if (option.value == value) return option;
    }
    return AdminOption(value, value.isEmpty ? 'Non défini' : value);
  }

  List<AdminOption> nextOptions(AdminJson json) {
    final current = valueOf(json);
    final allowed = transitions;
    if (allowed == null) {
      return options.where((option) => option.value != current).toList();
    }
    final next = allowed[current] ?? const <String>[];
    return options.where((option) => next.contains(option.value)).toList();
  }

  AdminJson patch(String value, AdminJson current) {
    return {
      field: boolean ? value == 'ACTIF' : value,
      ...?extra?.call(value, current),
    };
  }
}

class AdminSpec {
  const AdminSpec({
    required this.resource,
    required this.title,
    required this.singular,
    required this.newTitle,
    required this.editTitle,
    required this.path,
    required this.idField,
    required this.icon,
    required this.accent,
    required this.titleOf,
    required this.subtitleOf,
    required this.detailsOf,
    this.amountOf,
    this.imageOf,
    this.status,
    this.fields = const [],
    this.lookups = const [],
    this.canCreate = true,
    this.createDefaults,
    this.prepare,
    this.validate,
    this.sortKey,
    this.descending = false,
    this.searchHint = 'Rechercher',
    this.emptyHint = 'Aucun élément pour le moment.',
  });

  final AdminResource resource;
  final String title;
  final String singular;
  final String newTitle;
  final String editTitle;

  /// Préfixe API, ex. `/produit`.
  final String path;
  final String idField;
  final IconData icon;
  final Color accent;
  final String Function(AdminJson json, AdminLookups lookups) titleOf;
  final String Function(AdminJson json, AdminLookups lookups) subtitleOf;
  final List<(String, String)> Function(AdminJson json, AdminLookups lookups)
      detailsOf;
  final String Function(AdminJson json)? amountOf;

  /// Chemin de la photo de la fiche (`/fichiers/...`), vide s'il n'y en a pas.
  final String Function(AdminJson json)? imageOf;
  final AdminStatus? status;
  final List<AdminField> fields;
  final List<AdminLookup> lookups;
  final bool canCreate;
  final AdminJson Function()? createDefaults;

  /// Dernier ajustement du corps avant envoi (`original` nul à la création).
  final AdminJson Function(AdminJson body, AdminJson? original)? prepare;

  /// Contrôle de cohérence entre champs. Retourne un message ou `null`.
  final String? Function(AdminJson values)? validate;
  final String Function(AdminJson json)? sortKey;
  final bool descending;
  final String searchHint;
  final String emptyHint;

  String get listPath => '$path/lister';

  String idOf(AdminJson json) => (json[idField] ?? '').toString();

  bool get canEdit => fields.any((field) => !field.createOnly);
}

// ---------------------------------------------------------------------------
// Mise en forme
// ---------------------------------------------------------------------------

String adminText(AdminJson json, String key) =>
    (json[key] ?? '').toString().trim();

String adminMoney(AdminJson json, String key) {
  final value = json[key];
  return value is num ? formatFcfa(value) : '';
}

String _two(int value) => value.toString().padLeft(2, '0');

/// `2026-11-27` → `27/11/2026`.
String adminDate(String raw) {
  final parts = raw.split('T').first.split('-');
  if (parts.length != 3) return raw;
  return '${parts[2]}/${parts[1]}/${parts[0]}';
}

/// `10:00:00` → `10:00`.
String adminTime(String raw) => raw.length >= 5 ? raw.substring(0, 5) : raw;

/// Horodatage ISO → `27/11/2026 à 12:01` (heure locale).
String adminDateTime(String raw) {
  final parsed = DateTime.tryParse(raw)?.toLocal();
  if (parsed == null) return raw;
  return '${_two(parsed.day)}/${_two(parsed.month)}/${parsed.year} '
      'à ${_two(parsed.hour)}:${_two(parsed.minute)}';
}

String _join(Iterable<String> parts) =>
    parts.where((part) => part.isNotEmpty).join(' · ');

String _ref(AdminLookups lookups, String key, AdminJson json, String field) =>
    lookups[key]?[adminText(json, field)] ?? '';

String _label(List<AdminOption> options, String value) {
  final upper = value.toUpperCase();
  for (final option in options) {
    if (option.value == upper) return option.label;
  }
  return value;
}

String _nowIso() => DateTime.now().toUtc().toIso8601String();

String _stamp() => DateTime.now().millisecondsSinceEpoch.toString();

// ---------------------------------------------------------------------------
// Références partagées
// ---------------------------------------------------------------------------

const _utilisateurs = AdminLookup(
  key: 'utilisateur',
  path: '/utilisateur/lister',
  idField: 'idUtilisateur',
  labelFields: ['prenom', 'nom'],
);

const _commandes = AdminLookup(
  key: 'commande',
  path: '/commande/lister',
  idField: 'idCommande',
  labelFields: ['numeroCommande'],
);

const _categories = AdminLookup(
  key: 'categorie',
  path: '/categorie-produit/lister',
  idField: 'idCategorie',
  labelFields: ['nom'],
);

const _marques = AdminLookup(
  key: 'marque',
  path: '/marque/lister',
  idField: 'idMarque',
  labelFields: ['nom'],
);

const _specialistes = AdminLookup(
  key: 'specialiste',
  path: '/specialiste/lister',
  idField: 'idSpecialiste',
  labelFields: ['numeroOrdre'],
);

// ---------------------------------------------------------------------------
// Statuts
// ---------------------------------------------------------------------------

const _actifInactif = [
  AdminOption('ACTIF', 'Actif', AdminTone.success),
  AdminOption('INACTIF', 'Inactif'),
];

const _modesReception = [
  AdminOption('LIVRAISON', 'Livraison'),
  AdminOption('RETRAIT', 'Retrait'),
];

const _modesPaiement = [
  AdminOption('YENGAPAY', 'YengaPay'),
  AdminOption('ORANGE_MONEY', 'Orange Money'),
  AdminOption('MOOV_MONEY', 'Moov Money'),
  AdminOption('PAIEMENT_LIVRAISON', 'Paiement à la livraison'),
];

const _modesConsultation = [
  AdminOption('PRESENTIEL', 'Présentiel'),
  AdminOption('TELECONSULTATION', 'Téléconsultation'),
];

const _statutCommande = AdminStatus(
  field: 'statutCommande',
  options: [
    AdminOption('EN_ATTENTE', 'En attente', AdminTone.warning),
    AdminOption('CONFIRMEE', 'Confirmée', AdminTone.info),
    AdminOption('EN_PREPARATION', 'En préparation', AdminTone.info),
    AdminOption('PRETE_A_ETRE_RECUPEREE', 'Prête au retrait', AdminTone.info),
    AdminOption('EN_COURS_DE_LIVRAISON', 'En livraison', AdminTone.info),
    AdminOption('LIVREE', 'Livrée', AdminTone.success),
    AdminOption('ANNULEE', 'Annulée', AdminTone.danger),
  ],
  aliases: {'CONFIRME': 'CONFIRMEE', 'LIVRE': 'LIVREE', 'ANNULE': 'ANNULEE'},
  transitions: {
    'EN_ATTENTE': ['CONFIRMEE', 'ANNULEE'],
    'CONFIRMEE': ['EN_PREPARATION', 'ANNULEE'],
    'EN_PREPARATION': [
      'PRETE_A_ETRE_RECUPEREE',
      'EN_COURS_DE_LIVRAISON',
      'LIVREE',
      'ANNULEE',
    ],
    'PRETE_A_ETRE_RECUPEREE': ['LIVREE', 'ANNULEE'],
    'EN_COURS_DE_LIVRAISON': ['LIVREE'],
  },
);

AdminJson _paiementExtra(String value, AdminJson current) {
  if (value == 'PAYE' && adminText(current, 'datePaiement').isEmpty) {
    return {'datePaiement': _nowIso()};
  }
  return const {};
}

const _statutPaiement = AdminStatus(
  field: 'statut',
  options: [
    AdminOption('EN_ATTENTE', 'En attente', AdminTone.warning),
    AdminOption('EN_COURS', 'En cours', AdminTone.info),
    AdminOption('PAYE', 'Payé', AdminTone.success),
    AdminOption('ECHEC', 'Échec', AdminTone.danger),
    AdminOption('REMBOURSE', 'Remboursé'),
  ],
  extra: _paiementExtra,
);

AdminJson _livraisonExtra(String value, AdminJson current) {
  if (value == 'PRISE_EN_CHARGE' &&
      adminText(current, 'datePriseEnCharge').isEmpty) {
    return {'datePriseEnCharge': _nowIso()};
  }
  if (value == 'LIVREE') return {'dateLivraison': _nowIso()};
  return const {};
}

const _statutLivraison = AdminStatus(
  field: 'statutLivraison',
  options: [
    AdminOption('EN_PREPARATION', 'En préparation', AdminTone.warning),
    AdminOption('PRISE_EN_CHARGE', 'Prise en charge', AdminTone.info),
    AdminOption('EN_ROUTE', 'En route', AdminTone.info),
    AdminOption('ARRIVE', 'Arrivé', AdminTone.info),
    AdminOption('LIVREE', 'Livrée', AdminTone.success),
    AdminOption('ECHEC_ABSENT', 'Échec : client absent', AdminTone.danger),
    AdminOption('ECHEC_ADRESSE', 'Échec : adresse', AdminTone.danger),
  ],
  transitions: {
    'EN_PREPARATION': ['PRISE_EN_CHARGE', 'ECHEC_ADRESSE'],
    'PRISE_EN_CHARGE': ['EN_ROUTE', 'ECHEC_ABSENT', 'ECHEC_ADRESSE'],
    'EN_ROUTE': ['ARRIVE', 'ECHEC_ABSENT', 'ECHEC_ADRESSE'],
    'ARRIVE': ['LIVREE', 'ECHEC_ABSENT'],
    'ECHEC_ABSENT': ['EN_PREPARATION'],
    'ECHEC_ADRESSE': ['EN_PREPARATION'],
  },
  extra: _livraisonExtra,
);

const _statutRendezVous = AdminStatus(
  field: 'statut',
  options: [
    AdminOption('EN_ATTENTE', 'En attente', AdminTone.warning),
    AdminOption('CONFIRME', 'Confirmé', AdminTone.info),
    AdminOption('TERMINE', 'Terminé', AdminTone.success),
    AdminOption('ANNULE', 'Annulé', AdminTone.danger),
    AdminOption('REFUSE', 'Refusé', AdminTone.danger),
    AdminOption('REPORTE', 'Reporté'),
  ],
  aliases: {'CONFIRMEE': 'CONFIRME', 'ANNULEE': 'ANNULE'},
  transitions: {
    'EN_ATTENTE': ['CONFIRME', 'REFUSE', 'ANNULE'],
    'CONFIRME': ['TERMINE', 'ANNULE'],
    'REPORTE': ['CONFIRME', 'ANNULE'],
  },
);

const _statutPharmacie = AdminStatus(
  field: 'statut',
  options: [
    AdminOption('ACTIF', 'Active', AdminTone.success),
    AdminOption('INACTIF', 'Inactive'),
    AdminOption('EN_ATTENTE', 'En attente', AdminTone.warning),
    AdminOption('REFUSE', 'Refusée', AdminTone.danger),
  ],
);

// ---------------------------------------------------------------------------
// Ressources
// ---------------------------------------------------------------------------

String _commandeTitle(AdminJson json, AdminLookups lookups) {
  final numero = adminText(json, 'numeroCommande');
  return numero.isEmpty ? 'Commande' : numero;
}

String _commandeSubtitle(AdminJson json, AdminLookups lookups) => _join([
      _ref(lookups, 'utilisateur', json, 'idUtilisateur'),
      adminDateTime(adminText(json, 'dateCommande')),
    ]);

List<(String, String)> _commandeDetails(AdminJson json, AdminLookups lookups) {
  final reduction = json['montantReduction'];
  return [
    ('Client', _ref(lookups, 'utilisateur', json, 'idUtilisateur')),
    ('Date', adminDateTime(adminText(json, 'dateCommande'))),
    ('Réception', _label(_modesReception, adminText(json, 'modeReception'))),
    ('Sous-total', adminMoney(json, 'sousTotal')),
    ('Livraison', adminMoney(json, 'fraisLivraison')),
    if (reduction is num && reduction > 0)
      ('Réduction', adminMoney(json, 'montantReduction')),
    ('Total', adminMoney(json, 'montantTotal')),
  ];
}

String _paiementTitle(AdminJson json, AdminLookups lookups) {
  final reference = adminText(json, 'referencePaiement');
  return reference.isEmpty ? 'Paiement' : reference;
}

String _paiementSubtitle(AdminJson json, AdminLookups lookups) => _join([
      _label(_modesPaiement, adminText(json, 'modePaiement')),
      _ref(lookups, 'commande', json, 'idCommande'),
    ]);

List<(String, String)> _paiementDetails(AdminJson json, AdminLookups lookups) =>
    [
      ('Commande', _ref(lookups, 'commande', json, 'idCommande')),
      ('Mode', _label(_modesPaiement, adminText(json, 'modePaiement'))),
      ('Montant', adminMoney(json, 'montant')),
      ('Payé le', adminDateTime(adminText(json, 'datePaiement'))),
      ('Réf. externe', adminText(json, 'referenceExterne')),
    ];

AdminJson _paiementPrepare(AdminJson body, AdminJson? original) {
  final dejaDate = original != null &&
      adminText(original, 'datePaiement').isNotEmpty;
  if (body['statut'] == 'PAYE' && !dejaDate) {
    return {...body, 'datePaiement': _nowIso()};
  }
  return body;
}

String _livraisonTitle(AdminJson json, AdminLookups lookups) {
  final commande = _ref(lookups, 'commande', json, 'idCommande');
  return commande.isEmpty ? 'Livraison' : 'Livraison $commande';
}

String _livraisonSubtitle(AdminJson json, AdminLookups lookups) {
  final livreur = adminText(json, 'nomLivreur');
  return _join([
    livreur.isEmpty ? 'Livreur non attribué' : livreur,
    adminText(json, 'adresseLivraison'),
  ]);
}

List<(String, String)> _livraisonDetails(
  AdminJson json,
  AdminLookups lookups,
) =>
    [
      ('Commande', _ref(lookups, 'commande', json, 'idCommande')),
      ('Livreur', adminText(json, 'nomLivreur')),
      ('Téléphone', adminText(json, 'telephoneLivreur')),
      ('Adresse', adminText(json, 'adresseLivraison')),
      ('Frais', adminMoney(json, 'frais')),
      ('Prise en charge', adminDateTime(adminText(json, 'datePriseEnCharge'))),
      ('Livrée le', adminDateTime(adminText(json, 'dateLivraison'))),
    ];

String _rendezVousTitle(AdminJson json, AdminLookups lookups) {
  final numero = adminText(json, 'numeroRendezVous');
  return numero.isEmpty ? 'Rendez-vous' : numero;
}

String _rendezVousSubtitle(AdminJson json, AdminLookups lookups) => _join([
      _ref(lookups, 'utilisateur', json, 'idUtilisateur'),
      '${adminDate(adminText(json, 'dateRendezVous'))} '
              '${adminTime(adminText(json, 'heureDebut'))}'
          .trim(),
    ]);

List<(String, String)> _rendezVousDetails(
  AdminJson json,
  AdminLookups lookups,
) =>
    [
      ('Patient', _ref(lookups, 'utilisateur', json, 'idUtilisateur')),
      ('Spécialiste', _ref(lookups, 'specialiste', json, 'idSpecialiste')),
      ('Date', adminDate(adminText(json, 'dateRendezVous'))),
      (
        'Horaire',
        _join([
          adminTime(adminText(json, 'heureDebut')),
          adminTime(adminText(json, 'heureFin')),
        ]).replaceFirst(' · ', ' – '),
      ),
      ('Motif', adminText(json, 'motif')),
      (
        'Mode',
        _label(_modesConsultation, adminText(json, 'modeConsultation')),
      ),
      ('Tarif', adminMoney(json, 'montant')),
    ];

String? _rendezVousValidate(AdminJson values) {
  final debut = adminText(values, 'heureDebut');
  final fin = adminText(values, 'heureFin');
  if (debut.isNotEmpty && fin.isNotEmpty && fin.compareTo(debut) <= 0) {
    return 'L’heure de fin doit être après l’heure de début.';
  }
  return null;
}

String _produitTitle(AdminJson json, AdminLookups lookups) {
  final nom = adminText(json, 'nom');
  return nom.isEmpty ? 'Produit' : nom;
}

String _produitSubtitle(AdminJson json, AdminLookups lookups) => _join([
      adminText(json, 'reference'),
      _ref(lookups, 'categorie', json, 'idCategorie'),
    ]);

List<(String, String)> _produitDetails(AdminJson json, AdminLookups lookups) =>
    [
      ('Référence', adminText(json, 'reference')),
      ('Catégorie', _ref(lookups, 'categorie', json, 'idCategorie')),
      ('Marque', _ref(lookups, 'marque', json, 'idMarque')),
      ('Prix', adminMoney(json, 'prixVente')),
      ('Unité', adminText(json, 'unite')),
      ('Description', adminText(json, 'description')),
    ];

String _pharmacieTitle(AdminJson json, AdminLookups lookups) {
  final nom = adminText(json, 'nomPharmacie');
  return nom.isEmpty ? 'Pharmacie' : nom;
}

String _pharmacieSubtitle(AdminJson json, AdminLookups lookups) => _join([
      adminText(json, 'ville'),
      adminText(json, 'quartier'),
      adminText(json, 'telephone'),
    ]);

List<(String, String)> _pharmacieDetails(
  AdminJson json,
  AdminLookups lookups,
) =>
    [
      ('Téléphone', adminText(json, 'telephone')),
      ('Ville', adminText(json, 'ville')),
      ('Quartier', adminText(json, 'quartier')),
      ('Adresse', adminText(json, 'adresse')),
      ('Agrément', adminText(json, 'numeroAgrement')),
    ];

String _utilisateurTitle(AdminJson json, AdminLookups lookups) {
  final nom = '${adminText(json, 'prenom')} ${adminText(json, 'nom')}'.trim();
  return nom.isEmpty ? adminText(json, 'telephone') : nom;
}

String _utilisateurSubtitle(AdminJson json, AdminLookups lookups) => _join([
      adminText(json, 'telephone'),
      _ref(lookups, 'roles', json, 'idUtilisateur'),
    ]);

List<(String, String)> _utilisateurDetails(
  AdminJson json,
  AdminLookups lookups,
) =>
    [
      ('Téléphone', adminText(json, 'telephone')),
      ('Courriel', adminText(json, 'courriel')),
      ('Rôles', _ref(lookups, 'roles', json, 'idUtilisateur')),
      ('Créé le', adminDateTime(adminText(json, 'dateCreation'))),
    ];

String _sortLower(AdminJson json, String key) =>
    adminText(json, key).toLowerCase();

/// Libellés des rôles côté interface.
const adminRoleLabels = {
  'CLIENT': 'Client',
  'EMPLOYE': 'Employé',
  'ADMIN': 'Administrateur',
  'SPECIALISTE': 'Spécialiste',
};

final Map<AdminResource, AdminSpec> adminSpecs = {
  AdminResource.commandes: AdminSpec(
    resource: AdminResource.commandes,
    title: 'Commandes',
    singular: 'commande',
    newTitle: 'Nouvelle commande',
    editTitle: 'Modifier la commande',
    path: '/commande',
    idField: 'idCommande',
    icon: Icons.receipt_long_outlined,
    accent: AppColors.primary,
    titleOf: _commandeTitle,
    subtitleOf: _commandeSubtitle,
    detailsOf: _commandeDetails,
    amountOf: (json) => adminMoney(json, 'montantTotal'),
    status: _statutCommande,
    lookups: const [_utilisateurs],
    canCreate: false,
    sortKey: (json) => adminText(json, 'dateCommande'),
    descending: true,
    searchHint: 'Numéro, client…',
    emptyHint: 'Aucune commande pour le moment.',
  ),
  AdminResource.paiements: AdminSpec(
    resource: AdminResource.paiements,
    title: 'Paiements',
    singular: 'paiement',
    newTitle: 'Nouveau paiement',
    editTitle: 'Modifier le paiement',
    path: '/paiement',
    idField: 'idPaiement',
    icon: Icons.payments_outlined,
    accent: const Color(0xFF287BC1),
    titleOf: _paiementTitle,
    subtitleOf: _paiementSubtitle,
    detailsOf: _paiementDetails,
    amountOf: (json) => adminMoney(json, 'montant'),
    status: _statutPaiement,
    lookups: const [_commandes],
    fields: const [
      AdminField(
        key: 'idCommande',
        label: 'Commande',
        type: AdminFieldType.lookup,
        lookup: 'commande',
        required: true,
      ),
      AdminField(key: 'referencePaiement', label: 'Référence', required: true),
      AdminField(
        key: 'modePaiement',
        label: 'Mode de paiement',
        type: AdminFieldType.choice,
        options: _modesPaiement,
        required: true,
      ),
      AdminField(
        key: 'montant',
        label: 'Montant (FCFA)',
        type: AdminFieldType.money,
        required: true,
      ),
      AdminField(
        key: 'statut',
        label: 'Statut',
        type: AdminFieldType.choice,
        options: [
          AdminOption('EN_ATTENTE', 'En attente'),
          AdminOption('EN_COURS', 'En cours'),
          AdminOption('PAYE', 'Payé'),
          AdminOption('ECHEC', 'Échec'),
          AdminOption('REMBOURSE', 'Remboursé'),
        ],
        initial: 'EN_ATTENTE',
        required: true,
        createOnly: true,
      ),
    ],
    createDefaults: () => {'referencePaiement': 'PAY-${_stamp()}'},
    prepare: _paiementPrepare,
    sortKey: (json) => adminText(json, 'dateCreation'),
    descending: true,
    searchHint: 'Référence, commande…',
    emptyHint: 'Aucun paiement pour le moment.',
  ),
  AdminResource.livraisons: AdminSpec(
    resource: AdminResource.livraisons,
    title: 'Livraisons',
    singular: 'livraison',
    newTitle: 'Nouvelle livraison',
    editTitle: 'Modifier la livraison',
    path: '/livraison',
    idField: 'idLivraison',
    icon: Icons.local_shipping_outlined,
    accent: const Color(0xFFB66B10),
    titleOf: _livraisonTitle,
    subtitleOf: _livraisonSubtitle,
    detailsOf: _livraisonDetails,
    amountOf: (json) => adminMoney(json, 'frais'),
    status: _statutLivraison,
    lookups: const [_commandes],
    fields: const [
      AdminField(
        key: 'idCommande',
        label: 'Commande',
        type: AdminFieldType.lookup,
        lookup: 'commande',
        required: true,
      ),
      AdminField(key: 'nomLivreur', label: 'Livreur'),
      AdminField(
        key: 'telephoneLivreur',
        label: 'Téléphone du livreur',
        type: AdminFieldType.phone,
      ),
      AdminField(
        key: 'adresseLivraison',
        label: 'Adresse de livraison',
        type: AdminFieldType.multiline,
        required: true,
      ),
      AdminField(
        key: 'frais',
        label: 'Frais (FCFA)',
        type: AdminFieldType.money,
        required: true,
      ),
    ],
    createDefaults: () => {'statutLivraison': 'EN_PREPARATION'},
    sortKey: (json) => adminText(json, 'dateCreation'),
    descending: true,
    searchHint: 'Livreur, adresse…',
    emptyHint: 'Aucune livraison pour le moment.',
  ),
  AdminResource.rendezVous: AdminSpec(
    resource: AdminResource.rendezVous,
    title: 'Rendez-vous',
    singular: 'rendez-vous',
    newTitle: 'Nouveau rendez-vous',
    editTitle: 'Modifier le rendez-vous',
    path: '/rendez-vous',
    idField: 'idRendezVous',
    icon: Icons.calendar_month_outlined,
    accent: const Color(0xFF7658B7),
    titleOf: _rendezVousTitle,
    subtitleOf: _rendezVousSubtitle,
    detailsOf: _rendezVousDetails,
    amountOf: (json) => adminMoney(json, 'montant'),
    status: _statutRendezVous,
    lookups: const [_utilisateurs, _specialistes],
    fields: const [
      AdminField(
        key: 'idUtilisateur',
        label: 'Patient',
        type: AdminFieldType.lookup,
        lookup: 'utilisateur',
        required: true,
      ),
      AdminField(
        key: 'idSpecialiste',
        label: 'Spécialiste',
        type: AdminFieldType.lookup,
        lookup: 'specialiste',
        required: true,
      ),
      AdminField(
        key: 'dateRendezVous',
        label: 'Date',
        type: AdminFieldType.date,
        required: true,
      ),
      AdminField(
        key: 'heureDebut',
        label: 'Heure de début',
        type: AdminFieldType.time,
        required: true,
      ),
      AdminField(
        key: 'heureFin',
        label: 'Heure de fin',
        type: AdminFieldType.time,
        required: true,
      ),
      AdminField(key: 'motif', label: 'Motif', type: AdminFieldType.multiline),
      AdminField(
        key: 'modeConsultation',
        label: 'Mode de consultation',
        type: AdminFieldType.choice,
        options: _modesConsultation,
        initial: 'PRESENTIEL',
        required: true,
      ),
      AdminField(
        key: 'montant',
        label: 'Tarif (FCFA)',
        type: AdminFieldType.money,
      ),
    ],
    createDefaults: () => {
      'numeroRendezVous': 'RDV-${_stamp()}',
      'statut': 'EN_ATTENTE',
    },
    validate: _rendezVousValidate,
    sortKey: (json) =>
        '${adminText(json, 'dateRendezVous')} ${adminText(json, 'heureDebut')}',
    descending: true,
    searchHint: 'Numéro, patient…',
    emptyHint: 'Aucun rendez-vous pour le moment.',
  ),
  AdminResource.produits: AdminSpec(
    resource: AdminResource.produits,
    title: 'Produits',
    singular: 'produit',
    newTitle: 'Nouveau produit',
    editTitle: 'Modifier le produit',
    path: '/produit',
    idField: 'idProduit',
    icon: Icons.inventory_2_outlined,
    accent: AppColors.secondary,
    titleOf: _produitTitle,
    subtitleOf: _produitSubtitle,
    detailsOf: _produitDetails,
    amountOf: (json) => adminMoney(json, 'prixVente'),
    imageOf: (json) => adminText(json, 'imagePrincipale'),
    status: const AdminStatus(
      field: 'estActif',
      options: _actifInactif,
      boolean: true,
    ),
    lookups: const [_categories, _marques],
    fields: const [
      AdminField(
        key: 'imagePrincipale',
        label: 'Photo du produit',
        type: AdminFieldType.image,
      ),
      AdminField(key: 'nom', label: 'Nom du produit', required: true),
      AdminField(key: 'reference', label: 'Référence', required: true),
      AdminField(
        key: 'idCategorie',
        label: 'Catégorie',
        type: AdminFieldType.lookup,
        lookup: 'categorie',
        required: true,
      ),
      AdminField(
        key: 'idMarque',
        label: 'Marque',
        type: AdminFieldType.lookup,
        lookup: 'marque',
      ),
      AdminField(
        key: 'prixVente',
        label: 'Prix de vente (FCFA)',
        type: AdminFieldType.money,
        required: true,
      ),
      AdminField(key: 'unite', label: 'Unité', hint: 'Boîte, flacon, tube…'),
      AdminField(
        key: 'description',
        label: 'Description',
        type: AdminFieldType.multiline,
      ),
      AdminField(
        key: 'estActif',
        label: 'Visible dans la boutique',
        type: AdminFieldType.toggle,
        initial: true,
      ),
    ],
    sortKey: (json) => _sortLower(json, 'nom'),
    searchHint: 'Nom, référence…',
    emptyHint: 'Aucun produit dans le catalogue.',
  ),
  AdminResource.pharmacies: AdminSpec(
    resource: AdminResource.pharmacies,
    title: 'Pharmacies',
    singular: 'pharmacie',
    newTitle: 'Nouvelle pharmacie',
    editTitle: 'Modifier la pharmacie',
    path: '/pharmacie',
    idField: 'idPharmacie',
    icon: Icons.local_pharmacy_outlined,
    accent: AppColors.primary,
    titleOf: _pharmacieTitle,
    subtitleOf: _pharmacieSubtitle,
    detailsOf: _pharmacieDetails,
    status: _statutPharmacie,
    fields: const [
      AdminField(key: 'nomPharmacie', label: 'Nom', required: true),
      AdminField(
        key: 'telephone',
        label: 'Téléphone',
        type: AdminFieldType.phone,
      ),
      AdminField(
        key: 'ville',
        label: 'Ville',
        initial: 'Ouagadougou',
        required: true,
      ),
      AdminField(key: 'quartier', label: 'Quartier'),
      AdminField(
        key: 'adresse',
        label: 'Adresse',
        type: AdminFieldType.multiline,
      ),
      AdminField(
        key: 'statut',
        label: 'Statut',
        type: AdminFieldType.choice,
        options: [
          AdminOption('ACTIF', 'Active'),
          AdminOption('INACTIF', 'Inactive'),
          AdminOption('EN_ATTENTE', 'En attente'),
          AdminOption('REFUSE', 'Refusée'),
        ],
        initial: 'ACTIF',
        required: true,
      ),
    ],
    createDefaults: () => {'pays': 'Burkina Faso'},
    sortKey: (json) => _sortLower(json, 'nomPharmacie'),
    searchHint: 'Nom, ville, quartier…',
    emptyHint: 'Aucune pharmacie enregistrée.',
  ),
  AdminResource.utilisateurs: AdminSpec(
    resource: AdminResource.utilisateurs,
    title: 'Utilisateurs',
    singular: 'utilisateur',
    newTitle: 'Nouvel utilisateur',
    editTitle: 'Modifier l’utilisateur',
    path: '/utilisateur',
    idField: 'idUtilisateur',
    icon: Icons.person_outline_rounded,
    accent: const Color(0xFF7658B7),
    titleOf: _utilisateurTitle,
    subtitleOf: _utilisateurSubtitle,
    detailsOf: _utilisateurDetails,
    status: const AdminStatus(field: 'statut', options: _actifInactif),
    fields: const [
      AdminField(key: 'prenom', label: 'Prénom', required: true),
      AdminField(key: 'nom', label: 'Nom', required: true),
      AdminField(
        key: 'telephone',
        label: 'Téléphone',
        type: AdminFieldType.phone,
        required: true,
      ),
      AdminField(
        key: 'courriel',
        label: 'Courriel',
        type: AdminFieldType.email,
      ),
      AdminField(
        key: 'motDePasse',
        label: 'Mot de passe',
        type: AdminFieldType.password,
        requiredOnCreate: true,
        hint: '6 caractères minimum',
      ),
      AdminField(
        key: 'nomRole',
        label: 'Rôle',
        type: AdminFieldType.choice,
        options: [
          AdminOption('CLIENT', 'Client'),
          AdminOption('EMPLOYE', 'Employé'),
          AdminOption('ADMIN', 'Administrateur'),
        ],
        initial: 'CLIENT',
        required: true,
        createOnly: true,
        virtual: true,
      ),
      AdminField(
        key: 'statut',
        label: 'Statut',
        type: AdminFieldType.choice,
        options: _actifInactif,
        initial: 'ACTIF',
        required: true,
      ),
    ],
    sortKey: (json) => _sortLower(json, 'nom'),
    searchHint: 'Nom, téléphone…',
    emptyHint: 'Aucun utilisateur enregistré.',
  ),
};
