# How the builder works — `build_image.sh`

This repository builds bootable Linux USB images for the PlayStation 5 (a GPT disk
image you flash to a USB drive) by chaining Docker containers: compiling the PS5
kernel, building the distribution root filesystem, then assembling the disk image.

- Build catalogue: [`editions_en.md`](editions_en.md)
- Graphical YAML editor: [`editor_en.md`](editor_en.md)
- CI pipeline: [`ci_en.md`](ci_en.md) — Troubleshooting: [`troubleshooting_en.md`](troubleshooting_en.md)
- Documentation index: [`README.md`](README.md)
- Version française : [`builder_fr.md`](builder_fr.md)

## Overview

```
build_image.sh --distro fedora --variant fedora-gaming_edition
        │
        ├─ 1. Kernel   : clone ps5-linux-patches + stable linux, apply the patches,
        │                compile, install modules into linux-bin/staging,
        │                then package as .rpm (fedora) / .deb / .pkg.tar.zst
        │
        ├─ 2. Rootfs   : distrobuilder build-dir distros/fedora/<edition>.yaml
        │                (final YAML assembled from distros/fedora-src/)
        │                -> work/chroot-fedora-<edition>/  (dnf, files, scripts)
        │
        └─ 3. Image    : truncate + parted + mkfs + copy the rootfs
                         -> output/<image.name>.img
```

Everything verbose goes to `build.log`; the terminal shows one spinner line per stage.
The script runs with `set -e`: the first failing stage stops the build, and the final
message suggests `--clean` when the cache looks stale.

## Requirements

- Docker, allowed to run `--privileged` containers (`sudo usermod -aG docker $USER`
  then `newgrp docker`).
- ~30 GB free disk space (rootfs + kernel + a 12 GB image, 16 GB for Workstation GNOME).
- The build runs as `linux/amd64` (`DOCKER_DEFAULT_PLATFORM` is exported).

## Usage

```bash
./build_image.sh                                        # Ubuntu 26.04 (default)
./build_image.sh --distro fedora                         # base edition (image.yaml)
./build_image.sh --distro fedora --variant fedora-dev_edition
./build_image.sh --distro all                            # 32 GB multi-distro image
./build_image.sh --kernel-only                           # kernel only, no image
```

| Option | Purpose | Default |
|---|---|---|
| `--distro` | `ubuntu2604`, `arch`, `cachyos`, `fedora`, `proxmox`, `debian`, `bazzite`, `bazzite-deck`, `batocera`, `all` | `ubuntu2604` |
| `--variant` | YAML stem in `distros/<distro>/` (without `.yaml`) | `image` |
| `--kernel` | already-cloned kernel source directory | auto (`work/linux`) |
| `--img-size` | disk image size in MB | `12000` (`16000` for Workstation GNOME, `32000` for `all`) |
| `--clean` | wipe every cache, then rebuild | off |
| `--clean-only` | wipe caches and exit | off |
| `--kernel-only` | compile and package the kernel, then exit | off |
| `--patches-ref` | PS5 patch branch/tag/SHA | tag defined in the script |
| `--print-name` | print the image name resolved from the YAML, then exit | off |

An unknown variant prints the available editions and exits with an error.

## The three stages

### 1. Kernel

1. `work/ps5-linux-patches` is shallow-cloned at `--patches-ref`.
2. The target version is read from the `# Linux/x.y.z …` header of the patch set's
   `.config`, then the matching stable kernel is shallow-cloned into `work/linux`.
3. All `*.patch` files are applied (`git apply --exclude=Makefile`) and the patch set
   `.config` is copied in. The `kernel-custom/netfilter.config` fragment is then merged
   (Docker options: legacy iptables, ipset, macvlan, VLAN, etc.) and verified after
   `olddefconfig`: a missing required option fails the build.
4. The `ps5-kernel-builder` image compiles the kernel; every artifact goes to
   `linux-bin/staging/` (bzImage, System.map, modules, headers, plus `/etc` and
   `/usr/local` for the PS5 helpers: firmware, Bluetooth, …).
5. The package format depends on the distribution: `.rpm` (fedora/bazzite), `.deb`
   (ubuntu/debian/proxmox), `.pkg.tar.zst` (arch/cachyos), all three for `all`.
6. `linux-bin/VERSION` holds the kernel version (modules directory name).

### 2. Rootfs

`docker/image-builder/entrypoint.sh` fills `/tmp/build-staging` (`zz-update-boot` hook,
`fstab` with partition labels, `grow-rootfs`, kernel packages), then runs:

```bash
distrobuilder build-dir "$IMAGE_YAML" "$CHROOT" \
    --with-post-files --cache-dir /build/cache --cleanup=false
```

**The edition YAML drives this stage**: packages, files and actions. Distributions that
ship their own `distros/<distro>/build-rootfs.sh` (bazzite, batocera…) bypass
distrobuilder entirely.

The chroot is reused between runs when already populated; `--clean` resets it.

### 3. Disk image

- temporary file `output/.<name>.img.tmp` (`truncate` to `--img-size`);
- GPT layout: p1 ext4 (root, 500 MB → end), p2 FAT32 (ESP, 1 MB → 500 MB);
- `losetup` + `kpartx`, `mkfs.ext4 -L <distro>` and `mkfs.vfat -n boot`;
- copy the chroot, move `/boot/efi` onto the ESP partition;
- `cmdline.txt` (from `distros/<distro>/cmdline.txt` or `boot/cmdline.txt`, with
  `__DISTRO__` replaced by the label), `vram.txt`, `kexec.sh`;
- rename to `output/<image.name>.img`.

## Editions (sources and final YAML) and image name

Fedora sources live in `distros/fedora-src/`:

- `common.yaml`: `base` and `desktop` package groups, files, reusable script blocks
  (`{{name}}`) and default actions;
- `common_gnome_extra.yml`: optional GNOME extras (extensions, GDM autologin, Nautilus,
  keyring, Decky), included by `image` and Workstation;
- `editions/<stem>.yaml`: the edition-specific source (`image`, groups,
  `packages_extra`/`packages_exclude`, overridden blocks, additions).

`tools/assemble_fedora_yaml.py` combines them and writes the final YAML files
`distros/fedora/<stem>.yaml` used by `build_image.sh` and CI. The workflow assembles the
sources before each build; locally:

```bash
python3 tools/assemble_fedora_yaml.py --validate
python3 tools/assemble_fedora_yaml.py --check --validate   # what sync-check runs
```

The image name comes from `image.name` in the edition source:

| Edition | Source (`editions/`) | Final YAML (`distros/fedora/`) | `image.name` |
|---|---|---|---|
| Base | `image.yaml` | `image.yaml` | `ps5-fedora` |
| Workstation | `fedora-workstation_gnome_edition.yaml` | `fedora-workstation_gnome_edition.yaml` | `ps5-fedora-workstation_gnome_edition` |
| COSMIC | `fedora-cosmic_edition.yaml` | `fedora-cosmic_edition.yaml` | `ps5-fedora-cosmic_edition` |
| KDE Plasma | `fedora-kde_edition.yaml` | `fedora-kde_edition.yaml` | `ps5-fedora-kde_edition` |
| Sway | `fedora-sway_edition.yaml` | `fedora-sway_edition.yaml` | `ps5-fedora-sway_edition` |
| Niri | `fedora-niri_edition.yaml` | `fedora-niri_edition.yaml` | `ps5-fedora-niri_edition` |
| Miracle WM | `fedora-miraclewm_edition.yaml` | `fedora-miraclewm_edition.yaml` | `ps5-fedora-miraclewm_edition` |
| Cinnamon | `fedora-cinnamon_edition.yaml` | `fedora-cinnamon_edition.yaml` | `ps5-fedora-cinnamon_edition` |
| Budgie | `fedora-budgie_edition.yaml` | `fedora-budgie_edition.yaml` | `ps5-fedora-budgie_edition` |
| Minimal | `fedora-minimal_setup.yaml` | `fedora-minimal_setup.yaml` | `ps5-fedora-minimal_setup` |

- `image.name` becomes the `.img`, the archive names and the release tag prefix.
- Without `image.name` the script falls back to `ps5-<distro>[-<variant>]`.
- Every edition has **its own chroot**: `work/chroot` for `image.yaml`,
  `work/chroot-<distro>-<variant>` otherwise. No cross-edition reuse.
- `--print-name` prints the resolved name (used by the workflow).

## Edition YAML anatomy

```yaml
image:
  name: ps5-fedora-gaming_edition     # -> output/ps5-fedora-gaming_edition.img
  distribution: fedora
  release: "45"
  description: Fedora GNOME + Gaming  # reused in the GitHub release
  architecture: x86_64

source:                               # where the rootfs comes from
  downloader: fedora-http
  url: https://kojipkgs.fedoraproject.org
  skip_verification: true

packages:
  manager: dnf
  update: true
  cleanup: true
  sets:
    - packages:
        # comment = group title in the editor
        - gnome-shell
        - gdm
      action: install

files:
  - path: /etc/hostname
    generator: hostname
  - path: /etc/fstab
    generator: copy
    source: /tmp/build-staging/fstab

actions:
  - trigger: post-unpack            # always executed in full
    action: |-
      #!/bin/bash
      set -eux
      dnf makecache || true

  - trigger: post-packages
    action: |-
      #!/bin/bash
      set -eux

      # --- RPM Fusion, Codecs & Flathub ---
      dnf install -y …rpmfusion-free-release…

      # --- Gaming stack (Steam, Gamescope, MangoHud, GameMode) ---
      dnf install -y steam gamescope mangohud gamemode
```

Key points:

- **Triggers** in use: `post-unpack`, `post-update`, `post-packages`, `post-files`.
- `# --- Title ---` comments split a trigger into blocks the editor can tick; without a
  marker the whole script is kept.
- Kernel packages are copied into `/opt/rpms` (a `copy` generator from
  `/tmp/build-staging/rpms`) and installed by a `post-packages` block.
- `steam`, `gamescope`, `mangohud`, `gamemode` must be installed **after** RPM Fusion
  (inside `post-packages`), otherwise `dnf` fails: those packages are not in the base
  Fedora repositories.
- `ps5-linux-tools` (fan/boost) is compiled during the build for editions without First
  Run Assistant (`minimal_setup`, `runtipi`, `cosmos`): the `git`, `make`, `gcc` toolchain
  (plus `binutils`, `pkgconf`) must stay in those editions. Desktop editions let First
  Run Assistant install fan/boost and PS5 Hardware Control on first boot.
- Blocks present in every desktop build: RPM Fusion, Flathub, PS5 Fedora First Run
  Assistant, Gaming Center and System Manager; in every build: kernel, internal WiFi,
  grow-rootfs, SELinux, default user, zram, and sleep fully
  disabled (`sudo ps5-no-sleep`: `sleep`/`suspend`/`hibernate` targets masked, `logind`
  idle ignored, XDG autostart for the screen).

## Adding an edition

**With the editor** (recommended): see [`editor_en.md`](editor_en.md), then `Save` —
the source lands in `distros/fedora-src/editions/`, the final YAML in `distros/fedora/`
and the comparison is regenerated.

**By hand**:

1. create `distros/fedora-src/editions/fedora-my_edition.yaml` from an existing source;
2. change `image.name` and `image.description`, adjust packages/blocks/additions;
3. run `python3 tools/assemble_fedora_yaml.py --validate` (or `--only <stem>`);
4. nothing else: the workflow assembles, lists `distros/fedora/*.yaml` and builds,
   compresses and publishes every file it finds.

`distros/fedora-src/editions/image.yaml` is also the base for the CI kernel job, so it
must stay the complete reference build.

## Continuous integration (GitHub Actions)

`.github/workflows/trigger-builds.yml` (`deploy`) runs `build-image.yml` on pushes to
`main` (except `tools/**`, `doc/**`, `**.md`, `.gitignore` and maintenance workflows),
on manual dispatch, or on a `run-ci`-labelled pull request. The
`.github/workflows/sync-check.yml` workflow separately checks that
`distros/fedora-src/` and `distros/fedora/` are in sync.

```
editions ──► kernel ──► build (matrix) ──► publish ──► release (matrix, upload) ──► release-prune
```

| Job | Role |
|---|---|
| `editions` | lists `distros/fedora/*.yaml`, applies the form selection (`all_editions`, ticked boxes, `variant`, `skip_editions`) and builds the matrix |
| `kernel` | compiles the kernel **once**, copies the `.rpm` into `kernel-pkg/` and uploads the `kernel-rpm` artifact |
| `build` | per edition: download the `.rpm`, run `build_image.sh --variant <edition>`, verify the image, split it into 1.5 GiB 7z volumes (`7z -mx=4 -v1500m`) |
| `publish` | creates **one** dated release for the run, notes assembled from the `meta-*` artifacts |
| `release` | one entry per edition: adds its volumes to the shared release (`gh release upload`) |
| `release-prune` | prunes old dated releases (5 by default) |

- Tag: `ps5-<distro>-images-YYYY.MM.DD-HHMMSS` in UTC, e.g.
  `ps5-fedora-images-2026.11.24-020015`. There is **one release per run**, holding the
  volumes of every edition built.
- Nothing is overwritten: each run creates a new tag.
- `KEEP_RELEASES: '5'` (in `build-image.yml`): only the 5 newest dated releases are kept,
  older ones are deleted (release + tag). The *Latest* badge follows the newest release.
- 7z volumes are 1.5 GiB to stay under GitHub's 2 GiB per-file limit.
- The `kernel` job copies the `.rpm` into a runner-owned directory before uploading:
  `linux-bin/` also holds the root-owned `staging/` tree written by the container, which
  `upload-artifact` cannot read.
- **The kernel is cached.** The key combines the patches tag SHA (`PATCHES_REF` in
  `build_image.sh`), a fingerprint of the `docker/kernel-builder{,-rpm}` recipes and the
  `kernel-custom/netfilter.config` fragment.
  When nothing changed since the previous build the `kernel` job restores
  `kernel-pkg/` (≈45 min saved) instead of recompiling; otherwise it builds and stores
  the new `.rpm` in the cache (never re-saved on a hit).
- **A failing edition is isolated.** `build` runs with `fail-fast: false`; the
  "Build <edition> image" step uses `continue-on-error`, the following steps (report,
  compression, artifacts) are skipped for that edition only, then a last step fails the
  job again with a job-summary message. The other matrix entries keep building, and
  `release` (`!cancelled()`) publishes only the editions that produced their archives:
  an edition without artifacts just gets a warning. A run can therefore be red while
  still publishing the valid builds.

## Outputs

| Path | Content |
|---|---|
| `output/<image.name>.img` | GPT disk image to flash |
| `output/*.img.7z.00*` | archives (CI) |
| `linux-bin/*.rpm` / `*.deb` / `*.pkg.tar.zst` | kernel packages |
| `linux-bin/VERSION` | version of the compiled kernel |
| `linux-bin/staging/` | intermediate kernel artifacts (not published) |
| `work/chroot[-…]/` | cached root filesystem |
| `build.log` | full build log |

Flash to a USB drive:

```bash
sudo dd if=output/ps5-fedora.img of=/dev/sdX bs=4M status=progress
```

For releases, download **every** volume, then extract the `.001`.

## Kernel only and multi-distro

```bash
./build_image.sh --kernel-only                     # .deb (default ubuntu)
./build_image.sh --kernel-only --distro fedora     # .rpm
./build_image.sh --kernel-only --distro all        # .deb + .pkg.tar.zst
```

`--distro all` builds a 32 GB image with four partitions (ESP + Ubuntu + Arch +
CachyOS) plus `kexec` scripts to switch distributions at boot.

## Troubleshooting

| Symptom | Cause / fix |
|---|---|
| `permission denied` on `docker` | `sudo usermod -aG docker $USER` then `newgrp docker` |
| `Unknown edition 'x' for fedora` | the YAML does not exist in `distros/fedora/`; the message lists editions |
| `dnf` fails on steam/gamescope | installed before RPM Fusion: move them later in `post-packages` |
| ps5-linux-tools fails to compile | `git`/`make`/`gcc` missing from the edition |
| inconsistent rootfs after edits | rerun with `--clean` (wipes `work/`, `linux-bin/`, `cache/`, `output/`) |
| "no space left on device" | free space: each edition keeps its chroot plus a 12 GB image |
| kernel artifact `EACCES` in CI | never upload all of `linux-bin/`: the workflow copies the `.rpm` first |
| nothing starts after a push | the workflow ignores `tools/**`, `doc/**`, `**.md`, `.gitignore`: touch `distros/**` or dispatch `deploy` manually |
| Final YAML out of sync | `python3 tools/assemble_fedora_yaml.py --check --validate` (same check as `sync-check.yml`), then `--validate` to regenerate |
| `Failed to enable unit: Unit x.service does not exist` | the script enables a service whose package is not installed in that edition; `enable_unit` (in `post-packages`) now skips missing units |
| only one edition is red, the others are published | intended behaviour: failures are isolated; fix the YAML and rerun with `variant` |

## File map

```
build_image.sh                     # orchestration (kernel, rootfs, image)
docker/kernel-builder/             # kernel compilation + .deb packaging
docker/kernel-builder-rpm/         # .rpm packaging (linux-ps5 spec)
docker/kernel-builder-arch/        # .pkg.tar.zst packaging
docker/image-builder/
  Dockerfile                       # distrobuilder, skopeo, umoci, parted…
  entrypoint.sh                    # single-distro build
  entrypoint-multi.sh              # multi-distro build
distros/fedora-src/common.yaml    # shared Fedora base (packages, blocks, actions)
distros/fedora-src/common_gnome_extra.yml  # optional GNOME extras
distros/fedora-src/editions/*.yaml # one source per edition
distros/fedora/*.yaml              # generated final YAML (used by the build)
distros/fedora/build-rootfs.sh     # (when present) custom rootfs
distros/shared/                    # shared hooks (zz-update-boot…)
boot/                              # cmdline.txt, vram.txt, kexec.sh
tools/assemble_fedora_yaml.py      # assembles sources into final YAML
tools/edition_editor.py            # graphical source editor
doc/                               # this documentation
```
