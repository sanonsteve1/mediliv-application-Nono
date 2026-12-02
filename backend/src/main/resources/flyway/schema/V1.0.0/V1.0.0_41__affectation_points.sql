CREATE TABLE affectation_points (
    id_affectation_points   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_lot_points           UUID NOT NULL,
    id_transaction_debit    UUID NOT NULL,
    points_affectes         INTEGER NOT NULL CHECK (points_affectes > 0),
    date_affectation        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_affectation_lot
        FOREIGN KEY (id_lot_points) REFERENCES lot_points (id_lot_points),
    CONSTRAINT fk_affectation_transaction
        FOREIGN KEY (id_transaction_debit) REFERENCES transaction_fidelite (id_transaction_fidelite)
);

CREATE INDEX idx_affectation_lot ON affectation_points (id_lot_points);
CREATE INDEX idx_affectation_transaction ON affectation_points (id_transaction_debit);
