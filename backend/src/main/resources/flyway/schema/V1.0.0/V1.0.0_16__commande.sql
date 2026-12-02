CREATE TABLE commande (
    id_commande             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    numero_commande         VARCHAR(50) NOT NULL,
    id_utilisateur          UUID NOT NULL,
    id_adresse              UUID,
    id_point_vente          UUID,
    date_commande           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    sous_total              BIGINT NOT NULL DEFAULT 0 CHECK (sous_total >= 0),
    montant_reduction       BIGINT NOT NULL DEFAULT 0 CHECK (montant_reduction >= 0),
    frais_livraison         BIGINT NOT NULL DEFAULT 0 CHECK (frais_livraison >= 0),
    montant_total           BIGINT NOT NULL DEFAULT 0 CHECK (montant_total >= 0),
    mode_reception          VARCHAR(30) NOT NULL,
    statut_commande         VARCHAR(40) NOT NULL DEFAULT 'EN_ATTENTE',
    commentaire             TEXT,
    CONSTRAINT fk_commande_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    CONSTRAINT fk_commande_adresse
        FOREIGN KEY (id_adresse) REFERENCES adresse_utilisateur (id_adresse),
    CONSTRAINT fk_commande_point_vente
        FOREIGN KEY (id_point_vente) REFERENCES point_vente (id_point_vente),
    CONSTRAINT uq_commande_numero UNIQUE (numero_commande)
);

CREATE INDEX idx_commande_utilisateur ON commande (id_utilisateur);
CREATE INDEX idx_commande_statut ON commande (statut_commande);
CREATE INDEX idx_commande_date ON commande (date_commande);
