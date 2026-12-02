CREATE TABLE tentative_paiement (
    id_tentative            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_paiement             UUID NOT NULL,
    numero_tentative        INTEGER NOT NULL CHECK (numero_tentative > 0),
    reponse_prestataire     JSONB,
    statut                  VARCHAR(30) NOT NULL,
    date_tentative          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_tentative_paiement
        FOREIGN KEY (id_paiement) REFERENCES paiement (id_paiement) ON DELETE CASCADE,
    CONSTRAINT uq_tentative_paiement_numero UNIQUE (id_paiement, numero_tentative)
);

CREATE INDEX idx_tentative_paiement ON tentative_paiement (id_paiement);
