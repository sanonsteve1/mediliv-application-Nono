-- Rattache la notification d'accueil au compte Steve (74064010).
-- est_envoyee reste faux : le premier jeton FCM déclenche l'envoi.
INSERT INTO notification_utilisateur (
    id_notification_utilisateur,
    id_notification,
    id_utilisateur,
    est_lue,
    est_envoyee
)
SELECT
    '97000000-0000-4000-8000-000000000012',
    '97000000-0000-4000-8000-000000000001',
    u.id_utilisateur,
    FALSE,
    FALSE
FROM utilisateur u
WHERE u.telephone = '74064010'
ON CONFLICT (id_notification, id_utilisateur) DO NOTHING;
