CREATE TABLE appareil_utilisateur (
    id_appareil             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_utilisateur          UUID NOT NULL,
    jeton_notification      TEXT NOT NULL,
    type_appareil           VARCHAR(30) NOT NULL,
    est_actif               BOOLEAN NOT NULL DEFAULT TRUE,
    date_enregistrement     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_appareil_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    CONSTRAINT uq_appareil_jeton UNIQUE (jeton_notification)
);

CREATE INDEX idx_appareil_utilisateur ON appareil_utilisateur (id_utilisateur, est_actif);
