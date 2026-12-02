CREATE TABLE stock_produit (
    id_stock                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_produit              UUID NOT NULL,
    id_point_vente          UUID NOT NULL,
    quantite_disponible     INTEGER NOT NULL DEFAULT 0 CHECK (quantite_disponible >= 0),
    quantite_reservee       INTEGER NOT NULL DEFAULT 0 CHECK (quantite_reservee >= 0),
    seuil_alerte            INTEGER NOT NULL DEFAULT 0 CHECK (seuil_alerte >= 0),
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_stock_produit
        FOREIGN KEY (id_produit) REFERENCES produit (id_produit),
    CONSTRAINT fk_stock_point_vente
        FOREIGN KEY (id_point_vente) REFERENCES point_vente (id_point_vente),
    CONSTRAINT uq_stock_produit_point_vente UNIQUE (id_produit, id_point_vente)
);

CREATE INDEX idx_stock_point_vente ON stock_produit (id_point_vente);
CREATE INDEX idx_stock_alerte ON stock_produit (seuil_alerte, quantite_disponible);
