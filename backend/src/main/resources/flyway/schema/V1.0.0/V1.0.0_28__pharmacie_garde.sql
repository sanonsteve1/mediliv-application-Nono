CREATE TABLE pharmacie_garde (
    id_garde                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_pharmacie            UUID NOT NULL,
    date_debut              TIMESTAMPTZ NOT NULL,
    date_fin                TIMESTAMPTZ NOT NULL,
    source_information      VARCHAR(150),
    date_verification       TIMESTAMPTZ,
    statut_validation       VARCHAR(30) NOT NULL DEFAULT 'A_VERIFIER',
    commentaire             TEXT,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_garde_pharmacie
        FOREIGN KEY (id_pharmacie) REFERENCES pharmacie (id_pharmacie),
    CONSTRAINT ck_garde_periode CHECK (date_fin > date_debut)
);

CREATE INDEX idx_garde_pharmacie ON pharmacie_garde (id_pharmacie);
CREATE INDEX idx_garde_periode ON pharmacie_garde (date_debut, date_fin);
CREATE INDEX idx_garde_validation ON pharmacie_garde (statut_validation);
