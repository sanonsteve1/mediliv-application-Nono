CREATE TABLE personnel_pharmacie (
    id_personnel            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_utilisateur          UUID NOT NULL,
    id_pharmacie            UUID NOT NULL,
    id_point_vente          UUID,
    fonction                VARCHAR(100) NOT NULL,
    statut                  VARCHAR(30) NOT NULL DEFAULT 'ACTIF',
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_personnel_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    CONSTRAINT fk_personnel_pharmacie
        FOREIGN KEY (id_pharmacie) REFERENCES pharmacie (id_pharmacie),
    CONSTRAINT fk_personnel_point_vente
        FOREIGN KEY (id_point_vente) REFERENCES point_vente (id_point_vente),
    CONSTRAINT uq_personnel_utilisateur_pharmacie UNIQUE (id_utilisateur, id_pharmacie)
);

CREATE INDEX idx_personnel_pharmacie ON personnel_pharmacie (id_pharmacie);
