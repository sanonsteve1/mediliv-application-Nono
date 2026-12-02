CREATE TABLE ligne_commande (
    id_ligne_commande       UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_commande             UUID NOT NULL,
    id_produit              UUID NOT NULL,
    designation_produit     VARCHAR(200) NOT NULL,
    quantite                INTEGER NOT NULL CHECK (quantite > 0),
    prix_unitaire           BIGINT NOT NULL CHECK (prix_unitaire >= 0),
    montant_ligne           BIGINT NOT NULL CHECK (montant_ligne >= 0),
    CONSTRAINT fk_ligne_commande_commande
        FOREIGN KEY (id_commande) REFERENCES commande (id_commande) ON DELETE CASCADE,
    CONSTRAINT fk_ligne_commande_produit
        FOREIGN KEY (id_produit) REFERENCES produit (id_produit)
);

CREATE INDEX idx_ligne_commande ON ligne_commande (id_commande);
