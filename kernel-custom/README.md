# Noyaux custom PS5 (branche `kernel`)

Cette branche construit trois noyaux custom, un par distribution, à partir de la
dernière version du noyau PS5 officiel (`PATCHES_REF` dans `build_image.sh`) et du
pack complet d'options de `netfilter.config` (195 options : réseau, Docker, VLAN,
pare-feu, iptables legacy, ipset, tc/QoS, tunnels, agrégation, VM/Proxmox, stockage)
plus `CONFIG_LOCALVERSION="-custom"` :

- `ps5-fedora-kernel-custom.rpm`
- `ps5-ubuntu2604-kernel-custom.deb`
- `ps5-proxmox-kernel-custom.deb`

Le noyau compilé s'appelle donc `7.3.8-custom` (par exemple) et le paquet
`linux-ps5-custom`. Les paquets sont publiés dans les pré-releases à tag fixe
`ps5-<distro>-kernel-custom`. Ils s'installent à côté de `linux-ps5` et sauvegardent
le noyau de démarrage en `bzImage.base` / `initrd.img.base`.

## Fonctionnement

- `.github/workflows/upstream-patches-watch.yml` tourne chaque nuit : quand
  `ps5-linux/ps5-linux-patches` publie un nouveau tag `kernel-<version>-<sha>`, il met
  à jour `PATCHES_REF` dans `build_image.sh` sur la branche `kernel`, puis lance
  `kernel-custom.yml`. Les trois noyaux sont ainsi toujours reconstruits sur la
  dernière version du noyau PS5 avec nos options.
- `.github/workflows/kernel-custom.yml` se lance au push sur `kernel` (chemins
  `kernel-custom/**`, `build_image.sh`, le workflow ou une recette de packaging) ou
  manuellement.
- `plan.sh` compare l'empreinte des entrées (config, commit des patches PS5 de
  `build_image.sh`, recettes) à celle publiée dans `BUILD_INFO` de chaque
  release. Rien n'est recompilé quand tout est à jour ; `force` passe outre.
- `build_image.sh --kernel-only` accepte `CUSTOM_CONFIG` : les options sont vérifiées
  dans le `.config` compilé (une option obligatoire manquante fait échouer le build)
  et le paquet est nommé `linux-ps5-custom`. Le workflow vérifie aussi les modules
  clés (netfilter, virtio, LVM-thin, iSCSI, Ceph, tc, L2TP, team…).

Pour ajouter ou changer des options, modifier `kernel-custom/netfilter.config` sur
cette branche (parties « Obligatoire » et « Optionnel ») : le push relance le build.
Le noyau de base et les recettes viennent de `main` (mêmes sources, mêmes patches).

## Build local

```bash
CUSTOM_CONFIG=kernel-custom/netfilter.config \
  ./build_image.sh --distro fedora --variant image --kernel-only

CUSTOM_CONFIG=kernel-custom/netfilter.config \
  ./build_image.sh --distro ubuntu2604 --variant image --kernel-only

CUSTOM_CONFIG=kernel-custom/netfilter.config \
  ./build_image.sh --distro proxmox --variant image --kernel-only
```

Les paquets arrivent dans `linux-bin/`.

## Documentation

- `README.md` — présentation de la branche, CI et releases
- `doc/docker_runtipi-setup_full.md` / `doc/docker_runtipi-setup_full_en.md` — Docker + Runtipi sur la PS5
