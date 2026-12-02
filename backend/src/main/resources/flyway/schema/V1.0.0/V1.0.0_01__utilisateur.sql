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
