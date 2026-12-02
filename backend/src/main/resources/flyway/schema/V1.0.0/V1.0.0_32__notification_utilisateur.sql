CREATE TABLE notification_utilisateur (
    id_notification_utilisateur UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_notification         UUID NOT NULL,
    id_utilisateur          UUID NOT NULL,
    est_lue                 BOOLEAN NOT NULL DEFAULT FALSE,
    date_lecture            TIMESTAMPTZ,
    est_envoyee             BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_notif_utilisateur_notification
        FOREIGN KEY (id_notification) REFERENCES notification (id_notification) ON DELETE CASCADE,
    CONSTRAINT fk_notif_utilisateur_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    CONSTRAINT uq_notification_destinataire UNIQUE (id_notification, id_utilisateur)
);

CREATE INDEX idx_notif_utilisateur ON notification_utilisateur (id_utilisateur, est_lue);
