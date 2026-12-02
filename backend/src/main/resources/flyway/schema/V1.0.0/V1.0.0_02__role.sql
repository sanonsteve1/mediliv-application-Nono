CREATE TABLE role (
    id_role                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom_role                VARCHAR(50) NOT NULL,
    description             TEXT,
    CONSTRAINT uq_role_nom UNIQUE (nom_role)
);
