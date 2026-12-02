CREATE TABLE programme_fidelite (
    id_programme_fidelite   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom                     VARCHAR(120) NOT NULL,
    description             TEXT,
    est_actif               BOOLEAN NOT NULL DEFAULT TRUE,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_programme_fidelite_nom UNIQUE (nom)
);
