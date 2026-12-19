# Docker et Runtipi sur PS5 Fedora — installation complète

Guide de A à Z, testé sur une PS5 qui démarre avec le noyau **`7.3.3-custom`** :
installation de Docker, de Runtipi, du domaine local et du certificat, puis les
commandes du quotidien et le dépannage.

- Noyau et options requis : `kernel-custom/netfilter.config` et workflow `kernel-custom.yml` sur la branche **`kernel`** (voir [`branches_fr.md`](branches_fr.md))
- Dépannage général de la PS5 : [`troubleshooting_fr.md`](troubleshooting_fr.md)
- Catalogue des builds : [`editions_fr.md`](editions_fr.md)
- Index de la documentation : [`README.md`](README.md)
- English version: [`docker_runtipi-setup_full_en.md`](docker_runtipi-setup_full_en.md)

## Pourquoi un noyau spécial

Les images normales gardent le noyau d'origine. Ce noyau-là ne sert qu'aux conteneurs :
il ajoute les anciennes tables `iptables` (`filter`, `nat`, `mangle`, `raw`), `ipset`,
`macvlan`/`macvtap` et le VLAN 802.1Q. Sans elles, Docker démarre mais ne peut pas créer
ses règles réseau, et Runtipi échoue au premier `docker compose up`.

Le noyau custom s'installe **à côté** du noyau normal : dossier de modules
`/usr/lib/modules/7.3.3-custom`, initramfs séparé, entrée de démarrage séparée.

## Étape 0 — installer le noyau custom

Télécharge le paquet depuis la release dédiée :

```text
https://github.com/nexgen999/PS5-Fedora_Test_Build/releases/download/ps5-fedora-kernel-custom/ps5-fedora-kernel-custom.rpm
```

La branche `kernel` du dépôt publie trois noyaux custom, un par distribution, avec les
mêmes options : `ps5-fedora-kernel-custom.rpm`, `ps5-ubuntu2604-kernel-custom.deb` et
`ps5-proxmox-kernel-custom.deb`. Prends celui de ton image. La branche `main` ne construit
que les images standard avec le noyau officiel.

Puis, sur la PS5 :

```bash
sudo dnf install -y ./ps5-fedora-kernel-custom.rpm
sudo reboot
```

Au démarrage, choisis l'entrée `7.3.3-custom`. Le `%post` du paquet sauvegarde le noyau
EFI actuel en `bzImage.base` / `initrd.img.base` avant de déployer le nouveau, donc le
retour arrière reste possible (voir la dernière section).

## Étape 1 — vérifier le noyau avant d'aller plus loin

```bash
uname -r
sudo zcat /proc/config.gz | grep -E "XTABLES_LEGACY|IP_NF_IPTABLES_LEGACY|IP_NF_FILTER|MACVLAN|VLAN_8021Q"
```

Attendu :

| Commande | Résultat attendu |
|---|---|
| `uname -r` | `7.3.3-custom` (si tu vois `7.3.3` seul, tu as démarré l'ancien noyau) |
| `grep` | `CONFIG_NETFILTER_XTABLES_LEGACY=y`, `CONFIG_IP_NF_IPTABLES_LEGACY=m`, `CONFIG_IP_NF_FILTER=m`, `CONFIG_MACVLAN=m`, `CONFIG_VLAN_8021Q=m` |

Si `uname -r` n'affiche pas `-custom`, arrête-toi ici : Docker ne pourra pas fonctionner.

## Étape 2 — installer Docker

```bash
sudo dnf -y install dnf5-plugins
sudo dnf config-manager addrepo --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo
sudo dnf -y install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
sudo usermod -aG docker $USER
newgrp docker
```

`newgrp docker` ouvre un shell avec le nouveau groupe. Sinon, déconnecte-toi et reconnecte-toi.

Si `dnf` répond qu'il ne trouve pas `docker-ce` (le dépôt Docker n'a pas encore ta version
de Fedora), force la version précédente :

```bash
sudo sed -i 's/\$releasever/44/g' /etc/yum.repos.d/docker-ce.repo
sudo dnf -y install docker-ce docker-ce-cli containerd.io docker-compose-plugin
```

### Vérifier que Docker fonctionne vraiment

```bash
sudo systemctl status docker --no-pager
docker run --rm hello-world
docker compose version
sudo iptables -t nat -S | grep DOCKER
```

| Commande | Ce qu'elle prouve |
|---|---|
| `systemctl status` | le service tourne (`active (running)`) |
| `hello-world` | le moteur télécharge et lance un conteneur |
| `docker compose version` | le plugin Compose v2 est là (Runtipi en a besoin) |
| `iptables -t nat -S` | des règles `DOCKER` / `DOCKER-ISOLATION` existent → le NAT passe sur ce noyau |

Si la dernière commande ne renvoie rien alors que Docker tourne :

```bash
sudo modprobe ip_tables iptable_nat iptable_filter
sudo journalctl -u docker -b --no-pager | tail -40
```

## Étape 3 — installer Runtipi

Vérifie d'abord que les ports 80 et 443 sont libres et qu'il reste de la place :

```bash
ss -tlnp | grep -E ':(80|443)\s'   # doit être vide
df -h /                            # ~10 Go libres
ip -br addr                        # note l'IP, ex. 192.168.1.24
```

Puis :

```bash
cd ~
curl -L https://setup.runtipi.io | bash
```

Tiens à l'œil ce que fait le script :

- il voit que Docker est déjà installé et ne le réinstalle pas ;
- il télécharge `runtipi-cli` dans `~/runtipi/` ;
- il démarre les conteneurs et affiche `Visit http://<IP>:80 to access the dashboard`.

Ouvre cette adresse depuis un navigateur, crée ton compte administrateur, puis installe
une application (par exemple **Homepage**) depuis le magasin.

## Étape 4 — domaine local et certificat

Runtipi a déjà son reverse proxy (Traefik) : il écoute sur 80 et 443 et route
`<app>.<domaine local>`. **Rien à activer.** Il manque deux choses : la résolution du nom
et la confiance dans le certificat auto-signé.

### 4.1 Vérifier que le proxy route bien l'app

```bash
curl -k -I -H "Host: homepage.tipi.local" https://192.168.1.24/
```

- `HTTP/2 200` → le routage est bon, le problème est le nom.
- `404` → l'app n'est pas exposée en local. Page de l'app → **Settings** → partie « Local »
  (nom `homepage`), puis **Stop** puis **Start**.

Adapte `homepage` et l'IP à ton cas.

### 4.2 Faire résoudre le nom

Dans le fichier `/etc/hosts` de la machine qui contient le navigateur :

```text
192.168.1.24  homepage.tipi.local tipi.local
```

Sur la PS5 elle-même, la ligne s'ajoute avec :

```bash
echo "192.168.1.24  homepage.tipi.local tipi.local" | sudo tee -a /etc/hosts
getent hosts homepage.tipi.local
```

Sur Windows : `C:\Windows\System32\drivers\etc\hosts`.

### 4.3 Installer le certificat

Dans Runtipi : **Settings** → sous *Local domain*, **Download certificate**. Le fichier
s'appelle `cert.pem` et arrive dans `~/Téléchargements`.

```bash
# 1. Vérifier que c'est un certificat et pas une clé privée
head -1 ~/Téléchargements/cert.pem          # attendu : -----BEGIN CERTIFICATE-----

# 2. Vérifier les noms couverts
openssl x509 -in ~/Téléchargements/cert.pem -noout -subject -dates -ext subjectAltName

# 3. Installer (renommer en .pem/.crt : Fedora ignore les autres extensions)
sudo cp ~/Téléchargements/cert.pem /etc/pki/ca-trust/source/anchors/runtipi-local.pem

# 4. Recharger le magasin du système
sudo update-ca-trust

# 5. Tester sans -k : doit répondre HTTP/2 200
curl -sI https://homepage.tipi.local/ | head -1
```

`Subject Alternative Name` doit contenir `*.tipi.local` (ou le nom exact de l'app). S'il
n'y a que `tipi.local`, le navigateur refusera le sous-domaine : change le domaine local
dans Runtipi, redémarre, retélécharge le certificat.

**Firefox** n'utilise pas le magasin Fedora. Deux solutions : Paramètres → Vie privée →
Certificats → Afficher → Autorités → Importer (cocher « approuver pour les sites web »),
ou `security.enterprise_roots.enabled = true` dans `about:config`.

### 4.4 Le piège du `.local`

`.local` est réservé au mDNS (découverte Bonjour/Avahi). Certains appareils n'envoient
jamais cette requête à ton routeur. Si un appareil ne résout pas le nom alors que
`/etc/hosts` est correct, change le domaine local en `tipi.lan` (ou `home.arpa`) dans
**Settings** → *Local domain*, puis :

```bash
cd ~/runtipi && sudo ./runtipi-cli restart
```

### 4.5 Les autres appareils du réseau

Un fichier `hosts` ne se modifie pas sur un téléphone. Pour tout le réseau, il faut un DNS :

- **Box** : cherche « DNS local », « hôte statique » ou « Local DNS record » et ajoute
  `homepage.tipi.local` → `192.168.1.24`.
- **Sans box compatible** : installe **AdGuard Home** ou **Pi-hole** depuis Runtipi, ajoute
  le rewrite `homepage.tipi.local` → `192.168.1.24`, puis mets l'IP de la PS5 comme
  serveur DNS dans le DHCP de la box.

`/etc/hosts` n'accepte pas de joker : ajoute une ligne par application.

## Commandes Docker du quotidien

```bash
# État du moteur
sudo systemctl status docker          # état
sudo systemctl restart docker         # redémarre le moteur (coupe les conteneurs)
sudo systemctl disable --now docker   # désactive au démarrage

# Conteneurs
docker ps                             # ceux qui tournent
docker ps -a                          # tous, y compris arrêtés
docker logs -f <nom>                  # suivre les logs
docker logs --tail 100 <nom>          # les 100 dernières lignes
docker inspect <nom>                  # configuration complète (labels Traefik inclus)
docker exec -it <nom> sh              # entrer dans un conteneur
docker stats                          # CPU / RAM en direct

# Images et espace disque
docker images                         # images locales
docker system df                      # ce que Docker occupe
docker system prune                   # nettoie l'inutile (attention avec -a --volumes)

# Réseau
ip -br addr                           # interfaces, dont docker0 et les bridges
sudo iptables -t nat -S | grep DOCKER # règles NAT de Docker
docker network ls                     # réseaux Docker
```

Runtipi gère ses propres conteneurs : utilise son CLI (ci-dessous) plutôt que
`docker stop` à la main, sinon l'interface et l'état réel divergent.

## Commandes Runtipi

Tout se passe dans `~/runtipi`, et la plupart des commandes demandent `sudo` :

```bash
cd ~/runtipi
sudo ./runtipi-cli help        # liste toutes les commandes disponibles
sudo ./runtipi-cli start       # démarre Runtipi et ses services
sudo ./runtipi-cli stop        # arrête tout
sudo ./runtipi-cli restart     # redémarre (après un changement de domaine, par ex.)
sudo ./runtipi-cli logs        # logs des services
sudo ./runtipi-cli update      # met à jour Runtipi et ses conteneurs
sudo ./runtipi-cli version     # version installée
```

Emplacements utiles :

| Chemin | Contenu |
|---|---|
| `~/runtipi/runtipi-cli` | le binaire du CLI |
| `~/runtipi/app-data/` | les données des applications installées |
| `~/runtipi/state/settings.json` | réglages (domaine local, ports, chemins) |
| `~/runtipi/apps/` | configuration par application |
| `~/runtipi/.env` | variables d'environnement générées |

Après une mise à jour système qui redémarre la PS5, Docker revient tout seul
(`systemctl enable`) et les conteneurs Runtipi aussi (politique `restart`). Si l'interface
ne répond pas, `sudo ./runtipi-cli start`.

## Sauvegarde et mise à jour

```bash
# Sauvegarde des données et des réglages (à copier ailleurs)
sudo tar czf ~/runtipi-backup-$(date +%F).tar.gz -C ~ runtipi/app-data runtipi/state

# Mise à jour
cd ~/runtipi && sudo ./runtipi-cli update

# Nettoyage des vieilles images après une mise à jour
docker image prune -f
```

Surveille l'espace disque : chaque application télécharge son image et écrit dans
`app-data`.

```bash
df -h /
docker system df
```

## Dépannage

| Symptôme | Cause | Solution |
|---|---|---|
| Docker démarre mais `iptables` échoue, ou aucune règle `DOCKER` | l'ancien noyau `7.3.3` est démarré | redémarrer sur l'entrée `7.3.3-custom`, vérifier `uname -r` |
| `dnf` ne trouve pas `docker-ce` | dépôt Docker sans la Fedora 45 | forcer `$releasever` à `44` (voir étape 2) |
| `permission denied` sur `docker` | utilisateur hors du groupe `docker` | `sudo usermod -aG docker $USER` puis reconnexion |
| `docker compose` inconnu | plugin Compose absent | `sudo dnf -y install docker-compose-plugin` |
| Le script Runtipi dit « OS not supported » | détection de la distribution | installer Docker à la main (étape 2) puis relancer |
| `404` sur `https://<app>.tipi.local` | app non exposée en local | app → Settings → « Local » → Stop puis Start |
| Le nom ne résout pas | pas d'entrée DNS | `/etc/hosts` ou DNS du routeur (étape 4.2 / 4.5) |
| « Connexion non sécurisée » | certificat auto-signé non approuvé | installer `cert.pem` (étape 4.3), ou Firefox à la main |
| `curl` sans `-k` échoue mais le site s'ouvre | seul le navigateur a le certificat | normal : le magasin système et celui du navigateur sont séparés |
| Le nom résout sur le PC mais pas sur le téléphone | pas de fichier `hosts` sur mobile | DNS local (Pi-hole / AdGuard / box) |
| Runtipi HS après un redémarrage | services non démarrés | `cd ~/runtipi && sudo ./runtipi-cli start` |
| `hostname: commande introuvable` | paquet absent de l'image | `sudo dnf -y install hostname`, ou `ip -br addr` |

## Retour arrière

Revenir au noyau d'origine (Docker cessera de fonctionner, c'est normal) :

```bash
sudo cp /boot/efi/bzImage.base /boot/efi/bzImage
sudo cp /boot/efi/initrd.img.base /boot/efi/initrd.img
sudo reboot
```

Ou retirer le paquet :

```bash
sudo dnf remove linux-ps5-custom
```

Retirer Docker et Runtipi :

```bash
cd ~/runtipi && sudo ./runtipi-cli stop
cd ~ && sudo rm -rf ~/runtipi          # supprime les données des applications
sudo dnf remove docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo rm -rf /var/lib/docker /var/lib/containerd
sudo rm /etc/pki/ca-trust/source/anchors/runtipi-local.pem
sudo update-ca-trust
```

## Ce qui n'a pas été testé

Ce guide décrit l'installation faite sur une PS5 réelle, avec Fedora 45 et le noyau
`7.3.3-custom` : Docker, Runtipi, une application, le domaine local et le certificat
HTTPS ont été vus fonctionner. Les parties liées au réseau du lecteur (box, DNS,
téléphones) dépendent de son matériel et ne peuvent pas être vérifiées ici.
