CREATE TABLE rendez_vous (
    id_rendez_vous          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    numero_rendez_vous      VARCHAR(50) NOT NULL,
    id_utilisateur          UUID NOT NULL,
    id_specialiste          UUID NOT NULL,
    date_rendez_vous        DATE NOT NULL,
    heure_debut             TIME NOT NULL,
    heure_fin               TIME NOT NULL,
    motif                   TEXT,
    mode_consultation       VARCHAR(30) NOT NULL DEFAULT 'PRESENTIEL',
    statut                  VARCHAR(40) NOT NULL DEFAULT 'EN_ATTENTE',
    montant                 BIGINT CHECK (montant IS NULL OR montant >= 0),
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_modification       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_rdv_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    CONSTRAINT fk_rdv_specialiste
        FOREIGN KEY (id_specialiste) REFERENCES specialiste (id_specialiste),
    CONSTRAINT uq_rendez_vous_numero UNIQUE (numero_rendez_vous),
    CONSTRAINT ck_rdv_horaires CHECK (heure_fin > heure_debut),
    -- RG12 : un créneau confirmé ne peut pas être réservé deux fois
    CONSTRAINT uq_rdv_creneau_specialiste
        UNIQUE (id_specialiste, date_rendez_vous, heure_debut)
);

CREATE INDEX idx_rdv_utilisateur ON rendez_vous (id_utilisateur);
CREATE INDEX idx_rdv_specialiste ON rendez_vous (id_specialiste);
CREATE INDEX idx_rdv_date ON rendez_vous (date_rendez_vous);
CREATE INDEX idx_rdv_statut ON rendez_vous (statut);
