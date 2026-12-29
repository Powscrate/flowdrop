# Changelog

Toutes les modifications notables sont documentées ici.
Format inspiré de Keep a Changelog ; versions SemVer.

## [Unreleased]

### Phase 2 — Foundation (en Blood)

- Paquet `flowdrop` (Blood, `package.blood`), tests dans des fichiers `*_tests.blood`.
- `core` : limites de protocole et de ressources (`limits`), formatage des tailles (`size`),
  progression et ETA (`progress`), découpage en morceaux (`chunks`).
- `security` : règles de nom de fichier sûr, y compris noms réservés Windows et séparateurs
  (`names`) ; validation des chemins distants avec profondeur, longueur et anti-traversée (`paths`).
- `config` : valeurs par défaut sûres, validation champ par champ, JSON, lecture et écriture
  sur disque (`config`, `store`).
- `logging` : niveaux, filtre, format de ligne (`log`). Pas de secrets dans les messages.
- `security.digest` : SHA-256 via OpenSSL `libcrypto` (EVP, FFI), Linux. Hachage incrémental
  (`Sha256Stream`), hachage de fichier en flux (`sha256_file`). Vérifié par vecteurs NIST, un
  fichier de 3 Mio et `sha256sum`.
- Licence MIT (`LICENSE`).
- `security.tls` : identité locale (clé P-256 et certificat auto-signé de 10 ans, empreinte SHA-256),
  via OpenSSL `libssl` (FFI). Testé : création, PEM, empreintes distinctes.
- `security.tls_session` : contextes client et serveur, deux modes de confiance (`Pairing`,
  `Paired`), handshake, lecture et écriture, clé d'export pour le code SAS. **Non testé par un
  handshake réel** : à couvrir en boucle locale avec le transfert (Phase 3).
- `security.pairing` : code SAS à 6 chiffres, `sas_code` et `sas_display`.
- `security.trust` : magasin des appareils appairés (index, certificats, paquet de confiance
  reconstruit à chaque changement). Aucune confiance automatique.
- `scripts/check.sh` : porte de qualité (`blood check`, `blood test`, `blood lint`).

### Non fait

- Découverte, réseau, transfert, chiffrement, interface : Phases 3 à 5.
- Vérification d'intégrité par morceau côté transfert : Phase 3.
- Windows et macOS : pas de lien configuré, non testés.
