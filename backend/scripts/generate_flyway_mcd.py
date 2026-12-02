#!/usr/bin/env python3
"""Génère une migration Flyway par table du MCD Mediliv."""

from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / "src/main/resources/flyway/schema/V1.0.0"
OUT.mkdir(parents=True, exist_ok=True)

migrations: list[tuple[str, str, str]] = []


def add(num: str, name: str, sql: str) -> None:
    migrations.append((num, name, sql.strip() + "\n"))


add(
    "00",
    "extensions",
    """
-- Mediliv MCD : extensions PostgreSQL (schéma public)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "postgis";
""",
)

add(
    "01",
    "utilisateur",
    """
CREATE TABLE utilisateur (
    id_utilisateur          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom                     VARCHAR(100) NOT NULL,
    prenom                  VARCHAR(100) NOT NULL,
    telephone               VARCHAR(20)  NOT NULL,
    courriel                VARCHAR(150),
    mot_de_passe            VARCHAR(255) NOT NULL,
    photo                   TEXT,
    date_naissance          DATE,
    sexe                    VARCHAR(20),
    statut                  VARCHAR(30)  NOT NULL DEFAULT 'ACTIF',
    date_creation           TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    date_modification       TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_utilisateur_telephone UNIQUE (telephone),
    CONSTRAINT uq_utilisateur_courriel UNIQUE (courriel)
);

CREATE INDEX idx_utilisateur_statut ON utilisateur (statut);
CREATE INDEX idx_utilisateur_nom_prenom ON utilisateur (nom, prenom);
""",
)

add(
    "02",
    "role",
    """
CREATE TABLE role (
    id_role                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom_role                VARCHAR(50) NOT NULL,
    description             TEXT,
    CONSTRAINT uq_role_nom UNIQUE (nom_role)
);
""",
)

add(
    "03",
    "utilisateur_role",
    """
CREATE TABLE utilisateur_role (
    id_utilisateur          UUID NOT NULL,
    id_role                 UUID NOT NULL,
    date_attribution        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT pk_utilisateur_role PRIMARY KEY (id_utilisateur, id_role),
    CONSTRAINT fk_utilisateur_role_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    CONSTRAINT fk_utilisateur_role_role
        FOREIGN KEY (id_role) REFERENCES role (id_role)
);
""",
)

add(
    "04",
    "adresse_utilisateur",
    """
CREATE TABLE adresse_utilisateur (
    id_adresse              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_utilisateur          UUID NOT NULL,
    libelle                 VARCHAR(100) NOT NULL,
    nom_destinataire        VARCHAR(150),
    telephone               VARCHAR(20),
    pays                    VARCHAR(100) NOT NULL DEFAULT 'Burkina Faso',
    ville                   VARCHAR(100) NOT NULL,
    commune                 VARCHAR(100),
    quartier                VARCHAR(100),
    rue                     VARCHAR(150),
    indication              TEXT,
    coordonnees             GEOGRAPHY(POINT, 4326),
    est_adresse_principale  BOOLEAN NOT NULL DEFAULT FALSE,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_adresse_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur)
);

CREATE INDEX idx_adresse_utilisateur ON adresse_utilisateur (id_utilisateur);
CREATE INDEX idx_adresse_coordonnees ON adresse_utilisateur USING GIST (coordonnees);
""",
)

add(
    "05",
    "pharmacie",
    """
CREATE TABLE pharmacie (
    id_pharmacie            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom_pharmacie           VARCHAR(150) NOT NULL,
    numero_agrement         VARCHAR(100),
    telephone               VARCHAR(20),
    courriel                VARCHAR(150),
    pays                    VARCHAR(100) NOT NULL DEFAULT 'Burkina Faso',
    ville                   VARCHAR(100) NOT NULL,
    commune                 VARCHAR(100),
    quartier                VARCHAR(100),
    adresse                 TEXT,
    coordonnees             GEOGRAPHY(POINT, 4326),
    horaires                JSONB,
    statut                  VARCHAR(30) NOT NULL DEFAULT 'ACTIF',
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_pharmacie_agrement UNIQUE (numero_agrement)
);

CREATE INDEX idx_pharmacie_ville ON pharmacie (ville);
CREATE INDEX idx_pharmacie_coordonnees ON pharmacie USING GIST (coordonnees);
CREATE INDEX idx_pharmacie_statut ON pharmacie (statut);
""",
)

add(
    "06",
    "point_vente",
    """
CREATE TABLE point_vente (
    id_point_vente          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_pharmacie            UUID NOT NULL,
    nom                     VARCHAR(150) NOT NULL,
    adresse                 TEXT,
    coordonnees             GEOGRAPHY(POINT, 4326),
    telephone               VARCHAR(20),
    est_actif               BOOLEAN NOT NULL DEFAULT TRUE,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_point_vente_pharmacie
        FOREIGN KEY (id_pharmacie) REFERENCES pharmacie (id_pharmacie)
);

CREATE INDEX idx_point_vente_pharmacie ON point_vente (id_pharmacie);
CREATE INDEX idx_point_vente_coordonnees ON point_vente USING GIST (coordonnees);
""",
)

add(
    "07",
    "personnel_pharmacie",
    """
CREATE TABLE personnel_pharmacie (
    id_personnel            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_utilisateur          UUID NOT NULL,
    id_pharmacie            UUID NOT NULL,
    id_point_vente          UUID,
    fonction                VARCHAR(100) NOT NULL,
    statut                  VARCHAR(30) NOT NULL DEFAULT 'ACTIF',
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_personnel_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    CONSTRAINT fk_personnel_pharmacie
        FOREIGN KEY (id_pharmacie) REFERENCES pharmacie (id_pharmacie),
    CONSTRAINT fk_personnel_point_vente
        FOREIGN KEY (id_point_vente) REFERENCES point_vente (id_point_vente),
    CONSTRAINT uq_personnel_utilisateur_pharmacie UNIQUE (id_utilisateur, id_pharmacie)
);

CREATE INDEX idx_personnel_pharmacie ON personnel_pharmacie (id_pharmacie);
""",
)

add(
    "08",
    "categorie_produit",
    """
CREATE TABLE categorie_produit (
    id_categorie            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_categorie_parent     UUID,
    nom                     VARCHAR(120) NOT NULL,
    description             TEXT,
    image                   TEXT,
    est_active              BOOLEAN NOT NULL DEFAULT TRUE,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_categorie_parent
        FOREIGN KEY (id_categorie_parent) REFERENCES categorie_produit (id_categorie)
);

CREATE INDEX idx_categorie_parent ON categorie_produit (id_categorie_parent);
CREATE INDEX idx_categorie_active ON categorie_produit (est_active);
""",
)

add(
    "09",
    "marque",
    """
CREATE TABLE marque (
    id_marque               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom                     VARCHAR(120) NOT NULL,
    description             TEXT,
    logo                    TEXT,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_marque_nom UNIQUE (nom)
);
""",
)

add(
    "10",
    "produit",
    """
CREATE TABLE produit (
    id_produit              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_categorie            UUID NOT NULL,
    id_marque               UUID,
    reference               VARCHAR(50) NOT NULL,
    code_barres             VARCHAR(100),
    nom                     VARCHAR(200) NOT NULL,
    description             TEXT,
    composition             TEXT,
    conseils_utilisation    TEXT,
    prix_vente              BIGINT NOT NULL CHECK (prix_vente >= 0),
    unite                   VARCHAR(50),
    image_principale        TEXT,
    est_actif               BOOLEAN NOT NULL DEFAULT TRUE,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_produit_categorie
        FOREIGN KEY (id_categorie) REFERENCES categorie_produit (id_categorie),
    CONSTRAINT fk_produit_marque
        FOREIGN KEY (id_marque) REFERENCES marque (id_marque),
    CONSTRAINT uq_produit_reference UNIQUE (reference),
    CONSTRAINT uq_produit_code_barres UNIQUE (code_barres)
);

CREATE INDEX idx_produit_categorie ON produit (id_categorie);
CREATE INDEX idx_produit_marque ON produit (id_marque);
CREATE INDEX idx_produit_actif ON produit (est_actif);
CREATE INDEX idx_produit_nom ON produit (nom);
""",
)

add(
    "11",
    "image_produit",
    """
CREATE TABLE image_produit (
    id_image                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_produit              UUID NOT NULL,
    url_image               TEXT NOT NULL,
    ordre_affichage         INTEGER NOT NULL DEFAULT 0,
    est_principale          BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_image_produit
        FOREIGN KEY (id_produit) REFERENCES produit (id_produit) ON DELETE CASCADE
);

CREATE INDEX idx_image_produit ON image_produit (id_produit);
""",
)

add(
    "12",
    "stock_produit",
    """
CREATE TABLE stock_produit (
    id_stock                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_produit              UUID NOT NULL,
    id_point_vente          UUID NOT NULL,
    quantite_disponible     INTEGER NOT NULL DEFAULT 0 CHECK (quantite_disponible >= 0),
    quantite_reservee       INTEGER NOT NULL DEFAULT 0 CHECK (quantite_reservee >= 0),
    seuil_alerte            INTEGER NOT NULL DEFAULT 0 CHECK (seuil_alerte >= 0),
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_stock_produit
        FOREIGN KEY (id_produit) REFERENCES produit (id_produit),
    CONSTRAINT fk_stock_point_vente
        FOREIGN KEY (id_point_vente) REFERENCES point_vente (id_point_vente),
    CONSTRAINT uq_stock_produit_point_vente UNIQUE (id_produit, id_point_vente)
);

CREATE INDEX idx_stock_point_vente ON stock_produit (id_point_vente);
CREATE INDEX idx_stock_alerte ON stock_produit (seuil_alerte, quantite_disponible);
""",
)

add(
    "13",
    "mouvement_stock",
    """
CREATE TABLE mouvement_stock (
    id_mouvement            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_stock                UUID NOT NULL,
    type_mouvement          VARCHAR(30) NOT NULL,
    quantite                INTEGER NOT NULL CHECK (quantite > 0),
    reference               VARCHAR(100),
    motif                   TEXT,
    id_utilisateur          UUID,
    date_mouvement          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_mouvement_stock
        FOREIGN KEY (id_stock) REFERENCES stock_produit (id_stock),
    CONSTRAINT fk_mouvement_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur)
);

CREATE INDEX idx_mouvement_stock ON mouvement_stock (id_stock);
CREATE INDEX idx_mouvement_date ON mouvement_stock (date_mouvement);
CREATE INDEX idx_mouvement_type ON mouvement_stock (type_mouvement);
""",
)

add(
    "14",
    "panier",
    """
CREATE TABLE panier (
    id_panier               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_utilisateur          UUID NOT NULL,
    statut                  VARCHAR(30) NOT NULL DEFAULT 'EN_COURS',
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_panier_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur)
);

CREATE INDEX idx_panier_utilisateur ON panier (id_utilisateur);
CREATE INDEX idx_panier_statut ON panier (statut);
""",
)

add(
    "15",
    "ligne_panier",
    """
CREATE TABLE ligne_panier (
    id_ligne_panier         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_panier               UUID NOT NULL,
    id_produit              UUID NOT NULL,
    quantite                INTEGER NOT NULL CHECK (quantite > 0),
    prix_unitaire           BIGINT NOT NULL CHECK (prix_unitaire >= 0),
    CONSTRAINT fk_ligne_panier_panier
        FOREIGN KEY (id_panier) REFERENCES panier (id_panier) ON DELETE CASCADE,
    CONSTRAINT fk_ligne_panier_produit
        FOREIGN KEY (id_produit) REFERENCES produit (id_produit),
    CONSTRAINT uq_ligne_panier_produit UNIQUE (id_panier, id_produit)
);

CREATE INDEX idx_ligne_panier ON ligne_panier (id_panier);
""",
)

add(
    "16",
    "commande",
    """
CREATE TABLE commande (
    id_commande             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    numero_commande         VARCHAR(50) NOT NULL,
    id_utilisateur          UUID NOT NULL,
    id_adresse              UUID,
    id_point_vente          UUID,
    date_commande           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    sous_total              BIGINT NOT NULL DEFAULT 0 CHECK (sous_total >= 0),
    montant_reduction       BIGINT NOT NULL DEFAULT 0 CHECK (montant_reduction >= 0),
    frais_livraison         BIGINT NOT NULL DEFAULT 0 CHECK (frais_livraison >= 0),
    montant_total           BIGINT NOT NULL DEFAULT 0 CHECK (montant_total >= 0),
    mode_reception          VARCHAR(30) NOT NULL,
    statut_commande         VARCHAR(40) NOT NULL DEFAULT 'EN_ATTENTE',
    commentaire             TEXT,
    CONSTRAINT fk_commande_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    CONSTRAINT fk_commande_adresse
        FOREIGN KEY (id_adresse) REFERENCES adresse_utilisateur (id_adresse),
    CONSTRAINT fk_commande_point_vente
        FOREIGN KEY (id_point_vente) REFERENCES point_vente (id_point_vente),
    CONSTRAINT uq_commande_numero UNIQUE (numero_commande)
);

CREATE INDEX idx_commande_utilisateur ON commande (id_utilisateur);
CREATE INDEX idx_commande_statut ON commande (statut_commande);
CREATE INDEX idx_commande_date ON commande (date_commande);
""",
)

add(
    "17",
    "ligne_commande",
    """
CREATE TABLE ligne_commande (
    id_ligne_commande       UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_commande             UUID NOT NULL,
    id_produit              UUID NOT NULL,
    designation_produit     VARCHAR(200) NOT NULL,
    quantite                INTEGER NOT NULL CHECK (quantite > 0),
    prix_unitaire           BIGINT NOT NULL CHECK (prix_unitaire >= 0),
    montant_ligne           BIGINT NOT NULL CHECK (montant_ligne >= 0),
    CONSTRAINT fk_ligne_commande_commande
        FOREIGN KEY (id_commande) REFERENCES commande (id_commande) ON DELETE CASCADE,
    CONSTRAINT fk_ligne_commande_produit
        FOREIGN KEY (id_produit) REFERENCES produit (id_produit)
);

CREATE INDEX idx_ligne_commande ON ligne_commande (id_commande);
""",
)

add(
    "18",
    "historique_statut_commande",
    """
CREATE TABLE historique_statut_commande (
    id_historique           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_commande             UUID NOT NULL,
    ancien_statut           VARCHAR(40),
    nouveau_statut          VARCHAR(40) NOT NULL,
    commentaire             TEXT,
    id_utilisateur          UUID,
    date_changement         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_hist_statut_commande
        FOREIGN KEY (id_commande) REFERENCES commande (id_commande) ON DELETE CASCADE,
    CONSTRAINT fk_hist_statut_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur)
);

CREATE INDEX idx_hist_statut_commande ON historique_statut_commande (id_commande);
CREATE INDEX idx_hist_statut_date ON historique_statut_commande (date_changement);
""",
)

add(
    "19",
    "paiement",
    """
CREATE TABLE paiement (
    id_paiement             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_commande             UUID NOT NULL,
    reference_paiement      VARCHAR(100) NOT NULL,
    mode_paiement           VARCHAR(30) NOT NULL,
    montant                 BIGINT NOT NULL CHECK (montant >= 0),
    statut                  VARCHAR(40) NOT NULL DEFAULT 'EN_ATTENTE',
    date_paiement           TIMESTAMPTZ,
    reference_externe       VARCHAR(150),
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_paiement_commande
        FOREIGN KEY (id_commande) REFERENCES commande (id_commande),
    CONSTRAINT uq_paiement_reference UNIQUE (reference_paiement)
);

CREATE INDEX idx_paiement_commande ON paiement (id_commande);
CREATE INDEX idx_paiement_statut ON paiement (statut);
""",
)

add(
    "20",
    "tentative_paiement",
    """
CREATE TABLE tentative_paiement (
    id_tentative            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_paiement             UUID NOT NULL,
    numero_tentative        INTEGER NOT NULL CHECK (numero_tentative > 0),
    reponse_prestataire     JSONB,
    statut                  VARCHAR(30) NOT NULL,
    date_tentative          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_tentative_paiement
        FOREIGN KEY (id_paiement) REFERENCES paiement (id_paiement) ON DELETE CASCADE,
    CONSTRAINT uq_tentative_paiement_numero UNIQUE (id_paiement, numero_tentative)
);

CREATE INDEX idx_tentative_paiement ON tentative_paiement (id_paiement);
""",
)

add(
    "21",
    "livraison",
    """
CREATE TABLE livraison (
    id_livraison            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_commande             UUID NOT NULL,
    nom_livreur             VARCHAR(150),
    telephone_livreur       VARCHAR(20),
    adresse_livraison       TEXT NOT NULL,
    coordonnees_destination GEOGRAPHY(POINT, 4326),
    frais                   BIGINT NOT NULL DEFAULT 0 CHECK (frais >= 0),
    statut_livraison        VARCHAR(40) NOT NULL DEFAULT 'EN_PREPARATION',
    date_prise_en_charge    TIMESTAMPTZ,
    date_livraison          TIMESTAMPTZ,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_livraison_commande
        FOREIGN KEY (id_commande) REFERENCES commande (id_commande),
    CONSTRAINT uq_livraison_commande UNIQUE (id_commande)
);

CREATE INDEX idx_livraison_statut ON livraison (statut_livraison);
CREATE INDEX idx_livraison_destination ON livraison USING GIST (coordonnees_destination);
""",
)

add(
    "22",
    "suivi_livraison",
    """
CREATE TABLE suivi_livraison (
    id_suivi                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_livraison            UUID NOT NULL,
    statut                  VARCHAR(40) NOT NULL,
    coordonnees             GEOGRAPHY(POINT, 4326),
    commentaire             TEXT,
    date_suivi              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_suivi_livraison
        FOREIGN KEY (id_livraison) REFERENCES livraison (id_livraison) ON DELETE CASCADE
);

CREATE INDEX idx_suivi_livraison ON suivi_livraison (id_livraison);
CREATE INDEX idx_suivi_date ON suivi_livraison (date_suivi);
""",
)

add(
    "23",
    "specialite",
    """
CREATE TABLE specialite (
    id_specialite           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom                     VARCHAR(120) NOT NULL,
    description             TEXT,
    est_active              BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_specialite_nom UNIQUE (nom)
);
""",
)

add(
    "24",
    "specialiste",
    """
CREATE TABLE specialiste (
    id_specialiste          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_utilisateur          UUID NOT NULL,
    numero_ordre            VARCHAR(100),
    biographie              TEXT,
    experience              INTEGER CHECK (experience IS NULL OR experience >= 0),
    tarif_consultation      BIGINT CHECK (tarif_consultation IS NULL OR tarif_consultation >= 0),
    photo                   TEXT,
    statut_validation       VARCHAR(30) NOT NULL DEFAULT 'EN_ATTENTE',
    est_actif               BOOLEAN NOT NULL DEFAULT FALSE,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_specialiste_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    CONSTRAINT uq_specialiste_utilisateur UNIQUE (id_utilisateur),
    CONSTRAINT uq_specialiste_numero_ordre UNIQUE (numero_ordre)
);

CREATE INDEX idx_specialiste_actif ON specialiste (est_actif);
CREATE INDEX idx_specialiste_validation ON specialiste (statut_validation);
""",
)

add(
    "25",
    "specialiste_specialite",
    """
CREATE TABLE specialiste_specialite (
    id_specialiste          UUID NOT NULL,
    id_specialite           UUID NOT NULL,
    CONSTRAINT pk_specialiste_specialite PRIMARY KEY (id_specialiste, id_specialite),
    CONSTRAINT fk_ss_specialiste
        FOREIGN KEY (id_specialiste) REFERENCES specialiste (id_specialiste) ON DELETE CASCADE,
    CONSTRAINT fk_ss_specialite
        FOREIGN KEY (id_specialite) REFERENCES specialite (id_specialite)
);
""",
)

add(
    "26",
    "disponibilite_specialiste",
    """
CREATE TABLE disponibilite_specialiste (
    id_disponibilite        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_specialiste          UUID NOT NULL,
    jour_semaine            INTEGER NOT NULL CHECK (jour_semaine BETWEEN 1 AND 7),
    heure_debut             TIME NOT NULL,
    heure_fin               TIME NOT NULL,
    duree_creneau           INTEGER NOT NULL CHECK (duree_creneau > 0),
    est_active              BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_disponibilite_specialiste
        FOREIGN KEY (id_specialiste) REFERENCES specialiste (id_specialiste) ON DELETE CASCADE,
    CONSTRAINT ck_disponibilite_horaires CHECK (heure_fin > heure_debut)
);

CREATE INDEX idx_disponibilite_specialiste ON disponibilite_specialiste (id_specialiste, jour_semaine);
""",
)

add(
    "27",
    "rendez_vous",
    """
CREATE TABLE rendez_vous (
    id_rendez_vous          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    numero_rendez_vous      VARCHAR(50) NOT NULL,
    id_utilisateur          UUID NOT NULL,
    id_specialiste          UUID NOT NULL,
    date_rendez_vous        DATE NOT NULL,
    heure_debut             TIME NOT NULL,
    heure_fin               TIME NOT NULL,
    motif                   TEXT,
    mode_consultation       VARCHAR(30) NOT NULL DEFAULT 'PRESENTIEL',
    statut                  VARCHAR(40) NOT NULL DEFAULT 'EN_ATTENTE',
    montant                 BIGINT CHECK (montant IS NULL OR montant >= 0),
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_rdv_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    CONSTRAINT fk_rdv_specialiste
        FOREIGN KEY (id_specialiste) REFERENCES specialiste (id_specialiste),
    CONSTRAINT uq_rendez_vous_numero UNIQUE (numero_rendez_vous),
    CONSTRAINT ck_rdv_horaires CHECK (heure_fin > heure_debut),
    -- RG12 : un créneau confirmé ne peut pas être réservé deux fois
    CONSTRAINT uq_rdv_creneau_specialiste
        UNIQUE (id_specialiste, date_rendez_vous, heure_debut)
);

CREATE INDEX idx_rdv_utilisateur ON rendez_vous (id_utilisateur);
CREATE INDEX idx_rdv_specialiste ON rendez_vous (id_specialiste);
CREATE INDEX idx_rdv_date ON rendez_vous (date_rendez_vous);
CREATE INDEX idx_rdv_statut ON rendez_vous (statut);
""",
)

add(
    "28",
    "pharmacie_garde",
    """
CREATE TABLE pharmacie_garde (
    id_garde                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_pharmacie            UUID NOT NULL,
    date_debut              TIMESTAMPTZ NOT NULL,
    date_fin                TIMESTAMPTZ NOT NULL,
    source_information      VARCHAR(150),
    date_verification       TIMESTAMPTZ,
    statut_validation       VARCHAR(30) NOT NULL DEFAULT 'A_VERIFIER',
    commentaire             TEXT,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_garde_pharmacie
        FOREIGN KEY (id_pharmacie) REFERENCES pharmacie (id_pharmacie),
    CONSTRAINT ck_garde_periode CHECK (date_fin > date_debut)
);

CREATE INDEX idx_garde_pharmacie ON pharmacie_garde (id_pharmacie);
CREATE INDEX idx_garde_periode ON pharmacie_garde (date_debut, date_fin);
CREATE INDEX idx_garde_validation ON pharmacie_garde (statut_validation);
""",
)

add(
    "29",
    "type_etablissement",
    """
CREATE TABLE type_etablissement (
    id_type                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom                     VARCHAR(100) NOT NULL,
    description             TEXT,
    CONSTRAINT uq_type_etablissement_nom UNIQUE (nom)
);
""",
)

add(
    "30",
    "etablissement_sante",
    """
CREATE TABLE etablissement_sante (
    id_etablissement        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_type                 UUID NOT NULL,
    nom                     VARCHAR(150) NOT NULL,
    telephone               VARCHAR(20),
    courriel                VARCHAR(150),
    adresse                 TEXT,
    ville                   VARCHAR(100) NOT NULL,
    commune                 VARCHAR(100),
    coordonnees             GEOGRAPHY(POINT, 4326),
    horaires                JSONB,
    services                JSONB,
    statut_validation       VARCHAR(30) NOT NULL DEFAULT 'A_VERIFIER',
    date_verification       TIMESTAMPTZ,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_etablissement_type
        FOREIGN KEY (id_type) REFERENCES type_etablissement (id_type)
);

CREATE INDEX idx_etablissement_type ON etablissement_sante (id_type);
CREATE INDEX idx_etablissement_ville ON etablissement_sante (ville);
CREATE INDEX idx_etablissement_coordonnees ON etablissement_sante USING GIST (coordonnees);
CREATE INDEX idx_etablissement_validation ON etablissement_sante (statut_validation);
""",
)

add(
    "31",
    "notification",
    """
CREATE TABLE notification (
    id_notification         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    titre                   VARCHAR(150) NOT NULL,
    contenu                 TEXT NOT NULL,
    type_notification       VARCHAR(50) NOT NULL,
    reference_type          VARCHAR(50),
    reference_id            UUID,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_notification_type ON notification (type_notification);
CREATE INDEX idx_notification_date ON notification (date_creation);
""",
)

add(
    "32",
    "notification_utilisateur",
    """
CREATE TABLE notification_utilisateur (
    id_notification_utilisateur UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_notification         UUID NOT NULL,
    id_utilisateur          UUID NOT NULL,
    est_lue                 BOOLEAN NOT NULL DEFAULT FALSE,
    date_lecture            TIMESTAMPTZ,
    est_envoyee             BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_notif_utilisateur_notification
        FOREIGN KEY (id_notification) REFERENCES notification (id_notification) ON DELETE CASCADE,
    CONSTRAINT fk_notif_utilisateur_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    CONSTRAINT uq_notification_destinataire UNIQUE (id_notification, id_utilisateur)
);

CREATE INDEX idx_notif_utilisateur ON notification_utilisateur (id_utilisateur, est_lue);
""",
)

add(
    "33",
    "appareil_utilisateur",
    """
CREATE TABLE appareil_utilisateur (
    id_appareil             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_utilisateur          UUID NOT NULL,
    jeton_notification      TEXT NOT NULL,
    type_appareil           VARCHAR(30) NOT NULL,
    est_actif               BOOLEAN NOT NULL DEFAULT TRUE,
    date_enregistrement     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_appareil_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    CONSTRAINT uq_appareil_jeton UNIQUE (jeton_notification)
);

CREATE INDEX idx_appareil_utilisateur ON appareil_utilisateur (id_utilisateur, est_actif);
""",
)

add(
    "34",
    "programme_fidelite",
    """
CREATE TABLE programme_fidelite (
    id_programme_fidelite   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom                     VARCHAR(120) NOT NULL,
    description             TEXT,
    est_actif               BOOLEAN NOT NULL DEFAULT TRUE,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_programme_fidelite_nom UNIQUE (nom)
);
""",
)

add(
    "35",
    "regle_fidelite",
    """
CREATE TABLE regle_fidelite (
    id_regle_fidelite       UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_programme_fidelite   UUID NOT NULL,
    montant_par_unite       BIGINT NOT NULL CHECK (montant_par_unite > 0),
    points_par_unite        INTEGER NOT NULL CHECK (points_par_unite > 0),
    seuil_echange_minimum   INTEGER NOT NULL DEFAULT 0 CHECK (seuil_echange_minimum >= 0),
    duree_validite_jours    INTEGER NOT NULL DEFAULT 365 CHECK (duree_validite_jours > 0),
    montant_commande_minimum BIGINT NOT NULL DEFAULT 0 CHECK (montant_commande_minimum >= 0),
    est_active              BOOLEAN NOT NULL DEFAULT TRUE,
    date_debut              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_fin                TIMESTAMPTZ,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_regle_programme
        FOREIGN KEY (id_programme_fidelite) REFERENCES programme_fidelite (id_programme_fidelite)
);

CREATE INDEX idx_regle_programme ON regle_fidelite (id_programme_fidelite, est_active);
""",
)

add(
    "36",
    "niveau_fidelite",
    """
CREATE TABLE niveau_fidelite (
    id_niveau_fidelite      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_programme_fidelite   UUID NOT NULL,
    nom                     VARCHAR(50) NOT NULL,
    seuil_minimum           INTEGER NOT NULL DEFAULT 0 CHECK (seuil_minimum >= 0),
    avantages               JSONB,
    taux_bonus              NUMERIC(5,2) NOT NULL DEFAULT 1.00 CHECK (taux_bonus > 0),
    ordre_affichage         INTEGER NOT NULL DEFAULT 0,
    est_actif               BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_niveau_programme
        FOREIGN KEY (id_programme_fidelite) REFERENCES programme_fidelite (id_programme_fidelite),
    CONSTRAINT uq_niveau_programme_nom UNIQUE (id_programme_fidelite, nom)
);

CREATE INDEX idx_niveau_programme ON niveau_fidelite (id_programme_fidelite, seuil_minimum);
""",
)

add(
    "37",
    "compte_fidelite",
    """
CREATE TABLE compte_fidelite (
    id_compte_fidelite      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_utilisateur          UUID NOT NULL,
    id_programme_fidelite   UUID NOT NULL,
    id_niveau_fidelite      UUID,
    numero_membre           VARCHAR(50) NOT NULL,
    solde_points            INTEGER NOT NULL DEFAULT 0 CHECK (solde_points >= 0),
    points_en_attente       INTEGER NOT NULL DEFAULT 0 CHECK (points_en_attente >= 0),
    total_points_gagnes     INTEGER NOT NULL DEFAULT 0 CHECK (total_points_gagnes >= 0),
    total_points_utilises   INTEGER NOT NULL DEFAULT 0 CHECK (total_points_utilises >= 0),
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_compte_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    CONSTRAINT fk_compte_programme
        FOREIGN KEY (id_programme_fidelite) REFERENCES programme_fidelite (id_programme_fidelite),
    CONSTRAINT fk_compte_niveau
        FOREIGN KEY (id_niveau_fidelite) REFERENCES niveau_fidelite (id_niveau_fidelite),
    -- RG02 : un utilisateur ne possède qu'un compte fidélité par programme
    CONSTRAINT uq_compte_utilisateur_programme UNIQUE (id_utilisateur, id_programme_fidelite),
    CONSTRAINT uq_compte_numero_membre UNIQUE (numero_membre)
);

CREATE INDEX idx_compte_fidelite_utilisateur ON compte_fidelite (id_utilisateur);
""",
)

add(
    "38",
    "jeton_carte_fidelite",
    """
CREATE TABLE jeton_carte_fidelite (
    id_jeton_carte_fidelite UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_compte_fidelite      UUID NOT NULL,
    empreinte_jeton         VARCHAR(128) NOT NULL,
    date_emission           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_expiration         TIMESTAMPTZ NOT NULL,
    date_revocation         TIMESTAMPTZ,
    statut                  VARCHAR(30) NOT NULL DEFAULT 'ACTIF',
    CONSTRAINT fk_jeton_compte
        FOREIGN KEY (id_compte_fidelite) REFERENCES compte_fidelite (id_compte_fidelite) ON DELETE CASCADE,
    CONSTRAINT uq_jeton_empreinte UNIQUE (empreinte_jeton)
);

CREATE INDEX idx_jeton_compte ON jeton_carte_fidelite (id_compte_fidelite, statut);
""",
)

add(
    "39",
    "transaction_fidelite",
    """
CREATE TABLE transaction_fidelite (
    id_transaction_fidelite UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_compte_fidelite      UUID NOT NULL,
    type_transaction        VARCHAR(30) NOT NULL,
    points                  INTEGER NOT NULL CHECK (points > 0),
    description             TEXT NOT NULL,
    reference               VARCHAR(100),
    statut                  VARCHAR(30) NOT NULL DEFAULT 'CONFIRMEE',
    date_expiration         TIMESTAMPTZ,
    cle_idempotence         VARCHAR(120) NOT NULL,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_transaction_compte
        FOREIGN KEY (id_compte_fidelite) REFERENCES compte_fidelite (id_compte_fidelite),
    -- RG16 : une transaction ne peut être comptabilisée deux fois
    CONSTRAINT uq_transaction_idempotence UNIQUE (cle_idempotence)
);

CREATE INDEX idx_transaction_compte ON transaction_fidelite (id_compte_fidelite);
CREATE INDEX idx_transaction_type ON transaction_fidelite (type_transaction);
CREATE INDEX idx_transaction_reference ON transaction_fidelite (reference);
CREATE INDEX idx_transaction_date ON transaction_fidelite (date_creation);
""",
)

add(
    "40",
    "lot_points",
    """
CREATE TABLE lot_points (
    id_lot_points           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_compte_fidelite      UUID NOT NULL,
    id_transaction_origine  UUID NOT NULL,
    points_initiaux         INTEGER NOT NULL CHECK (points_initiaux > 0),
    points_restants         INTEGER NOT NULL CHECK (points_restants >= 0),
    date_expiration         TIMESTAMPTZ,
    statut                  VARCHAR(30) NOT NULL DEFAULT 'ACTIF',
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_lot_compte
        FOREIGN KEY (id_compte_fidelite) REFERENCES compte_fidelite (id_compte_fidelite),
    CONSTRAINT fk_lot_transaction
        FOREIGN KEY (id_transaction_origine) REFERENCES transaction_fidelite (id_transaction_fidelite),
    CONSTRAINT ck_lot_points_restants CHECK (points_restants <= points_initiaux)
);

CREATE INDEX idx_lot_compte ON lot_points (id_compte_fidelite, statut);
CREATE INDEX idx_lot_expiration ON lot_points (date_expiration);
""",
)

add(
    "41",
    "affectation_points",
    """
CREATE TABLE affectation_points (
    id_affectation_points   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_lot_points           UUID NOT NULL,
    id_transaction_debit    UUID NOT NULL,
    points_affectes         INTEGER NOT NULL CHECK (points_affectes > 0),
    date_affectation        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_affectation_lot
        FOREIGN KEY (id_lot_points) REFERENCES lot_points (id_lot_points),
    CONSTRAINT fk_affectation_transaction
        FOREIGN KEY (id_transaction_debit) REFERENCES transaction_fidelite (id_transaction_fidelite)
);

CREATE INDEX idx_affectation_lot ON affectation_points (id_lot_points);
CREATE INDEX idx_affectation_transaction ON affectation_points (id_transaction_debit);
""",
)

add(
    "42",
    "recompense",
    """
CREATE TABLE recompense (
    id_recompense           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_programme_fidelite   UUID NOT NULL,
    nom                     VARCHAR(150) NOT NULL,
    description             TEXT,
    points_requis           INTEGER NOT NULL CHECK (points_requis > 0),
    type_recompense         VARCHAR(50) NOT NULL,
    valeur                  BIGINT NOT NULL DEFAULT 0 CHECK (valeur >= 0),
    date_debut              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_fin                TIMESTAMPTZ,
    est_active              BOOLEAN NOT NULL DEFAULT TRUE,
    conditions_utilisation  TEXT,
    id_niveau_minimum       UUID,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_recompense_programme
        FOREIGN KEY (id_programme_fidelite) REFERENCES programme_fidelite (id_programme_fidelite),
    CONSTRAINT fk_recompense_niveau
        FOREIGN KEY (id_niveau_minimum) REFERENCES niveau_fidelite (id_niveau_fidelite)
);

CREATE INDEX idx_recompense_programme ON recompense (id_programme_fidelite, est_active);
""",
)

add(
    "43",
    "echange_recompense",
    """
CREATE TABLE echange_recompense (
    id_echange_recompense   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_compte_fidelite      UUID NOT NULL,
    id_recompense           UUID NOT NULL,
    id_transaction_fidelite UUID,
    points_utilises         INTEGER NOT NULL CHECK (points_utilises > 0),
    code_echange            VARCHAR(50) NOT NULL,
    statut                  VARCHAR(30) NOT NULL DEFAULT 'DISPONIBLE',
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_expiration         TIMESTAMPTZ,
    date_utilisation        TIMESTAMPTZ,
    CONSTRAINT fk_echange_compte
        FOREIGN KEY (id_compte_fidelite) REFERENCES compte_fidelite (id_compte_fidelite),
    CONSTRAINT fk_echange_recompense
        FOREIGN KEY (id_recompense) REFERENCES recompense (id_recompense),
    CONSTRAINT fk_echange_transaction
        FOREIGN KEY (id_transaction_fidelite) REFERENCES transaction_fidelite (id_transaction_fidelite),
    CONSTRAINT uq_echange_code UNIQUE (code_echange)
);

CREATE INDEX idx_echange_compte ON echange_recompense (id_compte_fidelite, statut);
""",
)

add(
    "44",
    "journal_activite",
    """
CREATE TABLE journal_activite (
    id_journal              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_utilisateur          UUID,
    action                  VARCHAR(100) NOT NULL,
    entite                  VARCHAR(100) NOT NULL,
    identifiant_entite      UUID,
    anciennes_valeurs       JSONB,
    nouvelles_valeurs       JSONB,
    adresse_ip              VARCHAR(50),
    date_action             TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_journal_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur)
);

CREATE INDEX idx_journal_utilisateur ON journal_activite (id_utilisateur);
CREATE INDEX idx_journal_entite ON journal_activite (entite, identifiant_entite);
CREATE INDEX idx_journal_date ON journal_activite (date_action);
""",
)

add(
    "45",
    "parametre_systeme",
    """
CREATE TABLE parametre_systeme (
    id_parametre            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cle                     VARCHAR(100) NOT NULL,
    valeur                  TEXT NOT NULL,
    description             TEXT,
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_parametre_cle UNIQUE (cle)
);
""",
)


def main() -> None:
    for num, name, sql in migrations:
        path = OUT / f"V1.0.0_{num}__{name}.sql"
        path.write_text(sql, encoding="utf-8")
        print(f"écrit {path.name}")
    print(f"\n{len(migrations)} migrations générées dans {OUT}")


if __name__ == "__main__":
    main()
