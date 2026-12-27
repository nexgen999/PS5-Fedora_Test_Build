# The edition editor — `tools/edition_editor.py`

A Python/Tkinter tool that starts from the shared source `distros/fedora-src/common.yaml`
and the base `distros/fedora-src/editions/image.yaml`. You tick the packages and script
blocks to keep, optionally add repositories, RPM packages, Flatpaks, commands and
free-form scripts, then save. The tool writes the edition source into
`distros/fedora-src/editions/` and regenerates the final YAML
`distros/fedora/<edition>.yaml` with `tools/assemble_fedora_yaml.py`. The workflow also
assembles the sources before each build, so the edition simply has to exist to get a
new build, its archives and its release.

- Builder documentation: [`builder_en.md`](builder_en.md)
- Version française : [`editor_fr.md`](editor_fr.md)

## Requirements and launch

```bash
sudo dnf install python3-tkinter     # Fedora (once)
sudo apt install python3-tk          # Debian/Ubuntu

python3 tools/edition_editor.py               # opens the window
python3 tools/edition_editor.py --check       # prints what it parsed, no GUI
python3 tools/edition_editor.py --difference  # regenerates build.difference.md
```

| Command | Effect |
|---|---|
| no argument | graphical interface |
| `--check` | lists package groups and script blocks (tagged `commun` or `optionnel`) |
| `--difference` | rewrites `build.difference.md` at the repository root |

Without tkinter the module is still importable: `--check` and `--difference` work, and
only opening the window is refused with an install hint. PyYAML is **required** to read
and assemble `distros/fedora-src/` (`python3 -m pip install pyyaml`).

## Sources read: `distros/fedora-src/`

The tool reads the **sources** and assembles the final YAML in memory for display:

- `distros/fedora-src/common.yaml`: package groups `base` and `desktop`, files,
  reusable script blocks (`{{name}}`) and default actions;
- `distros/fedora-src/common_gnome_extra.yml`: optional GNOME extras (extensions, GDM
  autologin, Nautilus, keyring, Decky);
- `distros/fedora-src/editions/*.yaml`: one small file per edition (`image`, groups,
  `packages_extra`/`packages_exclude`, overridden blocks, `post_packages_extra`,
  `post_files_extra`).

A generated YAML in `distros/fedora/` is not accepted as a source: open the matching
file in `distros/fedora-src/editions/`. The assembled model is split line by line, so
groups and blocks can be ticked without copying scripts.

| YAML part | Handling |
|---|---|
| `image:` | copied as-is, except `name` and `description`, which are replaced on save |
| `source:` | copied as-is |
| `packages:` → `sets:` → `- packages:` | each comment line followed by `- package` lines forms a **group**; the rest (`manager`, `update`, `cleanup`, `sets:`, `action: install`) is preserved |
| `files:` | copied as-is (`hostname`, `hosts`, `dump`, `copy` generators pointing at `/tmp/build-staging`) |
| `actions:` | split by `- trigger:` and then by block markers |

### Block markers

Inside an `action: |-` block, every section introduced by a comment such as

```yaml
      # --- Global bash-completion activation for Bash sessions ---
```

becomes a checkbox. Whatever comes before the first marker of a trigger is the
**preamble** and is always kept. Purely system triggers (`post-unpack`, `post-update`)
are never split: all of their content is kept.

Blocks flagged as **common** stay in every build; their checkbox is ticked and greyed
out. The list lives in `REQUIRED_HINTS` in the script:

> RPM Fusion, Flathub, ps5-linux-tools, SSH & Services, Firmware AMD PS5,
> grow-rootfs, SELinux, Utilisateur par défaut, zram, kernel rpm, WiFi,
> Fan ON et Boost ON, First Run Assistant

Practical consequence: to make a new script selectable, add a `# --- Title ---`
comment right above it in `common.yaml` or in the edition block.

## The interface

### "Packages & blocks" tab

- **Packages**: one header per group showing `(checked/total)`. Ticking the header
  toggles the whole group. The **Search** field filters by package or group name, and
  **Check all / Uncheck all** act globally. Packages unticked from a shared group are
  saved in `packages_exclude`.
- **Script blocks**: one checkbox per block, with its first code line as a preview.
  Common `[commun]` blocks are locked; an unticked block is written empty in the source.

### "Additions" tab

Five free-text fields, one entry per line, for things the shared source does not contain.
They are stored in the edition source in the `post_packages_extra` (repositories,
packages, Flatpaks, commands) and `post_files_extra` (scripts) blocks, then injected
into the final YAML. The fields refill when the edition is reopened.

| Field | What is written to the YAML | Placement |
|---|---|---|
| Extra repositories | the lines verbatim | `post-packages`, right after RPM Fusion / Flathub |
| RPM packages | `dnf install -y --allowerasing --skip-unavailable p1 p2 \|\| true` | after the repositories |
| Flatpak apps | `flatpak install -y flathub id1 id2 \|\| true` | after the RPM packages |
| Install commands | the lines verbatim | after the Flatpaks |
| Extra scripts | the lines verbatim | end of `post-files` |

Generated block titles (also used when reading back):
`Dépôts supplémentaires (édition)`, `Paquets supplémentaires (édition)`,
`Applications Flatpak (édition)`, `Commandes d'installation (édition)`,
`Scripts supplémentaires (édition)`.

On reload the tool reads those blocks back into the fields; `dnf install` and
`flatpak install` lines are tokenised so only package names and Flatpak IDs are kept.

### Buttons

| Button | Action |
|---|---|
| Load an edition… | opens a source in `distros/fedora-src/editions/` and fills checkboxes, name, description and additions |
| Save | writes `distros/fedora-src/editions/<file>.yaml`, regenerates `distros/fedora/<file>.yaml` and `build.difference.md` |
| Save as… | chooses another path for the source |
| YAML preview | shows the source that would be written, without saving |
| Build comparison | regenerates `build.difference.md` |
| Reset to base | reloads `distros/fedora-src/editions/image.yaml` with everything checked and empty additions |

The status bar permanently shows `checked/total packages — checked/total blocks`.

## Saving

1. **Image name**: `[A-Za-z0-9][A-Za-z0-9._-]*`. This is `image.name` in the source
   and final YAML, therefore the `.img` name, archive names and release name.
2. **Source file**: pre-filled from the name (`ps5-` stripped, remainder sanitised) and
   editable by hand. The source is written to `distros/fedora-src/editions/` (unless
   *Save as…*).
3. **Description**: required; it ends up in `image.description` and in the GitHub
   release body.
4. **Checks**:
   - refused when the name is invalid, the description empty, or no package selected;
   - source validation (`image.name`, `image.description`), then assembly and
     PyYAML/bash validation of the final YAML;
   - warnings (can be bypassed): `git`/`make`/`gcc` unticked while ps5-linux-tools is
     compiled; Flatpaks requested without the Flathub block; additions filled in locked
     mode;
   - confirmation before overwriting an existing source, and a second confirmation for
     `distros/fedora-src/editions/image.yaml` (the reference build).
5. After writing, the tool runs `assemble_fedora_yaml.py --only <edition> --validate`,
   regenerates `distros/fedora/<edition>.yaml` and `build.difference.md`, then reports
   success (or a warning if regeneration failed).

## Locked mode (hand-written edition)

If the loaded source contains code that does not exist in the assembled base, the tool
does not try to split it: it keeps the `actions` section **verbatim** and locks the
block checkboxes. A banner explains it and only the name, description and packages stay
editable. This is the case for `fedora-minimal_setup.yaml`, which overrides its actions.

Two consequences worth knowing:

- the **Additions** fields are not written in this mode (a warning says so on save);
- on save, package choices are stored in the source's `packages_extra` and
  `packages_exclude`; the final YAML content stays equivalent.

Editions produced by the tool itself round-trip byte for byte.

## The `build.difference.md` comparison

Generated on every save, by the **Build comparison** button, or by `--difference`.
There is no timestamp: the file only changes when the builds change. It contains:

1. a **summary** per build (image, package count, block count, repositories, added
   packages, Flatpaks, scripts);
2. the **package × build** table (`✓` or blank);
3. the **script block × build** table;
4. one section per edition: packages added / removed relative to the base, blocks
   specific to the edition, and the list of its repositories, RPM packages, Flatpaks,
   commands and scripts.

## Known limitations

- The tool does not build anything: it writes a source and regenerates the final YAML.
  Building and releasing happen afterwards through `build_image.sh` or the GitHub
  workflow.
- It changes the edition in `distros/fedora-src/editions/`: name, description, packages,
  blocks and additions. Shared base changes, file generators or image size must be
  edited in `distros/fedora-src/common.yaml` or in the edition source.
- Blocks are recognised by their marker title: renaming a `# --- Title ---` in
  `common.yaml` or an edition turns that block into an edition-specific one on reload
  (still included, but no longer linked to the base).
- The window has no theme or responsive layout below 940×620.

## Troubleshooting

| Symptom | Cause / fix |
|---|---|
| `ModuleNotFoundError: No module named 'tkinter'` | install `python3-tkinter` (Fedora) or `python3-tk` (Debian/Ubuntu); `--check` works without it |
| `AttributeError: 'Checkbutton' object has no attribute 'get'` | old version of the tool: update `tools/edition_editor.py` |
| "YAML invalide" on save | PyYAML is installed and the generated text does not parse; report the message, the YAML preview shows the exact text |
| The final YAML is out of date | the tool and the workflow assemble the sources: run `python3 tools/assemble_fedora_yaml.py --validate`, or check the source is in `distros/fedora-src/editions/` |
| The comparison misses an edition | check the source is in `distros/fedora-src/editions/` and the final YAML was regenerated |
| Nothing builds after a push | the `deploy` workflow ignores `tools/**`, `doc/**`, `**.md` and `.gitignore`: only `distros/**` changes (or a manual run) start a build |

## Code map

| Item | Role |
|---|---|
| `load_base_model` / `load_source_data` / `assemble_source_text` | read the shared source and edition, assemble the final YAML in memory |
| `build_source_data` / `_build_source_data` | rebuild the edition source from checkboxes and additions |
| `load_model` / `parse_text` | split the assembled YAML into `image`, `source`, package groups, `files`, triggers and blocks |
| `extras_blocks` / `apply_extras` / `extras_from_blocks` | round-trip between the "Additions" fields and the YAML blocks |
| `selection_from_loaded` | derive checkbox state from an existing YAML (+ locked mode) |
| `difference_markdown` / `write_difference_file` | generate `build.difference.md` |
| `validate_edition_text` | PyYAML checks before writing |
| `EditionEditor` | the Tkinter window (`_build_ui`, `_populate`, `_save`, `_load_file`) |

Quick headless checks:

```bash
python3 -m py_compile tools/edition_editor.py
python3 tools/edition_editor.py --check
python3 tools/edition_editor.py --difference
```
