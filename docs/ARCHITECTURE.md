# Architecture

FlowDrop est un paquet Blood unique (`package.blood`). Les modules sont des sous-dossiers, et chaque
dossier correspond à un espace de noms (`flowdrop.<dossier>`).

## Modules et état (Phase 2)

| Module | Espace de noms | Fichiers | État |
|---|---|---|---|
| Core Engine | `flowdrop.core` | `limits`, `size`, `progress`, `chunks` | fait, testé |
| Security Layer | `flowdrop.security` | `names`, `paths` | fait, testé |
| Configuration | `flowdrop.config` | `config`, `store` | fait, testé |
| Logging | `flowdrop.logging` | `log` | fait, testé |
| Network Engine | `flowdrop.net` | — | Phase 3 |
| Device Discovery | `flowdrop.discovery` | — | Phase 3 |
| Transfer Engine | `flowdrop.transfer` | — | Phase 3 |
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

Le moteur n'utilise que `std.sys.Fs`, `std.sys.Env` et `std.sys.Stdio` pour l'instant. La
configuration (`config.store`) a besoin de `std.sys.Fs`.

## Dépendances natives

Aucune pour la Phase 2. Pour la Phase 3 (réseau et TLS), le choix est en cours. Options étudiées :
- `pkg/tls` et `std.crypto` de Blood : **non audités**, exclus pour la sécurité.
- Bibliothèque C éprouvée via FFI (OpenSSL 3) : possible, mais exige des en-têtes et une liaison
  par plateforme. Non encore réalisé.

## Vérification

`scripts/check.sh` : `blood check`, `blood test --engine native`, `blood lint`. Les tests disque
(`config.store`) exigent le moteur natif : le moteur VM les refuse (« host effects require native execution »).
Les tests utilisent `provide { std.sys.SystemFs, std.sys.SystemEnv }` pour les tests disque, dans un
dossier temporaire (`std.test.TempDir`) fermé par `defer`.
