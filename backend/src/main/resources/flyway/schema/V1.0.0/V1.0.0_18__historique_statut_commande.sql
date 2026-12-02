CREATE TABLE historique_statut_commande (
    id_historique           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_commande             UUID NOT NULL,
    ancien_statut           VARCHAR(40),
    nouveau_statut          VARCHAR(40) NOT NULL,
    commentaire             TEXT,
    id_utilisateur          UUID,
    date_changement         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_hist_statut_commande
        FOREIGN KEY (id_commande) REFERENCES commande (id_commande) ON DELETE CASCADE,
    CONSTRAINT fk_hist_statut_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur)
);

CREATE INDEX idx_hist_statut_commande ON historique_statut_commande (id_commande);
CREATE INDEX idx_hist_statut_date ON historique_statut_commande (date_changement);
