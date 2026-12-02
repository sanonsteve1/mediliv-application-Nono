CREATE TABLE notification (
    id_notification         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    titre                   VARCHAR(150) NOT NULL,
    contenu                 TEXT NOT NULL,
    type_notification       VARCHAR(50) NOT NULL,
    reference_type          VARCHAR(50),
    reference_id            UUID,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_notification_type ON notification (type_notification);
CREATE INDEX idx_notification_date ON notification (date_creation);
