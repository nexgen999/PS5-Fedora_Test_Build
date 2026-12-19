# Repository branches — main, kernel and experimental

The repository is split into three branches to separate normal builds, custom kernels
and the experimental build. Each branch is self-contained: it has everything its builds
need, and the specialised branches start from `main`.

| Branch | Purpose | Specific content |
|---|---|---|
| `main` | Normal builds and official PS5 kernel | Fedora images (10 editions), Ubuntu 26.04, Proxmox VE 8; shared source tree `distros/fedora-src/`; base kernel `ps5-linux-patches` |
| `kernel` | Three custom kernels (Fedora, Ubuntu 26.04, Proxmox VE 8) | Docker/network options in `kernel-custom/netfilter.config`, `kernel-custom.yml` workflow, `kernel-custom/plan.sh` |
| `experimental` | Experimental Fedora GNOME build on patched Linux 7.3.9 | `distros/fedora-exp/`, `kernel-experimental/`, `experimental-gnome.yml` workflow, rmux PS5 patch + `ps5-bazzite-deck` series |

## Working rules

- **`main`** contains no custom kernel and no experimental build. A push to `main`
  triggers `deploy` (`trigger-builds.yml`): Fedora, Ubuntu 26.04 and Proxmox are built
  and published to their `ps5-<distro>-latest` release.
- **`kernel`** is `main` plus the custom kernel. A push to `kernel` that changes
  `kernel-custom/**`, its workflow or a packaging recipe triggers `kernel-custom.yml`.
  The workflow only rebuilds what changed (see `kernel-custom/plan.sh`) and publishes
  the `ps5-<distro>-kernel-custom` pre-releases.
- **`experimental`** is `main` plus the experimental build. A push to `experimental`
  that changes `distros/fedora-exp/**`, `kernel-experimental/**` or its workflow
  triggers `experimental-gnome.yml`; the build is published to the `ps5-fedora-exp`
  pre-release.
- **Never merge `kernel` or `experimental` into `main`.** To bring a fix from `main`
  into a specialised branch: merge or rebase `main` into that branch. To move an
  experimental change into `main`: extract it by hand on a working branch, then open a
  PR to `main`.

## Sync check (`sync-check.yml`)

The final YAML files in `distros/fedora/` are generated from `distros/fedora-src/`
(`common.yaml`, `common_gnome_extra.yml` and `editions/*.yaml`). The
`.github/workflows/sync-check.yml` workflow runs on all three branches (push) and on
PRs to `main`. It fails when:

- a generated YAML file is no longer in sync with its sources;
- a generated YAML file or bash script is invalid.

Locally:

```bash
python3 -m pip install --user pyyaml     # once, if PyYAML is missing
python3 tools/assemble_fedora_yaml.py --validate
python3 tools/assemble_fedora_yaml.py --check --validate
```

After editing a source, regenerate the final YAML files with
`python3 tools/assemble_fedora_yaml.py --validate`, or use the graphical editor
`tools/edition_editor.py`, which writes to `distros/fedora-src/editions/` and then
regenerates the final YAML file.

## Related documents

- Fedora catalogue: [`editions_en.md`](editions_en.md)
- Builder: [`builder_en.md`](builder_en.md)
- CI and releases: [`ci_en.md`](ci_en.md)
- Editor: [`editor_en.md`](editor_en.md)
- Docker + Runtipi (custom kernel, `kernel` branch):
  [`docker_runtipi-setup_full_en.md`](docker_runtipi-setup_full_en.md)
- Experimental build (`experimental` branch): `doc/experimental_build_fr.md` on the
  `experimental` branch.
- French version: [`branches_fr.md`](branches_fr.md)
