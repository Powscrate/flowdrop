# Architecture

FlowDrop est un paquet Blood unique (`package.blood`). Les modules sont des sous-dossiers, et chaque
dossier correspond à un espace de noms (`flowdrop.<dossier>`).

## Modules et état (Phase 2)

| Module | Espace de noms | Fichiers | État |
|---|---|---|---|
| Core Engine | `flowdrop.core` | `limits`, `size`, `progress`, `chunks` | fait, testé |
| Security Layer | `flowdrop.security` | `names`, `paths`, `digest` | fait, testé (Linux) |
| Configuration | `flowdrop.config` | `config`, `store` | fait, testé |
| Logging | `flowdrop.logging` | `log` | fait, testé |
| Network Engine | `flowdrop.net` | — | Phase 3 |
| Device Discovery | `flowdrop.discovery` | — | Phase 3 |
| Transfer Engine | `flowdrop.transfer` | `wire`, `engine` | Phase 3 en cours : moteur testé en boucle locale TCP+TLS ; parallélisme et progression à faire |
| Update System | `flowdrop.update` | — | Phase 6 |
| Desktop UI | `flowdrop.ui` | — | Phase 4 |

Les modules « à faire » n'existent pas dans le dépôt. Ils ne sont pas stubés.

## Règles de dépendances

- `core` ne dépend de rien d'autre que la stdlib de Blood.
- `security` dépend de `core` (limites).
- `config` dépend de `core` (valeurs par défaut, limites) et de `std.sys.Fs` pour la lecture et l'écriture.
- `logging` ne dépend que de `std.sys.Stdio`.
- L'interface et le moteur réseau doivent rester indépendants : l'interface parle au moteur par
  une API de commandes et d'événements, jamais par des structures internes partagées.

## Capacités système

Le moteur utilise `std.sys.Fs`, `std.sys.Env` et `std.sys.Stdio`. Le module de hachage utilise de plus
les appels EVP d'OpenSSL, déclarés dans `extern service flowdrop.security.Sha256Sys`. Ce service est
fourni à la racine du programme ou du test (`provide { flowdrop.security.Sha256Sys } { ... }`). La
configuration (`config.store`) a besoin de `std.sys.Fs`.

## Dépendances natives

| Dépendance | Usage | Plateformes | État |
|---|---|---|---|
| OpenSSL `libcrypto` 3 (FFI, `package.blood` → `ffi`) | SHA-256 (`security.digest`) | Linux | fait, testé avec OpenSSL 3.0.20 |
| OpenSSL `libssl` 3 (FFI) | identité, TLS, code SAS (`security.tls`, `security.tls_session`) | Linux | écrit et compilé ; handshake réel non testé |

Le paquet de développement (`libssl-dev` sur Debian/Ubuntu) doit être installé pour lier.
`pkg/tls` et `std.crypto` de Blood restent exclus pour la sécurité (non audités).

## Vérification

`scripts/check.sh` : `blood check`, `blood test --engine native`, `blood lint`. Les tests disque
(`config.store`) exigent le moteur natif : le moteur VM les refuse (« host effects require native execution »).
Les tests utilisent `provide { std.sys.SystemFs, std.sys.SystemEnv }` pour les tests disque, dans un
dossier temporaire (`std.test.TempDir`) fermé par `defer`.
