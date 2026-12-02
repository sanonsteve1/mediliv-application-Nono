CREATE TABLE marque (
    id_marque               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom                     VARCHAR(120) NOT NULL,
    description             TEXT,
    logo                    TEXT,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_marque_nom UNIQUE (nom)
);
