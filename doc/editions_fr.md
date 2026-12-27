# Les builds Fedora — catalogue

Chaque build part d'une **source** dans `distros/fedora-src/editions/` (socle commun
`common.yaml` + fichier de l'édition) assemblée en un **YAML final** dans
`distros/fedora/`. Le workflow assemble puis découvre tous les YAML finaux : ajouter une
source et son YAML final suffit à obtenir une nouvelle image et ses archives, et toutes
les éditions construites par un run sont regroupées dans **une seule release**. Le nom de
l'image et des archives vient de `image.name`.

- Éditeur graphique pour cocher/décocher : [`editor_fr.md`](editor_fr.md)
- Fonctionnement du builder : [`builder_fr.md`](builder_fr.md)
- Pipeline GitHub Actions : [`ci_fr.md`](ci_fr.md)
- Dépannage : [`troubleshooting_fr.md`](troubleshooting_fr.md)
- English version: [`editions_en.md`](editions_en.md)

## Tableau récapitulatif

| Édition | YAML (`distros/fedora/`) | `image.name` | Paquets | Bureau / session | Connexion |
|---|---|---|--:|---|---|
| Base | `image.yaml` | `ps5-fedora` | 199 | GNOME (Wayland) | GDM + autologin |
| Workstation | `fedora-workstation_gnome_edition.yaml` | `ps5-fedora-workstation_gnome_edition` | 199 | GNOME complet Workstation (Wayland) | GDM + autologin |
| COSMIC | `fedora-cosmic_edition.yaml` | `ps5-fedora-cosmic_edition` | 137 | COSMIC (Wayland) | cosmic-greeter (greetd) |
| KDE | `fedora-kde_edition.yaml` | `ps5-fedora-kde_edition` | 137 | Plasma 6 (Wayland) | SDDM |
| Sway | `fedora-sway_edition.yaml` | `ps5-fedora-sway_edition` | 137 | Sway (Wayland) | SDDM |
| Niri | `fedora-niri_edition.yaml` | `ps5-fedora-niri_edition` | 137 | Niri (Wayland) | SDDM |
| Miracle WM | `fedora-miraclewm_edition.yaml` | `ps5-fedora-miraclewm_edition` | 137 | Miracle WM (Wayland) | SDDM |
| Sinty | `fedora-sinty_edition.yaml` | `ps5-fedora-sinty_edition` | 137 | Sinty Desktop (Wayland, labwc) + 52 apps | Écran de connexion Sinty (greetd) + autologin |
| Cinnamon | `fedora-cinnamon_edition.yaml` | `ps5-fedora-cinnamon_edition` | 148 | Cinnamon (X11) | LightDM + autologin |
| Budgie | `fedora-budgie_edition.yaml` | `ps5-fedora-budgie_edition` | 148 | Budgie (Wayland labwc, Xorg dispo) | SDDM + autologin |
| Minimal | `fedora-minimal_setup.yaml` | `ps5-fedora-minimal_setup` | 72 | aucune au départ (CLI + menu d'installation) | console (autologin) / SSH |
| Runtipi | `fedora-runtipi.yaml` | `ps5-fedora-runtipi` | 71 | aucune (serveur console + SSH) | console (autologin) / SSH |
| Cosmos Cloud | `fedora-cosmos.yaml` | `ps5-fedora-cosmos` | 75 | aucune (serveur console + SSH) | console (autologin) / SSH |

Le nombre de paquets est celui **listé dans le YAML final** (ce que voit
[`build.difference.md`](../build.difference.md)) ; il inclut les paquets du socle commun
`common.yaml` et les extras de `common_gnome_extra.yml` pour Base et Workstation. Les
environnements de bureau alternatifs (COSMIC, Plasma, Sway, Niri, Miracle WM, Sinty) sont
installés par leur groupe comps ou leur dépôt dans `post-packages`, donc l'image finale
contient bien plus que ces 137 paquets.


## Socle commun à toutes les builds Fedora

Tout ce qui suit est présent dans **chaque** image Fedora, quelle que soit l'édition :

- Fedora 45 x86_64 (`image.release: "45"`, source `kojipkgs.fedoraproject.org`), rootfs
  construit par distrobuilder.
- **Noyau PS5** compilé depuis `ps5-linux-patches` (tag `kernel-7.3.3-faffc7a`, voir
  `PATCHES_REF` dans `build_image.sh`), empaqueté en `.rpm` et installé dans l'image
  depuis `/opt/rpms` par `post-files`.
- **Socle commun** : paquets des groupes `base` (47) et `desktop` (90) dans
  `distros/fedora-src/common.yaml`, blocs `{{nom}}` réutilisables.
- Utilisateur `ps5` / mot de passe `ps5`, groupe `wheel` avec `sudo` sans mot de passe,
  compte `root` verrouillé (`passwd -l root`), SSH activé (`PermitRootLogin no`,
  `PasswordAuthentication yes`).
- Réseau : `NetworkManager`, `avahi`, `iw`/`wpa_supplicant`/`wireless-regdb`,
  `linux-firmware`, SSH.
- **WiFi interne IW620** : service `ps5-iw620.service` qui récupère le firmware depuis
  l'ESP, décharge `moal` si nécessaire et réactive le radio.
- **Fan ON + Boost ON** : `ps5fan.service` (`ps5_control --fan on`) et `ps5boost.service`
  (`ps5_control --boost on`), unités oneshot identiques à `ps5-linux-tools` (noms reconnus par
  les applications PS5 Fedora), binaire compilé depuis `ps5-linux-tools`.
- Rootfs extensible (`grow-rootfs.service`), zram = moitié de la RAM en zstd, SELinux
  désactivé.
- XWayland (`xorg-x11-server-Xwayland`) pour les applications X11, polkit, portals,
  polices, `bash-completion`. Les éditions Cinnamon et Budgie embarquent en plus le
  serveur Xorg complet (`xorg-x11-server-Xorg` + pilote `amdgpu`) : session X11 native
  pour Cinnamon, secours X11 pour Budgie qui démarre en Wayland (labwc).
- **Mise en veille désactivée** : `sleep.target`, `suspend.target`, `hibernate.target` et
  `hybrid-sleep.target` sont masqués, `logind` ignore l'inactivité et la commande
  `sudo ps5-no-sleep` (relancée à chaque login pour l'écran) coupe aussi l'extinction
  automatique de l'écran (GNOME, Cinnamon, Budgie, KDE Plasma).

Commun à toutes **sauf `minimal_setup`, `runtipi` et `cosmos`** :

- RPM Fusion free + nonfree et les codecs (`ffmpeg`, `gstreamer1-plugins-bad-freeworld`,
  `gstreamer1-plugins-ugly`), dépôts Flatpak **Flathub** et **Flatpark**, Balena Etcher,
  pilotes Mesa 32 bits (Steam/i686).
- **PS5 Fedora First Run Assistant**, **PS5 Fedora Gaming Center** et **PS5 Fedora System
  Manager** (applications GTK4), installées dans `/usr/share/applications` ; l'assistant
  s'ouvre au premier démarrage pour guider la suite de l'installation.

Sur les éditions GNOME (`image` et `fedora-workstation_gnome_edition`), le fichier
`common_gnome_extra.yml` ajoute 5 paquets (`dconf`, `unzip`, `gnome-menus`,
`gnome-shell-extension-appindicator`, `libgtop2`) et préinstalle les extensions GNOME :
ArcMenu, Bluetooth Battery Monitor (active), Blur my Shell, Clipboard Indicator (active),
Dash to Dock (active), Dhruva, EasyEffects Preset Selector (ignorée sans version
compatible GNOME 51), Just Perfection (active), Tiling Shell (active), Vitals (active),
AppIndicator Support et GSConnect.

## Famille GNOME

Ces deux builds partagent le même bloc de bureau (GNOME Shell + GDM), les extras de
`common_gnome_extra.yml` et le même mécanisme d'autologin : `/etc/gdm/custom.conf` avec
`AutomaticLogin=ps5` et le marqueur `gnome-initial-setup-done` pour ne pas afficher
l'assistant au premier boot.

### Base — `editions/image.yaml` → `ps5-fedora` (199 paquets)

La référence : GNOME complet, applications GNOME, connectivité mobile (GSConnect, MTP,
SSHFS, ADB/Fastboot), impression/scan, codecs, outils de développement complets, pile
gaming (Steam, Decky Loader), extensions GNOME, **PS5 Fedora First Run Assistant**,
**PS5 Fedora Gaming Center** et **PS5 Fedora System Manager**. Elle publie dans la release `ps5-fedora-latest`.

### Workstation — `editions/fedora-workstation_gnome_edition.yaml` → `ps5-fedora-workstation_gnome_edition` (199 paquets)

La Fedora Workstation de référence sur PS5 : GNOME est installé par son groupe comps
officiel `@workstation-product-environment` (comme KDE, Cinnamon ou Budgie utilisent le
leur), avec un contrôle explicite que `gnome-shell` est bien présent. Par-dessus : Steam,
Gamescope, MangoHud, GameMode, Mesa 32 bits, codecs RPM Fusion, Flathub, Flatpark,
Balena Etcher, extensions GNOME, **PS5 Fedora First Run Assistant**, **PS5 Fedora Gaming
Center**, **PS5 Fedora System Manager**, **PS5 Hardware Control** (interface PyQt6) et
fan/boost activés au boot. C'est l'édition
à choisir pour « la Workstation complète ».

Ordre garanti pour le fan : `ps5-linux-tools` est compilé (`make`) puis son binaire est
copié dans `/usr/local/sbin/ps5_control` en `post-packages` (son `install.sh` n'est pas
utilisé : il lance `systemctl daemon-reload`/`enable --now`, impossible dans le chroot de
construction). Le binaire existe donc avant que `post-files` n'active
`ps5fan.service` et `ps5boost.service` (`--fan on` et `--boost on`) ; les deux étapes échouent
explicitement s'il manque. PS5 Hardware Control, dont l'installateur refuse de tourner en
root, est installé en `post-files` en tant que `ps5` avec `--force`.

Elle demande une image de **16 Go** (au lieu des 12 Go par défaut) : l'environnement
Workstation complet ne tient pas dans la partition racine d'une image de 12 Go
(`No space left on device` pendant la copie du rootfs). `build_image.sh` applique cette
taille tout seul ; un `--img-size` explicite reste prioritaire.

## Famille Wayland alternative (137 paquets listés)

Ces cinq builds partagent un socle identique : infrastructure de bureau (portals, GVfs,
polkit, PipeWire/WirePlumber, Mesa, NetworkManager et plugins), impression/scan,
connectivité mobile, toolchain de dev, localisation FR/EN + ibus, polices, Firefox,
Flatpak, et tout le post-files PS5 (fan/boost, applications PS5 Fedora, rpm noyau, WiFi
interne, zram).
**GNOME est totalement absent** (pas de `gnome-shell`, `gdm`, `nautilus`,
`gnome-keyring`, ni applications GNOME).

Le bureau est installé dans `post-packages` par un groupe comps, puis une session
Wayland est activée avec autologin `ps5` :

| Édition | Installation | Session / autologin |
|---|---|---|
| COSMIC | `@cosmic-desktop-environment` + `cosmic-greeter cosmic-session cosmic-settings` | `cosmic-greeter.service` (greetd), `[initial_session] command = "cosmic-session"` dans `/etc/greetd/cosmic-greeter.toml` |
| KDE | `@kde-desktop-environment` + `sddm-wayland-plasma` | `sddm`, `/etc/sddm.conf.d/autologin.conf` → `Session=plasma` |
| Sway | `@sway-desktop-environment` + Waybar/foot/fuzzel/mako/grim/slurp, `xdg-desktop-portal-wlr`, `xwayland-satellite` | `sddm` (+ `sddm-wayland-sway`), `Session=sway` |
| Niri | `niri` + même outillage | `sddm`, `Session=niri` |
| Miracle WM | `@miraclewm-desktop-environment` + même outillage | `sddm`, `Session=miracle-wm` |

Détails utiles :

- Chaque édition vérifie que le binaire de session existe
  (`startplasma-wayland`, `sway`, `niri`, `miracle-wm`) et **échoue explicitement** sinon :
  pas d'image sans bureau.
- `xorg-x11-server-Xorg` est installé en secours pour le greeter SDDM s'il retombe sur son
  mode X11 ; les applications X11 tournent de toute façon via XWayland.
- Le nom dans `Session=` doit correspondre à un fichier de
  `/usr/share/wayland-sessions/` (sans `.desktop`). Pour changer de session par défaut,
  c'est cette ligne qu'il faut éditer.
- Contrairement à la famille GNOME, ces builds n'installent pas l'Extension Manager
  Flatpak (application GNOME).

À choisir selon la préférence : **KDE** pour l'écosystème Qt et les réglages graphiques,
**COSMIC** pour un bureau moderne proche de GNOME, **Sway/Miracle WM** pour du pavage
i3-like, **Niri** pour du pavage défilant.

## Sinty Desktop — `fedora-sinty_edition.yaml` → 137 paquets listés

L'édition **Sinty Desktop** remplace GNOME par le bureau [Sinty](https://sinty.dev/)
(Wayland, basé sur labwc) livré avec ses **52 applications** (Fichiers, Write,
Spreadsheet, Slides, Photos, Musique, Vidéos, Terminal Leafs, Store, etc.). Le bureau
et ses applications arrivent par le dépôt Fedora officiel de Sinty
(`https://singularityos-lab.github.io/packaging/singularity-fedora.repo`, prévu pour
Fedora 45) et le paquet `singularity-desktop`.

Deux commandes sont proposées sur le site ; c'est la **seconde** (ajout du fichier
`.repo` puis `dnf install singularity-desktop`) qui est utilisée dans le build : elle
fait exactement ce que fait le script `install.sh`, sans son invite interactive
`Install it? [y/N]` qui bloquerait la construction de l'image.

- **Session** : `/usr/share/wayland-sessions/singularity.desktop`
  (`singularity-session compositor`), avec l'**écran de connexion de Sinty**
  (`singularity-greeter.service`, sur greetd) comme gestionnaire de session.
  L'autologin `ps5` passe par greetd : `[initial_session]` dans
  `/usr/share/singularity/greetd.toml` lance `/usr/bin/singularity-session compositor`
  au boot ; après une déconnexion, l'écran de connexion Sinty réapparaît. SDDM n'est
  pas installé.
- **Dépendance ajoutée** : `adwaita-icon-theme` (icônes du bureau). L'écran de
  connexion, greetd et la session viennent du dépôt Sinty.
- **Noyau custom PS5 par défaut** : c'est le noyau PS5 de la build (compilé depuis
  `ps5-linux-patches`, installé depuis `/opt/rpms` par `custom_kernel_rpm`), comme dans
  toutes les éditions Fedora — aucun noyau Fedora standard n'est utilisé.
- Le reste du post-files PS5 s'applique : fan/boost ON, WiFi interne, zram, SELinux
  désactivé, mise en veille désactivée, PS5 tools, **First Run Assistant**, **Gaming
  Center** et **System Manager**.
- Vérifications : la build échoue si `singularity-labwc-session`, `singularity.desktop`,
  `singularity-greeter` ou `/usr/share/singularity/greetd.toml` manque (pas d'image sans
  bureau ni sans écran de connexion).

## Famille X11 / Budgie (148 paquets listés)

Deux builds qui reprennent le socle de la famille Wayland (portals, GVfs,
PipeWire/WirePlumber, Mesa, impression, toolchain, `gtk4`/`libadwaita`) en y ajoutant le
socle X11 complet et l'agent polkit graphique nécessaire à `pkexec` :

| Édition | Installation | Session / autologin |
|---|---|---|
| Cinnamon | `@cinnamon-desktop-environment` + `lightdm`/`slick-greeter`, `mate-polkit` | LightDM, `user-session=cinnamon` (session X11), autologin `ps5` (groupe `autologin`) |
| Budgie | `@budgie-desktop-environment` + `budgie-desktop-apps`, SDDM, `mate-polkit` | SDDM, `Session=` détecté dans `/usr/share/wayland-sessions` (labwc) ou `/usr/share/xsessions` |

- **X11 et XWayland** : `xorg-x11-server-Xorg`, le pilote `amdgpu` et XWayland sont
  installés dans les deux éditions. Cinnamon ouvre une session X11 comme le spin Fedora ;
  Budgie démarre en Wayland (labwc) et fait tourner les applications X11 via XWayland.
- Le nom de session n'est pas figé : `post-files` lit les fichiers `.desktop` réellement
  installés et écrit la valeur dans la configuration du gestionnaire de session
  (`/etc/lightdm/lightdm.conf.d/50-ps5-autologin.conf` ou
  `/etc/sddm.conf.d/autologin.conf`).
- Chaque édition **échoue explicitement** si le bureau n'est pas installé : pas d'image
  sans session graphique.

## Minimal — `fedora-minimal_setup.yaml` → 72 paquets

Aucune session graphique de départ : SSH, NetworkManager (+ WiFi et `nmtui`), noyau PS5,
fan/boost, WiFi interne, zram, grow-rootfs, `git`/`make`/`gcc` (nécessaires pour compiler
`ps5_control`), polices console, localisation FR/EN, outils réseau (`ip`, `ping`,
`ethtool`, `dhcp-client`), `whiptail` et **la pile graphique AMD** de la PS5
(`mesa-dri-drivers`, `mesa-libEGL`, `mesa-libgbm`, `mesa-libGL`, `mesa-vulkan-drivers`,
`mesa-va-drivers`, `libinput`, `vulkan-tools`, `mesa-demos`, `xorg-x11-server-Xorg`,
`xorg-x11-server-Xwayland`, `xorg-x11-drv-amdgpu`, `xorg-x11-drv-libinput`,
`xorg-x11-xinit`). Pas de Flatpak, pas de codecs, pas d'applications PS5 Fedora.

Le noyau PS5 affiche la console sur `ttyTitania0`, pas sur un VT classique : l'autologin
`ps5` est donc posé sur le **modèle** `getty@.service` (et `serial-getty@.service`) pour
couvrir toutes les instances, `tty1`/`tty2`/`tty3` restent en autologin pour
`Ctrl+Alt+F2`, et le service `ps5-console` démarre un `agetty` si aucun getty n'est visible
sur la console active. Le réseau s'auto-configure au boot avec `ps5-network-setup`
(profil DHCP autoconnect sur chaque carte filaire, radio WiFi activée, `dhclient` en
dernier recours, journal `/var/log/ps5-network.log`). Le boot arrive donc directement sur
un shell `ps5` (sudo sans mot de passe) avec un accueil et l'état du réseau. Au premier login, un **menu
d'installation de bureau** (`sudo ps5-desktop-setup`) propose les 15 groupes comps Fedora
— Workstation/GNOME, KDE, Cinnamon, MATE, Xfce, LXDE, LXQt, Budgie, COSMIC, i3, Sway,
Miracle WM, Sugar, Phosh, bureau de base — plus une entrée `nmtui` pour le réseau.

Choisir un environnement installe le groupe (`dnf install -y @<groupe>`, journal dans
`/var/log/ps5-desktop-setup.log`), active le gestionnaire de session présent (`gdm` en
priorité, sinon `sddm`/`lightdm`/`greetd`, avec `systemctl enable --force`), règle
`graphical.target` comme cible par défaut, ajoute l'autologin GDM pour `ps5` et réapplique
`ps5-no-sleep`. L'option « rester en console » remet `multi-user.target`. Une fois un
choix fait le menu ne réapparaît plus ; `sudo ps5-desktop-setup` le rouvre à tout moment
et `--reset` le réarme au login.

Si `whiptail` ne peut pas s'afficher sur la console (pas de taille de terminal),
l'installateur bascule automatiquement sur un menu texte numéroté : jamais d'écran noir
sans possibilité de choix.

Équivalent en une commande, sans menu (réseau requis) :

```bash
sudo ps5-desktop-setup --list
sudo ps5-desktop-setup --install workstation-product-environment
sudo reboot
```

## Serveurs applicatifs — `fedora-runtipi.yaml` (71 paquets) et `fedora-cosmos.yaml` (75 paquets)

Deux images serveur prêtes à l'emploi, sans bureau (console `ps5` + SSH), à flasher
puis utiliser directement. Elles partagent le socle commun `distros/fedora-src/apps_common.yml` :
console sur `ttyTitania0` (autologin `ps5`, `Ctrl+Alt+F2`), NetworkManager + DHCP
automatique au boot (`ps5-network-setup`, journal `/var/log/ps5-network.log`), `nmtui`,
chrony, SSH, **noyau PS5 custom** (options Docker/réseau de la branche `kernel`,
téléchargé depuis la pré-release à tag fixe `ps5-fedora-kernel-custom`), fan/boost ON,
WiFi interne, zram, grow-rootfs, SELinux désactivé, mise en veille désactivée et Docker
(`docker-ce` + plugin Compose, service `docker` activé, `ps5` dans le groupe `docker`).
Le dépôt Docker sans paquets pour la Fedora courante est géré en réessayant sur Fedora 44.
Côté graphique, seuls Mesa/Vulkan/VA-API et `libva` sont présents (transcodage matériel),
sans serveur Xorg. Aucun menu interactif : au login, l'accueil affiche l'adresse IP et
les commandes utiles (`sudo ps5-net`, `sudo ps5-update`, `ps5-status`,
`ps5-logs [docker|web|boot|service]`, `sudo ps5-backup`, `sudo poweroff`).

- **`fedora-runtipi.yaml` → `ps5-fedora-runtipi`** : Runtipi est déjà installé
  (`/opt/runtipi/runtipi-cli`, téléchargé depuis la release officielle) et lancé au
  démarrage par `ps5-runtipi.service` après le réseau et Docker. Au premier boot il
  télécharge ses images Docker, puis l'interface répond sur `http://<IP>`.
- **`fedora-cosmos.yaml` → `ps5-fedora-cosmos`** : Cosmos Cloud est déjà installé dans
  `/opt/cosmos` (dernière release officielle vérifiée par MD5) et lancé au démarrage par
  `CosmosCloud.service` sur les ports 80/443 (`/etc/sysconfig/CosmosCloud`), avec en plus
  `fuse`, `fuse3`, `samba`, `avahi-tools` et, si disponibles, `snapraid` et `mergerfs`.
  Le script officiel `cosmos-cloud.io/get.sh` n'est pas appelé au premier boot : il
  échoue sur Fedora à cause du paquet `mergerfs` fc39 disparu. L'interface répond sur
  `http://<IP>` ; logs : `sudo journalctl -u CosmosCloud` ou `/var/lib/cosmos/cosmos.log`.

Le Wi-Fi se configure avec `nmtui` ou `sudo nmcli device wifi connect <SSID>`.

## Choisir en une ligne

| Besoin | Édition |
|---|---|
| Le maximum d'applications GNOME | Base (`ps5-fedora`) |
| Fedora Workstation complète (GNOME comps) | Workstation |
| Bureau Wayland non-GNOME | KDE, COSMIC, Sway, Niri ou Miracle WM |
| Bureau complet clé en main avec ses 52 applications | Sinty |
| Bureau X11 classique | Cinnamon |
| Bureau Budgie (Wayland sous labwc) | Budgie |
| Serveur web Runtipi prêt à l'emploi, console/SSH | Runtipi |
| Serveur web Cosmos Cloud prêt à l'emploi, console/SSH | Cosmos Cloud |
| Console seule, ou base à transformer en bureau | Minimal |

## Construire une édition

```bash
./build_image.sh --distro fedora --variant fedora-sway_edition
# -> output/ps5-fedora-sway_edition.img  (12 Go par défaut)
```

- `--variant` prend le **nom du fichier sans `.yaml`**. Une variante inconnue liste les
  éditions disponibles et sort en erreur.
- `--print-name` affiche seulement le nom d'image résolu (utilisé par le CI).
- `--img-size` change la taille de l'image, `--clean` repart de zéro.
- Comptez ~30 Go libres : chaque édition garde son chroot dans
  `work/chroot-fedora-<édition>/`, plus l'image de 12 Go.
- Via GitHub Actions, tout est construit automatiquement (voir [`ci_fr.md`](ci_fr.md)) ;
  le formulaire *Run workflow* permet de cocher les éditions à construire, ou d'utiliser
  `variant` / `skip_editions`.

## Modifier une édition

Deux méthodes, décrites en détail dans [`editor_fr.md`](editor_fr.md) :

1. **Éditeur graphique** (`python3 tools/edition_editor.py`) : cocher/décocher des
   paquets et des blocs `# --- … ---`, ajouter dépôts, paquets RPM, flatpaks, commandes
   et scripts, puis enregistrer la source ; l'outil régénère le YAML final et
   `build.difference.md`.
2. **À la main** : éditer la source dans `distros/fedora-src/editions/` (ou
   `common.yaml` pour le socle commun), puis régénérer avec
   `python3 tools/assemble_fedora_yaml.py --validate`. Les blocs de script sont repérés
   par leurs marqueurs `# --- Titre ---` ; garder ces marqueurs permet à l'éditeur de
   continuer à les reconnaître.

Le workflow `sync-check.yml` vérifie que les YAML finaux restent synchronisés avec les
sources. Après modification, `git push` sur `main` déclenche la reconstruction (sauf si le
commit ne touche que `tools/**`, `doc/**`, `**.md` ou `.gitignore`).

## Limites connues

- Les images ne sont **pas signées** et la vérification de la source Fedora est
  désactivée (`skip_verification: true`) : la chaîne repose sur HTTPS et sur les
  checksums publiés dans chaque release.
- Le mot de passe `ps5` est public : à changer après le premier boot si la machine est
  exposée au réseau.
- Seule l'édition Cinnamon ouvre une session X11 complète ; les autres tournent en Wayland,
  où XWayland couvre la majorité des applications X11. Le serveur Xorg est présent dans la
  famille GNOME, Cinnamon et Budgie pour les cas restants.
- Les anciennes releases sont élaguées à 5 (`KEEP_RELEASES`, une release par run), et les
  artefacts CI expirent après 7 jours.
