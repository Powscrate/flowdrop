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

### Phase 3 — Moteur de transfert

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

### Phase 4 — Application en ligne de commande et paquet Linux (0.1.0)

- `flowdrop.app` : point d'entrée (`entry` dans `package.blood`). Commandes `init`, `serve`,
  `pair <adresse>`, `send <adresse> <fichier>`, `peers`, `forget <nom>`, `version`, `help`.
- Appairage sur le réseau : port `53316`, TLS sans vérification de certificat, code SAS à 6 chiffres
  confirmé des deux côtés, certificat échangé dans la trame d'appairage et épinglé par empreinte.
  Une identité qui change pour un nom connu bloque l'appairage.
- Transferts sur le port `53317`, en mode TLS `Paired` (certificat client exigé).
- `security.private_file` : droits `0600` sur la clé privée et la configuration.
- `security.pem` : empreinte d'un certificat PEM (SHA-256 du DER), base64 décodé ; testé contre
  l'empreinte du certificat en direct.
- `security.tls_session.export_key` (export de clé TLS RFC 5705, label et contexte).
- `scripts/smoke.sh` : test de bout en bout en boucle locale (appairage, envoi, SHA-256 identique,
  appareil non appairé refusé). Les fichiers de test vont dans un dossier temporaire.
- `scripts/package.sh` : archive `flowdrop-<version>-linux-x86_64.tar.gz`, SHA-256 publié, refus d'un
  binaire avec `RUNPATH`.
- `docs/GUIDE_INSTALLATION.md` : installation et utilisation sur Linux Mint.
- Corrigé pendant les tests réels : le receveur n'écrivait pas faute de dossier de réception (créé
  au démarrage) ; un `read` sur l'entrée standard lisait plusieurs lignes d'un coup (désormais une
  ligne) ; le serveur en mode `Pairing` ne reçoit pas le certificat du client (remplacé par
  l'échange dans la trame).
- Lint : `unwired_export` désactivé dans `blood-lint.json` (raison documentée dans
  `docs/ARCHITECTURE.md`).

### Non fait

- Découverte automatique (UDP multicast), interface graphique, interface locale `127.0.0.1:53380`.
- Envoi de dossiers, parallélisme, progression affichée pendant le transfert.
- Délai d'expiration de l'appairage (`PAIR_TTL_SECS`).
- Windows et macOS : pas de lien configuré, non testés.
- Test sur Linux Mint : pas de machine Mint disponible pour ce développement.
- Chaîne de compilation release avec un vrai Clang 16+ : le build utilise un wrapper vers `zig cc`
  dans l'environnement de développement.
