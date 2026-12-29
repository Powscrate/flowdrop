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
- `scripts/check.sh` : porte de qualité (`blood check`, `blood test`, `blood lint`).

### Non fait

- Découverte, réseau, transfert, chiffrement, interface : Phases 3 à 5.
- Vérification d'intégrité par morceau côté transfert : Phase 3.
- Windows et macOS : pas de lien configuré, non testés.
