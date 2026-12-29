# FlowDrop

> Files should flow.

FlowDrop est une application de transfert de fichiers pour le réseau local (LAN). Elle fonctionne
sans compte, sans publicité, sans serveur cloud, et sans accès Internet.

**Statut : version de test 0.1.0 (CLI, Linux).** Appairage par code, transferts TLS sur le réseau
local, reprise et vérification SHA-256 par morceau. Pas encore d'interface graphique ni de découverte
automatique : il faut saisir l'adresse IP de l'autre appareil.

- Installation et utilisation sur Linux Mint : [docs/GUIDE_INSTALLATION.md](docs/GUIDE_INSTALLATION.md).
- Construire l'archive Linux : `scripts/package.sh` (sortie dans `dist/`, ignoré par Git).

## Langage et outils

- Langage principal : **Blood** (v0.0.26, pré-alpha), release officielle `anomalyco/blood`.
- Commandes : `blood check`, `blood test`, `blood lint`, ou `scripts/check.sh` pour les trois.
- Environnement de test utilisé : Debian 12 x86_64. Aucune autre plateforme n'a été testée.
- Compilation native : Blood demande un compilateur C (Clang 16 ou plus). Sur la machine de test,
  Clang étant absent, un wrapper vers `zig cc` (ziglang 0.17.1) a servi de substitut. Ce n'est pas
  une chaîne officielle. Une version publiable exigera un vrai Clang 16+.

Dépendances natives :
- OpenSSL `libcrypto` et `libssl` 3, Linux, via FFI (SHA-256, TLS, certificats). Installer `libssl-dev`
  (Debian/Ubuntu). Sans ce paquet, le lien échoue (« unable to find dynamic system library crypto »).
  Si seuls `libcrypto.so.3` et `libssl.so.3` sont installés (pas de `-dev`), créer les liens
  `libcrypto.so` et `libssl.so` vers eux.
- `scripts/gen_ffi_symbols.py` régénère la liste `ffi.symbols` de `package.blood` à partir des
  `extern service`. Le lancer après toute nouvelle fonction C.

## Documentation

| Document | Contenu | État |
|---|---|---|
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Modules et dépendances | à jour pour la Phase 2 |
| [docs/SECURITY.md](docs/SECURITY.md) | Modèle de menace et règles | à jour pour la Phase 2 |
| [docs/NETWORK_PROTOCOL.md](docs/NETWORK_PROTOCOL.md) | Protocole LAN | implémenté, sauf découverte et interface |
| [docs/GUIDE_INSTALLATION.md](docs/GUIDE_INSTALLATION.md) | Installation et utilisation (Linux) | à jour pour 0.1.0 |
| [CHANGELOG.md](CHANGELOG.md) | Historique | à jour |

Licence : MIT, voir [LICENSE](LICENSE).

Documents encore à écrire : CONTRIBUTING.

## Vérifier le code

```sh
scripts/check.sh
```

Le script exécute `blood check`, `blood test` puis `blood lint`. Aucun test n'est marqué réussi sans
avoir été exécuté.

Test de bout en bout (deux maisons isolées, appairage, envoi, comparaison SHA-256) :

```sh
blood build -o /tmp/flowdrop && FD_BIN=/tmp/flowdrop sh scripts/smoke.sh
```
