CREATE TABLE regle_fidelite (
    id_regle_fidelite       UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_programme_fidelite   UUID NOT NULL,
    montant_par_unite       BIGINT NOT NULL CHECK (montant_par_unite > 0),
    points_par_unite        INTEGER NOT NULL CHECK (points_par_unite > 0),
    seuil_echange_minimum   INTEGER NOT NULL DEFAULT 0 CHECK (seuil_echange_minimum >= 0),
    duree_validite_jours    INTEGER NOT NULL DEFAULT 365 CHECK (duree_validite_jours > 0),
    montant_commande_minimum BIGINT NOT NULL DEFAULT 0 CHECK (montant_commande_minimum >= 0),
    est_active              BOOLEAN NOT NULL DEFAULT TRUE,
    date_debut              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_fin                TIMESTAMPTZ,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_regle_programme
        FOREIGN KEY (id_programme_fidelite) REFERENCES programme_fidelite (id_programme_fidelite)
);

CREATE INDEX idx_regle_programme ON regle_fidelite (id_programme_fidelite, est_active);
