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
  `Paired`), handshake, lecture et écriture, clé d'export pour le code SAS. Testé par handshake
  réel en boucle locale (voir Phase 3).
- `security.pairing` : code SAS à 6 chiffres, `sas_code` et `sas_display`.
- `security.trust` : magasin des appareils appairés (index, certificats, paquet de confiance
  reconstruit à chaque changement). Aucune confiance automatique.
- `scripts/check.sh` : porte de qualité (`blood check`, `blood test`, `blood lint`).

### Phase 3 — Moteur de transfert (en cours)

- `transfer.wire` : trames (kind, longueur, charge utile), offre, bitmap ; limites de taille avant lecture.
- `transfer.engine` : envoi et réception d'un fichier sur une session TLS. Hachage par morceau et
  du fichier entier, reprise depuis `<nom>.part`, refus des noms dangereux, des tailles hors
  limites et des morceaux qui ne correspondent pas à l'offre. Rien n'est écrit hors du dossier de
  réception.
- Tests réels en boucle locale (TCP + TLS, deux tâches) : fichier de 2 Mio + 100 octets intact,
  reprise avec seulement les morceaux manquants, nom `../` refusé, morceau corrompu refusé, offre
  au-dessus de la limite refusée, appairage avec un pair inconnu refusé, appairage entre deux
  appareils de confiance accepté. Une mutation (vérification par morceau désactivée) fait échouer
  le test correspondant.
- `security.tls_session` est maintenant exercé par ces tests (handshake réel, clé d'appairage
  identique des deux côtés).
- Corrigé : `SSL_CTX_set_min_proto_version` est une macro dans OpenSSL 3 ; l'appel réel est
  `SSL_CTX_ctrl` avec la commande 123.

### Non fait

- Découverte, réseau, transfert, chiffrement, interface : Phases 3 à 5.
- Windows et macOS : pas de lien configuré, non testés.
