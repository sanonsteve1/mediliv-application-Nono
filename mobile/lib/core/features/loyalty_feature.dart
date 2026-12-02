/// Fonctionnalités ouvertes.
///
/// - `loyalty-points` : le client voit sa carte, son solde et son historique,
///   et gagne des points sur ses commandes.
/// - `loyalty-rewards` : le client peut échanger ses points contre des
///   récompenses. Fermé pour le moment : ajouter la clé pour l'ouvrir.
final Set<String> _enabledFeatures = <String>{'loyalty-points'};

// Ces réglages sont volontairement lus à l'exécution et non déclarés en
// constantes : avec une constante, le compilateur supprime les écrans fermés
// et leurs icônes, ce qui modifie la police d'icônes et fait refuser les
// correctifs OTA.

/// Carte, solde, historique et gain de points.
bool get loyaltyPointsEnabled => _enabledFeatures.contains('loyalty-points');

/// Échange des points contre des récompenses (catalogue, avantage au
/// paiement). Sans effet si les points sont fermés.
bool get loyaltyRewardsEnabled =>
    loyaltyPointsEnabled && _enabledFeatures.contains('loyalty-rewards');
