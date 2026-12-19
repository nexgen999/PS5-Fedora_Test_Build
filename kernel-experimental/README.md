# Noyau expérimental (édition GNOME `fedora-exp`)

Espace de test séparé : **aucune autre image du dépôt ne l'utilise**.

Documentation détaillée (tous les changements par rapport à une build normale) :
[doc/experimental_build_fr.md](../doc/experimental_build_fr.md).

Ce que contient le noyau expérimental (`linux-ps5-experimental`) :

- base **Linux 7.3.9** (le reste du dépôt est sur Linux 7.3.3 ; le `.config` de rmux
  annonce encore 7.3.1, le tag `v7.3.9` est donc épinglé dans `build_image.sh`) ;
- le patch PS5 de rmux (`VivaLaVent/ps5-linux-patches-rmux`, branche `shitshow`) ;
- les **30 patchs** de `VivaLaVent/ps5-bazzite-deck` (`kernel/patches/series`) :
  gouverneurs CPU/GPU, Bluetooth (Pro/MediaTek/IW620), RTC, ventilateur,
  veille s2idle, affichage, etc. ;
- les options de `kernel-experimental/experimental.config` :
  - USB sans mise en veille (`CONFIG_USB_AUTOSUSPEND_DELAY=-1`) ;
  - ~1,5 Go de RAM rendus (`CONFIG_KEXEC_HANDOVER_ENABLE_DEFAULT=n`) ;
  - journal noyau 1 Mo (`CONFIG_LOG_BUF_SHIFT=20`) ;
  - drivers Bluetooth en plus (UART, Intel, Broadcom, Realtek, Qualcomm,
    Atheros, MediaTek, virtio...) ;
  - manettes/volants Logitech, ACPI EC/batterie, media PCI/tw68 ;
- **et** les options reseau/firewall de `kernel-experimental/netfilter.config`
  (reprises de la branche `kernel`) : iptables legacy,
  ipset, macvlan, VLAN, tc/netem, nftables en plus, Samba/firewall
  (`CONFIG_NF_CONNTRACK_NETBIOS_NS=m`).
- pilote Wi-Fi IW620 épinglé (`1ce8d66`) avec les patchs Bazzite en plus
  (`rest-resume`, `c1-qos`, `roc-bounded-wait`, `txpower-bounded-wait`) et
  `ps_mode=0` (pas de veille Wi-Fi).

## Fichiers

| Fichier | Rôle |
|---|---|
| `experimental.config` | options ajoutées au noyau expérimental |
| `netfilter.config` | options réseau/firewall (iptables legacy, ipset, VLAN, nftables...) |
| `../distros/fedora-exp/` | l'édition Fedora GNOME expérimentale (`image.yaml`, `cmdline.txt`) |
| `../.github/workflows/experimental-gnome.yml` | build au push sur `experimental` (partie expérimentale) ou manuel : noyau + image, publiés en pré-release `ps5-fedora-exp` |

Les sources (patchs Bazzite, patch rmux, pilote Wi-Fi) sont téléchargées à des
commits précis définis dans `build_image.sh` (`EXPERIMENTAL_*`), pas copiées ici.

## Lancer le build

Dans GitHub : onglet **Actions** → **Experimental GNOME (kernel patché)** →
**Run workflow**.

En local (avec Docker) :

```bash
./build_image.sh --distro fedora-exp --variant image --img-size 16000
```

Le résultat est `output/ps5-fedora-gnome-experimental.img`, le noyau
`linux-bin-experimental/linux-ps5-experimental-*.rpm`. Les images normales
(`linux-bin/`, `output/ps5-fedora-*`) ne sont pas touchées.

## Retour arrière sur la console

Le noyau expérimental s'installe à côté du noyau normal (`linux-ps5`) et
sauvegarde le noyau de démarrage actuel en `bzImage.base` / `initrd.img.base`
sur la partition EFI. Pour revenir au noyau normal, réinstaller l'image normale
(ou restaurer ces fichiers `.base`).
