export interface ResourceColumn {
	field: string;
	header: string;
	kind?: 'text' | 'money' | 'bool' | 'date' | 'tag';
}

export interface ResourceLookup {
	field: string;
	endpoint: string;
	idField: string;
	labelFields: string[];
	as: string;
}

export type ResourceRow = Record<string, unknown>;

export interface ResourceKpiDef {
	label: string;
	icon: string;
	tone: 'blue' | 'lime' | 'orange' | 'teal' | 'ink';
	kind: 'count' | 'equals' | 'truthy' | 'falsy' | 'unique';
	field?: string;
	value?: string | boolean | number;
}

export interface ResourceFilterDef {
	field: string;
	label: string;
	allLabel: string;
}

export interface ResourceSource {
	endpoint?: string;
	description: string;
	columns: ResourceColumn[];
	lookups?: ResourceLookup[];
	prepare?: (rows: ResourceRow[]) => ResourceRow[];
	emptyHint: string;
	searchPlaceholder?: string;
	entityLabel?: string;
	icon?: string;
	kpis?: ResourceKpiDef[];
	filters?: ResourceFilterDef[];
}

const utilisateur: ResourceLookup = {
	field: 'idUtilisateur',
	endpoint: '/ws/utilisateur/lister',
	idField: 'idUtilisateur',
	labelFields: ['prenom', 'nom'],
	as: 'utilisateur'
};

const pharmacie: ResourceLookup = {
	field: 'idPharmacie',
	endpoint: '/ws/pharmacie/lister',
	idField: 'idPharmacie',
	labelFields: ['nomPharmacie'],
	as: 'pharmacie'
};

const produit: ResourceLookup = {
	field: 'idProduit',
	endpoint: '/ws/produit/lister',
	idField: 'idProduit',
	labelFields: ['nom'],
	as: 'produit'
};

const pointVente: ResourceLookup = {
	field: 'idPointVente',
	endpoint: '/ws/point-vente/lister',
	idField: 'idPointVente',
	labelFields: ['nom'],
	as: 'pointVente'
};

const categorie: ResourceLookup = {
	field: 'idCategorie',
	endpoint: '/ws/categorie-produit/lister',
	idField: 'idCategorie',
	labelFields: ['nom'],
	as: 'categorie'
};

const marque: ResourceLookup = {
	field: 'idMarque',
	endpoint: '/ws/marque/lister',
	idField: 'idMarque',
	labelFields: ['nom'],
	as: 'marque'
};

const typeEtablissement: ResourceLookup = {
	field: 'idType',
	endpoint: '/ws/type-etablissement/lister',
	idField: 'idType',
	labelFields: ['nom'],
	as: 'typeNom'
};

const niveau: ResourceLookup = {
	field: 'idNiveauFidelite',
	endpoint: '/ws/niveau-fidelite/lister',
	idField: 'idNiveauFidelite',
	labelFields: ['nom'],
	as: 'niveau'
};

const programme: ResourceLookup = {
	field: 'idProgrammeFidelite',
	endpoint: '/ws/programme-fidelite/lister',
	idField: 'idProgrammeFidelite',
	labelFields: ['nom'],
	as: 'programme'
};

const compte: ResourceLookup = {
	field: 'idCompteFidelite',
	endpoint: '/ws/compte-fidelite/lister',
	idField: 'idCompteFidelite',
	labelFields: ['numeroMembre'],
	as: 'membre'
};

const role: ResourceLookup = {
	field: 'idRole',
	endpoint: '/ws/role/lister',
	idField: 'idRole',
	labelFields: ['nomRole'],
	as: 'role'
};

const specialiste: ResourceLookup = {
	field: 'idSpecialiste',
	endpoint: '/ws/specialiste/lister',
	idField: 'idSpecialiste',
	labelFields: ['numeroOrdre'],
	as: 'specialiste'
};

const specialite: ResourceLookup = {
	field: 'idSpecialite',
	endpoint: '/ws/specialite/lister',
	idField: 'idSpecialite',
	labelFields: ['nom'],
	as: 'specialite'
};

function texte(row: ResourceRow, field: string): string {
	return String(row[field] ?? '').trim();
}

function statutParmi(field: string, valeurs: string[]) {
	const attendus = new Set(valeurs.map((valeur) => valeur.toUpperCase()));
	return (rows: ResourceRow[]) =>
		rows.filter((row) => attendus.has(texte(row, field).toUpperCase()));
}

function typeContient(fragment: string) {
	const aiguille = fragment.toLowerCase();
	return (rows: ResourceRow[]) =>
		rows.filter((row) => texte(row, 'typeNom').toLowerCase().includes(aiguille));
}

function cleContient(fragment: string) {
	const aiguille = fragment.toLowerCase();
	return (rows: ResourceRow[]) =>
		rows.filter((row) => texte(row, 'cle').toLowerCase().includes(aiguille));
}

const colonnesPharmacie: ResourceColumn[] = [
	{field: 'nomPharmacie', header: 'Pharmacie'},
	{field: 'telephone', header: 'Téléphone'},
	{field: 'ville', header: 'Ville'},
	{field: 'quartier', header: 'Quartier'},
	{field: 'adresse', header: 'Adresse'},
	{field: 'statut', header: 'Statut', kind: 'tag'}
];

const colonnesCommande: ResourceColumn[] = [
	{field: 'numeroCommande', header: 'N°'},
	{field: 'utilisateur', header: 'Client'},
	{field: 'dateCommande', header: 'Date', kind: 'date'},
	{field: 'modeReception', header: 'Réception', kind: 'tag'},
	{field: 'montantTotal', header: 'Total', kind: 'money'},
	{field: 'statutCommande', header: 'Statut', kind: 'tag'}
];

const colonnesPaiement: ResourceColumn[] = [
	{field: 'referencePaiement', header: 'Référence'},
	{field: 'modePaiement', header: 'Mode', kind: 'tag'},
	{field: 'montant', header: 'Montant', kind: 'money'},
	{field: 'statut', header: 'Statut', kind: 'tag'},
	{field: 'datePaiement', header: 'Date', kind: 'date'}
];

const colonnesProduit: ResourceColumn[] = [
	{field: 'reference', header: 'Référence'},
	{field: 'nom', header: 'Produit'},
	{field: 'categorie', header: 'Catégorie'},
	{field: 'marque', header: 'Marque'},
	{field: 'prixVente', header: 'Prix', kind: 'money'},
	{field: 'unite', header: 'Unité'},
	{field: 'estActif', header: 'Actif', kind: 'bool'}
];

const colonnesStock: ResourceColumn[] = [
	{field: 'produit', header: 'Produit'},
	{field: 'pointVente', header: 'Point de vente'},
	{field: 'quantiteDisponible', header: 'Disponible'},
	{field: 'quantiteReservee', header: 'Réservée'},
	{field: 'seuilAlerte', header: 'Seuil'},
	{field: 'dateModification', header: 'Mis à jour', kind: 'date'}
];

const colonnesEtablissement: ResourceColumn[] = [
	{field: 'nom', header: 'Établissement'},
	{field: 'typeNom', header: 'Type', kind: 'tag'},
	{field: 'telephone', header: 'Téléphone'},
	{field: 'ville', header: 'Ville'},
	{field: 'commune', header: 'Commune'},
	{field: 'adresse', header: 'Adresse'},
	{field: 'statutValidation', header: 'Validation', kind: 'tag'}
];

const colonnesRendezVous: ResourceColumn[] = [
	{field: 'numeroRendezVous', header: 'N°'},
	{field: 'utilisateur', header: 'Patient'},
	{field: 'specialiste', header: 'Spécialiste'},
	{field: 'dateRendezVous', header: 'Date', kind: 'date'},
	{field: 'heureDebut', header: 'Début'},
	{field: 'motif', header: 'Motif'},
	{field: 'montant', header: 'Tarif', kind: 'money'},
	{field: 'statut', header: 'Statut', kind: 'tag'}
];

const colonnesCompte: ResourceColumn[] = [
	{field: 'numeroMembre', header: 'N° membre'},
	{field: 'utilisateur', header: 'Client'},
	{field: 'programme', header: 'Programme'},
	{field: 'niveau', header: 'Niveau'},
	{field: 'soldePoints', header: 'Solde'},
	{field: 'totalPointsGagnes', header: 'Gagnés'},
	{field: 'totalPointsUtilises', header: 'Utilisés'}
];

const colonnesRecompense: ResourceColumn[] = [
	{field: 'nom', header: 'Récompense'},
	{field: 'typeRecompense', header: 'Type', kind: 'tag'},
	{field: 'pointsRequis', header: 'Points'},
	{field: 'valeur', header: 'Valeur', kind: 'money'},
	{field: 'conditionsUtilisation', header: 'Conditions'},
	{field: 'estActive', header: 'Active', kind: 'bool'}
];

export const RESOURCE_SOURCES: Record<string, ResourceSource> = {
	'clients-fiches': {
		endpoint: '/ws/utilisateur/lister-clients',
		description: 'Consultez les fiches détaillées des comptes clients.',
		emptyHint: 'Aucun client enregistré.',
		searchPlaceholder: 'Rechercher une fiche',
		entityLabel: 'fiches',
		icon: 'pi pi-id-card',
		kpis: [
			{label: 'Total fiches', icon: 'pi pi-id-card', tone: 'lime', kind: 'count'},
			{label: 'Clients actifs', icon: 'pi pi-check-circle', tone: 'lime', kind: 'equals', field: 'statut', value: 'ACTIF'},
			{label: 'Clients inactifs', icon: 'pi pi-times-circle', tone: 'orange', kind: 'equals', field: 'statut', value: 'INACTIF'},
			{label: 'Avec e-mail', icon: 'pi pi-envelope', tone: 'teal', kind: 'truthy', field: 'courriel'}
		],
		filters: [
			{field: 'sexe', label: 'Sexe', allLabel: 'Tous'},
			{field: 'statut', label: 'Statut', allLabel: 'Tous les statuts'}
		],
		columns: [
			{field: 'nom', header: 'Nom'},
			{field: 'prenom', header: 'Prénoms'},
			{field: 'telephone', header: 'Téléphone'},
			{field: 'courriel', header: 'Courriel'},
			{field: 'sexe', header: 'Sexe'},
			{field: 'dateNaissance', header: 'Naissance', kind: 'date'},
			{field: 'statut', header: 'Statut', kind: 'tag'}
		]
	},
	'clients-adresses': {
		endpoint: '/ws/adresse-utilisateur/lister',
		description: 'Adresses de livraison rattachées aux comptes clients.',
		emptyHint: 'Aucune adresse enregistrée.',
		searchPlaceholder: 'Rechercher une adresse',
		entityLabel: 'adresses',
		icon: 'pi pi-map-marker',
		lookups: [utilisateur],
		kpis: [
			{label: 'Total adresses', icon: 'pi pi-map-marker', tone: 'lime', kind: 'count'},
			{label: 'Adresses principales', icon: 'pi pi-home', tone: 'blue', kind: 'truthy', field: 'estAdressePrincipale'},
			{label: 'Secondaires', icon: 'pi pi-building', tone: 'teal', kind: 'falsy', field: 'estAdressePrincipale'},
			{label: 'Villes distinctes', icon: 'pi pi-globe', tone: 'orange', kind: 'unique', field: 'ville'}
		],
		filters: [
			{field: 'ville', label: 'Ville', allLabel: 'Toutes les villes'}
		],
		columns: [
			{field: 'utilisateur', header: 'Client'},
			{field: 'libelle', header: 'Libellé'},
			{field: 'ville', header: 'Ville'},
			{field: 'commune', header: 'Commune'},
			{field: 'quartier', header: 'Quartier'},
			{field: 'rue', header: 'Rue'},
			{field: 'estAdressePrincipale', header: 'Principale', kind: 'bool'}
		]
	},
	'clients-achats': {
		endpoint: '/ws/commande/lister',
		description: 'Historique des commandes passées par les clients.',
		emptyHint: 'Aucune commande enregistrée.',
		searchPlaceholder: 'Rechercher une commande',
		entityLabel: 'commandes',
		icon: 'pi pi-shopping-bag',
		lookups: [utilisateur],
		kpis: [
			{label: 'Total commandes', icon: 'pi pi-shopping-bag', tone: 'lime', kind: 'count'},
			{label: 'Livrées', icon: 'pi pi-check-circle', tone: 'lime', kind: 'equals', field: 'statutCommande', value: 'LIVREE'},
			{label: 'Confirmées', icon: 'pi pi-verified', tone: 'blue', kind: 'equals', field: 'statutCommande', value: 'CONFIRMEE'},
			{label: 'En attente', icon: 'pi pi-clock', tone: 'orange', kind: 'equals', field: 'statutCommande', value: 'EN_ATTENTE'}
		],
		filters: [
			{field: 'statutCommande', label: 'Statut', allLabel: 'Tous les statuts'},
			{field: 'modeReception', label: 'Réception', allLabel: 'Tous les modes'}
		],
		columns: colonnesCommande
	},
	pharmacies: {
		endpoint: '/ws/pharmacie/lister',
		description: 'Gérez les pharmacies partenaires Mediliv et leur statut.',
		emptyHint: 'Aucune pharmacie enregistrée.',
		searchPlaceholder: 'Rechercher une pharmacie',
		entityLabel: 'pharmacies',
		icon: 'pi pi-building',
		kpis: [
			{label: 'Total pharmacies', icon: 'pi pi-building', tone: 'lime', kind: 'count'},
			{label: 'Actives', icon: 'pi pi-check-circle', tone: 'lime', kind: 'equals', field: 'statut', value: 'ACTIF'},
			{label: 'Inactives', icon: 'pi pi-times-circle', tone: 'orange', kind: 'equals', field: 'statut', value: 'INACTIF'},
			{label: 'Villes distinctes', icon: 'pi pi-globe', tone: 'teal', kind: 'unique', field: 'ville'}
		],
		filters: [
			{field: 'ville', label: 'Ville', allLabel: 'Toutes les villes'},
			{field: 'statut', label: 'Statut', allLabel: 'Tous les statuts'}
		],
		columns: colonnesPharmacie
	},
	'points-de-vente': {
		endpoint: '/ws/point-vente/lister',
		description: 'Points de retrait rattachés aux pharmacies partenaires.',
		emptyHint: 'Aucun point de vente enregistré.',
		searchPlaceholder: 'Rechercher un point de vente',
		entityLabel: 'points de vente',
		icon: 'pi pi-shop',
		lookups: [pharmacie],
		kpis: [
			{label: 'Total points', icon: 'pi pi-shop', tone: 'lime', kind: 'count'},
			{label: 'Actifs', icon: 'pi pi-check-circle', tone: 'lime', kind: 'truthy', field: 'estActif'},
			{label: 'Inactifs', icon: 'pi pi-times-circle', tone: 'orange', kind: 'falsy', field: 'estActif'},
			{label: 'Pharmacies liées', icon: 'pi pi-building', tone: 'blue', kind: 'unique', field: 'pharmacie'}
		],
		filters: [
			{field: 'pharmacie', label: 'Pharmacie', allLabel: 'Toutes les pharmacies'},
			{field: 'estActif', label: 'Statut', allLabel: 'Tous les statuts'}
		],
		columns: [
			{field: 'nom', header: 'Point de vente'},
			{field: 'pharmacie', header: 'Pharmacie'},
			{field: 'telephone', header: 'Téléphone'},
			{field: 'adresse', header: 'Adresse'},
			{field: 'estActif', header: 'Actif', kind: 'bool'}
		]
	},
	'personnel-pharmacie': {
		endpoint: '/ws/personnel-pharmacie/lister',
		description: 'Personnel affecté aux pharmacies partenaires.',
		emptyHint: 'Aucun personnel enregistré.',
		searchPlaceholder: 'Rechercher un membre du personnel',
		entityLabel: 'membres',
		icon: 'pi pi-users',
		lookups: [utilisateur, pharmacie, pointVente],
		kpis: [
			{label: 'Total personnel', icon: 'pi pi-users', tone: 'lime', kind: 'count'},
			{label: 'Actifs', icon: 'pi pi-check-circle', tone: 'lime', kind: 'equals', field: 'statut', value: 'ACTIF'},
			{label: 'Inactifs', icon: 'pi pi-times-circle', tone: 'orange', kind: 'equals', field: 'statut', value: 'INACTIF'},
			{label: 'Fonctions', icon: 'pi pi-briefcase', tone: 'teal', kind: 'unique', field: 'fonction'}
		],
		filters: [
			{field: 'pharmacie', label: 'Pharmacie', allLabel: 'Toutes les pharmacies'},
			{field: 'statut', label: 'Statut', allLabel: 'Tous les statuts'}
		],
		columns: [
			{field: 'utilisateur', header: 'Personne'},
			{field: 'pharmacie', header: 'Pharmacie'},
			{field: 'pointVente', header: 'Point de vente'},
			{field: 'fonction', header: 'Fonction'},
			{field: 'statut', header: 'Statut', kind: 'tag'}
		]
	},
	'validation-pharmacies': {
		endpoint: '/ws/pharmacie/lister',
		description: 'Suivez le statut de validation des pharmacies partenaires.',
		emptyHint: 'Aucune pharmacie à valider.',
		searchPlaceholder: 'Rechercher une pharmacie',
		entityLabel: 'pharmacies',
		icon: 'pi pi-verified',
		kpis: [
			{label: 'Total dossiers', icon: 'pi pi-verified', tone: 'lime', kind: 'count'},
			{label: 'Validées', icon: 'pi pi-check-circle', tone: 'lime', kind: 'equals', field: 'statut', value: 'ACTIF'},
			{label: 'En attente', icon: 'pi pi-clock', tone: 'orange', kind: 'equals', field: 'statut', value: 'EN_ATTENTE'},
			{label: 'Refusées', icon: 'pi pi-times-circle', tone: 'orange', kind: 'equals', field: 'statut', value: 'REFUSE'}
		],
		filters: [
			{field: 'ville', label: 'Ville', allLabel: 'Toutes les villes'},
			{field: 'statut', label: 'Statut', allLabel: 'Tous les statuts'}
		],
		columns: [
			{field: 'nomPharmacie', header: 'Pharmacie'},
			{field: 'numeroAgrement', header: 'Agrément'},
			{field: 'ville', header: 'Ville'},
			{field: 'statut', header: 'Statut', kind: 'tag'},
			{field: 'dateCreation', header: 'Créée le', kind: 'date'}
		]
	},
	produits: {
		endpoint: '/ws/produit/lister',
		description: 'Catalogue des produits disponibles à la vente.',
		emptyHint: 'Aucun produit enregistré.',
		searchPlaceholder: 'Rechercher un produit',
		entityLabel: 'produits',
		icon: 'pi pi-box',
		lookups: [categorie, marque],
		kpis: [
			{label: 'Total produits', icon: 'pi pi-box', tone: 'lime', kind: 'count'},
			{label: 'Actifs', icon: 'pi pi-check-circle', tone: 'lime', kind: 'truthy', field: 'estActif'},
			{label: 'Inactifs', icon: 'pi pi-times-circle', tone: 'orange', kind: 'falsy', field: 'estActif'},
			{label: 'Catégories', icon: 'pi pi-folder', tone: 'teal', kind: 'unique', field: 'categorie'}
		],
		filters: [
			{field: 'categorie', label: 'Catégorie', allLabel: 'Toutes les catégories'},
			{field: 'marque', label: 'Marque', allLabel: 'Toutes les marques'},
			{field: 'estActif', label: 'Statut', allLabel: 'Tous les statuts'}
		],
		columns: colonnesProduit
	},
	categories: {
		endpoint: '/ws/categorie-produit/lister',
		description: 'Organisez le catalogue par catégories de produits.',
		emptyHint: 'Aucune catégorie enregistrée.',
		searchPlaceholder: 'Rechercher une catégorie',
		entityLabel: 'catégories',
		icon: 'pi pi-folder',
		kpis: [
			{label: 'Total catégories', icon: 'pi pi-folder', tone: 'lime', kind: 'count'},
			{label: 'Actives', icon: 'pi pi-check-circle', tone: 'lime', kind: 'truthy', field: 'estActive'},
			{label: 'Inactives', icon: 'pi pi-times-circle', tone: 'orange', kind: 'falsy', field: 'estActive'},
			{label: 'Avec image', icon: 'pi pi-image', tone: 'teal', kind: 'truthy', field: 'image'}
		],
		filters: [{field: 'estActive', label: 'Statut', allLabel: 'Tous les statuts'}],
		columns: [
			{field: 'nom', header: 'Catégorie'},
			{field: 'description', header: 'Description'},
			{field: 'estActive', header: 'Active', kind: 'bool'},
			{field: 'dateCreation', header: 'Créée le', kind: 'date'}
		]
	},
	marques: {
		endpoint: '/ws/marque/lister',
		description: 'Marques référencées dans le catalogue Mediliv.',
		emptyHint: 'Aucune marque enregistrée.',
		searchPlaceholder: 'Rechercher une marque',
		entityLabel: 'marques',
		icon: 'pi pi-tags',
		kpis: [
			{label: 'Total marques', icon: 'pi pi-tags', tone: 'lime', kind: 'count'},
			{label: 'Avec description', icon: 'pi pi-align-left', tone: 'blue', kind: 'truthy', field: 'description'},
			{label: 'Avec logo', icon: 'pi pi-image', tone: 'teal', kind: 'truthy', field: 'logo'},
			{label: 'Sans logo', icon: 'pi pi-minus-circle', tone: 'orange', kind: 'falsy', field: 'logo'}
		],
		columns: [
			{field: 'nom', header: 'Marque'},
			{field: 'description', header: 'Description'},
			{field: 'dateCreation', header: 'Créée le', kind: 'date'}
		]
	},
	'images-produit': {
		endpoint: '/ws/image-produit/lister',
		description: 'Images rattachées aux produits du catalogue.',
		emptyHint: 'Aucune image produit enregistrée.',
		searchPlaceholder: 'Rechercher une image',
		entityLabel: 'images',
		icon: 'pi pi-images',
		lookups: [produit],
		kpis: [
			{label: 'Total images', icon: 'pi pi-images', tone: 'lime', kind: 'count'},
			{label: 'Principales', icon: 'pi pi-star', tone: 'lime', kind: 'truthy', field: 'estPrincipale'},
			{label: 'Secondaires', icon: 'pi pi-image', tone: 'blue', kind: 'falsy', field: 'estPrincipale'},
			{label: 'Produits liés', icon: 'pi pi-box', tone: 'teal', kind: 'unique', field: 'produit'}
		],
		filters: [
			{field: 'produit', label: 'Produit', allLabel: 'Tous les produits'},
			{field: 'estPrincipale', label: 'Principale', allLabel: 'Toutes'}
		],
		columns: [
			{field: 'produit', header: 'Produit'},
			{field: 'urlImage', header: 'Image'},
			{field: 'ordreAffichage', header: 'Ordre'},
			{field: 'estPrincipale', header: 'Principale', kind: 'bool'}
		]
	},
	promotions: {
		description: 'Suivez les promotions catalogue dès qu’elles seront enregistrées.',
		emptyHint: 'Aucune promotion enregistrée pour le moment.',
		searchPlaceholder: 'Rechercher une promotion',
		entityLabel: 'promotions',
		icon: 'pi pi-percentage',
		kpis: [
			{label: 'Total promotions', icon: 'pi pi-percentage', tone: 'lime', kind: 'count'},
			{label: 'Actives', icon: 'pi pi-check-circle', tone: 'lime', kind: 'equals', field: 'statut', value: 'ACTIF'},
			{label: 'Planifiées', icon: 'pi pi-calendar', tone: 'blue', kind: 'equals', field: 'statut', value: 'PLANIFIE'},
			{label: 'Terminées', icon: 'pi pi-flag', tone: 'orange', kind: 'equals', field: 'statut', value: 'TERMINE'}
		],
		filters: [{field: 'statut', label: 'Statut', allLabel: 'Tous les statuts'}],
		columns: [
			{field: 'nom', header: 'Promotion'},
			{field: 'statut', header: 'Statut', kind: 'tag'},
			{field: 'dateDebut', header: 'Début', kind: 'date'},
			{field: 'dateFin', header: 'Fin', kind: 'date'}
		]
	},
	stocks: {
		endpoint: '/ws/stock-produit/lister',
		description: 'Quantités disponibles par produit et point de vente.',
		emptyHint: 'Aucun stock enregistré.',
		lookups: [produit, pointVente],
		columns: colonnesStock
	},
	'mouvements-stock': {
		endpoint: '/ws/mouvement-stock/lister',
		description: 'Entrées et sorties de stock.',
		emptyHint: 'Aucun mouvement de stock enregistré.',
		columns: [
			{field: 'dateMouvement', header: 'Date', kind: 'date'},
			{field: 'typeMouvement', header: 'Type', kind: 'tag'},
			{field: 'quantite', header: 'Quantité'},
			{field: 'reference', header: 'Référence'},
			{field: 'motif', header: 'Motif'}
		]
	},
	'alertes-stock': {
		endpoint: '/ws/stock-produit/lister',
		description: 'Produits dont la quantité disponible atteint le seuil d’alerte.',
		emptyHint: 'Aucune alerte de rupture.',
		lookups: [produit, pointVente],
		columns: colonnesStock,
		prepare: (rows) =>
			rows.filter((row) => Number(row['quantiteDisponible'] ?? 0) <= Number(row['seuilAlerte'] ?? 0))
	},
	inventaires: {
		endpoint: '/ws/stock-produit/lister',
		description: 'Inventaire courant, calculé à partir des stocks.',
		emptyHint: 'Aucun stock à inventorier.',
		lookups: [produit, pointVente],
		columns: colonnesStock
	},
	commandes: {
		endpoint: '/ws/commande/lister',
		description: 'Toutes les commandes.',
		emptyHint: 'Aucune commande enregistrée.',
		lookups: [utilisateur, pointVente],
		columns: [...colonnesCommande.slice(0, 5), {field: 'pointVente', header: 'Point de vente'}, colonnesCommande[5]]
	},
	'commandes-attente': {
		endpoint: '/ws/commande/lister',
		description: 'Commandes encore en attente.',
		emptyHint: 'Aucune commande en attente.',
		lookups: [utilisateur],
		columns: colonnesCommande,
		prepare: statutParmi('statutCommande', ['EN_ATTENTE'])
	},
	'commandes-confirmees': {
		endpoint: '/ws/commande/lister',
		description: 'Commandes confirmées.',
		emptyHint: 'Aucune commande confirmée.',
		lookups: [utilisateur],
		columns: colonnesCommande,
		prepare: statutParmi('statutCommande', ['CONFIRMEE', 'CONFIRME'])
	},
	'commandes-preparation': {
		endpoint: '/ws/commande/lister',
		description: 'Commandes en préparation.',
		emptyHint: 'Aucune commande en préparation.',
		lookups: [utilisateur],
		columns: colonnesCommande,
		prepare: statutParmi('statutCommande', ['EN_PREPARATION'])
	},
	'commandes-livrees': {
		endpoint: '/ws/commande/lister',
		description: 'Commandes livrées.',
		emptyHint: 'Aucune commande livrée.',
		lookups: [utilisateur],
		columns: colonnesCommande,
		prepare: statutParmi('statutCommande', ['LIVREE', 'LIVRE'])
	},
	'commandes-annulees': {
		endpoint: '/ws/commande/lister',
		description: 'Commandes annulées.',
		emptyHint: 'Aucune commande annulée.',
		lookups: [utilisateur],
		columns: colonnesCommande,
		prepare: statutParmi('statutCommande', ['ANNULEE', 'ANNULE'])
	},
	paiements: {
		endpoint: '/ws/paiement/lister',
		description: 'Transactions de paiement.',
		emptyHint: 'Aucun paiement enregistré.',
		columns: colonnesPaiement
	},
	'paiements-attente': {
		endpoint: '/ws/paiement/lister',
		description: 'Paiements encore en attente.',
		emptyHint: 'Aucun paiement en attente.',
		columns: colonnesPaiement,
		prepare: statutParmi('statut', ['EN_ATTENTE', 'EN_COURS'])
	},
	'paiements-echecs': {
		endpoint: '/ws/paiement/lister',
		description: 'Paiements en échec.',
		emptyHint: 'Aucun échec de paiement.',
		columns: colonnesPaiement,
		prepare: statutParmi('statut', ['ECHEC', 'FAILED', 'CANCELLED'])
	},
	'paiements-remboursements': {
		endpoint: '/ws/paiement/lister',
		description: 'Paiements remboursés.',
		emptyHint: 'Aucun remboursement enregistré.',
		columns: colonnesPaiement,
		prepare: statutParmi('statut', ['REMBOURSE', 'REMBOURSEE'])
	},
	livraisons: {
		endpoint: '/ws/livraison/lister',
		description: 'Livraisons rattachées aux commandes.',
		emptyHint: 'Aucune livraison enregistrée.',
		columns: [
			{field: 'nomLivreur', header: 'Livreur'},
			{field: 'telephoneLivreur', header: 'Téléphone'},
			{field: 'adresseLivraison', header: 'Adresse'},
			{field: 'frais', header: 'Frais', kind: 'money'},
			{field: 'statutLivraison', header: 'Statut', kind: 'tag'},
			{field: 'dateLivraison', header: 'Livrée le', kind: 'date'}
		]
	},
	livreurs: {
		endpoint: '/ws/livraison/lister',
		description: 'Livreurs déduits des livraisons enregistrées.',
		emptyHint: 'Aucun livreur enregistré.',
		columns: [
			{field: 'nomLivreur', header: 'Livreur'},
			{field: 'telephoneLivreur', header: 'Téléphone'},
			{field: 'courses', header: 'Courses'}
		],
		prepare: (rows) => {
			const parNom = new Map<string, ResourceRow>();
			for (const row of rows) {
				const nom = texte(row, 'nomLivreur');
				if (!nom) continue;
				const existant = parNom.get(nom);
				if (existant) {
					existant['courses'] = Number(existant['courses']) + 1;
				} else {
					parNom.set(nom, {
						nomLivreur: nom,
						telephoneLivreur: row['telephoneLivreur'],
						courses: 1
					});
				}
			}
			return [...parNom.values()];
		}
	},
	'suivi-livraison': {
		endpoint: '/ws/suivi-livraison/lister',
		description: 'Étapes de suivi des livraisons.',
		emptyHint: 'Aucun suivi enregistré.',
		columns: [
			{field: 'statut', header: 'Statut', kind: 'tag'},
			{field: 'commentaire', header: 'Commentaire'},
			{field: 'dateSuivi', header: 'Date', kind: 'date'}
		]
	},
	'zones-livraison': {
		description: 'Les zones de livraison seront listées ici dès qu’elles seront enregistrées.',
		emptyHint: 'Aucune zone de livraison enregistrée.',
		columns: [{field: 'nom', header: 'Zone'}]
	},
	specialistes: {
		endpoint: '/ws/specialiste/lister',
		description: 'Profils des spécialistes.',
		emptyHint: 'Aucun spécialiste enregistré.',
		lookups: [utilisateur],
		columns: [
			{field: 'utilisateur', header: 'Spécialiste'},
			{field: 'numeroOrdre', header: 'N° ordre'},
			{field: 'experience', header: 'Expérience (ans)'},
			{field: 'tarifConsultation', header: 'Tarif', kind: 'money'},
			{field: 'statutValidation', header: 'Validation', kind: 'tag'},
			{field: 'estActif', header: 'Actif', kind: 'bool'}
		]
	},
	specialites: {
		endpoint: '/ws/specialite/lister',
		description: 'Spécialités médicales.',
		emptyHint: 'Aucune spécialité enregistrée.',
		columns: [
			{field: 'nom', header: 'Spécialité'},
			{field: 'description', header: 'Description'},
			{field: 'estActive', header: 'Active', kind: 'bool'}
		]
	},
	'liens-specialites': {
		endpoint: '/ws/specialiste-specialite/lister',
		description: 'Spécialités rattachées à chaque profil.',
		emptyHint: 'Aucun rattachement spécialiste / spécialité.',
		lookups: [specialiste, specialite, utilisateur],
		columns: [
			{field: 'specialiste', header: 'N° ordre'},
			{field: 'specialite', header: 'Spécialité'}
		]
	},
	'validation-specialistes': {
		endpoint: '/ws/specialiste/lister',
		description: 'Statut de validation des profils.',
		emptyHint: 'Aucun profil à valider.',
		lookups: [utilisateur],
		columns: [
			{field: 'utilisateur', header: 'Spécialiste'},
			{field: 'numeroOrdre', header: 'N° ordre'},
			{field: 'statutValidation', header: 'Validation', kind: 'tag'},
			{field: 'estActif', header: 'Actif', kind: 'bool'}
		]
	},
	'rendez-vous': {
		endpoint: '/ws/rendez-vous/lister',
		description: 'Tous les rendez-vous.',
		emptyHint: 'Aucun rendez-vous enregistré.',
		lookups: [utilisateur, specialiste],
		columns: colonnesRendezVous
	},
	'rendez-vous-attente': {
		endpoint: '/ws/rendez-vous/lister',
		description: 'Demandes de rendez-vous en attente.',
		emptyHint: 'Aucune demande en attente.',
		lookups: [utilisateur, specialiste],
		columns: colonnesRendezVous,
		prepare: statutParmi('statut', ['EN_ATTENTE'])
	},
	'rendez-vous-confirmes': {
		endpoint: '/ws/rendez-vous/lister',
		description: 'Rendez-vous confirmés.',
		emptyHint: 'Aucun rendez-vous confirmé.',
		lookups: [utilisateur, specialiste],
		columns: colonnesRendezVous,
		prepare: statutParmi('statut', ['CONFIRME', 'CONFIRMEE'])
	},
	'rendez-vous-annules': {
		endpoint: '/ws/rendez-vous/lister',
		description: 'Rendez-vous annulés.',
		emptyHint: 'Aucune annulation.',
		lookups: [utilisateur, specialiste],
		columns: colonnesRendezVous,
		prepare: statutParmi('statut', ['ANNULE', 'ANNULEE'])
	},
	'etablissements-cliniques': {
		endpoint: '/ws/etablissement-sante/lister',
		description: 'Cliniques enregistrées.',
		emptyHint: 'Aucune clinique enregistrée.',
		lookups: [typeEtablissement],
		columns: colonnesEtablissement,
		prepare: typeContient('clinique')
	},
	'etablissements-hopitaux': {
		endpoint: '/ws/etablissement-sante/lister',
		description: 'Hôpitaux enregistrés.',
		emptyHint: 'Aucun hôpital enregistré.',
		lookups: [typeEtablissement],
		columns: colonnesEtablissement,
		prepare: typeContient('hôpital')
	},
	'etablissements-centres': {
		endpoint: '/ws/etablissement-sante/lister',
		description: 'Centres de santé et laboratoires.',
		emptyHint: 'Aucun centre enregistré.',
		lookups: [typeEtablissement],
		columns: colonnesEtablissement,
		prepare: (rows) =>
			rows.filter((row) => {
				const type = texte(row, 'typeNom').toLowerCase();
				return type.includes('centre') || type.includes('laboratoire');
			})
	},
	gardes: {
		endpoint: '/ws/pharmacie-garde/lister',
		description: 'Gardes planifiées.',
		emptyHint: 'Aucune garde enregistrée.',
		lookups: [pharmacie],
		columns: [
			{field: 'pharmacie', header: 'Pharmacie'},
			{field: 'dateDebut', header: 'Début', kind: 'date'},
			{field: 'dateFin', header: 'Fin', kind: 'date'},
			{field: 'sourceInformation', header: 'Source'},
			{field: 'statutValidation', header: 'Validation', kind: 'tag'},
			{field: 'commentaire', header: 'Commentaire'}
		]
	},
	'programme-fidelite': {
		endpoint: '/ws/programme-fidelite/lister',
		description: 'Programmes de fidélité.',
		emptyHint: 'Aucun programme enregistré.',
		columns: [
			{field: 'nom', header: 'Programme'},
			{field: 'description', header: 'Description'},
			{field: 'estActif', header: 'Actif', kind: 'bool'},
			{field: 'dateCreation', header: 'Créé le', kind: 'date'}
		]
	},
	'membres-fidelite': {
		endpoint: '/ws/compte-fidelite/lister',
		description: 'Comptes membres et soldes de points.',
		emptyHint: 'Aucun membre enregistré.',
		lookups: [utilisateur, programme, niveau],
		columns: colonnesCompte
	},
	'cartes-fidelite': {
		endpoint: '/ws/jeton-carte-fidelite/lister',
		description: 'Jetons des cartes de fidélité.',
		emptyHint: 'Aucune carte enregistrée.',
		lookups: [compte],
		columns: [
			{field: 'membre', header: 'Membre'},
			{field: 'statut', header: 'Statut', kind: 'tag'},
			{field: 'dateEmission', header: 'Émise le', kind: 'date'},
			{field: 'dateExpiration', header: 'Expire le', kind: 'date'}
		]
	},
	'transactions-fidelite': {
		endpoint: '/ws/transaction-fidelite/lister',
		description: 'Mouvements de points.',
		emptyHint: 'Aucune transaction de points.',
		lookups: [compte],
		columns: [
			{field: 'membre', header: 'Membre'},
			{field: 'typeTransaction', header: 'Type', kind: 'tag'},
			{field: 'points', header: 'Points'},
			{field: 'description', header: 'Description'},
			{field: 'statut', header: 'Statut', kind: 'tag'},
			{field: 'dateCreation', header: 'Date', kind: 'date'}
		]
	},
	'niveaux-fidelite': {
		endpoint: '/ws/niveau-fidelite/lister',
		description: 'Niveaux du programme et leurs avantages.',
		emptyHint: 'Aucun niveau enregistré.',
		lookups: [programme],
		columns: [
			{field: 'nom', header: 'Niveau'},
			{field: 'programme', header: 'Programme'},
			{field: 'seuilMinimum', header: 'Seuil'},
			{field: 'tauxBonus', header: 'Bonus'},
			{field: 'avantages', header: 'Avantages'},
			{field: 'ordreAffichage', header: 'Ordre'},
			{field: 'estActif', header: 'Actif', kind: 'bool'}
		]
	},
	'regles-fidelite': {
		endpoint: '/ws/regle-fidelite/lister',
		description: 'Règles de gain et d’échange de points.',
		emptyHint: 'Aucune règle enregistrée.',
		lookups: [programme],
		columns: [
			{field: 'programme', header: 'Programme'},
			{field: 'montantParUnite', header: 'Montant / unité', kind: 'money'},
			{field: 'pointsParUnite', header: 'Points / unité'},
			{field: 'seuilEchangeMinimum', header: 'Seuil d’échange'},
			{field: 'dureeValiditeJours', header: 'Validité (jours)'},
			{field: 'montantCommandeMinimum', header: 'Commande min.', kind: 'money'},
			{field: 'estActive', header: 'Active', kind: 'bool'}
		]
	},
	recompenses: {
		endpoint: '/ws/recompense/lister',
		description: 'Catalogue des récompenses.',
		emptyHint: 'Aucune récompense enregistrée.',
		columns: colonnesRecompense
	},
	'bons-reduction': {
		endpoint: '/ws/recompense/lister',
		description: 'Bons et réductions échangeables.',
		emptyHint: 'Aucun bon de réduction enregistré.',
		columns: colonnesRecompense,
		prepare: (rows) =>
			rows.filter((row) => {
				const type = texte(row, 'typeRecompense').toUpperCase();
				return type.includes('REDUCTION') || type.includes('BON');
			})
	},
	'echanges-recompense': {
		endpoint: '/ws/echange-recompense/lister',
		description: 'Échanges de points contre une récompense.',
		emptyHint: 'Aucun échange enregistré.',
		lookups: [compte],
		columns: [
			{field: 'membre', header: 'Membre'},
			{field: 'codeEchange', header: 'Code'},
			{field: 'pointsUtilises', header: 'Points'},
			{field: 'statut', header: 'Statut', kind: 'tag'},
			{field: 'dateCreation', header: 'Date', kind: 'date'},
			{field: 'dateExpiration', header: 'Expiration', kind: 'date'}
		]
	},
	'conditions-recompense': {
		endpoint: '/ws/recompense/lister',
		description: 'Conditions d’utilisation des récompenses.',
		emptyHint: 'Aucune condition enregistrée.',
		columns: [
			{field: 'nom', header: 'Récompense'},
			{field: 'pointsRequis', header: 'Points'},
			{field: 'conditionsUtilisation', header: 'Conditions'},
			{field: 'dateDebut', header: 'Début', kind: 'date'},
			{field: 'dateFin', header: 'Fin', kind: 'date'}
		]
	},
	notifications: {
		endpoint: '/ws/notification/lister',
		description: 'Notifications créées.',
		emptyHint: 'Aucune notification enregistrée.',
		columns: [
			{field: 'titre', header: 'Titre'},
			{field: 'contenu', header: 'Contenu'},
			{field: 'typeNotification', header: 'Type', kind: 'tag'},
			{field: 'dateCreation', header: 'Date', kind: 'date'}
		]
	},
	'notifications-envoyees': {
		endpoint: '/ws/notification-utilisateur/lister',
		description: 'Notifications remises aux utilisateurs.',
		emptyHint: 'Aucune notification envoyée.',
		lookups: [utilisateur],
		columns: [
			{field: 'utilisateur', header: 'Destinataire'},
			{field: 'estEnvoyee', header: 'Envoyée', kind: 'bool'},
			{field: 'estLue', header: 'Lue', kind: 'bool'},
			{field: 'dateLecture', header: 'Lue le', kind: 'date'}
		]
	},
	'preferences-notifications': {
		endpoint: '/ws/appareil-utilisateur/lister',
		description: 'Appareils enregistrés pour les notifications.',
		emptyHint: 'Aucun appareil enregistré.',
		lookups: [utilisateur],
		columns: [
			{field: 'utilisateur', header: 'Utilisateur'},
			{field: 'typeAppareil', header: 'Appareil', kind: 'tag'},
			{field: 'estActif', header: 'Actif', kind: 'bool'},
			{field: 'dateEnregistrement', header: 'Enregistré le', kind: 'date'}
		]
	},
	campagnes: {
		description: 'Les campagnes seront listées ici dès qu’elles seront enregistrées.',
		emptyHint: 'Aucune campagne enregistrée.',
		columns: [{field: 'nom', header: 'Campagne'}]
	},
	offres: {
		description: 'Les offres promotionnelles seront listées ici dès qu’elles seront enregistrées.',
		emptyHint: 'Aucune offre enregistrée.',
		columns: [{field: 'nom', header: 'Offre'}]
	},
	coupons: {
		description: 'Les coupons seront listés ici dès qu’ils seront enregistrés.',
		emptyHint: 'Aucun coupon enregistré.',
		columns: [{field: 'code', header: 'Coupon'}]
	},
	'rapport-ventes': {
		endpoint: '/ws/commande/lister',
		description: 'Commandes servant de base au rapport des ventes.',
		emptyHint: 'Aucune vente enregistrée.',
		lookups: [utilisateur],
		columns: colonnesCommande
	},
	'rapport-clients': {
		endpoint: '/ws/utilisateur/lister-clients',
		description: 'Clients servant de base au rapport.',
		emptyHint: 'Aucun client enregistré.',
		columns: [
			{field: 'prenom', header: 'Prénom'},
			{field: 'nom', header: 'Nom'},
			{field: 'telephone', header: 'Téléphone'},
			{field: 'statut', header: 'Statut', kind: 'tag'},
			{field: 'dateCreation', header: 'Inscrit le', kind: 'date'}
		]
	},
	'rapport-produits': {
		endpoint: '/ws/produit/lister',
		description: 'Produits servant de base au rapport.',
		emptyHint: 'Aucun produit enregistré.',
		lookups: [categorie, marque],
		columns: colonnesProduit
	},
	'rapport-commandes': {
		endpoint: '/ws/commande/lister',
		description: 'Commandes servant de base au rapport.',
		emptyHint: 'Aucune commande enregistrée.',
		lookups: [utilisateur],
		columns: colonnesCommande
	},
	'rapport-fidelite': {
		endpoint: '/ws/compte-fidelite/lister',
		description: 'Comptes de fidélité servant de base au rapport.',
		emptyHint: 'Aucun compte de fidélité.',
		lookups: [utilisateur, niveau],
		columns: colonnesCompte
	},
	'rapport-paiements': {
		endpoint: '/ws/paiement/lister',
		description: 'Paiements servant de base au rapport.',
		emptyHint: 'Aucun paiement enregistré.',
		columns: colonnesPaiement
	},
	utilisateurs: {
		endpoint: '/ws/utilisateur/lister',
		description: 'Tous les comptes, quel que soit le rôle.',
		emptyHint: 'Aucun utilisateur enregistré.',
		columns: [
			{field: 'prenom', header: 'Prénom'},
			{field: 'nom', header: 'Nom'},
			{field: 'telephone', header: 'Téléphone'},
			{field: 'courriel', header: 'Courriel'},
			{field: 'statut', header: 'Statut', kind: 'tag'},
			{field: 'dateCreation', header: 'Créé le', kind: 'date'}
		]
	},
	roles: {
		endpoint: '/ws/role/lister',
		description: 'Rôles applicatifs.',
		emptyHint: 'Aucun rôle enregistré.',
		columns: [
			{field: 'nomRole', header: 'Rôle'},
			{field: 'description', header: 'Description'}
		]
	},
	autorisations: {
		endpoint: '/ws/utilisateur-role/lister',
		description: 'Rôles attribués aux utilisateurs.',
		emptyHint: 'Aucune autorisation enregistrée.',
		lookups: [utilisateur, role],
		columns: [
			{field: 'utilisateur', header: 'Utilisateur'},
			{field: 'role', header: 'Rôle', kind: 'tag'},
			{field: 'dateAttribution', header: 'Attribué le', kind: 'date'}
		]
	},
	'parametres-general': {
		endpoint: '/ws/parametre-systeme/lister',
		description: 'Paramètres système.',
		emptyHint: 'Aucun paramètre enregistré.',
		columns: [
			{field: 'cle', header: 'Clé'},
			{field: 'valeur', header: 'Valeur'},
			{field: 'description', header: 'Description'},
			{field: 'dateModification', header: 'Modifié le', kind: 'date'}
		]
	},
	'parametres-paiements': {
		endpoint: '/ws/parametre-systeme/lister',
		description: 'Paramètres dont la clé concerne les paiements.',
		emptyHint: 'Aucun paramètre de paiement.',
		columns: [
			{field: 'cle', header: 'Clé'},
			{field: 'valeur', header: 'Valeur'},
			{field: 'description', header: 'Description'}
		],
		prepare: cleContient('paiement')
	},
	'parametres-livraisons': {
		endpoint: '/ws/parametre-systeme/lister',
		description: 'Paramètres dont la clé concerne les livraisons.',
		emptyHint: 'Aucun paramètre de livraison.',
		columns: [
			{field: 'cle', header: 'Clé'},
			{field: 'valeur', header: 'Valeur'},
			{field: 'description', header: 'Description'}
		],
		prepare: cleContient('livraison')
	},
	'parametres-fidelite': {
		endpoint: '/ws/parametre-systeme/lister',
		description: 'Paramètres dont la clé concerne la fidélité.',
		emptyHint: 'Aucun paramètre de fidélité.',
		columns: [
			{field: 'cle', header: 'Clé'},
			{field: 'valeur', header: 'Valeur'},
			{field: 'description', header: 'Description'}
		],
		prepare: cleContient('fidel')
	},
	'parametres-notifications': {
		endpoint: '/ws/parametre-systeme/lister',
		description: 'Paramètres dont la clé concerne les notifications.',
		emptyHint: 'Aucun paramètre de notification.',
		columns: [
			{field: 'cle', header: 'Clé'},
			{field: 'valeur', header: 'Valeur'},
			{field: 'description', header: 'Description'}
		],
		prepare: cleContient('notif')
	},
	journal: {
		endpoint: '/ws/journal-activite/lister',
		description: 'Journal des actions.',
		emptyHint: 'Aucune activité enregistrée.',
		lookups: [utilisateur],
		columns: [
			{field: 'dateAction', header: 'Date', kind: 'date'},
			{field: 'utilisateur', header: 'Utilisateur'},
			{field: 'action', header: 'Action', kind: 'tag'},
			{field: 'entite', header: 'Entité'},
			{field: 'adresseIp', header: 'Adresse IP'}
		]
	},
	'journal-connexions': {
		endpoint: '/ws/journal-activite/lister',
		description: 'Connexions relevées dans le journal.',
		emptyHint: 'Aucune connexion enregistrée.',
		lookups: [utilisateur],
		columns: [
			{field: 'dateAction', header: 'Date', kind: 'date'},
			{field: 'utilisateur', header: 'Utilisateur'},
			{field: 'action', header: 'Action', kind: 'tag'},
			{field: 'adresseIp', header: 'Adresse IP'}
		],
		prepare: (rows) =>
			rows.filter((row) => {
				const action = texte(row, 'action').toUpperCase();
				return action.includes('CONNEX') || action.includes('LOGIN') || action.includes('AUTH');
			})
	},
	'journal-admin': {
		endpoint: '/ws/journal-activite/lister',
		description: 'Actions administratives relevées dans le journal.',
		emptyHint: 'Aucune action administrative enregistrée.',
		lookups: [utilisateur],
		columns: [
			{field: 'dateAction', header: 'Date', kind: 'date'},
			{field: 'utilisateur', header: 'Utilisateur'},
			{field: 'action', header: 'Action', kind: 'tag'},
			{field: 'entite', header: 'Entité'}
		],
		prepare: (rows) =>
			rows.filter((row) => {
				const action = texte(row, 'action').toUpperCase();
				return action.includes('ADMIN') || action.includes('SUPPR') || action.includes('VALID');
			})
	},
	disponibilites: {
		endpoint: '/ws/disponibilite-specialiste/lister',
		description: 'Créneaux hebdomadaires des spécialistes.',
		emptyHint: 'Aucune disponibilité enregistrée.',
		lookups: [specialiste],
		columns: [
			{field: 'specialiste', header: 'N° ordre'},
			{field: 'jourSemaine', header: 'Jour'},
			{field: 'heureDebut', header: 'Début'},
			{field: 'heureFin', header: 'Fin'},
			{field: 'dureeCreneau', header: 'Créneau (min)'},
			{field: 'estActive', header: 'Active', kind: 'bool'}
		]
	}
};
