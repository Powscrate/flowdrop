# Sécurité — modèle de menace

Ce document décrit les menaces, les règles appliquées et ce qui reste à faire. Il est tenu à jour
à chaque phase. **Statut : brouillon, Phase 2.** Aucune protection réseau n'existe encore, donc
aucun comportement réseau n'est sûr à ce stade.

## Actifs

- Fichiers de l'utilisateur, sur l'appareil émetteur et récepteur.
- Liste des appareils appairés et leurs empreintes.
- Configuration locale.

## Acteurs et menaces

| Menace | Exemple | Mesure | État |
|---|---|---|---|
| Traversée de chemin | Un pair envoie `../../.bashrc` | Chaque segment est un nom sûr, `..` refusé, chemin absolu refusé (`security.paths`) | fait, testé |
| Nom dangereux | `CON`, `a:b`, `x/y`, `name.` | Règles de nom sûr (`security.names`) | fait, testé |
| Nom trop long | Nom de 10 Mo | Limite de 200 octets par nom, 1024 par chemin, 32 segments | fait, testé |
| Entrée JSON piégée | Configuration corrompue ou hostile | Décodage typé, validation champ par champ (`config.parse`) | fait, testé |
| Lien symbolique à la réception | Un `nom.part` existant est un lien vers `/etc` | Ouverture en `ReadWriteCreateNoFollow` ; testé (le lien est refusé, la cible reste intacte). Le dossier de réception lui-même n'est pas protégé contre un lien posé par un autre processus | fait (Linux) |
| Appareil usurpé | Un faux appareil se fait passer pour un appairé | Mode `Paired` : certificat du pair obligatoire dans le paquet de confiance ; testé (pair inconnu refusé des deux côtés). SAS, UI et alerte sur empreinte changée : à faire | partiel |
| Appareil découvert approuvé automatiquement | Un pair annonce un nom connu | Aucune confiance automatique. `auto_accept` est faux par défaut | règle en place dans la configuration ; logique à faire |
| Exécution du fichier reçu | Un script est lancé à la réception | Aucune ouverture automatique, jamais | règle de conception |
| Dépassement mémoire | Un pair envoie une trame de 4 Go | Limites `MAX_JSON_BODY` (8 Mio) et `MAX_CHUNK_BYTES` (16 Mio) | constantes définies, non appliquées au réseau |
| Fuite de secrets dans les journaux | Code d'appairage écrit dans un log | Convention : pas de secret dans `msg` (`logging.log`) | convention, pas de filtre automatique |
| Intégrité des données | Morceau corrompu ou modifié | SHA-256 par morceau et du fichier entier (`security.digest`), refus au premier morceau faux ; testé | fait (Linux) |

## Règles de conception

1. Pas de cryptographie maison. Seules des bibliothèques éprouvées sont utilisées.
2. `std.crypto` et `pkg/tls` de Blood ne sont pas utilisés pour la sécurité : ils sont explicitement
   marqués « pré-alpha, non audités » dans leur code source.
3. Aucune confiance automatique envers un appareil découvert. Un appareil connu dont l'empreinte
   change passe en état `identity_changed` et est bloqué jusqu'à une nouvelle validation.
4. Les fichiers reçus ne sont jamais ouverts ni exécutés automatiquement.
5. Tout fichier est lu et écrit en flux. Un fichier n'est jamais chargé entièrement en mémoire
   pour être transféré.
6. Le moteur réseau n'expose qu'un port de pair (53317) et un port UI en boucle locale (53380,
   127.0.0.1 uniquement).

## Hachage SHA-256 : décision

Décision (validée par délégation du propriétaire du projet) : **SHA-256 via OpenSSL `libcrypto`
(API EVP), lié par FFI**, sur Linux seulement pour l'instant.

- `std.crypto.sha256` de Blood est exclu : il est marqué « EARLY PRE-ALPHA et UNAUDITED ».
- Pas d'implémentation maison.
- Module : `security.digest` (`Sha256Stream`, `sha256`, `sha256_file`). Il lit les fichiers en
  flux par morceaux, sans les charger entièrement.
- Vérification : vecteurs NIST (vide, « abc », 448 bits, un million de `a`), découpage en
  plusieurs `update`, fichier de 3 145 745 octets lu en morceaux de 64 KiB et de 1 000 octets,
  comparé à `sha256sum` et à Python `hashlib`. Tous ces tests passent en natif.
- Version testée : OpenSSL 3.0.20 (Debian 12). Une modification du test sur un seul caractère fait
  échouer le test, ce qui prouve qu'il compare réellement.
- Dépendance native : `libcrypto` et `libssl` au moment du lien. Il faut le paquet de développement
  (`libssl-dev`), qui fournit les liens `libcrypto.so` et `libssl.so`. Windows et macOS ne sont pas configurés : le
  lien échouera sur ces systèmes tant qu'ils ne seront pas ajoutés et testés.

## Hors périmètre

- Chiffrement au repos des fichiers reçus.
- Protection contre un appareil déjà appairé qui devient malveillant.
- Sécurité d'un système d'exploitation compromis.

## Version 0.1.0 : contrôles en place

- Clé privée et configuration : droits `0600` (propriétaire seulement), posés après création.
- Appairage : code SAS dérivé de la session TLS. Confirmation des deux côtés. Certificat épinglé par
  son empreinte. Une identité qui change pour un nom connu bloque l'appairage.
- Transferts : TLS mode `Paired`, certificat client exigé, paquet de confiance reconstruit à chaque
  changement. Un appareil non appairé est refusé avant toute écriture.
- Réception : nom sûr, taille limitée (`max_file_bytes`), `.part` ouvert sans suivre les liens
  symboliques, aucune écriture hors du dossier de réception, empreinte par morceau et du fichier.
- Binaire de release : aucun chemin de recherche de bibliothèques (`RUNPATH`) ; `scripts/package.sh`
  refuse de paqueter un binaire qui en contient un. Une bibliothèque plantée dans `/tmp` ne peut donc
  pas être chargée.
- Journaux : pas de code d'appairage, pas de clé, pas de contenu de fichier.

Conséquences à connaître : pendant `flowdrop serve`, le port d'appairage accepte des connexions de
tout le réseau local. Un tiers peut déclencher une demande de confirmation, mais ne peut pas
appairer sans que le code soit identique et confirmé des deux côtés. Le délai de 300 secondes
(`PAIR_TTL_SECS`) n'est pas encore appliqué.

## Limites connues

- Blood est pré-alpha, sans compatibilité ascendante avant 1.0. Le compilateur utilisé est la
  release v0.0.26.
- L'analyse d'ownership de Blood a des lacunes connues (`.github/SECURITY.md` du dépôt Blood).
- Les tests de Phase 2 valident la logique pure et les écritures dans un dossier temporaire. Ils ne
  valident pas le comportement réseau.
- Le réseau est testé en boucle locale (127.0.0.1) et par `scripts/smoke.sh`. Aucun test sur deux
  machines réelles, ni sur Linux Mint.
- Le protocole d'appairage et de transfert n'a pas fait l'objet d'un audit externe.
