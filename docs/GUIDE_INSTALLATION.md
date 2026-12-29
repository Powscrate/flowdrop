# Guide d'installation et d'utilisation — FlowDrop 0.1.0 (Linux x86_64)

Version de test. FlowDrop 0.1.0 est une application en ligne de commande : pas encore d'interface
graphique, pas encore de découverte automatique des appareils. Les deux appareils doivent être sur le
même réseau local, et vous devez saisir l'adresse IP de l'autre appareil.

Cible vérifiée : Linux x86_64 dont glibc 2.34 ou plus récente, par exemple Linux Mint 21 (glibc 2.35)
et Linux Mint 22. Le binaire a été construit et testé en boucle locale sur Debian 12, pas sur Mint.

## 1. Installer

1. Téléchargez `flowdrop-0.1.0-linux-x86_64.tar.gz` et son fichier `.sha256`.
2. Vérifiez l'intégrité de l'archive :

   ```sh
   sha256sum -c flowdrop-0.1.0-linux-x86_64.tar.gz.sha256
   ```

   Le résultat doit être `OK`.
3. Extrayez l'archive :

   ```sh
   tar xzf flowdrop-0.1.0-linux-x86_64.tar.gz
   cd flowdrop-0.1.0-linux-x86_64
   ```

4. FlowDrop utilise la bibliothèque OpenSSL 3 du système. Mint 21 et Mint 22 l'incluent en général.
   Si le lancement échoue avec « libssl.so.3: cannot open shared object file », installez-la :

   ```sh
   sudo apt install libssl3
   ```

5. Initialisez la configuration et l'identité de l'appareil :

   ```sh
   ./flowdrop init
   ```

   Les fichiers sont créés dans `~/.flowdrop` avec des droits réservés à votre utilisateur. La clé
   privée ne quitte jamais cet appareil.

## 2. Autoriser le réseau local

FlowDrop écoute sur deux ports TCP :

- `53316` : appairage (code à confirmer des deux côtés) ;
- `53317` : réception des fichiers, uniquement des appareils appairés.

Si le pare-feu `ufw` est actif sur Mint, autorisez-les sur le réseau local :

```sh
sudo ufw allow from 192.168.0.0/16 to any port 53316:53317 proto tcp
```

Remplacez `192.168.0.0/16` par le sous-réseau de votre box si nécessaire. Pour connaître votre
adresse IP : `hostname -I`.

## 3. Appairer deux appareils (une seule fois)

Sur l'appareil qui reçoit (appelons-le A), lancez le serveur et laissez-le ouvert :

```sh
./flowdrop serve
```

Sur l'appareil qui envoie (B), lancez l'appairage avec l'adresse IP de A :

```sh
./flowdrop pair 192.168.1.20
```

Un code à 6 chiffres s'affiche sur les deux appareils, par exemple `428 872`.

- Vérifiez que **le même code** s'affiche sur A et sur B.
- Confirmez par `o` sur les deux appareils si les codes sont identiques. Sinon, répondez `N`.

Si un tiers se trouve entre les deux appareils, les codes sont différents. N'appairez pas dans ce cas.

Une fois appairés, les deux appareils se reconnaissent sans nouveau code. Voir les appareils connus
avec `./flowdrop peers`, et en retirer un avec `./flowdrop forget <nom>`.

## 4. Envoyer un fichier

Le serveur A doit être lancé (`./flowdrop serve`). Depuis B :

```sh
./flowdrop send 192.168.1.20 ./photo.jpg
```

Le fichier arrive dans `~/FlowDrop` sur A. Il est vérifié morceau par morceau (SHA-256). Si le
transfert est interrompu, relancez la même commande : la réception reprend là où elle s'est arrêtée.
Un fichier de même nom n'écrase rien : il est enregistré sous un autre nom (`photo (2).jpg`).

## Référence des commandes

| Commande | Effet |
|---|---|
| `flowdrop init` | Crée la configuration et l'identité, si elles n'existent pas |
| `flowdrop serve` | Reçoit les fichiers des appareils appairés et accepte les appairages |
| `flowdrop pair <adresse>` | Appaire avec l'appareil à cette adresse, après confirmation du code |
| `flowdrop send <adresse> <fichier>` | Envoie un fichier à un appareil appairé |
| `flowdrop peers` | Liste les appareils appairés |
| `flowdrop forget <nom>` | Oublie un appareil appairé |
| `flowdrop version` | Affiche la version |
| `flowdrop help` | Affiche l'aide |

Variables d'environnement : `FLOWDROP_HOME` change le dossier de données (par défaut `~/.flowdrop`).
Le dossier de réception est défini dans `~/.flowdrop/config.txt` (`download_dir`).

## Dépannage

- **« Aucun appareil appairé »** : appairez d'abord les deux appareils (étape 3).
- **« l'identité de « … » a changé. Appairage bloqué. »** : un appareil déjà connu sous ce nom a
  une nouvelle identité. Par sécurité, FlowDrop refuse. Si vous avez réinstallé l'autre appareil,
  oubliez-le sur les deux côtés (`forget`), puis appairez à nouveau.
- **« le port 53316 n'est pas disponible »** : un autre programme ou une autre instance de FlowDrop
  utilise le port. Fermez-la.
- **Le transfert échoue sans message précis** : vérifiez l'adresse IP, le pare-feu, et que le serveur
  tourne sur l'autre appareil. Un appareil non appairé est toujours refusé.

## Limites de cette version

- Pas d'interface graphique ni de découverte automatique : saisissez l'adresse IP.
- Pas d'envoi de dossiers, un fichier à la fois.
- Test sur Linux uniquement. Pas de Windows ni de macOS.
- TLS est fourni par OpenSSL 3. La couche d'échange et le protocole n'ont pas fait l'objet d'un
  audit externe. N'utilisez pas FlowDrop pour des données sensibles avant un audit.
