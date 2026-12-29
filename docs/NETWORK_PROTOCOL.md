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

- Un transfert est découpé en morceaux de taille fixe (`core.chunks`).
- Chaque morceau reçu est vérifié avant d'être compté comme reçu, avec SHA-256 (`security.digest`).
  Le hachage existe ; l'intégration au protocole reste à faire.
- Le fichier partiel est écrit dans un fichier temporaire isolé, renommé seulement quand il est
  complet et vérifié.

## Interface locale

- Le serveur de l'interface écoute sur `127.0.0.1:53380` uniquement.
- Aucune route ne doit être accessible depuis une autre machine.

## Temporisations

- Un code d'appairage expire après 300 secondes (`PAIR_TTL_SECS`).
