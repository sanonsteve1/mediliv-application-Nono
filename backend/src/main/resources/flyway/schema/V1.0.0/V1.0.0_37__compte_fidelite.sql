CREATE TABLE compte_fidelite (
    id_compte_fidelite      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_utilisateur          UUID NOT NULL,
    id_programme_fidelite   UUID NOT NULL,
    id_niveau_fidelite      UUID,
    numero_membre           VARCHAR(50) NOT NULL,
    solde_points            INTEGER NOT NULL DEFAULT 0 CHECK (solde_points >= 0),
    points_en_attente       INTEGER NOT NULL DEFAULT 0 CHECK (points_en_attente >= 0),
    total_points_gagnes     INTEGER NOT NULL DEFAULT 0 CHECK (total_points_gagnes >= 0),
    total_points_utilises   INTEGER NOT NULL DEFAULT 0 CHECK (total_points_utilises >= 0),
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_compte_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    CONSTRAINT fk_compte_programme
        FOREIGN KEY (id_programme_fidelite) REFERENCES programme_fidelite (id_programme_fidelite),
    CONSTRAINT fk_compte_niveau
        FOREIGN KEY (id_niveau_fidelite) REFERENCES niveau_fidelite (id_niveau_fidelite),
    -- RG02 : un utilisateur ne possède qu'un compte fidélité par programme
    CONSTRAINT uq_compte_utilisateur_programme UNIQUE (id_utilisateur, id_programme_fidelite),
    CONSTRAINT uq_compte_numero_membre UNIQUE (numero_membre)
);

CREATE INDEX idx_compte_fidelite_utilisateur ON compte_fidelite (id_utilisateur);
