1. Vue d'ensemble du modèle de données Mediliv
Le système sera organisé en 12 domaines fonctionnels.
Les 12 domaines de Mediliv
01

Utilisateurs et sécurité
Comptes, rôles, adresses
02

Pharmacies et partenaires
Pharmacies et points de vente
03

Catalogue
Produits, catégories, marques
04

Stocks
Disponibilités et mouvements
05

Paniers et commandes
Achats et lignes de commande
06

Paiements et livraisons
Transactions et suivi
07

Spécialistes
Profils et spécialités
08

Rendez-vous
Disponibilités et réservations
09

Santé et géolocalisation
Gardes et établissements
10

Notifications
Messages et préférences
11

Fidélité
Cartes, points et récompenses
12

Administration
Paramétrage et traçabilité


2. Utilisateurs et sécurité
Ce domaine gère les clients, les administrateurs, les employés et les autres intervenants de Mediliv.
Table utilisateur
Champ	Type	Description
id_utilisateur	UUID	Identifiant principal
nom	VARCHAR(100)	Nom
prenom	VARCHAR(100)	Prénom
telephone	VARCHAR(20)	Numéro de téléphone
courriel	VARCHAR(150)	Adresse électronique
mot_de_passe	VARCHAR(255)	Mot de passe chiffré par hachage
photo	TEXT	Photo de profil
date_naissance	DATE	Date de naissance
sexe	VARCHAR(20)	Sexe, si nécessaire
statut	VARCHAR(30)	État du compte
date_creation	TIMESTAMP	Date de création
date_modification	TIMESTAMP	Dernière modification

Table role
Champ	Type	Description
id_role	UUID	Identifiant
nom_role	VARCHAR(50)	Client, Administrateur, Employé, Spécialiste
description	TEXT	Description

Table utilisateur_role
Champ	Type	Description
id_utilisateur	UUID	Utilisateur
id_role	UUID	Rôle attribué
date_attribution	TIMESTAMP	Date d'attribution

Table adresse_utilisateur
Champ	Type	Description
id_adresse	UUID	Identifiant
id_utilisateur	UUID	Propriétaire
libelle	VARCHAR(100)	Domicile, Bureau, Autre
nom_destinataire	VARCHAR(150)	Destinataire
telephone	VARCHAR(20)	Téléphone
pays	VARCHAR(100)	Pays
ville	VARCHAR(100)	Ville
commune	VARCHAR(100)	Commune
quartier	VARCHAR(100)	Quartier
rue	VARCHAR(150)	Rue
indication	TEXT	Indications complémentaires
coordonnees	GEOGRAPHY(POINT,4326)	Position géographique
est_adresse_principale	BOOLEAN	Adresse principale

Relations :
- Un utilisateur peut posséder plusieurs adresses.
- Un utilisateur peut avoir plusieurs rôles.
- Un utilisateur peut posséder un compte fidélité.
3. Pharmacies et partenaires
Table pharmacie
Champ	Type	Description
id_pharmacie	UUID	Identifiant
nom_pharmacie	VARCHAR(150)	Nom
numero_agrement	VARCHAR(100)	Numéro d'agrément
telephone	VARCHAR(20)	Téléphone
courriel	VARCHAR(150)	Courriel
pays	VARCHAR(100)	Pays
ville	VARCHAR(100)	Ville
commune	VARCHAR(100)	Commune
quartier	VARCHAR(100)	Quartier
adresse	TEXT	Adresse complète
coordonnees	GEOGRAPHY(POINT,4326)	Position
horaires	JSONB	Horaires habituels
statut	VARCHAR(30)	État de la pharmacie
date_creation	TIMESTAMP	Date d'enregistrement

Table point_vente
Permet de gérer plusieurs lieux de vente appartenant à une même pharmacie ou structure partenaire.
Champ	Type	Description
id_point_vente	UUID	Identifiant
id_pharmacie	UUID	Pharmacie propriétaire
nom	VARCHAR(150)	Nom du point de vente
adresse	TEXT	Adresse
coordonnees	GEOGRAPHY(POINT,4326)	Position
telephone	VARCHAR(20)	Téléphone
est_actif	BOOLEAN	Disponibilité

Table personnel_pharmacie
Champ	Type	Description
id_personnel	UUID	Identifiant
id_utilisateur	UUID	Compte utilisateur
id_pharmacie	UUID	Pharmacie
id_point_vente	UUID	Point de vente
fonction	VARCHAR(100)	Fonction
statut	VARCHAR(30)	État du personnel

4. Catalogue des produits
Table categorie_produit
Champ	Type	Description
id_categorie	UUID	Identifiant
id_categorie_parent	UUID	Catégorie parente
nom	VARCHAR(120)	Nom
description	TEXT	Description
image	TEXT	Illustration
est_active	BOOLEAN	État

Table marque
Champ	Type	Description
id_marque	UUID	Identifiant
nom	VARCHAR(120)	Nom de la marque
description	TEXT	Description
logo	TEXT	Logo

Table produit
Champ	Type	Description
id_produit	UUID	Identifiant
id_categorie	UUID	Catégorie
id_marque	UUID	Marque
reference	VARCHAR(50)	Référence
code_barres	VARCHAR(100)	Code-barres
nom	VARCHAR(200)	Nom du produit
description	TEXT	Description
composition	TEXT	Composition
conseils_utilisation	TEXT	Informations d'utilisation
prix_vente	BIGINT	Prix en FCFA
unite	VARCHAR(50)	Unité de vente
image_principale	TEXT	Image
est_actif	BOOLEAN	Produit actif
date_creation	TIMESTAMP	Date de création

Table image_produit
Champ	Type	Description
id_image	UUID	Identifiant
id_produit	UUID	Produit
url_image	TEXT	Adresse de l'image
ordre_affichage	INTEGER	Ordre
est_principale	BOOLEAN	Image principale

5. Gestion des stocks
Le stock doit être géré par point de vente et non uniquement au niveau du produit.
Table stock_produit
Champ	Type	Description
id_stock	UUID	Identifiant
id_produit	UUID	Produit
id_point_vente	UUID	Point de vente
quantite_disponible	INTEGER	Quantité en stock
quantite_reservee	INTEGER	Quantité réservée
seuil_alerte	INTEGER	Seuil minimum
date_modification	TIMESTAMP	Dernière mise à jour

Contrainte : un seul enregistrement de stock par couple produit / point de vente.
Table mouvement_stock
Champ	Type	Description
id_mouvement	UUID	Identifiant
id_stock	UUID	Stock concerné
type_mouvement	VARCHAR(30)	Entrée, sortie, ajustement, réservation
quantite	INTEGER	Quantité concernée
reference	VARCHAR(100)	Référence de l'opération
motif	TEXT	Motif
id_utilisateur	UUID	Auteur
date_mouvement	TIMESTAMP	Date

6. Paniers et commandes
Table panier
Champ	Type	Description
id_panier	UUID	Identifiant
id_utilisateur	UUID	Client
statut	VARCHAR(30)	En cours, Converti, Abandonné
date_creation	TIMESTAMP	Création
date_modification	TIMESTAMP	Modification

Table ligne_panier
Champ	Type	Description
id_ligne_panier	UUID	Identifiant
id_panier	UUID	Panier
id_produit	UUID	Produit
quantite	INTEGER	Quantité
prix_unitaire	BIGINT	Prix au moment de l'ajout

Table commande
Champ	Type	Description
id_commande	UUID	Identifiant
numero_commande	VARCHAR(50)	Numéro unique
id_utilisateur	UUID	Client
id_adresse	UUID	Adresse de livraison, nullable
id_point_vente	UUID	Point de retrait, nullable
date_commande	TIMESTAMP	Date
sous_total	BIGINT	Total produits
montant_reduction	BIGINT	Réductions
frais_livraison	BIGINT	Frais
montant_total	BIGINT	Montant final
mode_reception	VARCHAR(30)	Livraison ou retrait
statut_commande	VARCHAR(40)	État de la commande
commentaire	TEXT	Commentaire

Table ligne_commande
Champ	Type	Description
id_ligne_commande	UUID	Identifiant
id_commande	UUID	Commande
id_produit	UUID	Produit
designation_produit	VARCHAR(200)	Nom figé à l'achat
quantite	INTEGER	Quantité
prix_unitaire	BIGINT	Prix au moment de l'achat
montant_ligne	BIGINT	Total de la ligne

Il faut conserver la désignation et le prix dans la ligne de commande : une modification ultérieure du catalogue ne doit pas changer l'historique des achats.
Table historique_statut_commande
Champ	Type	Description
id_historique	UUID	Identifiant
id_commande	UUID	Commande
ancien_statut	VARCHAR(40)	Ancien état
nouveau_statut	VARCHAR(40)	Nouvel état
commentaire	TEXT	Explication
id_utilisateur	UUID	Auteur du changement
date_changement	TIMESTAMP	Date

7. Paiements et livraisons
Table paiement
Champ	Type	Description
id_paiement	UUID	Identifiant
id_commande	UUID	Commande
reference_paiement	VARCHAR(100)	Référence
mode_paiement	VARCHAR(30)	Orange Money, Moov Money, paiement à la livraison
montant	BIGINT	Montant
statut	VARCHAR(40)	En attente, Payé, Échec, Remboursé
date_paiement	TIMESTAMP	Date effective
reference_externe	VARCHAR(150)	Référence du prestataire

Table tentative_paiement
Champ	Type	Description
id_tentative	UUID	Identifiant
id_paiement	UUID	Paiement
numero_tentative	INTEGER	Numéro de tentative
reponse_prestataire	JSONB	Réponse technique
statut	VARCHAR(30)	Résultat
date_tentative	TIMESTAMP	Date

Table livraison
Champ	Type	Description
id_livraison	UUID	Identifiant
id_commande	UUID	Commande
nom_livreur	VARCHAR(150)	Livreur
telephone_livreur	VARCHAR(20)	Téléphone
adresse_livraison	TEXT	Adresse figée
coordonnees_destination	GEOGRAPHY(POINT,4326)	Destination
frais	BIGINT	Frais
statut_livraison	VARCHAR(40)	État
date_prise_en_charge	TIMESTAMP	Prise en charge
date_livraison	TIMESTAMP	Livraison effective

Table suivi_livraison
Champ	Type	Description
id_suivi	UUID	Identifiant
id_livraison	UUID	Livraison
statut	VARCHAR(40)	État
coordonnees	GEOGRAPHY(POINT,4326)	Position éventuelle
commentaire	TEXT	Information
date_suivi	TIMESTAMP	Date

8. Spécialistes et rendez-vous
Table specialite
Champ	Type	Description
id_specialite	UUID	Identifiant
nom	VARCHAR(120)	Cardiologie, pédiatrie, etc.
description	TEXT	Description
est_active	BOOLEAN	État

Table specialiste
Champ	Type	Description
id_specialiste	UUID	Identifiant
id_utilisateur	UUID	Compte associé
numero_ordre	VARCHAR(100)	Numéro professionnel
biographie	TEXT	Présentation
experience	INTEGER	Années d'expérience
tarif_consultation	BIGINT	Tarif en FCFA
photo	TEXT	Photo
statut_validation	VARCHAR(30)	État de validation
est_actif	BOOLEAN	Disponibilité

Table specialiste_specialite
Champ	Type	Description
id_specialiste	UUID	Spécialiste
id_specialite	UUID	Spécialité

Table disponibilite_specialiste
Champ	Type	Description
id_disponibilite	UUID	Identifiant
id_specialiste	UUID	Spécialiste
jour_semaine	INTEGER	Jour de la semaine
heure_debut	TIME	Début
heure_fin	TIME	Fin
duree_creneau	INTEGER	Durée en minutes
est_active	BOOLEAN	État

Table rendez_vous
Champ	Type	Description
id_rendez_vous	UUID	Identifiant
numero_rendez_vous	VARCHAR(50)	Référence
id_utilisateur	UUID	Patient
id_specialiste	UUID	Spécialiste
date_rendez_vous	DATE	Date
heure_debut	TIME	Début
heure_fin	TIME	Fin
motif	TEXT	Motif déclaré
mode_consultation	VARCHAR(30)	Présentiel ou à distance
statut	VARCHAR(40)	État
montant	BIGINT	Tarif
date_creation	TIMESTAMP	Création

9. Pharmacies de garde et établissements de santé
Table pharmacie_garde
Champ	Type	Description
id_garde	UUID	Identifiant
id_pharmacie	UUID	Pharmacie
date_debut	TIMESTAMP	Début de garde
date_fin	TIMESTAMP	Fin de garde
source_information	VARCHAR(150)	Source de l'information
date_verification	TIMESTAMP	Dernière vérification
statut_validation	VARCHAR(30)	À vérifier, Validée, Rejetée
commentaire	TEXT	Observations

Table type_etablissement
Champ	Type	Description
id_type	UUID	Identifiant
nom	VARCHAR(100)	Clinique, hôpital, centre médical
description	TEXT	Description

Table etablissement_sante
Champ	Type	Description
id_etablissement	UUID	Identifiant
id_type	UUID	Type
nom	VARCHAR(150)	Nom
telephone	VARCHAR(20)	Téléphone
courriel	VARCHAR(150)	Courriel
adresse	TEXT	Adresse
ville	VARCHAR(100)	Ville
commune	VARCHAR(100)	Commune
coordonnees	GEOGRAPHY(POINT,4326)	Position
horaires	JSONB	Horaires
services	JSONB	Services disponibles
statut_validation	VARCHAR(30)	État de validation
date_verification	TIMESTAMP	Dernière vérification

10. Notifications
Table notification
Champ	Type	Description
id_notification	UUID	Identifiant
titre	VARCHAR(150)	Titre
contenu	TEXT	Message
type_notification	VARCHAR(50)	Commande, paiement, rendez-vous, fidélité
reference_type	VARCHAR(50)	Type d'objet concerné
reference_id	UUID	Identifiant de l'objet
date_creation	TIMESTAMP	Date

Table notification_utilisateur
Champ	Type	Description
id_notification_utilisateur	UUID	Identifiant
id_notification	UUID	Notification
id_utilisateur	UUID	Destinataire
est_lue	BOOLEAN	Lecture
date_lecture	TIMESTAMP	Date de lecture
est_envoyee	BOOLEAN	Envoi effectué

Table appareil_utilisateur
Champ	Type	Description
id_appareil	UUID	Identifiant
id_utilisateur	UUID	Utilisateur
jeton_notification	TEXT	Jeton Firebase
type_appareil	VARCHAR(30)	Android ou iOS
est_actif	BOOLEAN	État
date_enregistrement	TIMESTAMP	Enregistrement

11. Programme de fidélité
On reprend ici le module de fidélité, mais avec des noms entièrement français.
Table	Rôle
programme_fidelite	Paramètres du programme
regle_fidelite	Règles d'attribution et de conversion
niveau_fidelite	Bronze, Argent, Or et Platine
compte_fidelite	Compte et solde du client
jeton_carte_fidelite	Jeton sécurisé du QR code
transaction_fidelite	Historique des points
lot_points	Lots de points et expiration
affectation_points	Affectation des points consommés
recompense	Catalogue des récompenses
echange_recompense	Échanges effectués

Les champs de ces tables suivent le modèle détaillé précédemment, avec les noms français. Par exemple :
- id_compte_fidelite
- id_utilisateur
- numero_membre
- solde_points
- points_en_attente
- total_points_gagnes
- total_points_utilises
- id_niveau
- date_creation
12. Administration et traçabilité
Table journal_activite
Champ	Type	Description
id_journal	UUID	Identifiant
id_utilisateur	UUID	Auteur
action	VARCHAR(100)	Action effectuée
entite	VARCHAR(100)	Table ou domaine concerné
identifiant_entite	UUID	Objet concerné
anciennes_valeurs	JSONB	Anciennes données
nouvelles_valeurs	JSONB	Nouvelles données
adresse_ip	VARCHAR(50)	Adresse IP
date_action	TIMESTAMP	Date

Table parametre_systeme
Champ	Type	Description
id_parametre	UUID	Identifiant
cle	VARCHAR(100)	Clé de configuration
valeur	TEXT	Valeur
description	TEXT	Description
date_modification	TIMESTAMP	Modification


13. Relations principales du système
Voici les principales relations entre les domaines :
Parcours client
UTILISATEUR

ADRESSES
COMPTE FIDÉLITÉ


PANIER

COMMANDE

PAIEMENT

LIVRAISON

FIDÉLITÉ



Parcours santé
UTILISATEUR / PATIENT

SPÉCIALISTE
ÉTABLISSEMENT DE SANTÉ


RENDEZ-VOUS

Recherche de proximité
PHARMACIE
PHARMACIE DE GARDE


14. Règles de gestion fondamentales
N°	Règle
RG01	Un utilisateur peut enregistrer plusieurs adresses.
RG02	Un utilisateur ne possède qu'un compte fidélité par programme.
RG03	Un produit peut appartenir à une catégorie et une marque.
RG04	Le stock est géré par produit et point de vente.
RG05	Un panier appartient à un seul utilisateur.
RG06	Une commande contient une ou plusieurs lignes.
RG07	Une commande conserve les prix appliqués au moment de l'achat.
RG08	Un paiement est rattaché à une commande.
RG09	Une commande en livraison possède une livraison associée.
RG10	Un spécialiste peut avoir plusieurs spécialités.
RG11	Un rendez-vous concerne un patient et un spécialiste.
RG12	Un créneau confirmé ne peut pas être réservé deux fois.
RG13	Une pharmacie peut avoir plusieurs périodes de garde.
RG14	Une garde doit être validée et comprise dans sa période de validité pour être affichée comme actuelle.
RG15	Les points sont attribués uniquement après validation des conditions d'achat.
RG16	Une transaction de fidélité ne peut être comptabilisée deux fois.
RG17	Toute opération de fidélité doit être historisée.
RG18	Les coordonnées géographiques doivent utiliser le système de référence EPSG:4326.

15. Architecture physique recommandée
Pour PostgreSQL, je recommande les schémas suivants :
Schéma	Contenu
securite	Utilisateurs, rôles et droits
partenaires	Pharmacies, points de vente, personnel
catalogue	Produits, catégories, marques, images
stock	Stocks et mouvements
commerce	Paniers, commandes et lignes
paiement	Paiements, tentatives et remboursements
livraison	Livraisons et suivis
sante	Spécialistes, spécialités, rendez-vous
geographie	Pharmacies de garde, établissements et données géographiques
communication	Notifications et appareils
fidelite	Comptes, points, cartes et récompenses
administration	Paramètres et journaux

Cela permet de séparer proprement les responsabilités tout en conservant une seule base PostgreSQL.

Points techniques à ne pas oublier :
- Utiliser des UUID comme identifiants principaux.
- Utiliser BIGINT pour les montants en FCFA entiers.
- Utiliser TIMESTAMPTZ pour les dates et heures.
- Utiliser PostGIS pour les recherches géographiques.
- Ajouter les clés étrangères, index et contraintes d'unicité.
- Ne pas enregistrer les numéros PIN Mobile Money.
- Conserver les historiques des commandes, paiements et transactions de fidélité.
- Protéger les informations personnelles et médicales par des droits d'accès adaptés.