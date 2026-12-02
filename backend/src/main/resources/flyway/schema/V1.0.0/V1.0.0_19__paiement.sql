CREATE TABLE paiement (
    id_paiement             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_commande             UUID NOT NULL,
    reference_paiement      VARCHAR(100) NOT NULL,
    mode_paiement           VARCHAR(30) NOT NULL,
    montant                 BIGINT NOT NULL CHECK (montant >= 0),
    statut                  VARCHAR(40) NOT NULL DEFAULT 'EN_ATTENTE',
    date_paiement           TIMESTAMPTZ,
    reference_externe       VARCHAR(150),
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_paiement_commande
        FOREIGN KEY (id_commande) REFERENCES commande (id_commande),
    CONSTRAINT uq_paiement_reference UNIQUE (reference_paiement)
);

CREATE INDEX idx_paiement_commande ON paiement (id_commande);
CREATE INDEX idx_paiement_statut ON paiement (statut);
