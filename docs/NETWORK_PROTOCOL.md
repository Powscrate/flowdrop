# Protocole réseau

**Statut : implémenté en version 0.1.0 (CLI), sauf la découverte et l'interface locale.** Le
protocole de transfert (trames, reprise) est décrit plus bas. Les constantes sont dans
`flowdrop.core.limits`.

## Découverte

**Non implémentée en 0.1.0.** Prévu : annonce UDP en multicast `239.255.77.68`, port `53318`. Une
annonce ne sera jamais une preuve d'identité, et un appareil découvert ne sera jamais approuvé
automatiquement. En 0.1.0, l'utilisateur saisit l'adresse IP de l'autre appareil.

## Transport

- Transferts : TCP, port `53317`. Appairage : TCP, port `53316`.
- TLS 1.2 ou plus récent, via OpenSSL 3 (`security.tls`, `security.tls_session`).
- Les transferts n'ont lieu qu'en mode `Paired` : chaque côté exige le certificat du pair dans le
  paquet de confiance (`trusted.pem`). Pas de confiance automatique.

## Appairage (implémenté)

1. Une connexion TLS est ouverte sur le port `53316` sans vérification de certificat. Les deux côtés
   dérivent du même secret de session, par export TLS (label `FLOWDROP-PAIRING-SAS-V1`), et
   calculent le même code à 6 chiffres (`security.pairing`). Un intermédiaire obtient deux sessions
   distinctes, donc deux codes distincts.
2. Chaque utilisateur compare le code et confirme (`o`) ou refuse.
3. Chaque côté envoie une trame : verdict (`o` ou `n`), nom de l'appareil, certificat au format PEM.
   La confirmation des deux côtés est nécessaire.
4. Le certificat reçu est épinglé par son empreinte SHA-256 (sur le DER) et ajouté au magasin
   (`security.trust`). Le paquet de confiance est reconstruit.
5. Si un nom déjà connu revient avec une autre empreinte, l'appairage est bloqué (« identité
   changée »). Il faut oublier l'appareil d'abord (`flowdrop forget`).

Format de la trame d'appairage : verdict `u8`, puis nom (`longueur u16` big-endian, octets), puis
certificat PEM (`longueur u16`, octets). Le nom est limité à `MAX_NAME_BYTES`, le PEM à 8 Kio.

## Authentification des transferts

Le TLS mutuel remplace l'authentification par nonce prévue dans la conception initiale : le serveur
exige un certificat présent dans le paquet de confiance, et le client vérifie celui du serveur. Cette
conception initiale (nonce ECDSA séparé) n'est pas implémentée, elle était redondante avec le TLS
mutuel.

## Messages de contrôle

Les messages de contrôle des transferts sont binaires (voir « Transfert »). Les messages en JSON
sont prévus pour une version ultérieure ; leur taille est limitée à 8 Mio (`MAX_JSON_BODY`).
Les données de fichier sont des trames de morceaux, limitées à 16 Mio (`MAX_CHUNK_BYTES`).
Les chemins distants respectent `security.paths` : au plus 32 segments, 1024 octets, aucun
segment `..`, noms sûrs.

## Reprise

- Un transfert est découpé en morceaux de taille fixe (`core.chunks`). Taille par défaut 1 Mio ;
  elle grandit si le fichier dépasse 65 536 morceaux (`MAX_OFFER_CHUNKS`).
- Chaque morceau est vérifié par SHA-256 avant d'être écrit (`security.digest`). Le hachage de
  chaque morceau et du fichier entier est donné dans l'offre.
- Le fichier partiel est `<nom>.part`, renommé vers `<nom>` seulement quand le fichier entier
  correspond à son empreinte. Un nom déjà pris devient `nom (2)`, `nom (3)`, etc.
- Reprise : à l'offre, le récepteur relit le `.part`, hache chaque morceau et annonce ceux qui sont
  déjà corrects. L'émetteur n'envoie que les autres (`transfer.engine`).

## Transfert (format des trames)

Ce format est binaire. Il ne suit pas la règle « contrôle en JSON » : c'est un choix de la
Phase 3, à réviser si les messages de contrôle deviennent JSON.

Trame : `kind: u8`, `longueur: u32` (big-endian, octets de charge utile seulement), charge utile.
Longueur refusée au-delà de `MAX_FRAME_BYTES` avant lecture.

| Kind | Sens | Charge utile |
|---|---|---|
| 1 `OFFER` | émetteur → récepteur | `nom_len u32`, `nom`, `taille u64`, `morceau u32`, `sha256 du fichier [32]`, `n u32`, `n × sha256 du morceau [32]` |
| 2 `ACCEPT` | récepteur → émetteur | bitmap : bit `i` (octet `i/8`, bit `i%8`) à 1 si le morceau `i` est déjà correct |
| 3 `REJECT` | récepteur → émetteur | motif en texte (« unsafe file name », « file too large », …) |
| 4 `CHUNK` | émetteur → récepteur | `index u32`, octets du morceau |
| 5 `FINISH` | émetteur → récepteur | vide |
| 6 `RESULT` | récepteur → émetteur | `statut u8` (0 ok, 1 hachage, 2 morceaux manquants, 3 E/S), `octets u64` |

Déroulement : OFFER → ACCEPT (ou REJECT) → CHUNK pour chaque morceau manquant → FINISH → RESULT.

Vérifications du récepteur, avant toute écriture : nom sûr (`security.names.is_safe_name`), taille
≤ limite configurée (`max_file_bytes`) et ≤ `MAX_FILE_BYTES`, taille de morceau dans les bornes,
nombre de morceaux cohérent avec la taille, nombre d'empreintes ≤ `MAX_OFFER_CHUNKS`. Chaque
morceau reçu : index dans les bornes, longueur exacte, empreinte égale à celle de l'offre. Enfin,
empreinte du fichier entier avant le renommage.

Non fait : plusieurs flux parallèles (`parallel_streams` de la configuration n'est pas utilisé),
accusés par morceau, progression et ETA affichés à l'écran (les fonctions `core.progress` existent).

## Interface locale

**Non implémentée en 0.1.0.** La CLI remplace l'interface. Prévu : serveur sur `127.0.0.1:53380`
uniquement, sans route accessible depuis une autre machine.

## Temporisations

- Un code d'appairage expire après 300 secondes (`PAIR_TTL_SECS`). En 0.1.0, la connexion d'appairage
  attend la réponse de l'utilisateur sans délai maximum : c'est à compléter.
