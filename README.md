# FlowDrop

> Files should flow.

FlowDrop est une application de transfert de fichiers pour le réseau local (LAN). Elle fonctionne
sans compte, sans publicité, sans serveur cloud, et sans accès Internet.

**Statut : Phase 2 (Foundation), en cours.** Le code en place est un socle (règles, limites,
configuration, journalisation, hachage SHA-256 via OpenSSL). Il n'y a encore ni découverte, ni réseau,
ni transfert, ni interface.
Rien ici n'est livrable à un utilisateur final.

## Langage et outils

- Langage principal : **Blood** (v0.0.26, pré-alpha), release officielle `anomalyco/blood`.
- Commandes : `blood check`, `blood test`, `blood lint`, ou `scripts/check.sh` pour les trois.
- Environnement de test utilisé : Debian 12 x86_64. Aucune autre plateforme n'a été testée.
- Compilation native : Blood demande un compilateur C (Clang 16 ou plus). Sur la machine de test,
  Clang étant absent, un wrapper vers `zig cc` (ziglang 0.17.1) a servi de substitut. Ce n'est pas
  une chaîne officielle. Une version publiable exigera un vrai Clang 16+ (voir
  docs/GUIDE_INSTALLATION.md, à écrire).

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
| [docs/NETWORK_PROTOCOL.md](docs/NETWORK_PROTOCOL.md) | Protocole LAN | conception, non implémentée |
| [CHANGELOG.md](CHANGELOG.md) | Historique | à jour |

Licence : MIT, voir [LICENSE](LICENSE).

Documents encore à écrire (Phases 5 et 6) : GUIDE_INSTALLATION, CONTRIBUTING.

## Vérifier le code

```sh
scripts/check.sh
```

Le script exécute `blood check`, `blood test` puis `blood lint`. Aucun test n'est marqué réussi sans
avoir été exécuté.
