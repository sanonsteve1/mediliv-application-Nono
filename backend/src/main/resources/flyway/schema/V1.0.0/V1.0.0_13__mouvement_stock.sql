CREATE TABLE mouvement_stock (
    id_mouvement            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_stock                UUID NOT NULL,
    type_mouvement          VARCHAR(30) NOT NULL,
    quantite                INTEGER NOT NULL CHECK (quantite > 0),
    reference               VARCHAR(100),
    motif                   TEXT,
    id_utilisateur          UUID,
    date_mouvement          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_mouvement_stock
        FOREIGN KEY (id_stock) REFERENCES stock_produit (id_stock),
    CONSTRAINT fk_mouvement_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur)
);

CREATE INDEX idx_mouvement_stock ON mouvement_stock (id_stock);
CREATE INDEX idx_mouvement_date ON mouvement_stock (date_mouvement);
CREATE INDEX idx_mouvement_type ON mouvement_stock (type_mouvement);
