# L'éditeur d'éditions — `tools/edition_editor.py`

Outil en Python/Tkinter qui part du socle commun `distros/fedora-src/common.yaml` et
de la base `distros/fedora-src/editions/image.yaml`. On y coche les paquets et les blocs
de script à garder, on ajoute éventuellement dépôts, paquets RPM, flatpaks, commandes et
scripts, puis on enregistre : l'outil écrit la source de l'édition dans
`distros/fedora-src/editions/` et régénère automatiquement le YAML final
`distros/fedora/<édition>.yaml` avec `tools/assemble_fedora_yaml.py`. Le workflow
assemble aussi les sources avant chaque build ; il suffit donc que l'édition existe pour
obtenir une nouvelle build, ses archives et sa release.

- Documentation du builder : [`builder_fr.md`](builder_fr.md)
- English version: [`editor_en.md`](editor_en.md)

## Prérequis et lancement

```bash
sudo dnf install python3-tkinter     # Fedora (une seule fois)
sudo apt install python3-tk          # Debian/Ubuntu

python3 tools/edition_editor.py               # ouvre la fenêtre
python3 tools/edition_editor.py --check       # affiche ce qui est lu, sans GUI
python3 tools/edition_editor.py --difference  # régénère build.difference.md
```

| Commande | Effet |
|---|---|
| sans argument | interface graphique |
| `--check` | liste les groupes de paquets et les blocs de script (marqués `commun` ou `optionnel`) |
| `--difference` | réécrit `build.difference.md` à la racine du dépôt |

Sans tkinter, le module reste importable : `--check` et `--difference` fonctionnent,
seul le lancement de la fenêtre est refusé avec un message d'installation. PyYAML est
**requis** pour lire et assembler `distros/fedora-src/` (`python3 -m pip install pyyaml`).

## Sources lues : `distros/fedora-src/`

L'outil lit les **sources** puis assemble le YAML final en mémoire pour l'affichage :

- `distros/fedora-src/common.yaml` : groupes de paquets `base` et `desktop`, fichiers,
  blocs de script réutilisables (`{{nom}}`) et actions par défaut ;
- `distros/fedora-src/common_gnome_extra.yml` : extras GNOME optionnels (extensions,
  autologin GDM, Nautilus, trousseau, Decky) ;
- `distros/fedora-src/editions/*.yaml` : un petit fichier par édition (`image`, groupes,
  `packages_extra`/`packages_exclude`, blocs surchargés, `post_packages_extra`,
  `post_files_extra`).

Un YAML généré de `distros/fedora/` n'est pas accepté comme source : il faut ouvrir le
fichier correspondant dans `distros/fedora-src/editions/`. Le modèle assemblé est
découpé ligne par ligne, ce qui permet de cocher les groupes et les blocs sans recopier
les scripts.

| Partie du YAML | Traitement |
|---|---|
| `image:` | recopié tel quel, sauf `name` et `description` qui sont remplacés à l'enregistrement |
| `source:` | recopié tel quel |
| `packages:` → `sets:` → `- packages:` | chaque ligne de commentaire suivie de `- paquet` forme un **groupe** ; le reste (`manager`, `update`, `cleanup`, `sets:`, `action: install`) est conservé |
| `files:` | recopié tel quel (générateurs `hostname`, `hosts`, `dump`, `copy` vers `/tmp/build-staging`) |
| `actions:` | découpé par `- trigger:` puis par marqueurs de blocs |

### Les marqueurs de blocs

Dans un `action: |-`, chaque section délimitée par un commentaire

```yaml
      # --- Activation globale de bash-completion pour les sessions Bash ---
```

devient une case à cocher. Ce qui précède le premier marqueur d'un trigger est le
**préambule** : il est toujours conservé. Les triggers purement système
(`post-unpack`, `post-update`) ne sont jamais découpés : tout leur contenu est gardé.

Les blocs dits **communs** restent dans toutes les builds ; leur case est cochée et
grisée. La liste est définie par `REQUIRED_HINTS` dans le script :

> RPM Fusion, Flathub, ps5-linux-tools, SSH & Services, Firmware AMD PS5,
> grow-rootfs, SELinux, Utilisateur par défaut, zram, kernel rpm, WiFi,
> Fan ON et Boost ON, First Run Assistant

Conséquence pratique : pour rendre un nouveau script sélectionnable, il suffit
d'ajouter un commentaire `# --- Titre ---` juste avant dans `common.yaml` ou dans le bloc de l'édition.

## L'interface

### Onglet « Paquets & blocs »

- **Paquets** : un en-tête par groupe avec le compteur `(cochés/total)`. Cocher ou
  décocher l'en-tête agit sur tout le groupe. Le champ **Rechercher** filtre par nom
  de paquet ou de groupe, et **Tout cocher / Tout décocher** agit globalement. Les
  paquets décochés d'un groupe commun sont enregistrés dans `packages_exclude`.
- **Blocs de script** : une case par bloc, avec sa première ligne de code en aperçu.
  Les blocs `[commun]` sont verrouillés ; un bloc décoché est écrit vide dans la source.

### Onglet « Ajouts »

Cinq champs libres, une entrée par ligne, pour ajouter ce que le socle commun ne contient
pas. Ils sont stockés dans la source de l'édition, dans les blocs
`post_packages_extra` (dépôts, paquets, flatpaks, commandes) et `post_files_extra`
(scripts), puis injectés dans le YAML final. Les champs se rechargent si on rouvre
l'édition.

| Champ | Ce qui est écrit dans le YAML | Emplacement |
|---|---|---|
| Dépôts supplémentaires | les lignes telles quelles | `post-packages`, juste après RPM Fusion / Flathub |
| Paquets RPM | `dnf install -y --allowerasing --skip-unavailable p1 p2 || true` | après les dépôts |
| Applications Flatpak | `flatpak install -y flathub id1 id2 || true` | après les paquets RPM |
| Commandes d'installation | les lignes telles quelles | après les flatpaks |
| Scripts supplémentaires | les lignes telles quelles | fin de `post-files` |

Titres des blocs générés (ils servent aussi à la relecture) :
`Dépôts supplémentaires (édition)`, `Paquets supplémentaires (édition)`,
`Applications Flatpak (édition)`, `Commandes d'installation (édition)`,
`Scripts supplémentaires (édition)`.

Au rechargement, l'outil relit ces blocs et remplit les champs à nouveau : les
commandes `dnf install` / `flatpak install` sont décomposées pour ne récupérer que les
noms de paquets et les identifiants flatpak.

### Boutons

| Bouton | Action |
|---|---|
| Charger une édition… | ouvre une source de `distros/fedora-src/editions/` et remplit cases, nom, description, ajouts |
| Enregistrer | écrit `distros/fedora-src/editions/<fichier>.yaml`, régénère `distros/fedora/<fichier>.yaml` et `build.difference.md` |
| Enregistrer sous… | choisit un autre chemin pour la source |
| Aperçu YAML | montre la source qui serait écrite, sans rien enregistrer |
| Comparatif des builds | régénère `build.difference.md` |
| Repartir de la base | recharge `distros/fedora-src/editions/image.yaml` avec tout coché et les ajouts vidés |

Le compteur en bas indique en permanence `paquets cochés/total — blocs cochés/total`.

## Enregistrement

1. **Nom de l'image** : `[A-Za-z0-9][A-Za-z0-9._-]*`. C'est `image.name` dans la source
   et le YAML final, donc le nom du `.img`, des archives et de la release.
2. **Fichier source** : pré-rempli automatiquement à partir du nom (`ps5-` retiré, le
   reste assaini), modifiable à la main. La source est écrite dans
   `distros/fedora-src/editions/` (sauf via *Enregistrer sous…*).
3. **Description** : obligatoire ; elle part dans `image.description` et dans le corps
   de la release GitHub.
4. **Contrôles** :
   - refus si le nom est invalide, la description vide, ou aucun paquet coché ;
   - validation de la source (`image.name`, `image.description`) puis assemblage et
     contrôle PyYAML/bash du YAML final ;
   - avertissements (on peut passer outre) : `git`/`make`/`gcc` décochés alors que
     ps5-linux-tools est compilé ; flatpaks demandés sans le bloc Flathub ; champs
     « Ajouts » remplis en mode verrouillé ;
   - confirmation avant d'écraser une source existante, et double confirmation pour
     `distros/fedora-src/editions/image.yaml` (la build de référence).
5. Après écriture, l'outil lance `assemble_fedora_yaml.py --only <édition> --validate`,
   régénère `distros/fedora/<édition>.yaml` et `build.difference.md`, puis affiche un
   message de confirmation (ou un avertissement si la régénération échoue).

## Mode verrouillé (édition écrite à la main)

Si la source chargée contient du code qui n'existe pas dans la base assemblée, l'outil
ne cherche pas à le découper : il conserve la section `actions` **telle quelle** et
verrouille les cases de blocs. Un bandeau l'indique et seuls le nom, la description et
les paquets restent modifiables. C'est le cas de `fedora-minimal_setup.yaml`, qui
surcharge ses actions.

Deux conséquences à connaître :

- les champs de l'onglet **Ajouts** ne sont pas écrits dans ce mode (un avertissement
  le signale à l'enregistrement) ;
- à l'enregistrement, le choix des paquets est stocké dans `packages_extra` et
  `packages_exclude` de la source ; le contenu du YAML final reste équivalent.

Les éditions générées par l'outil, elles, se réenregistrent à l'octet près.

## Le comparatif `build.difference.md`

Généré à chaque enregistrement, par le bouton **Comparatif des builds** ou par
`--difference`. Aucun horodatage : le fichier ne change que si les builds changent.
Il contient :

1. un **résumé** par build (image, nombre de paquets, de blocs, dépôts, paquets
   ajoutés, flatpaks, scripts) ;
2. le tableau **paquet × build** (`✓` ou vide) ;
3. le tableau **bloc de script × build** ;
4. une section par édition : paquets en plus / retirés par rapport à la base, blocs
   propres à l'édition, et la liste de ses dépôts, paquets RPM, flatpaks, commandes et
   scripts.

## Limites connues

- L'outil ne crée pas de build : il écrit une source et régénère le YAML final. La
  build et la release se font ensuite par `build_image.sh` ou par le workflow GitHub.
- Il modifie l'édition dans `distros/fedora-src/editions/` : nom, description, paquets,
  blocs et ajouts. Pour changer le socle commun, les générateurs de fichiers ou la
  taille d'image, éditer `distros/fedora-src/common.yaml` ou la source de l'édition.
- Les blocs ne sont reconnus que par leur titre de marqueur : renommer un
  `# --- Titre ---` dans `common.yaml` ou dans une édition transforme le bloc en bloc
  « propre à l'édition » à la relecture (il reste inclus, mais n'est plus relié à la base).
- La fenêtre n'a pas de thème ni de taille adaptative en dessous de 940×620.

## Dépannage

| Symptôme | Cause / solution |
|---|---|
| `ModuleNotFoundError: No module named 'tkinter'` | installer `python3-tkinter` (Fedora) ou `python3-tk` (Debian/Ubuntu) ; `--check` fonctionne sans |
| `AttributeError: 'Checkbutton' object has no attribute 'get'` | ancienne version de l'outil : mettre à jour `tools/edition_editor.py` |
| « YAML invalide » à l'enregistrement | PyYAML est installé et le fichier produit ne se relit pas ; envoyer le message d'erreur, l'aperçu YAML montre le texte exact |
| Le YAML final n'est pas à jour | l'outil ou le workflow assemble les sources : lancer `python3 tools/assemble_fedora_yaml.py --validate`, ou vérifier que la source est bien dans `distros/fedora-src/editions/` |
| Le comparatif n'inclut pas une édition | vérifier que la source est dans `distros/fedora-src/editions/` et que le YAML final a été régénéré |
| Rien ne se construit après un push | le workflow `deploy` ignore `tools/**`, `doc/**`, `**.md` et `.gitignore` : seuls les changements de `distros/**` (ou un lancement manuel) déclenchent une build |

## Repères dans le code

| Élément | Rôle |
|---|---|
| `load_base_model` / `load_source_data` / `assemble_source_text` | lit le socle commun et l'édition, assemble le YAML final en mémoire |
| `build_source_data` / `_build_source_data` | reconstruit la source de l'édition à partir des cases et des ajouts |
| `load_model` / `parse_text` | découpe le YAML assemblé en `image`, `source`, groupes de paquets, `files`, triggers et blocs |
| `extras_blocks` / `apply_extras` / `extras_from_blocks` | conversion aller-retour entre les champs « Ajouts » et les blocs du YAML |
| `selection_from_loaded` | déduit l'état des cases depuis un YAML existant (+ mode verrouillé) |
| `difference_markdown` / `write_difference_file` | génère `build.difference.md` |
| `validate_edition_text` | contrôles PyYAML avant écriture |
| `EditionEditor` | la fenêtre Tkinter (`_build_ui`, `_populate`, `_save`, `_load_file`) |

Tests rapides sans écran :

```bash
python3 -m py_compile tools/edition_editor.py
python3 tools/edition_editor.py --check
python3 tools/edition_editor.py --difference
```
