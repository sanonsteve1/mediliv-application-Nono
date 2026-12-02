CREATE TABLE specialite (
    id_specialite           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom                     VARCHAR(120) NOT NULL,
    description             TEXT,
    est_active              BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_specialite_nom UNIQUE (nom)
);
