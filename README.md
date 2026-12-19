# Build expérimentale PS5 — branche `experimental`

Cette branche construit **une seule image** : Fedora Workstation GNOME avec le noyau
Linux 7.3.9 patché pour la PS5 et ses options expérimentales.

- Image : `ps5-fedora-gnome-experimental`
- Noyau : `linux-ps5-experimental` (`7.3.9-experimental`)
- Release : pré-release GitHub à tag fixe `ps5-fedora-exp`
- Workflow : `.github/workflows/experimental-gnome.yml` (push sur `experimental` ou
  lancement manuel)

## Ce que fait la branche

- Base Fedora 45 Workstation GNOME complète, avec GNOME, Steam, codecs et Flathub.
- Noyau Linux 7.3.9 avec le patch PS5 de rmux et les 30 patchs de `ps5-bazzite-deck`.
- Options réseau/firewall de `kernel-experimental/netfilter.config` (iptables legacy,
  ipset, macvlan, VLAN, nftables...) et options de `kernel-experimental/experimental.config`
  (USB sans veille, mémoire, Bluetooth, Wi-Fi IW620 épinglé...).
- Publication de l'image et du RPM du noyau dans la pré-release `ps5-fedora-exp`.

## Contenu de la branche

| Chemin | Rôle |
|---|---|
| `distros/fedora-exp/` | édition GNOME expérimentale (`image.yaml`, `cmdline.txt`, scripts) |
| `kernel-experimental/` | configurations du noyau expérimental et README |
| `.github/workflows/experimental-gnome.yml` | build du noyau, de l'image et publication |
| `build_image.sh` | constructeur de l'image et du noyau expérimental |
| `docker/kernel-builder/`, `docker/kernel-builder-rpm/` | compilation et empaquetage RPM du noyau |
| `docker/image-builder/` | construction de l'image disque |
| `boot/`, `distros/shared/` | fichiers de démarrage et hook noyau utilisés par l'image |
| `doc/` | documentation de la build expérimentale |

## Lancer le build

Dans GitHub : onglet **Actions** → **Experimental GNOME (kernel patché)** →
**Run workflow**.

En local (avec Docker) :

```bash
./build_image.sh --distro fedora-exp --variant image --img-size 16000
./build_image.sh --distro fedora-exp --variant image --kernel-only
```

Sorties :

- `output/ps5-fedora-gnome-experimental.img`
- `linux-bin-experimental/linux-ps5-experimental-*.rpm`

Documentation détaillée : [`doc/experimental_build_fr.md`](doc/experimental_build_fr.md)
et [`doc/README.md`](doc/README.md).
