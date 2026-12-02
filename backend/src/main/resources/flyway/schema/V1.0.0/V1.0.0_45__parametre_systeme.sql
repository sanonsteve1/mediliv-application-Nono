CREATE TABLE parametre_systeme (
    id_parametre            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cle                     VARCHAR(100) NOT NULL,
    valeur                  TEXT NOT NULL,
    description             TEXT,
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_parametre_cle UNIQUE (cle)
);
