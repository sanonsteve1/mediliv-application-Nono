CREATE TABLE suivi_livraison (
    id_suivi                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_livraison            UUID NOT NULL,
    statut                  VARCHAR(40) NOT NULL,
    coordonnees             GEOGRAPHY(POINT, 4326),
    commentaire             TEXT,
    date_suivi              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_suivi_livraison
        FOREIGN KEY (id_livraison) REFERENCES livraison (id_livraison) ON DELETE CASCADE
);

CREATE INDEX idx_suivi_livraison ON suivi_livraison (id_livraison);
CREATE INDEX idx_suivi_date ON suivi_livraison (date_suivi);
