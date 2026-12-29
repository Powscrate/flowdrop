# Protocole réseau — conception

**Statut : conception, non implémentée.** Ce document fixe les décisions qui guident la Phase 3.
Il sera mis à jour quand le code existera. Les constantes citées sont dans `flowdrop.core.limits`.

## Découverte

- Annonce UDP en multicast `239.255.77.68`, port `53318`.
- L'annonce contient un identifiant d'appareil, un nom affiché, le port TCP du pair, et une
  version de protocole.
- Une annonce n'est **pas** une preuve d'identité. Elle sert uniquement à afficher l'appareil.
- Un appareil découvert n'est jamais approuvé automatiquement.

## Transport

- TCP, port de pair `53317`.
- TLS 1.2 ou plus récent. Le choix de la bibliothèque TLS dépend de la décision SHA-256 et TLS
  (voir docs/SECURITY.md).
- Épinglage de l'empreinte SHA-256 du certificat du pair, après appairage.

## Appairage

1. Les deux appareils affichent un code SAS à 6 chiffres, calculé sur les deux empreintes et les
   deux nonces (contexte `FLOWDROP-SAS-V1`).
2. L'utilisateur confirme que les codes sont identiques sur les deux écrans.
3. Le pair est enregistré avec son empreinte. Un changement d'empreinte bloque la connexion.

## Authentification par connexion

- Le serveur envoie un nonce aléatoire de 32 octets.
- Le client prouve la possession de sa clé par une signature ECDSA-SHA256 sur ce nonce, liée aux
  deux empreintes (contexte `FLOWDROP-AUTH-V1`).
- Un nonce n'est utilisable qu'une fois.

## Messages

- Les messages de contrôle sont du JSON, limités à 8 Mio (`MAX_JSON_BODY`).
- Les données de fichier sont des trames de morceaux, limitées à 16 Mio (`MAX_CHUNK_BYTES`).
- Les chemins distants respectent `security.paths` : au plus 32 segments, 1024 octets, aucun
  segment `..`, noms sûrs.
- Une demande contient au plus 10 000 éléments (`MAX_ITEMS`).

## Reprise

- Un transfert est découpé en morceaux de taille fixe (`core.chunks`). Taille par défaut 1 Mio ;
  elle grandit si le fichier dépasse 65 536 morceaux (`MAX_OFFER_CHUNKS`).
- Chaque morceau est vérifié par SHA-256 avant d'être écrit (`security.digest`). Le hachage de
  chaque morceau et du fichier entier est donné dans l'offre.
- Le fichier partiel est `<nom>.part`, renommé vers `<nom>` seulement quand le fichier entier
  correspond à son empreinte. Un nom déjà pris devient `nom (2)`, `nom (3)`, etc.
- Reprise : à l'offre, le récepteur relit le `.part`, hache chaque morceau et annonce ceux qui sont
  déjà corrects. L'émetteur n'envoie que les autres (`transfer.engine`).

## Transfert (format des trames, Phase 3)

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
accusés par morceau, progression et ETA côté transfert (les fonctions `core.progress` existent).

## Interface locale

- Le serveur de l'interface écoute sur `127.0.0.1:53380` uniquement.
- Aucune route ne doit être accessible depuis une autre machine.

## Temporisations

- Un code d'appairage expire après 300 secondes (`PAIR_TTL_SECS`).
