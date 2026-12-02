CREATE TABLE livraison (
    id_livraison            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_commande             UUID NOT NULL,
    nom_livreur             VARCHAR(150),
    telephone_livreur       VARCHAR(20),
    adresse_livraison       TEXT NOT NULL,
    coordonnees_destination GEOGRAPHY(POINT, 4326),
    frais                   BIGINT NOT NULL DEFAULT 0 CHECK (frais >= 0),
    statut_livraison        VARCHAR(40) NOT NULL DEFAULT 'EN_PREPARATION',
    date_prise_en_charge    TIMESTAMPTZ,
    date_livraison          TIMESTAMPTZ,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_livraison_commande
        FOREIGN KEY (id_commande) REFERENCES commande (id_commande),
    CONSTRAINT uq_livraison_commande UNIQUE (id_commande)
);

CREATE INDEX idx_livraison_statut ON livraison (statut_livraison);
CREATE INDEX idx_livraison_destination ON livraison USING GIST (coordonnees_destination);
