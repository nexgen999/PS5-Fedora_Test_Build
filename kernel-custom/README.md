# Noyaux custom PS5 (branche `kernel`)

Cette branche construit trois noyaux custom, un par distribution, avec les options
Docker/réseau de `netfilter.config` (iptables legacy, ipset, macvlan, VLAN, nftables) :

- `ps5-fedora-kernel-custom.rpm`
- `ps5-ubuntu2604-kernel-custom.deb`
- `ps5-proxmox-kernel-custom.deb`

Les paquets sont publiés dans les pré-releases à tag fixe `ps5-<distro>-kernel-custom`.
Ils s'installent à côté de `linux-ps5` et sauvegardent le noyau de démarrage en
`bzImage.base` / `initrd.img.base`.

## Fonctionnement

- `.github/workflows/kernel-custom.yml` se lance au push sur `kernel` (chemins
  `kernel-custom/**`, le workflow ou une recette de packaging) ou manuellement.
- `plan.sh` compare l'empreinte des entrées (config, commit des patches PS5 de
  `build_image.sh`, recettes) à celle publiée dans `BUILD_INFO` de chaque
  release. Rien n'est recompilé quand tout est à jour ; `force` passe outre.
- `build_image.sh --kernel-only` accepte `CUSTOM_CONFIG` : les options sont vérifiées
  dans le `.config` compilé et le paquet est nommé `linux-ps5-custom`.

Guide d'installation Docker + Runtipi : `doc/docker_runtipi-setup_full.md`.
Vue des branches : `doc/branches_fr.md` / `doc/branches_en.md`.
