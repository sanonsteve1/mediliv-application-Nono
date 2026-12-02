CREATE TABLE ligne_panier (
    id_ligne_panier         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_panier               UUID NOT NULL,
    id_produit              UUID NOT NULL,
    quantite                INTEGER NOT NULL CHECK (quantite > 0),
    prix_unitaire           BIGINT NOT NULL CHECK (prix_unitaire >= 0),
    CONSTRAINT fk_ligne_panier_panier
        FOREIGN KEY (id_panier) REFERENCES panier (id_panier) ON DELETE CASCADE,
    CONSTRAINT fk_ligne_panier_produit
        FOREIGN KEY (id_produit) REFERENCES produit (id_produit),
    CONSTRAINT uq_ligne_panier_produit UNIQUE (id_panier, id_produit)
);

CREATE INDEX idx_ligne_panier ON ligne_panier (id_panier);
