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
