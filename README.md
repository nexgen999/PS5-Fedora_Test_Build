# Noyaux custom PS5 — branche `kernel`

Cette branche ne construit que les **trois noyaux custom PS5** pour Docker et le réseau :

- `ps5-fedora-kernel-custom.rpm` (Fedora)
- `ps5-ubuntu2604-kernel-custom.deb` (Ubuntu 26.04)
- `ps5-proxmox-kernel-custom.deb` (Proxmox VE 8)

Chaque noyau reprend les sources et le patch PS5 officiel (`kernel-7.3.3-faffc7a`), avec
les options de `kernel-custom/netfilter.config` en plus : iptables legacy, ipset,
macvlan/macvtap, VLAN, tc/netem, nftables, aides conntrack et `/proc/config.gz`.
Il s'installe **à côté** de `linux-ps5` sous le nom `linux-ps5-custom` (version suffixe
`-custom`) et sauvegarde le noyau de démarrage en `bzImage.base` / `initrd.img.base`.

## Contenu de la branche

| Chemin | Rôle |
|---|---|
| `kernel-custom/netfilter.config` | options noyau ajoutées (obligatoires et facultatives) |
| `kernel-custom/plan.sh` | décide quels noyaux reconstruire selon l'empreinte des entrées |
| `kernel-custom/README.md` | détail du fonctionnement et des options |
| `.github/workflows/kernel-custom.yml` | workflow de build et de publication |
| `build_image.sh` | constructeur noyau (`--kernel-only`, `CUSTOM_CONFIG`) |
| `docker/kernel-builder/` | compilation du noyau |
| `docker/kernel-builder-rpm/` | empaquetage `.rpm` et `.deb` |
| `distros/<distro>/image.yaml` | nom d'image minimal pour résoudre la distribution |
| `doc/docker_runtipi-setup_full*.md` | installation Docker + Runtipi avec le noyau custom |

## CI et releases

Un push sur `kernel` qui touche `kernel-custom/**`, le workflow ou les recettes de
packaging déclenche `kernel-custom.yml`. Le workflow peut aussi être lancé à la main avec
l'option `force`. `plan.sh` compare l'empreinte des entrées à celle publiée dans chaque
release : rien n'est recompilé quand tout est à jour.

Les paquets sont publiés dans les pré-releases à tag fixe :

- `ps5-fedora-kernel-custom`
- `ps5-ubuntu2604-kernel-custom`
- `ps5-proxmox-kernel-custom`

## Build local

Avec Docker :

```bash
CUSTOM_CONFIG=kernel-custom/netfilter.config \
  ./build_image.sh --distro fedora --variant image --kernel-only

CUSTOM_CONFIG=kernel-custom/netfilter.config \
  ./build_image.sh --distro ubuntu2604 --variant image --kernel-only

CUSTOM_CONFIG=kernel-custom/netfilter.config \
  ./build_image.sh --distro proxmox --variant image --kernel-only
```

Les paquets arrivent dans `linux-bin/`. Le noyau compilé contient un suffixe `-custom`.

## Documentation

- [`kernel-custom/README.md`](kernel-custom/README.md) — options et fonctionnement
- [`doc/README.md`](doc/README.md) — index de la branche
- [`doc/docker_runtipi-setup_full.md`](doc/docker_runtipi-setup_full.md) / [`doc/docker_runtipi-setup_full_en.md`](doc/docker_runtipi-setup_full_en.md) — Docker + Runtipi sur la PS5
