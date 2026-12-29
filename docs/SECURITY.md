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
| Lien symbolique à la réception | Un fichier existant est un lien vers `/etc` | À vérifier à l'écriture (Phase 3) | à faire |
| Appareil usurpé | Un faux appareil se fait passer pour un appairé | Appairage explicite, empreinte épinglée, SAS à 6 chiffres | à faire (Phase 3) |
| Appareil découvert approuvé automatiquement | Un pair annonce un nom connu | Aucune confiance automatique. `auto_accept` est faux par défaut | règle en place dans la configuration ; logique à faire |
| Exécution du fichier reçu | Un script est lancé à la réception | Aucune ouverture automatique, jamais | règle de conception |
| Dépassement mémoire | Un pair envoie une trame de 4 Go | Limites `MAX_JSON_BODY` (8 Mio) et `MAX_CHUNK_BYTES` (16 Mio) | constantes définies, non appliquées au réseau |
| Fuite de secrets dans les journaux | Code d'appairage écrit dans un log | Convention : pas de secret dans `msg` (`logging.log`) | convention, pas de filtre automatique |
| Intégrité des données | Morceau corrompu ou modifié | SHA-256 par fichier et par morceau | **bloqué** (voir ci-dessous) |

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

## Hachage SHA-256 : décision en attente

La vérification d'intégrité demande SHA-256. Le seul SHA-256 disponible dans la stdlib Blood
(`std.crypto.sha256`) est marqué « EARLY PRE-ALPHA et UNAUDITED ». Il est donc exclu du chemin de
sécurité. Options à valider avec le propriétaire du projet :
- A. Lier une bibliothèque C éprouvée (OpenSSL `libcrypto`, via FFI), au prix d'une dépendance native
  et d'une liaison par plateforme.
- B. Attendre un SHA-256 audité dans la stdlib Blood.
- C. Utiliser `std.crypto.sha256` pour la seule détection accidentelle de corruption, sans valeur de
  sécurité, et le documenter ainsi.

Tant que ce point n'est pas tranché, la vérification d'intégrité n'est pas implémentée.

## Hors périmètre

- Chiffrement au repos des fichiers reçus.
- Protection contre un appareil déjà appairé qui devient malveillant.
- Sécurité d'un système d'exploitation compromis.

## Limites connues

- Blood est pré-alpha, sans compatibilité ascendante avant 1.0. Le compilateur utilisé est la
  release v0.0.26.
- L'analyse d'ownership de Blood a des lacunes connues (`.github/SECURITY.md` du dépôt Blood).
- Les tests de Phase 2 valident la logique pure et les écritures dans un dossier temporaire. Ils ne
  valident pas le comportement réseau.
