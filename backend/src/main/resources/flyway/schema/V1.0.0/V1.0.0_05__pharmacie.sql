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
