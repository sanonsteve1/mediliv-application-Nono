CREATE TABLE panier (
    id_panier               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_utilisateur          UUID NOT NULL,
    statut                  VARCHAR(30) NOT NULL DEFAULT 'EN_COURS',
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_panier_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur)
);

CREATE INDEX idx_panier_utilisateur ON panier (id_utilisateur);
CREATE INDEX idx_panier_statut ON panier (statut);
