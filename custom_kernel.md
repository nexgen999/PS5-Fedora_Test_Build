# Noyau custom PS5 (Linux 7.3.8)

Toutes les images du dépôt (Fedora 45, Ubuntu 26.04 et Proxmox VE 8) utilisent le même
noyau custom, compilé par la CI à partir du noyau stable Linux et des patchs PS5
`ps5-linux-patches`. Ce document liste **tout ce que le dépôt ajoute** par-dessus ces
sources : réglages du noyau, pilote Wi-Fi, services embarqués, paquetage et installation
dans les images.

## 1. Vue d'ensemble

| Élément | Source |
|---|---|
| Noyau de base | `https://git.kernel.org/.../stable/linux.git`, branche stable lue dans l'en-tête `# Linux/x.y.z` du `.config` des patchs (ici `v7.3.8`) |
| Patchs PS5 | `ps5-linux/ps5-linux-patches`, tag `PATCHES_REF` dans `build_image.sh` (actuellement `kernel-7.3.8-309a293`) |
| Options en plus (Docker, VLAN, ipset…) | `kernel-custom/netfilter.config` |
| Pilote Wi-Fi interne IW620 | `ps5-linux/ps5-linux-mwifiex` (branche `main`) + `nxp-imx/mwifiex` (tag `lf-6.18.2_1.0.0`) et ses patchs |
| Services embarqués | scripts et unités systemd écrits par `docker/kernel-builder/build.sh` |
| Paquets | `linux-ps5` en `.rpm`, `.deb` et `.pkg.tar.zst` |

Le noyau compilé s'appelle toujours **`7.3.8`** (pas de suffixe `-custom`, pas de paquet
séparé) et remplace directement le noyau de l'image.

## 2. Fichiers concernés

| Fichier | Rôle |
|---|---|
| `build_image.sh` | `PATCHES_REF`, `LINUX_REPO`, `PATCHES_REPO`, clonage, application des patchs, copie du `.config`, montage du fragment en `/extra-config` |
| `kernel-custom/netfilter.config` | Fragment de configuration ajouté au noyau (options Docker / homelab) |
| `docker/kernel-builder/Dockerfile` | Image de compilation Debian trixie (gcc croisé amd64, pahole, bc, flex, bison, etc.) |
| `docker/kernel-builder/build.sh` | Compilation, application et vérification du fragment, pilote IW620, helpers PS5, `bluetooth/install.py` |
| `docker/kernel-builder/package-deb.sh` | Paquet `.deb` `linux-ps5` + script `postinst` (initramfs, copie EFI) |
| `docker/kernel-builder-rpm/` | Paquet `.rpm` `linux-ps5` (`Dockerfile`, `build.sh`, `linux-ps5.spec`) |
| `docker/kernel-builder-arch/` | Paquet pacman `.pkg.tar.zst` (`Dockerfile`, `build.sh`, `install.sh`) |
| `.github/workflows/build-image.yml` | Job `kernel` : compilation unique, cache, publication de l'artefact |
| `.github/workflows/upstream-patches-watch.yml` | Mise à jour automatique de `PATCHES_REF` quand `ps5-linux-patches` publie une release |
| `distros/shared/zz-update-boot` | Hook qui copie `vmlinuz-$KVER` et `initrd.img-$KVER` vers `/boot/efi/bzImage` et `/boot/efi/initrd.img` |
| `distros/fedora-src/common.yaml` (`custom_kernel_rpm`) | Installation du `.rpm` depuis `/opt/rpms` dans les images Fedora |
| `distros/ubuntu2604/image.yaml`, `distros/proxmox/image.yaml` | Installation du `.deb` depuis `/opt/debs` |
| `boot/cmdline.txt`, `boot/vram.txt` | Ligne de commande et taille VRAM utilisées par le chargeur PS5 |

## 3. Fabrication du noyau (étape par étape)

1. `build_image.sh` clone `ps5-linux-patches` sur `PATCHES_REF` (tag, branche ou SHA).
2. Il lit la version cible dans le `.config` des patchs (`# Linux/x86 7.3.8 …`) et clone
   le noyau stable correspondant (`git clone --branch v7.3.8 --depth 1`).
3. Il applique **tous les `*.patch`** des patchs PS5 avec `git apply --exclude=Makefile`,
   puis copie le `.config` des patchs dans `work/linux/.config`.
4. Il monte `kernel-custom/netfilter.config` en lecture seule dans le conteneur
   (`/extra-config`), avec les sources (`/src`), les patchs (`/ps5-linux-patches`) et la
   sortie (`/out`).
5. `docker/kernel-builder/build.sh` :
   - applique chaque ligne `CONFIG_…=…` du fragment avec `scripts/config` (avant
     `make olddefconfig`) ;
   - compile `bzImage` et les modules (`make olddefconfig`, `make bzImage modules`) ;
   - **vérifie** la config obtenue : une option **obligatoire** manquante fait échouer le
     build ; une option **optionnelle** manquante affiche seulement un avertissement ;
   - installe les modules dans `/out/staging`, copie `bzImage`, `System.map` et `.config`,
     installe les en-têtes (pour compiler des modules externes) ;
   - compile le pilote Wi-Fi IW620 (section 5) ;
   - écrit les helpers et services PS5 (section 6) ;
   - lance `bluetooth/install.py` des patchs PS5 pour l'import des appairages Bluetooth ;
   - reconstruit l'index des modules (`depmod -b /out/staging`).
6. Le paquetage dépend de la distribution : `.deb` (Ubuntu, Proxmox), `.rpm` (Fedora),
   `.pkg.tar.zst` (Arch, CachyOS). Le même noyau et le même fragment servent aux trois.

## 4. Fragment de configuration `kernel-custom/netfilter.config`

Ce fichier ajoute au `.config` de `ps5-linux` un pack complet réseau, Docker, VLAN,
pare-feu, ipset, `tc`/QoS, tunnels, agrégation, machines virtuelles (Proxmox VE) et
stockage. Il reprend les options du noyau custom 7.3.3 de la branche `kernel` et les
complète : **195 options** (174 obligatoires, 21 optionnelles). Il ne contient **pas** de
`CONFIG_LOCALVERSION` : le noyau garde son nom 7.3.8 et reste le paquet `linux-ps5`.

Le fragment est monté à **chaque** build par `build_image.sh` (`/extra-config`), appliqué
avant `olddefconfig`, vérifié après compilation (une option obligatoire manquante fait
échouer le build) et inclus dans la clé de cache CI : modifier ce fichier force une
recompilation.

### Partie obligatoire (le build échoue si une option manque)

- **Anciennes tables iptables (iptables-legacy)** : `NETFILTER_XTABLES_LEGACY=y`,
  `IP_NF_IPTABLES_LEGACY=m`, `IP_NF_FILTER=m`, `IP_NF_NAT=m`, `IP_NF_MANGLE=m`,
  `IP_NF_RAW=m`, `IP6_NF_IPTABLES_LEGACY=m`, `IP6_NF_FILTER=m`, `IP6_NF_MANGLE=m`,
  `IP6_NF_RAW=m`, `IP6_NF_NAT=m`.
- **ipset (tous les jeux)** : `IP_SET=m`, `IP_SET_HASH_IP`, `_IPMARK`, `_IPPORT`,
  `_IPPORTIP`, `_IPPORTNET`, `_IPMAC`, `_MAC`, `_NET`, `_NETNET`, `_NETPORT`,
  `_NETPORTNET`, `_NETIFACE`, `IP_SET_BITMAP_IP`, `_IPMAC`, `_PORT`, `IP_SET_LIST_SET`,
  `NETFILTER_XT_SET=m`.
- **Une IP par conteneur / équipement** : `MACVLAN=m`, `MACVTAP=m`.
- **VLAN** : `VLAN_8021Q=m`, `BRIDGE_VLAN_FILTERING=y`.
- **Aides conntrack (FTP, TFTP, SIP, PPTP)** : `NF_CONNTRACK_FTP=m`, `NF_CONNTRACK_TFTP=m`,
  `NF_CONNTRACK_SIP=m`, `NF_CONNTRACK_PPTP=m`, `NF_NAT_FTP=m`, `NF_NAT_TFTP=m`,
  `NF_NAT_SIP=m`, `NF_NAT_PPTP=m`, `PPP=m`.
- **Matchs et cibles iptables courants** : `NETFILTER_XT_MATCH_STRING`, `_QUOTA`,
  `_STATISTIC`, `_RECENT`, `_CONNBYTES`, `_TIME`, `_U32`, `_LENGTH`,
  `NETFILTER_XT_TARGET_TCPMSS`, `_CLASSIFY`, `_NOTRACK`, `_TEE`.
- **Pare-feu en plus** : `NETFILTER_XT_MATCH_IPVS`, `_CONNLIMIT`, `_CONNLABEL`,
  `_SCTP`, `_TCPMSS`, `_POLICY`, `_CPU`, `_DEVGROUP`, `_DSCP`, `_RATEEST`, `_CLUSTER`,
  `_ECN`, `_HL`, `_L2TP`, `_NFACCT`, `_OSF`, `_REALM`, `_IPCOMP`, `_ESP`,
  `NETFILTER_XT_TARGET_HL`, `_AUDIT`, `_DSCP`, `_HMARK`, `_IDLETIMER`, `_TCPOPTSTRIP`,
  `_NFQUEUE`, `NF_CT_PROTO_SCTP=y`, `NF_CONNTRACK_PROCFS=y`, `NETLINK_DIAG=m`,
  `BRIDGE_NF_EBTABLES_LEGACY=m`, `XFRM_SUB_POLICY=y`.
- **tc / QoS** : `NET_CLS_ACT=y`, `NET_SCH_INGRESS`, `NETEM`, `HTB`, `TBF`, `PRIO`,
  `RED`, `SFQ`, `MQPRIO`, `MULTIQ`, `HHF`, `SFB`, `PLUG`, `CBS`, `ETF`, `TAPRIO`,
  `NET_CLS_U32`, `BASIC`, `ROUTE4`, `NET_EMATCH=y` + `CMP`, `U32`, `META`, `TEXT`,
  `IPSET`, `IPT`, `NET_ACT_POLICE`, `GACT`, `VLAN`, `SKBEDIT`, `CSUM`, `CT`, `CTINFO`,
  `NAT`, `MPLS`, `GATE`, `BPF`, `SAMPLE`, `TUNNEL_KEY`, `IFE`, `SIMP`, `IFB=m`.
- **Tunnels, liaisons, agrégation** : `GENEVE=m`, `L2TP=m`, `L2TP_V3=y`, `L2TP_ETH=m`,
  `L2TP_IP=m`, `PPPOE=m`, `PPP_ASYNC=m`, `PPP_SYNC_TTY=m`, `PPP_MULTILINK=y`,
  `PPP_DEFLATE=m`, `PPP_BSDCOMP=m`, `NET_TEAM=m` et tous ses modes (`BROADCAST`,
  `ROUNDROBIN`, `RANDOM`, `ACTIVEBACKUP`, `LOADBALANCE`).
- **Machines virtuelles / Proxmox VE** : `VIRTIO_MMIO`, `VIRTIO_NET`, `VIRTIO_BLK`,
  `VIRTIO_BALLOON`, `VIRTIO_CONSOLE`, `VIRTIO_INPUT`, `VIRTIO_FS`, `NET_9P_VIRTIO=m`,
  `SCSI_LOWLEVEL=y`, `SCSI_VIRTIO=m`, `ISCSI_TCP=m`.
- **Stockage** : `BLK_DEV_NBD=m`, `BLK_DEV_RBD=m`, `CEPH_LIB=m`, `CEPH_FS=m`,
  `F2FS_FS=m`, `EROFS_FS=m`, `DM_THIN_PROVISIONING` (LVM-thin de Proxmox), `DM_SNAPSHOT`,
  `DM_CRYPT`, `DM_CACHE`, `DM_WRITECACHE`, `DM_INTEGRITY`, `DM_VERITY`, `DM_CLONE`,
  `DM_DELAY`, `DM_FLAKEY`, `DM_MULTIPATH=m`.
- **Config lisible au boot** : `IKCONFIG=y`, `IKCONFIG_PROC=y` (donne `/proc/config.gz`).

### Partie optionnelle (avertissement seulement)

- Proxy transparent : `NETFILTER_XT_TARGET_TPROXY=m`, `NFT_TPROXY=m`, `NFT_SOCKET=m`,
  `NFT_SYNPROXY=m`. (`CONFIG_NETFILTER_XT_MATCH_TPROXY` n'existe plus en 7.3 : seule la
  cible reste.)
- nftables en plus : `NFT_QUOTA=m`, `NFT_HASH=m`, `NFT_DUP_IPV4=m`, `NFT_DUP_IPV6=m`,
  `NFT_XFRM=m`, `NFT_OSF=m`.
- Équilibrage de charge : `IP_VS=m`, `IP_VS_RR=m`, `IP_VS_WRR=m`, `IP_VS_SH=m`,
  `IP_VS_NFCT=y`.
- Open vSwitch : `OPENVSWITCH=m`.
- `tc` en plus : `NET_ACT_MIRRED=m`, `NET_CLS_FLOWER=m`.
- Autres aides conntrack : `NF_CONNTRACK_H323=m`, `NF_NAT_H323=m`, `PPP_MPPE=m`.

### Options déjà présentes dans la config `ps5-linux` 7.3.8

Le `.config` amont fournit déjà le socle Docker : `OVERLAY_FS`, `VETH`, `BRIDGE`,
`BRIDGE_NETFILTER`, `VXLAN`, `NF_TABLES`, `NF_TABLES_INET`, `NFT_NAT`, `NFT_MASQ`,
`NFT_REDIR`, `IP_NF_IPTABLES`, `IP6_NF_IPTABLES`, `NF_CONNTRACK`, `NF_NAT`,
`NF_NAT_MASQUERADE`, `NETFILTER_XT_TARGET_MASQUERADE`, `NETFILTER_XT_TARGET_REDIRECT`,
`NETFILTER_XT_MATCH_ADDRTYPE`, `NETFILTER_XT_MATCH_IPRANGE`, `NETFILTER_XT_MATCH_OWNER`,
`IPVLAN`, `DUMMY`, `TUN`, `TAP`, `NAMESPACES` (tous), `CGROUPS` (pids, mémoire, blkio,
devices, freezer…), `SECCOMP`, `KEYS`, `POSIX_MQUEUE`, `FUSE_FS`, `BINFMT_MISC`,
`XFRM_USER`, `INET_ESP`, `INET6_ESP`, `WIREGUARD`, `TLS`, `NET_SCHED`, `NET_CLS_CGROUP`,
`NET_SCH_NETEM`…

### Vérification

- Toutes les options du fragment étaient actives dans le vrai noyau custom 7.3.3
  (config extraite du paquet `ps5-ubuntu2604-kernel-custom.deb` publié).
- Test sur le code source v7.3.8 avec `scripts/config` + `make olddefconfig` (arbre
  v7.3.8 réel) : sur les **195 options**, **0 option obligatoire manquante et 0 option
  optionnelle manquante**. Les options cachées derrière `SCSI_LOWLEVEL` (virtio-scsi,
  iSCSI) sont débloquées par `SCSI_LOWLEVEL=y`.
- Les options activées par effet de bord en 7.3.3 (`MPLS`, `NET_MPLS_GSO`,
  `NF_CONNTRACK_OVS`, `NF_NAT_OVS`, `NET_NSH`, `NETFILTER_SYNPROXY`, `NF_DUP_IPV4/6`,
  `SLHC`, `TEXTSEARCH…`) le sont aussi en 7.3.8 : elles sont sélectionnées par les options
  du fragment (Open vSwitch, `NFT_SYNPROXY`, `NFT_DUP`, `PPP`, `NETFILTER_XT_MATCH_STRING`).
- Seules différences avec le 7.3.3-custom, choisies par `ps5-linux-patches` en 7.3.8 et
  laissées telles quelles : `CFG80211_DEFAULT_PS` désactivé (évitait des blocages Wi-Fi de
  0,9 s sur PS5 Pro), `KEXEC_HANDOVER_ENABLE_DEFAULT` désactivé (réservait ~1,5 Go de RAM
  au démarrage ; `kho=on` le réactive), `CEC_CORE` passé de y à m.

## 5. Pilote Wi-Fi interne NXP IW620 (`moal` / `mlan`)

La PS5 a une carte Wi-Fi NXP IW620 qui n'est pas gérée par le noyau principal : le pilote
est compilé **hors-arbre** à chaque build et embarqué dans le paquet du noyau.

- Dépôt du pilote : `https://github.com/ps5-linux/ps5-linux-mwifiex.git` (branche `main`).
- Base NXP : `https://github.com/nxp-imx/mwifiex.git`, tag `lf-6.18.2_1.0.0`.
- Patchs PS5 appliqués (dans cet ordre) : `ps5-iw620.patch`,
  `ps5-iw620-cmd-timeout-recover.patch`, `ps5-iw620-kernel71-compat.patch`,
  `ps5-iw620-kernel72-compat.patch`, `ps5-iw620-kernel73-compat.patch`,
  `ps5-iw620-rtnl-bounded-wait.patch`, `ps5-iw620-he.patch`,
  `ps5-iw620-tx-min128.patch`, `ps5-iw620-tx-priority.patch`,
  `ps5-iw620-fresh-fw.patch`, `ps5-iw620-no-tdls.patch`.
- Compilation contre les sources du noyau (`KERNELDIR=/src`), puis installation de
  `mlan.ko` et `moal.ko` dans `/usr/lib/modules/<version>/extra/ps5-iw620/`.
- Chargement au boot :
  - `/etc/modules-load.d/moal` charge `moal` ;
  - `/etc/modprobe.d/moal.conf` : `softdep moal pre: cfg80211 mlan`, firmware
    `nxp/pcieuartiw620_combo_v1.bin`, `pcie_int_mode=1`, `drv_mode=1`, `cfg80211_wext=4`,
    `ps_mode=2`, `amsdu_disable=1`, `country_ie_ignore=0`, `beacon_hints=0`, etc.
- Les images Fedora ont en plus leur propre service `ps5-iw620.service` (bloc
  `internal_wifi` de `distros/fedora-src/common.yaml`) qui recopie le firmware depuis
  `/boot/efi` et recharge le module.

## 6. Helpers et services embarqués dans le paquet du noyau

Tous sont écrits par `docker/kernel-builder/build.sh` dans `/out/staging`, donc inclus
dans les paquets `.rpm`, `.deb` et `.pkg.tar.zst`.

| Service | Fichier | Rôle |
|---|---|---|
| `ps5-stage-firmware.service` | `/usr/local/sbin/ps5-stage-firmware` | Recopie `nxp/pcieuartiw620_combo_v1.bin` depuis `/efi`, `/boot/efi` ou `/boot` vers `/lib/firmware` (ou `/etc/firmware` sur système ostree) puis charge `moal`. Lancé avant `systemd-modules-load` (`sysinit.target`). |
| `ps5-bt-quiet.service` | `/usr/local/sbin/ps5-bt-quiet` | Après `bluetooth.service` : coupe les adaptateurs `hciN` à adresse nulle (`00:00:00:00:00:00`) et met sous tension le bon adaptateur Bluetooth. |
| `ps5-stage-gpu-firmware.service` | `/usr/local/sbin/ps5-stage-gpu-firmware` | Sur PS5 Pro uniquement (`1002:13da`) : copie les 8 fichiers `viola_*.bin` de `/boot/efi/lib/firmware/amdgpu` vers `/usr/lib/firmware/amdgpu`, reconstruit l'initramfs (update-initramfs / mkinitcpio / dracut) s'il contient `amdgpu`, puis la déploie (`zz-update-boot` ou copie simple). État dans `/var/lib/ps5-stage-gpu-firmware/deployed`. |
| `ps5-bt-sync.service` | `/usr/local/libexec/ps5-bt-sync` | Installé par `bluetooth/install.py` des patchs PS5 (`--boot-dir /boot/efi --init systemd --destdir /out/staging`) : importe les appairages Bluetooth classiques de la PS5 vers BlueZ. Config `/etc/ps5-bt-sync.conf`, activé via `bluetooth.service.wants`. |

## 7. Paquetage et installation dans les images

### Paquets `linux-ps5`

- **`.deb`** (`package-deb.sh`) : `Provides: linux-image-<kver>, linux-headers-<kver>,
  linux-libc-dev` ; contient `/boot/vmlinuz-<kver>`, `System.map-<kver>`,
  `config-<kver>`, `/lib/modules/<kver>` (dont `extra/ps5-iw620`), les helpers
  `/etc` + `/usr/local` et les en-têtes. `postinst` reconstruit l'initramfs
  (`update-initramfs`, `mkinitcpio` ou `mkinitfs`) puis copie `vmlinuz` et `initrd` vers
  `/boot/efi/bzImage` et `/boot/efi/initrd.img`.
- **`.rpm`** (`linux-ps5.spec`) : `Provides: kernel, kernel-core, kernel-modules,
  kernel-devel` ; mêmes fichiers, plus `%config(noreplace)` pour `moal.conf`,
  `modules-load.d/moal`, `ps5-bt-sync.conf`. `%post` : `depmod`, `dracut --force
  --no-hostonly`, copie vers `/boot/efi/bzImage` et `/boot/efi/initrd.img`.
- **`.pkg.tar.zst`** (`kernel-builder-arch/install.sh`) : même contenu ; `post_install`
  reconstruit l'initramfs avec `mkinitcpio` et copie vers `/boot/efi`.

### Installation par les images

- **Fedora** : le `.rpm` est posé dans `/opt/rpms` et installé par le bloc
  `custom_kernel_rpm` (`rpm -ivh --nosignature --replacefiles /opt/rpms/*.rpm`), puis
  `KVER=$(ls -1t /lib/modules | head -1)`.
- **Ubuntu 26.04** : `dpkg -i /opt/debs/*.deb`, `apt-mark hold linux-ps5`,
  `update-initramfs -c -k "$KVER"`, puis `/etc/kernel/postinst.d/zz-update-boot "$KVER"`.
- **Proxmox VE 8** : un paquet « stub » equivs fournit `proxmox-default-kernel`,
  `proxmox-kernel-6.8`, etc. pour éviter le noyau Proxmox (non bootable sur PS5) ; le
  `.deb` `linux-ps5` est installé ensuite de la même façon qu'Ubuntu.

### Côté boot

- `/boot/efi/bzImage`, `/boot/efi/initrd.img`, `/boot/efi/cmdline.txt`,
  `/boot/efi/vram.txt` (0x20000000) sont lus par le chargeur PS5.
- Ligne de commande (`boot/cmdline.txt`) : `root=LABEL=__DISTRO__ rw rootwait
  console=ttyTitania0 console=tty0 video=DP-1:1920x1080@60 mitigations=off idle=halt
  preempt=full` ; la variante Fedora ajoute `selinux=0`.

## 8. CI et mise à jour automatique

- Le workflow `deploy` (`.github/workflows/trigger-builds.yml`, push sur `main`) lance
  `build-image.yml` pour `fedora`, `ubuntu2604` et `proxmox`.
- Le job `kernel` compile le noyau **une fois** par distribution. Clé de cache :
  `kernel-<format>-<16 premiers caractères du SHA du tag de patchs>-<empreinte>`.
  L'empreinte couvre `docker/kernel-builder/Dockerfile`, `docker/kernel-builder-rpm/Dockerfile`,
  tous les fichiers de `docker/kernel-builder` et `docker/kernel-builder-rpm`,
  `kernel-custom/netfilter.config`, et `PATCHES_REF` / `PATCHES_REPO` / `LINUX_REPO`.
  Si la clé change (tag, script ou fragment modifié), le noyau est recompilé.
- `upstream-patches-watch.yml` tourne chaque jour à 04:00 UTC : il choisit la release
  publiée la plus récente de `ps5-linux-patches` (`published_at`, hors brouillons), remplace
  `PATCHES_REF` dans `build_image.sh`, commit et pousse sur `main` → nouveau `deploy`.
- Si une option obligatoire du fragment est perdue (changement amont, `olddefconfig`),
  le job `kernel` échoue et rien n'est publié.

## 9. Changements depuis le noyau custom 7.3.3

L'ancien noyau custom 7.3.3 (`linux-ps5-custom`, branche `kernel`) n'est plus utilisé :
les images (y compris Runtipi et Cosmos) démarrent le noyau 7.3.8 des images, qui
contient maintenant les options Docker/VLAN/ipset. Entre les tags `kernel-7.3.3-faffc7a`
et `kernel-7.3.8-309a293`, `ps5-linux-patches` a apporté 12 commits :

- port des patchs et de la config de 7.3.3 vers 7.3.8 (`btusb.c` → `btusb_main.c`,
  `amdgpu_amdkfd` ne gère plus GFXOFF sur GC 12, nouvelle option `DRM_AMD_DC_DCE`
  désactivée, `CFG80211_DEFAULT_PS` désactivé) ;
- veille/reprise S3 retravaillée (réveil réécrit, moins d'offsets firmware) ;
- `cpufreq` conservé après la veille, USB-C rallumé après la veille, reset GPU propre,
  hotplug USB des ports avant de la PS5 Pro ;
- image plate en 4K au démarrage à froid corrigée, écran noir après économiseur/DPMS corrigé ;
- horloge RTC détachée de la version système ;
- kexec handover désactivé par défaut (`kho=on` pour le réactiver).

Côté `linux.patch` : 60 fichiers modifiés, nouveaux fichiers `amdgpu_ps5_reset.c`,
`amdgpu_reset.c`, `dcn201_*`, `btusb_main.c`, suppression de `offsets.h`.

## 10. Vérifier sur la PS5

```bash
uname -r                                   # 7.3.8
zcat /proc/config.gz | grep -E 'NETFILTER_XTABLES_LEGACY|IP_NF_IPTABLES_LEGACY|IP_SET=|VLAN_8021Q|MACVLAN|OPENVSWITCH|NF_TABLES='
lsmod | grep -E 'moal|mlan|8021q|ip_set|macvlan|openvswitch'
iptables-legacy -L -n                      # tables legacy (filter, nat, mangle, raw)
ipset list | head                          # ipset répond
ip link add link eth0 name testvlan type vlan id 10 && ip link del testvlan
docker network create testnet && docker network rm testnet
systemctl status ps5-stage-firmware ps5-bt-quiet ps5-stage-gpu-firmware ps5-bt-sync
```

Aucun démarrage réel sur PS5 n'est fait par la CI : ces contrôles sont à faire sur la
console après flashage.
