CREATE TABLE produit (
    id_produit              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_categorie            UUID NOT NULL,
    id_marque               UUID,
    reference               VARCHAR(50) NOT NULL,
    code_barres             VARCHAR(100),
    nom                     VARCHAR(200) NOT NULL,
    description             TEXT,
    composition             TEXT,
    conseils_utilisation    TEXT,
    prix_vente              BIGINT NOT NULL CHECK (prix_vente >= 0),
    unite                   VARCHAR(50),
    image_principale        TEXT,
    est_actif               BOOLEAN NOT NULL DEFAULT TRUE,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_produit_categorie
        FOREIGN KEY (id_categorie) REFERENCES categorie_produit (id_categorie),
    CONSTRAINT fk_produit_marque
        FOREIGN KEY (id_marque) REFERENCES marque (id_marque),
    CONSTRAINT uq_produit_reference UNIQUE (reference),
    CONSTRAINT uq_produit_code_barres UNIQUE (code_barres)
);

CREATE INDEX idx_produit_categorie ON produit (id_categorie);
CREATE INDEX idx_produit_marque ON produit (id_marque);
CREATE INDEX idx_produit_actif ON produit (est_actif);
CREATE INDEX idx_produit_nom ON produit (nom);
