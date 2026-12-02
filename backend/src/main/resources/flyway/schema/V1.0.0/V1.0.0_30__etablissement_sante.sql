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
