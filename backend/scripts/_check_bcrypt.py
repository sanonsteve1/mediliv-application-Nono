import bcrypt
h = b"$2a$10$/Iia0j3xMECzOwSnw4wzZ.OyZfvqpggk2mN9PtaWXVVUI.ppTynsW"
print(len(h), bcrypt.checkpw(b"Mediliv2026", h))
