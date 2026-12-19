# Documentation

Index des documents du dépôt. Chaque sujet existe en français et en anglais.

## Par besoin

| Je veux… | Document |
|---|---|
| Comprendre l'organisation `main` / `kernel` / `experimental` et le sync check | [`branches_fr.md`](branches_fr.md) · [`branches_en.md`](branches_en.md) |
| Voir la liste des builds et choisir la bonne | [`editions_fr.md`](editions_fr.md) · [`editions_en.md`](editions_en.md) |
| Comprendre comment une image est fabriquée (noyau → rootfs → disque) | [`builder_fr.md`](builder_fr.md) · [`builder_en.md`](builder_en.md) |
| Modifier une édition ou le socle commun Fedora | [`editor_fr.md`](editor_fr.md) · [`editor_en.md`](editor_en.md) |
| Savoir ce qui tourne dans GitHub Actions, les caches et les releases | [`ci_fr.md`](ci_fr.md) · [`ci_en.md`](ci_en.md) |
| Réparer un build rouge, une session qui ne démarre pas, un artefact | [`troubleshooting_fr.md`](troubleshooting_fr.md) · [`troubleshooting_en.md`](troubleshooting_en.md) |
| Installer Docker, Runtipi et le certificat HTTPS sur la PS5 (noyau custom, branche `kernel`) | [`docker_runtipi-setup_full.md`](docker_runtipi-setup_full.md) · [`docker_runtipi-setup_full_en.md`](docker_runtipi-setup_full_en.md) |

## Ordre de lecture conseillé

1. **Branches** — ce qui vit sur `main`, `kernel` et `experimental`, et comment garder
   les YAML synchronisés.
2. **Catalogue des builds** — ce que chaque édition Fedora produit, le socle commun PS5,
   les sessions Wayland et l'autologin.
3. **Builder** — les trois étapes, les options de `build_image.sh`, les sources
   `distros/fedora-src/` et le YAML final.
4. **CI** — déclencheurs, sync check, matrice parallèle, cache du noyau et releases.
5. **Éditeur** — modifier une édition sans casser les blocs communs.
6. **Dépannage** — à garder sous la main.

## Fichiers

| Fichier | Sujet |
|---|---|
| [`branches_fr.md`](branches_fr.md) / [`branches_en.md`](branches_en.md) | les 3 branches, leurs workflows et le contrôle de synchronisation |
| [`editions_fr.md`](editions_fr.md) / [`editions_en.md`](editions_en.md) | les 10 builds Fedora : contenu, bureau, connexion, quand la choisir, limites |
| [`builder_fr.md`](builder_fr.md) / [`builder_en.md`](builder_en.md) | `build_image.sh`, étapes noyau/rootfs/image, sources et YAML, sorties |
| [`editor_fr.md`](editor_fr.md) / [`editor_en.md`](editor_en.md) | éditeur Tkinter : sources, paquets, blocs, ajouts, comparatif |
| [`ci_fr.md`](ci_fr.md) / [`ci_en.md`](ci_en.md) | workflows GitHub Actions, sync check, parallélisme, cache, artefacts, releases |
| [`troubleshooting_fr.md`](troubleshooting_fr.md) / [`troubleshooting_en.md`](troubleshooting_en.md) | catalogue de symptômes et solutions |
| [`experimental_build_fr.md`](experimental_build_fr.md) | build Fedora GNOME expérimentale de la branche `experimental` (Linux 7.3.9 + patchs) |
| [`docker_runtipi-setup_full.md`](docker_runtipi-setup_full.md) / [`docker_runtipi-setup_full_en.md`](docker_runtipi-setup_full_en.md) | Docker + Runtipi sur la PS5 : noyau custom (branche `kernel`), installation, domaine local, certificat, commandes, retour arrière |


## Fichiers générés

| Fichier | Producteur |
|---|---|
| `distros/fedora/*.yaml` | `python3 tools/assemble_fedora_yaml.py` (ou chaque enregistrement dans l'éditeur ; aussi lancé par le CI) |
| [`../build.difference.md`](../build.difference.md) | `python3 tools/edition_editor.py --difference` (ou chaque enregistrement dans l'éditeur) |

## Rappels utiles

- Une édition Fedora = une source dans `distros/fedora-src/editions/` et un YAML final
  généré dans `distros/fedora/`. Le CI assemble puis découvre tous les YAML finaux.
- Le socle commun Fedora est dans `distros/fedora-src/common.yaml` ; les extras GNOME
  sont dans `distros/fedora-src/common_gnome_extra.yml`.
- Le contrôle `sync-check.yml` vérifie que `distros/fedora-src/` et `distros/fedora/`
  restent synchronisés (`tools/assemble_fedora_yaml.py --check --validate`).
- Le nom d'image (`image.name`) détermine le `.img` et les noms d'archives.
- Les commits qui ne touchent que `tools/**`, `doc/**`, `**.md` ou `.gitignore` ne
  déclenchent pas de build.
- Une release fixe par distribution (`ps5-<distro>-latest`) est mise à jour à chaque
  build ; les artefacts CI expirent en 7 jours.
