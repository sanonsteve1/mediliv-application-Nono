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
