# PS5 Linux Image Builder

Builds bootable Linux USB images for PlayStation 5 using Docker containers: Fedora
(13 editions), Ubuntu 26.04 (Resolute) and Proxmox VE 8, plus the multi-distro image.
The standard images use the official PS5 kernel.

## Documentation

Documentation is available in French and English (`doc/README.md` is the index):

- [`doc/editions_fr.md`](doc/editions_fr.md) / [`doc/editions_en.md`](doc/editions_en.md) — every Fedora build: content, desktop/session, autologin, when to pick it, limits
- [`doc/builder_fr.md`](doc/builder_fr.md) / [`doc/builder_en.md`](doc/builder_en.md) — how the builder works: kernel/rootfs/image stages, Fedora source files, edition YAML anatomy, CI and releases
- [`doc/editor_fr.md`](doc/editor_fr.md) / [`doc/editor_en.md`](doc/editor_en.md) — the graphical source editor: checkboxes, additions tab, build comparison
- [`doc/ci_fr.md`](doc/ci_fr.md) / [`doc/ci_en.md`](doc/ci_en.md) — GitHub Actions: triggers, sync check, parallel matrix, kernel cache, artifacts, releases and pruning
- [`doc/troubleshooting_fr.md`](doc/troubleshooting_fr.md) / [`doc/troubleshooting_en.md`](doc/troubleshooting_en.md) — symptom/cause/fix catalogue for builds, CI, YAML and the running PS5
- [`doc/README.md`](doc/README.md) — documentation index and reading order

## Prerequisites

- Docker (with permission to run `--privileged` containers) — install as per your distro's instructions
- ~30GB free disk space (16 GB image for Workstation GNOME)

Once Docker is installed, add your user to the docker group and apply it without logging out:

```bash
sudo usermod -aG docker $USER
newgrp docker
```

## Quick Start

```bash
# Build Ubuntu 26.04 (image: distros/ubuntu2604/image.yaml)
./build_image.sh --distro ubuntu2604

# Build the base Fedora edition (image: distros/fedora/image.yaml)
./build_image.sh --distro fedora

# Build one Fedora edition (any YAML in distros/fedora/)
./build_image.sh --distro fedora --variant fedora-kde_edition

# Build Proxmox VE 8
./build_image.sh --distro proxmox

# Build the multi-distro image (ubuntu2604 + arch + cachyos)
./build_image.sh --distro all
```

The script clones the kernel source, applies the PS5 patches, compiles, and builds the
image. Subsequent runs reuse cached artifacts. Press Ctrl+C to abort cleanly.

## Flash to USB

```bash
sudo dd if=output/ps5-fedora.img of=/dev/sdX bs=4M status=progress
```

## Options

| Flag | Description | Default |
|------|-------------|---------|
| `--distro` | `ubuntu2604`, `fedora`, `proxmox`, or `all` | `ubuntu2604` |
| `--variant` | Edition YAML to build: `distros/<distro>/<variant>.yaml` (see [Fedora editions](#fedora-editions)) | `image` |
| `--kernel` | Path to an already-cloned kernel source directory | auto-clone to `work/linux` |
| `--img-size` | Disk image size in MB | `12000` (`16000` for Workstation GNOME, `32000` for `all`) |
| `--clean` | Remove all cached build artifacts and start fresh | off |
| `--kernel-only` | Build and package the kernel only, then exit | off |
| `--patches-ref` | Branch, tag, or commit SHA for PS5 patches | `PATCHES_REF` in `build_image.sh` |

## Fedora sources and generated YAML

Fedora images use a shared source tree:

- `distros/fedora-src/common.yaml` — common packages (`base`, `desktop` groups),
  files, reusable script blocks (`{{block}}`) and default actions. A change here
  applies to every Fedora edition.
- `distros/fedora-src/common_gnome_extra.yml` — optional GNOME extras (GNOME
  extensions, GDM autologin, Nautilus scripts, keyring unlock, Decky Loader). Included
  by `image` and `fedora-workstation_gnome_edition` only.
- `distros/fedora-src/editions/<edition>.yaml` — one small source file per edition
  (image name/description, package groups, `packages_extra`/`packages_exclude`,
  overrides and per-edition additions).

`tools/assemble_fedora_yaml.py` combines them into the final YAML files in
`distros/fedora/*.yaml`, which `build_image.sh` and the CI consume:

```bash
python3 -m pip install --user pyyaml       # once, if PyYAML is missing
python3 tools/assemble_fedora_yaml.py --validate
python3 tools/assemble_fedora_yaml.py --check --validate   # what sync-check.yml runs
```

The final YAML files stay tracked in git so local builds and the CI work without a
separate assembly step. The `sync-check.yml` workflow fails if a final YAML is out of
sync with its sources or if a generated script is invalid.

All Fedora editions add the **Flatpark** Flatpak repository and install **PS5 Fedora First
Run Assistant**, **PS5 Fedora Gaming Center** and **PS5 Fedora System Manager**. GNOME
editions also preinstall the GNOME
extensions from `common_gnome_extra.yml`: ArcMenu, Bluetooth Battery Monitor (active),
Blur my Shell, Clipboard Indicator (active), Dash to Dock (active), Dhruva, EasyEffects
Preset Selector (skipped if no compatible release), Just Perfection (active), Tiling
Shell (active), Vitals (active), AppIndicator Support and GSConnect.

## Fedora editions

Each build of `--distro fedora` is generated from `distros/fedora-src/editions/`. The
image name is read from `image.name`, so every edition gets its own archives (all
editions built by one CI run are published together in the `ps5-fedora-latest` release):

| Edition | Source (`distros/fedora-src/editions/`) | Image | Content |
|---------|-----------------------------------------|-------|---------|
| Base | `image.yaml` | `ps5-fedora` | Full GNOME desktop build (reference edition) |
| Workstation | `fedora-workstation_gnome_edition.yaml` | `ps5-fedora-workstation_gnome_edition` | Fedora Workstation complete: GNOME from `@workstation-product-environment`, Steam/gamescope/mangohud, RPM Fusion codecs, Flathub, Flatpark, Etcher, PS5 Fedora First Run Assistant, PS5 Fedora Gaming Center, PS5 Fedora System Manager (First Run Assistant installs fan/boost and PS5 Hardware Control on first run) |
| COSMIC | `fedora-cosmic_edition.yaml` | `ps5-fedora-cosmic_edition` | COSMIC desktop (greetd/cosmic-greeter) instead of GNOME |
| KDE Plasma | `fedora-kde_edition.yaml` | `ps5-fedora-kde_edition` | Plasma 6 (Wayland) + KDE apps, SDDM with Wayland greeter |
| Sinty | `fedora-sinty_edition.yaml` | `ps5-fedora-sinty_edition` | Sinty Desktop (Wayland, labwc) with its 52 applications, Sinty login screen (greetd) with autologin, custom PS5 kernel by default, First Run Assistant, Gaming Center, System Manager |
| Sway | `fedora-sway_edition.yaml` | `ps5-fedora-sway_edition` | Sway (tiling, wlroots) + Waybar/foot/rofi, SDDM Wayland greeter |
| Niri | `fedora-niri_edition.yaml` | `ps5-fedora-niri_edition` | Niri (scrollable tiling) + Waybar/foot/fuzzel, SDDM Wayland greeter |
| Miracle WM | `fedora-miraclewm_edition.yaml` | `ps5-fedora-miraclewm_edition` | Miracle WM (tiling on Mir) + Waybar, SDDM Wayland greeter |
| Cinnamon | `fedora-cinnamon_edition.yaml` | `ps5-fedora-cinnamon_edition` | Cinnamon (X11) with LightDM autologin |
| Budgie | `fedora-budgie_edition.yaml` | `ps5-fedora-budgie_edition` | Budgie (Wayland labwc or Xorg) with SDDM autologin |
| Minimal | `fedora-minimal_setup.yaml` | `ps5-fedora-minimal_setup` | CLI/SSH console with autologin + first-boot menu to install any Fedora desktop and switch to `graphical.target` |
| Runtipi | `fedora-runtipi.yaml` | `ps5-fedora-runtipi` | Console/SSH server, no desktop: Docker + Runtipi preinstalled and started at boot, custom PS5 kernel (netfilter/Docker), automatic DHCP, web UI on port 80, maintenance commands |
| Cosmos Cloud | `fedora-cosmos.yaml` | `ps5-fedora-cosmos` | Console/SSH server, no desktop: Docker + Cosmos Cloud preinstalled and started at boot, custom PS5 kernel (netfilter/Docker), automatic DHCP, web UI on port 80, maintenance commands |


```bash
./build_image.sh --distro fedora --variant fedora-minimal_setup
# -> output/ps5-fedora-minimal_setup.img
./build_image.sh --distro fedora --variant fedora-runtipi
# -> output/ps5-fedora-runtipi.img
./build_image.sh --distro fedora --variant fedora-cosmos
# -> output/ps5-fedora-cosmos.img
./build_image.sh --distro fedora --variant fedora-sinty_edition
# -> output/ps5-fedora-sinty_edition.img
```

### Adding a new edition

1. Create `distros/fedora-src/editions/fedora-my_edition.yaml` from an existing source
   and change `image.name`, `image.description`, groups, packages and blocks.
2. Run `python3 tools/assemble_fedora_yaml.py --validate` (or save from the editor) to
   regenerate `distros/fedora/`.
3. Nothing else to wire: the CI lists and builds every `distros/fedora/*.yaml`. To also
   get a tickable entry in the manual *Run workflow* form, add a `type: boolean` input
   named after the YAML in `.github/workflows/build-image.yml`.

`image.yaml` is also the edition used for the kernel-only job, so keep it as the base
build.

## Graphical edition editor

`tools/edition_editor.py` reads the shared source and edits edition sources without
copying scripts by hand:

```bash
sudo dnf install python3-tkinter             # once (Debian/Ubuntu: python3-tk)
python3 -m pip install --user pyyaml         # required for the sources
python3 tools/edition_editor.py              # opens the GUI
python3 tools/edition_editor.py --check      # lists groups/blocks without GUI
python3 tools/edition_editor.py --difference # regenerates build.difference.md
```

- **Packages & blocks** tab: every package group is listed with a search field and
  checkboxes; script blocks are ticked/unticked, common blocks are locked. Unticked
  packages of shared groups are written to `packages_exclude`.
- **Additions** tab: extra repositories, RPM packages, Flatpak apps, install commands
  and free-form scripts. They are stored in `post_packages_extra` /
  `post_files_extra` in the edition source.
- **Save** writes the source in `distros/fedora-src/editions/` and regenerates the
  final YAML in `distros/fedora/` plus `build.difference.md`. Generated YAML files are
  refused as sources.

`build.difference.md` (repository root) is a comparison of all Fedora builds: summary,
package/block tables, and per-edition additions/removals relative to the base.

## Releases

One fixed release per distribution, updated by every CI run:

- tag: `ps5-<distro>-latest` (Fedora, Ubuntu 26.04, Proxmox VE 8)
- assets: the 7z volumes of all editions built in the run (`ps5-fedora.img.7z.001`,
  `ps5-fedora-kde_edition.img.7z.001`, ...)
- body: a table of editions, one section per image (description, kernel, patches, build
  date, volumes, SHA256) and any failed editions with a link to the run
- old volumes that are no longer part of the build are removed; the 5 newest per-edition
  dated releases from the old scheme are not touched and can be deleted by hand

## Multi-distro Image

`--distro all` builds a 32GB image with 4 partitions (one EFI boot partition plus three root filesystems):

| Partition | Type | Label | Content |
|-----------|------|-------|---------|
| p1 | FAT32 | boot | Shared kernel, per-distro initrds, kexec scripts |
| p2 | ext4 | ubuntu2604 | Ubuntu 26.04 rootfs |
| p3 | ext4 | arch | Arch rootfs |
| p4 | ext4 | cachyos | CachyOS rootfs |

The boot partition contains kexec scripts to switch between distros at runtime. Ubuntu 26.04 is the default boot target.

## Building the Kernel Standalone

Use `--kernel-only` to compile the PS5 kernel and produce installable packages without building a full disk image.

```bash
./build_image.sh --kernel-only                                # .deb (default)
./build_image.sh --kernel-only --distro fedora                # .rpm
./build_image.sh --kernel-only --distro all                   # .deb + .pkg.tar.zst
./build_image.sh --kernel-only --patches-ref main             # fetch from specific branch/tag
./build_image.sh --kernel-only --clean                        # wipe and rebuild from scratch
```

Output packages are written to `linux-bin/`. Install on a running PS5 Linux system:

```bash
sudo dpkg -i linux-bin/linux-ps5_*.deb
```


## PS5 Pro GPU Firmware

The kernel package installs `ps5-stage-gpu-firmware.service`. It only acts on a PS5 Pro, when ps5-linux-loader has dumped the Viola GPU firmware (`viola_*.bin`) to `/boot/efi/lib/firmware/amdgpu/` and the kernel's amdgpu can load it. Then it:

- copies the files to `/usr/lib/firmware/amdgpu/`
- rebuilds the initramfs and deploys it to the boot partition with `zz-update-boot`, or on Bazzite by copying it to `/boot/efi/initrd.img`

amdgpu uses the firmware from the next boot on. The service does nothing on other models, without the firmware, or on Batocera and SteamOS. Check it with `journalctl -u ps5-stage-gpu-firmware`.

## Repository Layout

```
build_image.sh                  # Image builder (also supports --kernel-only)
.github/workflows/              # deploy, Build Image, sync-check, watch, maintenance
docker/
  kernel-builder/               # Kernel compilation container
  kernel-builder-rpm/           # RPM packaging (Fedora)
  kernel-builder-arch/          # Repackages .deb kernel as .pkg.tar.zst
  image-builder/
    Dockerfile                  # Image building container (distrobuilder)
    entrypoint.sh               # Single-distro build logic
    entrypoint-multi.sh         # Multi-distro build logic
distros/
  fedora-src/                   # Fedora sources: common.yaml, common_gnome_extra.yml, editions/
  fedora/                       # Generated Fedora YAML + shared files (cmdline, grow-rootfs)
  ubuntu2604/                   # Ubuntu 26.04 (Resolute)
  proxmox/                      # Proxmox VE 8
  shared/                       # Kernel postinst hooks (single + multi)
boot/                           # cmdline.txt, vram.txt, kexec scripts
tools/
  assemble_fedora_yaml.py       # Assembles distros/fedora-src -> distros/fedora
  edition_editor.py             # Graphical source editor + build comparison
doc/                            # Bilingual documentation
work/                           # Build artifacts (auto-created)
linux-bin/                      # Compiled kernel packages
output/                         # Final .img files
```
