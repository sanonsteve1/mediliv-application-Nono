CREATE TABLE type_etablissement (
    id_type                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom                     VARCHAR(100) NOT NULL,
    description             TEXT,
    CONSTRAINT uq_type_etablissement_nom UNIQUE (nom)
);
