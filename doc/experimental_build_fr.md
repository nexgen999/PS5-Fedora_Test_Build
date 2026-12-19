# Build expérimentale — Fedora GNOME + noyau PS5 patché (`fedora-exp`)

Document de référence de l'édition **expérimentale** du dépôt.

- Image : `ps5-fedora-gnome-experimental`
- Édition : `distros/fedora-exp/` (`--distro fedora-exp --variant image`)
- Noyau : `linux-ps5-experimental-7.3.9-1.x86_64.rpm` (version `7.3.9-experimental`)
- Release : pré-release GitHub avec le tag fixe `ps5-fedora-exp`
- Workflow : `.github/workflows/experimental-gnome.yml` (au push sur la branche `experimental` ou manuel)

> **But** : tester le noyau de Bazzite (Linux 7.3.9 + patchs `ps5-bazzite-deck`) et des
> options noyau en plus (réseau/firewall, USB sans veille, drivers Bluetooth...) dans une
> image Fedora GNOME complète, **sans toucher** aux éditions normales du dépôt.

---

## 1. Comparaison rapide avec une build normale

| Élément | Build normale (ex. `fedora-workstation_gnome_edition`) | Build expérimentale (`fedora-exp`) |
|---|---|---|
| Image produite | `ps5-fedora-workstation_gnome_edition.img` | `ps5-fedora-gnome-experimental.img` |
| Distribution de base | Fedora 45 Workstation GNOME (comps `@workstation-product-environment`) | même base et mêmes scripts, 194 paquets contre 199 sur `main` |
| Version du noyau | Linux **7.3.3** | Linux **7.3.9** |
| Patchs PS5 | `ps5-linux-patches` officiel, tag `kernel-7.3.3-faffc7a` (`linux.patch` seul) | patch **rmux** (`ps5-linux-patches-rmux`, commit `8de2aff`) + les **30 patchs** de `ps5-bazzite-deck` (commit `e8cd0a4`) |
| Paquet noyau | `linux-ps5-7.3.3-1.x86_64.rpm` | `linux-ps5-experimental-7.3.9-1.x86_64.rpm` |
| Dossier de travail | `work/linux`, `work/ps5-linux-patches` | `work/linux-experimental`, `work/ps5-linux-patches-experimental`, `work/ps5-bazzite-deck` |
| Dossier de sortie | `linux-bin/` | `linux-bin-experimental/` |
| Options noyau en plus | aucune | `kernel-experimental/netfilter.config` + `kernel-experimental/experimental.config` |
| Pilote Wi-Fi IW620 | `ps5-linux-mwifiex` branche `main` (commit courant), 11 patchs, `ps_mode=2` | pilote épinglé `1ce8d66`, 15 patchs (dont `rest-resume` et 3 patchs Bazzite), `ps_mode=0` |
| Ligne de commande noyau | `boot/cmdline.txt` | `distros/fedora-exp/cmdline.txt` (calquée sur Bazzite, voir §7) |
| Mise en veille système | `CONFIG_SUSPEND` désactivé dans le noyau, services `no-sleep` | `CONFIG_SUSPEND=y` (patchs s2idle présents), mais l'image garde `ps5-no-sleep` actif |
| Serveur Samba / réseau | modules de base | iptables legacy, ipset, macvlan, VLAN, tc/netem, nftables en plus, NetBIOS conntrack |
| USB | `CONFIG_USB_AUTOSUSPEND_DELAY=2` | `CONFIG_USB_AUTOSUSPEND_DELAY=-1` (pas de veille USB) |

**Ce qui ne change pas** : l'image reprend les réglages, comptes (`ps5/ps5`),
autologin, zram, services PS5 (`ps5fan`, `ps5boost`, `ps5-iw620`, `ps5-no-sleep`),
PS5 Fedora Manager, PS5 Hardware Control, Steam, codecs RPM Fusion, Flathub, etc.
Le YAML `distros/fedora-exp/image.yaml` est autonome (il n'est pas généré depuis
`distros/fedora-src/`) et liste 194 paquets ; l'édition Workstation GNOME de `main`
en liste 199, avec 5 extras du socle commun en plus (`dconf`, `unzip`, `gnome-menus`,
`gnome-shell-extension-appindicator`, `libgtop2`).

---

## 2. Sources et versions épinglées

| Élément | Source | Commit / version |
|---|---|---|
| Noyau de base | `git.kernel.org/.../stable/linux.git` | tag `v7.3.9` |
| Patch PS5 de rmux | `VivaLaVent/ps5-linux-patches-rmux` (branche `shitshow`) | `8de2aff32314686792fb69b05ff2ebf8c120f67e` |
| Série de patchs Bazzite | `VivaLaVent/ps5-bazzite-deck` (`kernel/patches/`) | `e8cd0a44dd231196db727dd3f2240e428e0035fa` |
| Pilote Wi-Fi PS5 | `ps5-linux/ps5-linux-mwifiex` | `1ce8d6610eb4a9ff89a2179ea9634d539bf290f7` |
| Base du pilote Wi-Fi | `nxp-imx/mwifiex` | `lf-6.18.2_1.0.0` |

Ces commits sont définis dans `build_image.sh` (`EXPERIMENTAL_BAZZITE_REF`,
`EXPERIMENTAL_PATCHES_REF`, `EXPERIMENTAL_MWIFIEX_REF`).

### Ordre d'application

1. Clonage de Linux `v7.3.9`.
2. `linux.patch` de rmux, **sans** `Makefile`, `drivers/bluetooth/btusb.c`,
   `amdgpu/vcn_v2_0.c`, `amdgpu_dm.c`, `amdgpu_dm_connector.c`, `xhci-ring.c`
   (ces fichiers ont changé entre 7.3.6 et 7.3.8 : `ps5-rmux.patch` ré-ancre la partie de rmux).
3. Les 30 patchs de `kernel/patches/series` dans l'ordre.
4. Copie des 3 patchs Wi-Fi Bazzite dans le dossier monté du builder.
5. Copie du `.config` de rmux, puis ajout de `kernel-experimental/netfilter.config` (sans sa ligne
   `LOCALVERSION`) et de `kernel-experimental/experimental.config` ; `make olddefconfig`
   puis vérification que toutes les options obligatoires sont bien présentes.
6. Compilation du noyau + du pilote Wi-Fi, empaquetage en `linux-ps5-experimental`.

Le résultat a été testé ici : les 30 patchs + le patch rmux s'appliquent proprement sur Linux
7.3.9, et `make olddefconfig` conserve toutes les options obligatoires.

---

## 3. Les 30 patchs du noyau expérimental

Tous viennent de `ps5-bazzite-deck/kernel/patches/` (écrits notamment par Dasloh, Borchev,
Delta, niko86c, la communauté PS5-CachyOS et l'auteur de Bazzite). Ils ne sont appliqués
**que** dans le noyau expérimental.

### 3.1 Base PS5 et affichage / HDMI (matériel)

| Patch | Rôle |
|---|---|
| `ps5-rmux.patch` | Ré-ancre sur Linux 7.3.9 la partie du patch de rmux touchant les fichiers modifiés entre 7.3.6 et 7.3.8 (Bluetooth USB, VCN, display AMDC, xHCI, L2CAP). La console garde la plage RGB CTA-861 par défaut. |
| `ps5-display.patch` | Gros patch (≈7 700 lignes) : pile d'affichage **FLAVA3/VERDE** de la PS5 et pilote de la puce HDMI (modes, 4K120, VRR, HDR, HDCP, correctifs EDID, canaux audio...). |
| `ps5-scanout-segment.patch` | `amdgpu.ps5_scanout_segment` (256 Mio par défaut) : fenêtre VRAM pour le framebuffer afin qu'il puisse toujours se libérer. |
| `ps5-black-screen-fix.patch` | Corrige l'écran noir au démarrage avec `tsc=nowatchdog` : termine le changement de fréquence d'affichage du loader, récupère un pipe resté en underflow (`amdgpu.ps5_dentist_kick`, `amdgpu.ps5_underflow_recovery`). |
| `ps5-vcn-hevc-chroma.patch` | VCN 2.0.3 (PS5 Original/Slim) : corrige la corruption de chrominance HEVC P-frame (images roses, #115). |
| `ps5-override-tmds.patch` | Paramètre `hdmi.tmds_khz` pour forcer la fréquence TMDS max quand l'EDID de l'écran la sous-déclare (niko86c, #133). |
| `ps5-hdmi-sink-modes.patch` | Sur VERDE : timings 1440p de l'écran (1440p144), limite de plage = fréquence TMDS (repris de PS5-CachyOS). |

### 3.2 GPU, mémoire graphique et stabilité (matériel)

| Patch | Rôle |
|---|---|
| `ps5-gpu.patch` | Gouverneur de fréquence GPU avec limite de température (85 °C par défaut, `ps5_gpufreq.temp_limit`), flush TLB KFD, remplace l'ancien pilote `PS5_GPUFREQ` de rmux. |
| `ps5-gpu-reset.patch` | Pas de reset GPU complet sur PS5 (officiel #81) ; récupération logicielle GFX10 qui garde l'affichage (#118). |
| `ps5-pt-gtt.patch` | Les tables de pages GPU peuvent utiliser la mémoire système quand la VRAM est pleine, avec un domaine IOMMU identité (#127). |

### 3.3 CPU, alimentation, ventilateur, horloge (matériel)

| Patch | Rôle |
|---|---|
| `ps5-cpufreq.patch` | **Correctif du gouverneur CPU** : limite la fréquence de réévaluation de schedutil (`transition_delay_us = 10 ms`). Sans lui, schedutil redemandait un état toutes les ~75 µs (~275 requêtes MP1/s au repos, cœurs à 2,3–2,6 GHz, ~62 °C contre ~46 °C). Désactive aussi cpufreq sur la PS5 Pro. C'est le patch qui rend le gouverneur utilisable par PS5 Hardware Control. |
| `ps5-fan.patch` | Ventilateur : contrôle par le firmware de la console, courbe noyau à la demande. `pwm1_enable 3` = contrôle firmware sur la table Sony avec cible SoC 80 °C. |
| `ps5-rtc.patch` | Horloge temps réel `ps5_rtc` de la console, en lecture seule (heure correcte au démarrage, #91/#111). |

### 3.4 Veille `suspend-to-idle` (matériel)

| Patch | Rôle |
|---|---|
| `ps5-s2idle.patch` | Entrée et reprise en `s2idle` pour les périphériques PS5 (ICC, AHCI, xHCI, Ethernet, LED, amdgpu) ; nécessite `CONFIG_SUSPEND=y` (activé). |
| `ps5-s2idle-bt-wake.patch` | Réveil depuis `s2idle` par le bouton PS de la DualSense (Bluetooth) : le xHCI Salina garde le port Bluetooth interne en U0 (#119). |

> L'image expérimentale conserve le service `ps5-no-sleep` qui désactive la veille système et
> l'écran. Les patchs s2idle sont présents dans le noyau mais ne s'activent pas tout seuls.

### 3.5 Bluetooth et Wi-Fi noyau (matériel)

| Patch | Rôle |
|---|---|
| `ps5-bluetooth.patch` | Bluetooth de la PS5 : support des puces **Pro MediaTek** (`0e8d:3605`), **MediaTek** (`0e8d:3603`, pas de setup ISO), **IW620** (`1286:2059`, clé de liaison) ; le xHCI Salina est gardé en D0 (#78) et protégé d'une rafale de requêtes (#83). |
| `ps5-mt7921-no-fw-ps.patch` | MediaTek **MT7921E** (Wi-Fi interne PCIe de la PS5 d'origine/slim) : désactive la veille du firmware, qui peut faire tomber le southbridge de la PS5 (officiel #89). |

### 3.6 Série « Oberon » : fiabilisation du matériel PS5 (12 patchs)

Patches de robustesse (cycle de vie matériel, ACPI, IRQ, DMA) principalement pour la PS5
Original/Slim (Oberon).

| Patch | Rôle |
|---|---|
| `ps5-oberon-power-fan-hwmon.patch` | Étend le gouverneur CPU/GPU, le ventilateur et MP1 : états de puissance, télémétrie et capteurs hwmon cohérents. |
| `ps5-oberon-gpuvm-fence-memory.patch` | Fences/IRQ de la mémoire GPU (GPUVMs) : gestion des IRQ et de la libération mémoire des fences. |
| `ps5-oberon-gfx-ip-lifecycle.patch` | Cycle de vie du bloc graphique GFX : initialisation, arrêt et reprise propres (RLC, GFX10). |
| `ps5-oberon-acpi-idle.patch` | Support ACPI Oberon : découverte des tables/stubs ACPI de la PS5 et états d'inactivité du processeur (`drivers/acpi/processor_idle.c`). |
| `ps5-oberon-acpi-match-hardening.patch` | Vérifie strictement les descripteurs ACPI Oberon et la topologie LAPIC ; une table non conforme fait tourner la console sans ce support ACPI (donc sans les optimisations qui en dépendent). |
| `ps5-oberon-spcie-icc-lifetime.patch` | Libère correctement entrées et IRQ ICC si l'initialisation de SPCIE échoue. |
| `ps5-oberon-df-profile-context.patch` | Met en cache les profils de fréquence de la mémoire (DF) avec une durée de vie et une propriété sûres ; évite du trafic mailbox inutile. |
| `ps5-oberon-gfx-admission.patch` | Acquitte la demande GFX initiale avant d'admettre la politique HOST (démarrage du gouverneur GPU). |
| `ps5-oberon-ttm-dma-lifetime.patch` | Couverture SG et durée de vie du mapping DMA pour TTM (tables de pages GPU). |
| `ps5-oberon-gpuvm-kfd-completion.patch` | Invalidation PASID et propagation des erreurs de complétion (KFD/GPUVM, flush TLB). |
| `ps5-oberon-spcie-lifecycle.patch` | Bornes d'attente à l'initialisation, sérialisation des requêtes ICC, validation des réponses (SPCIE, xHCI PS5, RTC). |
| `ps5-oberon-salina-lifecycle.patch` | Durée de vie SATA (AHCI Salina) et xHCI : requêtes ICC vérifiées, gestion propre des ressources au démarrage/arrêt. |
| `ps5-oberon-mts-lifecycle.patch` | Ethernet Salina MTS : cycle de vie, PHY et propriété du DMA (démarrage/arrêt/récupération). |

La série Oberon compte 13 patchs. Avec les 17 patchs des sections 3.1 à 3.5, la série
`series` contient bien 30 patchs au total.

---

## 4. Pilote Wi-Fi IW620 (`moal`/`mlan`, NXP mwifiex)

Compilé à part contre le noyau expérimental et installé dans
`/usr/lib/modules/7.3.9-experimental/extra/ps5-iw620/`.

### Patchs appliqués (dans l'ordre)

| Patch | Rôle |
|---|---|
| `ps5-iw620.patch` | Port PS5 du pilote IW620 + contournement de stabilité des scans en état connecté. |
| `ps5-iw620-cmd-timeout-recover.patch` | Sur timeout d'une commande firmware : libère la commande et réveille l'attente ioctl, puis décide de continuer ou de déclarer un blocage. |
| `ps5-iw620-kernel71-compat.patch` | Compatibilité API cfg80211 pour noyaux ≥ 7. |
| `ps5-iw620-kernel72-compat.patch` | Compatibilité chaînes/cfg80211 noyau 7.2. |
| `ps5-iw620-kernel73-compat.patch` | Compatibilité API cfg80211 noyau 7.3 (cookies management TX et remain-on-channel). |
| `ps5-iw620-rtnl-bounded-wait.patch` | Borne les allers-retours firmware de `woal_cfg80211_dump_station_info()` pour qu'un firmware mort ne bloque pas RTNL. |
| `ps5-iw620-he.patch` | Corrige le profil **5 GHz HE (Wi-Fi 6)** de l'IW620 (firmware, association, cfg80211) ; demande un timeout TX BA nul. |
| `ps5-iw620-tx-min128.patch` | Complète à 128 octets les petits transferts DMA TX (longueurs réelles et propriété DMA conservées). |
| `ps5-iw620-tx-priority.patch` | Remappe les TID TX STA de l'IW620 (1→2, 3→0, 5→4) dans leur catégorie d'accès pour éviter des blocages de priorité. |
| `ps5-iw620-fresh-fw.patch` | Réinitialise l'IW620 au probe si un firmware d'un ancien noyau tourne encore, pour le retélécharger proprement ; signale un échec d'association sans réponse. |
| `ps5-iw620-no-tdls.patch` | N'annonce plus TDLS : le firmware IW620 rejette `TDLS_OPERATION`, ce qui finissait en déconnexion et commande de scan bloquée. |
| `ps5-iw620-rest-resume.patch` | **Ajouté en expérimental** : fait revenir l'IW620 après le mode repos (ACPI S3) ; retélécharge le firmware et re-probe après ~10 s (`ps5_rest_fw_delay_ms`). |
| `ps5-iw620-c1-qos.patch` | **Ajouté en expérimental (Bazzite)** : demander une latence CPU de 1 µs (au lieu de 0) pendant que le Wi-Fi est connecté permet aux cœurs inactifs d'entrer en **C1** (~97 % du temps au repos sur la console de l'auteur). Actif seulement si l'ACPI Oberon est reconnu et la carte PCIE9097 ; désactivable avec `moal.iw620_c1_qos=0`. |
| `ps5-iw620-roc-bounded-wait.patch` | **Ajouté en expérimental (Bazzite)** : une demande remain-on-channel n'attend plus indéfiniment un firmware muet (cause de gel complet du réseau, #60). |
| `ps5-iw620-txpower-bounded-wait.patch` | **Ajouté en expérimental (Bazzite)** : la requête de puissance TX a une attente bornée au lieu de bloquer tout le réseau si le firmware ne répond plus. |

### Fichiers de configuration du pilote

| Fichier | Build normale | Build expérimentale |
|---|---|---|
| `/etc/modprobe.d/moal.conf` | `ps_mode=2`, `auto_ds=2`, `amsdu_disable=1`, `ext_scan=2`, etc. | identique |
| `/etc/modprobe.d/ps5-experimental.conf` | absent | `options moal ps_mode=0` (veille Wi-Fi désactivée : avec `ps_mode=2`, le pilote partait en boucles de reset sous charge, constat Bazzite) |
| `/etc/modules-load.d/moal` | oui | oui |
| `ps5-stage-firmware.service`, `ps5-bt-quiet.service`, `ps5-stage-gpu-firmware.service` | oui | oui |

---

## 5. Options du noyau

Le noyau expérimental combine trois couches de configuration :

1. `.config` de rmux (`shitshow`) pour Linux 7.3.9 ;
2. `kernel-experimental/netfilter.config` (réseau, firewall, Samba, Docker/VLAN) — les
   options réseau de la branche `kernel`, sans la ligne `CONFIG_LOCALVERSION="-custom"` ;
3. `kernel-experimental/experimental.config` (USB, RAM, Bluetooth, drivers, etc.).

Le constructeur applique ces options avant `make olddefconfig`, puis **vérifie** chaque option
obligatoire dans le `.config` final : une option obligatoire qui disparaît fait échouer le build.

### 5.1 Options de `kernel-experimental/experimental.config`

| Option | Valeur | Effet |
|---|---|---|
| `CONFIG_LOCALVERSION` | `"-experimental"` | Version `7.3.9-experimental`, paquet séparé. |
| `CONFIG_KEXEC_HANDOVER_ENABLE_DEFAULT` | `n` | **Mémoire** : le handover kexec réservait ~1,6 Go de CMA « scratch » inutilisable pour les tampons GPU. Désactivé comme Bazzite → environ **1,5 Go de RAM rendus** (on passe d'environ 7 Go à 8,5 Go disponibles sur le GPU/la console). |
| `CONFIG_LOG_BUF_SHIFT` | `20` | Journal du noyau **1 Mo** au lieu de 256 Ko (plus de messages PS5 conservés). |
| `CONFIG_USB_AUTOSUSPEND_DELAY` | `-1` | **Plus de mise en veille automatique des USB** : un SSD ou disque USB sur la PS5 ne se coupe plus après 2 s d'inactivité. |
| `CONFIG_SUSPEND` | `y` | Nécessaire aux patchs s2idle (la build normale ne l'a pas). |
| `CONFIG_RTC_HCTOSYS` / `CONFIG_RTC_HCTOSYS_DEVICE` | `y` / `"rtc0"` | Heure de la console lue au démarrage via `ps5_rtc`. |
| `CONFIG_PS5_GPUFREQ` | `n` | Désactive l'ancien gouverneur GPU de rmux ; remplacé par celui de `ps5-gpu.patch`. |
| `CONFIG_MT7921E` | `m` | Wi-Fi MediaTek PCIe (PS5 d'origine/slim), avec le patch qui coupe la veille firmware. |
| `CONFIG_NF_CONNTRACK_NETBIOS_NS` | `m` | Suivi NetBIOS pour le service `samba-client` de firewalld (**Samba / firewall**). |
| `CONFIG_LOGITECH_FF`, `LOGIRUMBLEPAD2_FF`, `LOGIG940_FF`, `LOGIWHEELS_FF` | `y` | Retour de force des volants/manettes Logitech. |
| `CONFIG_ACPI_EC` / `CONFIG_ACPI_BATTERY` | `y` / `m` | ACPI EC et batterie (docks, capteurs, drivers externes Bazzite). |
| `CONFIG_MEDIA_PCI_SUPPORT` / `CONFIG_VIDEO_TW68` | `y` / `m` | Support média PCI + plus petit driver qui tire les dépendances vidéo (comme Bazzite). |
| `CONFIG_SERIAL_DEV_BUS` / `CONFIG_MMC` | `m` / `m` | Dépendances pour les drivers Bluetooth UART/SDIO. |
| `CONFIG_BT_HCIUART` | `m` | Bluetooth série/UART. |
| `CONFIG_BT_HCIUART_QCA`, `_ATH3K`, `_MRVL`, `_H4` | `y` | Protocoles Bluetooth UART Qualcomm, Atheros, Marvell. |
| `CONFIG_BT_HCIVHCI`, `BT_ATH3K`, `BT_INTEL_PCIE`, `BT_HCIBCM4377`, `BT_MTKSDIO`, `BT_MTKUART`, `BT_VIRTIO` | `m` | **Drivers Bluetooth en plus** : HCI virtuel, Atheros, Intel PCIe, Broadcom 4377, MediaTek SDIO/UART, virtio. |
| `CONFIG_PERF_EVENTS_AMD_UNCORE` | `y` | Compteurs de performance AMD (Bazzite). |
| `CONFIG_EROFS_FS` / `CONFIG_OVERLAY_FS` | `y` / `y` | EROFS et overlayfs (utilisés par Bazzite/composefs, utiles pour Docker). |
| `CONFIG_DEBUG_INFO_BTF` / `CONFIG_MODULE_ALLOW_BTF_MISMATCH` | `y` | BTF pour les modules externes (mwifiex...). Déjà présents dans les configs de base ; le conteneur de build a `pahole`. |

Options facultatives non compilées si leurs dépendances manquent (avertissement seulement) :
`CONFIG_BT_HCIUART_INTEL`, `CONFIG_BT_HCIUART_BCM`, `CONFIG_BT_HCIUART_RTL`
(il faut `GPIOLIB` ou `SERIAL_DEV_CTRL_TTYPORT`, absents de la base rmux).

### 5.2 Options réseau / firewall / Samba (fichier `kernel-experimental/netfilter.config`)

Options réseau reprises du noyau custom de la branche `kernel` (Docker, Runtipi, VLAN, firewall) :

- **iptables legacy complet** : `NETFILTER_XTABLES_LEGACY=y`, `IP_NF_IPTABLES_LEGACY=m`,
  `IP6_NF_IPTABLES_LEGACY=m` et les tables `filter`, `nat`, `mangle`, `raw` en IPv4 et IPv6 ;
- **ipset** : `IP_SET`, `IP_SET_HASH_IP`, `_HASH_NET`, `_HASH_NETPORT`, `_HASH_IPPORT`,
  `_BITMAP_IP`, `_BITMAP_PORT`, `_LIST_SET`, `NETFILTER_XT_SET` ;
- **réseau conteneurs** : `MACVLAN`, `MACVTAP`, `VLAN_8021Q`, `BRIDGE_VLAN_FILTERING`,
  `OPENVSWITCH`, `IP_VS` (RR/WRR/SH/NFCT) ;
- **NAT/conntrack** : aides FTP, TFTP, SIP, PPTP, H323, `NF_NAT_*` associés, `PPP`, `PPP_MPPE` ;
- **règles iptables/nftables** : `xt match` string, quota, statistic, recent, connbytes, time,
  u32, length ; `xt target` TCPMSS, CLASSIFY, NOTRACK, TEE, TPROXY ; nft quota, hash,
  dup ipv4/ipv6, socket, synproxy, tproxy ;
- **tc/netem** : `NET_SCH_NETEM`, `NET_SCH_TBF`, `NET_CLS_U32`, `NET_CLS_ACT`,
  `NET_ACT_MIRRED`, `NET_CLS_FLOWER` ;
- **lecture de la config** : `IKCONFIG=y`, `IKCONFIG_PROC=y` (`/proc/config.gz`).

### 5.3 Différences héritées de la base rmux / Linux 7.3.9

En plus des options ci-dessus, le `.config` de rmux pour 7.3.9 change quelques réglages par
rapport au `.config` officiel 7.3.3 :

| Option | Normal (7.3.3 officiel) | Expérimental (7.3.9) |
|---|---|---|
| `CONFIG_X86_PS5_CPUFREQ` | intégré autrement en 7.3.3 | `y` (pilote `ps5-cpufreq` séparé en 7.3.9) |
| `CONFIG_PS5_GPUFREQ` | absent | `y` dans rmux, puis **désactivé par nous** (`n`) |
| `CONFIG_MEDIA_SUPPORT` + V4L2/videobuf2/UVC | absent | `m` + sous-modules (déjà dans la base rmux ; Bazzite aussi) |
| `CONFIG_EROFS_FS`, `CONFIG_OVERLAY_FS` | `n`, `m` | `y`, `y` (notre config) |
| `CONFIG_KEXEC_HANDOVER_ENABLE_DEFAULT` | `y` | `n` (notre config) |
| `CONFIG_SUSPEND` | `n` | `y` (notre config) |
| `CONFIG_NETFILTER_XTABLES_LEGACY` | `n` | `y` (notre config) |
| `CONFIG_IKCONFIG` | `n` | `y` (notre config) |
| `CONFIG_MT7921E` | `m` | `n` dans rmux, **réactivé** `m` par nous |
| `CONFIG_RTC_HCTOSYS` | `y` | `n` dans rmux, **réactivé** `y` par nous |
| `CONFIG_LSM` | `landlock,lockdown,yama,integrity,apparmor` | identique (Bazzite utilise SELinux, nous gardons AppArmor comme la build normale) |

### 5.4 Liste complète des options actives en plus

Voir l'annexe A en fin de document : toutes les options qui passent de désactivée/absente à
active (`y`/`m`) ou changent de valeur entre le `.config` normal (`kernel-7.3.3-da36fbe`) et
le `.config` expérimental (après `make olddefconfig`). Environ 150 options, dont beaucoup
sont tirées automatiquement par les dépendances (médias/V4L2, netfilter, Bluetooth, MPLS...).
Les différences de compilateur hôte (`GCC_VERSION`, `PAHOLE_VERSION`, options `CC_HAS_*`)
sont exclues : elles dépendent de la machine qui compile, pas de la build.

---

## 6. Autres fichiers du noyau et services embarqués

Le RPM expérimental contient les mêmes aides que `linux-ps5` :

- `/boot/vmlinuz-7.3.9-experimental`, `System.map`, `config` ;
- `/usr/lib/modules/7.3.9-experimental/` (modules du noyau + `build/` pour compiler des
  modules externes) ;
- `ps5-stage-firmware.service` + `/usr/local/sbin/ps5-stage-firmware` (copie du firmware
  Wi-Fi IW620 depuis la partition EFI) ;
- `ps5-bt-quiet.service` + `/usr/local/sbin/ps5-bt-quiet` (coupe un hci fantôme, active le bon) ;
- `ps5-stage-gpu-firmware.service` + `/usr/local/sbin/ps5-stage-gpu-firmware` (firmware GPU
  PS5 Pro/Viola) ;
- `/etc/modprobe.d/moal.conf`, `/etc/modprobe.d/ps5-experimental.conf`,
  `/etc/modules-load.d/moal` ;
- modules Wi-Fi IW620 dans `extra/ps5-iw620/` (`moal.ko`, `mlan.ko`).

Le script `%post` du RPM reconstruit l'initramfs avec `dracut` et copie le noyau + l'initrd
sur la partition EFI (`/boot/efi/bzImage` et `initrd.img`, avec sauvegarde `.base`).

---

## 7. Ligne de commande du noyau (cmdline)

| Build normale (`boot/cmdline.txt`) | Build expérimentale (`distros/fedora-exp/cmdline.txt`) | Pourquoi |
|---|---|---|
| `root=LABEL=__DISTRO__ rw rootwait` | identique (label `fedora-exp`) | partition racine de l'image |
| `console=ttyTitania0 console=tty0` | identique | console |
| `mitigations=off preempt=full` | identique | performances |
| `video=DP-1:1920x1080@60` | **retiré** | rejeté par le noyau Bazzite à chaque détection d'écran (« User-defined mode not supported ») ; la pile d'affichage FLAVA3/VERDE gère les modes |
| `idle=halt` | **retiré** | remplacé par la gestion d'inactivité Bazzite/ACPI Oberon |
| — | `tsc=nowatchdog` | la PS5 n'a ni HPET ni minuteur ACPI PM pour vérifier le TSC : sans ça, pas de minuteurs haute résolution ni de tickless idle (le patch `black-screen-fix` corrige l'écran noir associé) |
| — | `ttm.pages_limit=2621440` | limite de pages TTM (mémoire GPU) comme Bazzite |
| — | `transparent_hugepage=always transparent_hugepage_shmem=within_size thp_anon=16K-2M:inherit thp_shmem=8K-2M:inherit` | pages transparentes mémoire (performances) |
| — | `init_on_alloc=0` | pas de zéroïsation systématique des allocations (performances) |

---

## 8. Espace utilisateur : identique à la Workstation GNOME

L'image expérimentale installe exactement la même liste que
`fedora-workstation_gnome_edition.yaml` :

- GNOME complet (`@workstation-product-environment`, GDM, Nautilus, apps GNOME, Firefox),
  session Wayland, autologin `ps5/ps5`, langue FR/EN ;
- Steam, Gamescope, MangoHud, GameMode, codecs RPM Fusion, Flathub, Etcher ;
- `ps5-linux-tools` (`/usr/local/sbin/ps5_control`) + `ps5fan.service` / `ps5boost.service` (ventilateur ON,
  boost ON au démarrage) ;
- PS5 Fedora Manager et PS5 Hardware Control (installés via leurs dépôts) ;
- Wi-Fi interne : `ps5-iw620.service` + `/usr/local/sbin/ps5-iw620-load` (copie du firmware
  depuis EFI, chargement de `moal`, NetworkManager) ;
- zram (`ram / 2`, zstd) ;
- `ps5-no-sleep` (veille système et écran désactivées) ;
- SSH activé (root interdit, mot de passe autorisé), CUPS, Bluetooth, Avahi ;
- Decky Loader, clavier/souris, imprimantes, outils dev, etc. ;
- extensions GNOME préinstallées depuis extensions.gnome.org (version compatible
  avec GNOME 51 choisie au build) : ArcMenu, Bluetooth Battery Monitor, Blur my Shell,
  Clipboard Indicator, Dash to Dock, Dhruva, Just Perfection, Tiling Shell, Vitals,
  AppIndicator (paquet Fedora) et GSConnect (paquet Fedora). Les extensions actives
  par défaut sont Bluetooth Battery Monitor, Clipboard Indicator, Dash to Dock,
  Just Perfection, Tiling Shell et Vitals ; les autres sont installées mais désactivées.
  EasyEffects Preset Selector est ignorée tant que son auteur ne publie pas de version
  compatible GNOME 51. La liste est dans `distros/fedora-exp/image.yaml`.

**Seules différences côté logiciels** : le RPM noyau installé est `linux-ps5-experimental`
(via `/opt/rpms/*.rpm`), et le fichier `/etc/modprobe.d/ps5-experimental.conf` est ajouté
(`ps_mode=0`). Le nom de l'image et sa description changent aussi.

---

## 9. Ce qui n'est pas repris de Bazzite

Cette image n'est **pas** Bazzite : c'est Fedora GNOME + le noyau de Bazzite.

- pas de couche image Bazzite/bootc, pas de Steam Game Mode KDE, pas de `rpm-ostree` ;
- pas de Mesa/RADV modifié ni DirectMesh (nous gardons Mesa Fedora standard) ;
- pas de loader PS5 modifié (nous gardons le loader/`kexec.sh` du dépôt) ;
- pas de pilotes externes Bazzite (`image/kmods` : ACPI EC/batterie System76/AYANEO,
  carte Elgato sc0710...) ;
- pas de patchs `ps5-bazzite-deck/kernel/patches` au-delà de la série : rien d'autre n'est
  modifié dans l'image ;
- les options `CONFIG_LSM` restent AppArmor (Bazzite met SELinux) ;
- le service `ps5-no-sleep` reste actif : la veille n'est pas utilisée malgré les patchs s2idle.

---

## 10. Construire, installer, revenir en arrière

### Lancer le build

- **GitHub Actions** : onglet *Actions* → *Experimental GNOME (kernel patché)* →
  *Run workflow*. Un push qui modifie `kernel-experimental/`, `distros/fedora-exp/` ou le
  workflow lance aussi le build.
- **En local** (avec Docker) :

  ```bash
  ./build_image.sh --distro fedora-exp --variant image --img-size 16000
  # noyau seul :
  ./build_image.sh --distro fedora-exp --variant image --kernel-only
  ```

Résultats : `output/ps5-fedora-gnome-experimental.img` et
`linux-bin-experimental/linux-ps5-experimental-7.3.9-1.x86_64.rpm`.
Le workflow publie dans la pré-release `ps5-fedora-exp` : volumes 7z de l'image, `.sha256` et
le RPM du noyau.

### Flash et retour arrière

1. Télécharger tous les volumes `ps5-fedora-gnome-experimental.img.7z.*` et le `.sha256`.
2. `sha256sum -c ps5-fedora-gnome-experimental.sha256`
3. `cat ps5-fedora-gnome-experimental.img.7z.* > ps5-fedora-gnome-experimental.img.7z`
4. `7z x ps5-fedora-gnome-experimental.img.7z`
5. `sudo dd if=ps5-fedora-gnome-experimental.img of=/dev/sdX bs=4M status=progress`

Pour revenir au noyau normal : réinstaller une image normale du dépôt. Sur une console déjà
installée, si le noyau expérimental a été installé par RPM, les fichiers
`/boot/efi/bzImage.base` et `/boot/efi/initrd.img.base` contiennent l'ancien noyau :

```bash
sudo cp /boot/efi/bzImage.base    /boot/efi/bzImage
sudo cp /boot/efi/initrd.img.base /boot/efi/initrd.img
sudo reboot
```

---

## 11. Limites et précautions

- Image **de test** : pas encore démarrable ou stable garantie ; rien n'est validé sur console
  par ce dépôt.
- Les patchs d'affichage/carte HDMI de Bazzite sont inclus dans la série (ils sont liés aux
  autres patchs) ; ils n'affectent **que** cette image expérimentale.
- Les autres éditions ne changent pas (noyau 7.3.3 officiel inchangé). Les scripts du
  constructeur de noyau ont été modifiés, donc le cache du noyau normal sera recalculé une
  fois au prochain build normal — le résultat est identique.
- Le noyau expérimental a sa propre version (`7.3.9-experimental`), son propre dossier de
  modules et son propre RPM : il ne remplace pas le paquet `linux-ps5` d'une installation
  normale.
- Si l'image ne démarre pas (écran noir, freeze), revenir à une image normale ou restaurer
  les fichiers `.base`.

---

## Annexe A — Toutes les options actives en plus (`.config` normal → expérimental)

Comparaison de `ps5-linux-patches/.config` (tag `kernel-7.3.3-da36fbe`) et du `.config`
expérimental après `make olddefconfig` (host de test sans `pahole` : `DEBUG_INFO_BTF` et
`MODULE_ALLOW_BTF_MISMATCH` restent `y` dans le conteneur de build ; les options de
compilateur `GCC_VERSION`, `PAHOLE_VERSION`, `CC_HAS_*` sont ignorées). Format :
`OPTION : avant -> après` (`?` = absente du `.config` normal, donc désactivée par défaut).

### Réseau, firewall, Samba, conteneurs

```text
BRIDGE_VLAN_FILTERING : ? -> y
IKCONFIG : n -> y
IKCONFIG_PROC : ? -> y
IP6_NF_FILTER : ? -> m
IP6_NF_IPTABLES_LEGACY : ? -> m
IP6_NF_MANGLE : ? -> m
IP6_NF_NAT : ? -> m
IP6_NF_RAW : ? -> m
IP_NF_FILTER : ? -> m
IP_NF_IPTABLES_LEGACY : ? -> m
IP_NF_MANGLE : ? -> m
IP_NF_NAT : ? -> m
IP_NF_RAW : ? -> m
IP_SET : n -> m
IP_SET_BITMAP_IP : ? -> m
IP_SET_BITMAP_PORT : ? -> m
IP_SET_HASH_IP : ? -> m
IP_SET_HASH_IPPORT : ? -> m
IP_SET_HASH_NET : ? -> m
IP_SET_HASH_NETPORT : ? -> m
IP_SET_LIST_SET : ? -> m
IP_VS : n -> m
IP_VS_NFCT : ? -> y
IP_VS_RR : ? -> m
IP_VS_SH : ? -> m
IP_VS_WRR : ? -> m
MACVLAN : n -> m
MACVTAP : ? -> m
MPLS : n -> y
NETFILTER_SKIP_EGRESS : ? -> y
NETFILTER_SYNPROXY : ? -> m
NETFILTER_XTABLES_LEGACY : n -> y
NETFILTER_XT_MATCH_CONNBYTES : n -> m
NETFILTER_XT_MATCH_LENGTH : n -> m
NETFILTER_XT_MATCH_QUOTA : n -> m
NETFILTER_XT_MATCH_RECENT : n -> m
NETFILTER_XT_MATCH_STATISTIC : n -> m
NETFILTER_XT_MATCH_STRING : n -> m
NETFILTER_XT_MATCH_TIME : n -> m
NETFILTER_XT_MATCH_U32 : n -> m
NETFILTER_XT_SET : ? -> m
NETFILTER_XT_TARGET_CLASSIFY : n -> m
NETFILTER_XT_TARGET_NOTRACK : ? -> m
NETFILTER_XT_TARGET_TCPMSS : n -> m
NETFILTER_XT_TARGET_TEE : n -> m
NETFILTER_XT_TARGET_TPROXY : n -> m
NET_ACT_MIRRED : ? -> m
NET_CLS_ACT : n -> y
NET_CLS_FLOWER : n -> m
NET_CLS_U32 : n -> m
NET_MPLS_GSO : ? -> m
NET_NSH : n -> m
NET_SCH_NETEM : n -> m
NET_SCH_TBF : n -> m
NFT_DUP_IPV4 : n -> m
NFT_DUP_IPV6 : n -> m
NFT_HASH : n -> m
NFT_QUOTA : n -> m
NFT_SOCKET : n -> m
NFT_SYNPROXY : n -> m
NFT_TPROXY : n -> m
NF_CONNTRACK_BROADCAST : ? -> m
NF_CONNTRACK_FTP : n -> m
NF_CONNTRACK_H323 : n -> m
NF_CONNTRACK_NETBIOS_NS : n -> m
NF_CONNTRACK_OVS : ? -> y
NF_CONNTRACK_PPTP : n -> m
NF_CONNTRACK_SIP : n -> m
NF_CONNTRACK_TFTP : n -> m
NF_CT_PROTO_GRE : ? -> y
NF_DUP_IPV4 : n -> m
NF_DUP_IPV6 : n -> m
NF_NAT_FTP : ? -> m
NF_NAT_H323 : ? -> m
NF_NAT_OVS : ? -> y
NF_NAT_PPTP : ? -> m
NF_NAT_SIP : ? -> m
NF_NAT_TFTP : ? -> m
OPENVSWITCH : n -> m
PPP : n -> m
PPP_MPPE : ? -> m
SLHC : ? -> m
VLAN_8021Q : n -> m
```

### Bluetooth, série, MMC

```text
BT_ATH3K : n -> m
BT_HCIBCM4377 : n -> m
BT_HCIUART : n -> m
BT_HCIUART_ATH3K : ? -> y
BT_HCIUART_H4 : ? -> y
BT_HCIUART_MRVL : ? -> y
BT_HCIUART_QCA : ? -> y
BT_HCIUART_SERDEV : ? -> y
BT_HCIVHCI : n -> m
BT_INTEL_PCIE : n -> m
BT_MTKSDIO : ? -> m
BT_MTKUART : ? -> m
BT_QCA : ? -> m
BT_VIRTIO : n -> m
MMC : n -> m
MMC_BLOCK : ? -> m
SERIAL_DEV_BUS : n -> m
```

### Média, vidéo, audio USB (tirés par `MEDIA_PCI_SUPPORT`/`VIDEO_TW68`)

```text
MEDIA_CAMERA_SUPPORT : ? -> y
MEDIA_CONTROLLER : ? -> y
MEDIA_PCI_SUPPORT : ? -> y
MEDIA_SUPPORT : n -> m
MEDIA_SUPPORT_FILTER : ? -> y
MEDIA_USB_SUPPORT : ? -> y
SND_USB_AUDIO_USE_MEDIA_CONTROLLER : ? -> y
USB_VIDEO_CLASS : ? -> m
USB_VIDEO_CLASS_INPUT_EVDEV : ? -> y
UVC_COMMON : ? -> m
V4L2_ASYNC : ? -> m
V4L2_FWNODE : ? -> m
VIDEOBUF2_CORE : ? -> m
VIDEOBUF2_DMA_SG : ? -> m
VIDEOBUF2_MEMOPS : ? -> m
VIDEOBUF2_V4L2 : ? -> m
VIDEOBUF2_VMALLOC : ? -> m
VIDEO_CAMERA_LENS : ? -> y
VIDEO_CAMERA_SENSOR : ? -> y
VIDEO_DEV : ? -> m
VIDEO_TW68 : ? -> m
VIDEO_V4L2_I2C : ? -> y
VIDEO_V4L2_SUBDEV_API : ? -> y
```

### Systèmes de fichiers et divers

```text
DRM_AMD_DC_DCE : ? -> y
FW_CACHE : ? -> y
KEXEC_HANDOVER_ENABLE_DEFAULT : y -> n
TEXTSEARCH : ? -> y
TEXTSEARCH_BM : ? -> m
TEXTSEARCH_FSM : ? -> m
TEXTSEARCH_KMP : ? -> m
```

### Matériel PS5, ACPI, veille, horloges, entrées

```text
ACPI_BATTERY : n -> m
ACPI_EC : n -> y
ACPI_SLEEP : ? -> y
EROFS_FS : n -> y
EROFS_FS_BACKED_BY_FILE : ? -> y
EROFS_FS_POSIX_ACL : ? -> y
EROFS_FS_SECURITY : ? -> y
EROFS_FS_XATTR : ? -> y
EROFS_FS_ZIP : ? -> y
EROFS_FS_ZIP_LZMA : ? -> y
LOGIG940_FF : n -> y
LOGIRUMBLEPAD2_FF : n -> y
LOGITECH_FF : n -> y
LOGIWHEELS_FF : n -> y
OVERLAY_FS : m -> y
PERF_EVENTS_AMD_UNCORE : m -> y
PM_GENERIC_DOMAINS_SLEEP : ? -> y
PM_SLEEP : ? -> y
PM_SLEEP_SMP : ? -> y
SUSPEND : n -> y
SUSPEND_FREEZER : ? -> y
VT_CONSOLE_SLEEP : ? -> y
XZ_DEC_MICROLZMA : n -> y
```

