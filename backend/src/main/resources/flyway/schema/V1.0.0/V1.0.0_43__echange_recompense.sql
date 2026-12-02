CREATE TABLE echange_recompense (
    id_echange_recompense   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_compte_fidelite      UUID NOT NULL,
    id_recompense           UUID NOT NULL,
    id_transaction_fidelite UUID,
    points_utilises         INTEGER NOT NULL CHECK (points_utilises > 0),
    code_echange            VARCHAR(50) NOT NULL,
    statut                  VARCHAR(30) NOT NULL DEFAULT 'DISPONIBLE',
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_expiration         TIMESTAMPTZ,
    date_utilisation        TIMESTAMPTZ,
    CONSTRAINT fk_echange_compte
        FOREIGN KEY (id_compte_fidelite) REFERENCES compte_fidelite (id_compte_fidelite),
    CONSTRAINT fk_echange_recompense
        FOREIGN KEY (id_recompense) REFERENCES recompense (id_recompense),
    CONSTRAINT fk_echange_transaction
        FOREIGN KEY (id_transaction_fidelite) REFERENCES transaction_fidelite (id_transaction_fidelite),
    CONSTRAINT uq_echange_code UNIQUE (code_echange)
);

CREATE INDEX idx_echange_compte ON echange_recompense (id_compte_fidelite, statut);
