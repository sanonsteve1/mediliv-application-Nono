CREATE TABLE jeton_carte_fidelite (
    id_jeton_carte_fidelite UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_compte_fidelite      UUID NOT NULL,
    empreinte_jeton         VARCHAR(128) NOT NULL,
    date_emission           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_expiration         TIMESTAMPTZ NOT NULL,
    date_revocation         TIMESTAMPTZ,
    statut                  VARCHAR(30) NOT NULL DEFAULT 'ACTIF',
    CONSTRAINT fk_jeton_compte
        FOREIGN KEY (id_compte_fidelite) REFERENCES compte_fidelite (id_compte_fidelite) ON DELETE CASCADE,
    CONSTRAINT uq_jeton_empreinte UNIQUE (empreinte_jeton)
);

CREATE INDEX idx_jeton_compte ON jeton_carte_fidelite (id_compte_fidelite, statut);
