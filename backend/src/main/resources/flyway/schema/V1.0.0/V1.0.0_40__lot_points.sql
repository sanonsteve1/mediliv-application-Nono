CREATE TABLE lot_points (
    id_lot_points           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_compte_fidelite      UUID NOT NULL,
    id_transaction_origine  UUID NOT NULL,
    points_initiaux         INTEGER NOT NULL CHECK (points_initiaux > 0),
    points_restants         INTEGER NOT NULL CHECK (points_restants >= 0),
    date_expiration         TIMESTAMPTZ,
    statut                  VARCHAR(30) NOT NULL DEFAULT 'ACTIF',
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_lot_compte
        FOREIGN KEY (id_compte_fidelite) REFERENCES compte_fidelite (id_compte_fidelite),
    CONSTRAINT fk_lot_transaction
        FOREIGN KEY (id_transaction_origine) REFERENCES transaction_fidelite (id_transaction_fidelite),
    CONSTRAINT ck_lot_points_restants CHECK (points_restants <= points_initiaux)
);

CREATE INDEX idx_lot_compte ON lot_points (id_compte_fidelite, statut);
CREATE INDEX idx_lot_expiration ON lot_points (date_expiration);
