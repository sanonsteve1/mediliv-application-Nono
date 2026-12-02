CREATE TABLE categorie_produit (
    id_categorie            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_categorie_parent     UUID,
    nom                     VARCHAR(120) NOT NULL,
    description             TEXT,
    image                   TEXT,
    est_active              BOOLEAN NOT NULL DEFAULT TRUE,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_categorie_parent
        FOREIGN KEY (id_categorie_parent) REFERENCES categorie_produit (id_categorie)
);

CREATE INDEX idx_categorie_parent ON categorie_produit (id_categorie_parent);
CREATE INDEX idx_categorie_active ON categorie_produit (est_active);
