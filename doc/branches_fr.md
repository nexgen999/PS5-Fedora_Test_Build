# Branches du dépôt — main, kernel et experimental

Le dépôt est organisé en trois branches pour séparer les builds normales, les noyaux
custom et la build expérimentale. Chaque branche est autonome : elle contient tout le
nécessaire pour ses builds, et les branches spécialisées partent de `main`.

| Branche | Rôle | Contenu propre |
|---|---|---|
| `main` | Builds normales et noyau PS5 officiel | Images Fedora (10 éditions), Ubuntu 26.04, Proxmox VE 8 ; socle commun `distros/fedora-src/` ; noyau de base `ps5-linux-patches` |
| `kernel` | Trois noyaux custom (Fedora, Ubuntu 26.04, Proxmox VE 8) | Options Docker/réseau `kernel-custom/netfilter.config`, workflow `kernel-custom.yml`, `kernel-custom/plan.sh` |
| `experimental` | Build expérimentale Fedora GNOME avec Linux 7.3.9 patché | `distros/fedora-exp/`, `kernel-experimental/`, workflow `experimental-gnome.yml`, patchs PS5 rmux + série `ps5-bazzite-deck` |

## Règles de travail

- **`main`** ne contient ni noyau custom ni build expérimentale. Un push sur `main`
  déclenche `deploy` (`trigger-builds.yml`) : Fedora, Ubuntu 26.04 et Proxmox sont
  construits et publiés dans leur release `ps5-<distro>-latest`.
- **`kernel`** contient `main` plus le noyau custom. Un push sur `kernel` qui modifie
  `kernel-custom/**`, son workflow ou une recette de packaging déclenche
  `kernel-custom.yml`. Le workflow ne recompile que ce qui a changé (voir
  `kernel-custom/plan.sh`) et publie les pré-releases `ps5-<distro>-kernel-custom`.
- **`experimental`** contient `main` plus la build expérimentale. Un push sur
  `experimental` qui modifie `distros/fedora-exp/**`, `kernel-experimental/**` ou son
  workflow déclenche `experimental-gnome.yml` ; la build est publiée dans la
  pré-release `ps5-fedora-exp`.
- **Ne jamais fusionner `kernel` ou `experimental` dans `main`.** Pour porter une
  correction de `main` vers une branche spécialisée : fusionner ou rebaser `main` dans
  la branche concernée. Pour porter une modification expérimentale vers `main` :
  l'extraire à la main dans une branche de travail, puis ouvrir une PR vers `main`.

## Contrôle de synchronisation (`sync-check.yml`)

Les YAML finaux de `distros/fedora/` sont générés à partir de
`distros/fedora-src/` (`common.yaml`, `common_gnome_extra.yml` et
`editions/*.yaml`). Le workflow `.github/workflows/sync-check.yml` tourne sur les trois
branches (push) et sur les PR vers `main`. Il échoue si :

- un YAML généré n'est plus à jour par rapport aux sources ;
- un YAML ou un script bash généré n'est pas valide.

En local :

```bash
python3 -m pip install --user pyyaml     # une seule fois si PyYAML manque
python3 tools/assemble_fedora_yaml.py --validate
python3 tools/assemble_fedora_yaml.py --check --validate
```

Après avoir modifié une source, régénérer les YAML finaux avec
`python3 tools/assemble_fedora_yaml.py --validate`, ou via l'éditeur graphique
`tools/edition_editor.py` qui écrit dans `distros/fedora-src/editions/` puis régénère
le YAML final.

## Documents associés

- Catalogue Fedora : [`editions_fr.md`](editions_fr.md)
- Builder : [`builder_fr.md`](builder_fr.md)
- CI et releases : [`ci_fr.md`](ci_fr.md)
- Éditeur : [`editor_fr.md`](editor_fr.md)
- Docker + Runtipi (noyau custom, branche `kernel`) :
  [`docker_runtipi-setup_full.md`](docker_runtipi-setup_full.md)
- Build expérimentale (branche `experimental`) : `doc/experimental_build_fr.md` sur la
  branche `experimental`.
- Version anglaise : [`branches_en.md`](branches_en.md)
