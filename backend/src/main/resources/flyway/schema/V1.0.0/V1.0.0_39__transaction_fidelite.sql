CREATE TABLE transaction_fidelite (
    id_transaction_fidelite UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_compte_fidelite      UUID NOT NULL,
    type_transaction        VARCHAR(30) NOT NULL,
    points                  INTEGER NOT NULL CHECK (points > 0),
    description             TEXT NOT NULL,
    reference               VARCHAR(100),
    statut                  VARCHAR(30) NOT NULL DEFAULT 'CONFIRMEE',
    date_expiration         TIMESTAMPTZ,
    cle_idempotence         VARCHAR(120) NOT NULL,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_transaction_compte
        FOREIGN KEY (id_compte_fidelite) REFERENCES compte_fidelite (id_compte_fidelite),
    -- RG16 : une transaction ne peut être comptabilisée deux fois
    CONSTRAINT uq_transaction_idempotence UNIQUE (cle_idempotence)
);

CREATE INDEX idx_transaction_compte ON transaction_fidelite (id_compte_fidelite);
CREATE INDEX idx_transaction_type ON transaction_fidelite (type_transaction);
CREATE INDEX idx_transaction_reference ON transaction_fidelite (reference);
CREATE INDEX idx_transaction_date ON transaction_fidelite (date_creation);
