# The Fedora builds — catalogue

Every build starts from a **source** in `distros/fedora-src/editions/` (shared
`common.yaml` + edition file) assembled into a **final YAML** in `distros/fedora/`. The
workflow assembles and then discovers all final YAML files: adding a source and its final
YAML is enough to get a new image and its archives, and every edition built by one run
lands in **a single release**. The image name and archive names come from `image.name`.

- Graphical editor: [`editor_en.md`](editor_en.md)
- Builder internals: [`builder_en.md`](builder_en.md)
- GitHub Actions pipeline: [`ci_en.md`](ci_en.md)
- Troubleshooting: [`troubleshooting_en.md`](troubleshooting_en.md)
- Version française : [`editions_fr.md`](editions_fr.md)

## Overview table

| Edition | YAML (`distros/fedora/`) | `image.name` | Packages | Desktop / session | Login |
|---|---|---|--:|---|---|
| Base | `image.yaml` | `ps5-fedora` | 199 | GNOME (Wayland) | GDM + autologin |
| Workstation | `fedora-workstation_gnome_edition.yaml` | `ps5-fedora-workstation_gnome_edition` | 199 | Full Workstation GNOME (Wayland) | GDM + autologin |
| COSMIC | `fedora-cosmic_edition.yaml` | `ps5-fedora-cosmic_edition` | 137 | COSMIC (Wayland) | cosmic-greeter (greetd) |
| KDE | `fedora-kde_edition.yaml` | `ps5-fedora-kde_edition` | 137 | Plasma 6 (Wayland) | SDDM |
| Sway | `fedora-sway_edition.yaml` | `ps5-fedora-sway_edition` | 137 | Sway (Wayland) | SDDM |
| Niri | `fedora-niri_edition.yaml` | `ps5-fedora-niri_edition` | 137 | Niri (Wayland) | SDDM |
| Miracle WM | `fedora-miraclewm_edition.yaml` | `ps5-fedora-miraclewm_edition` | 137 | Miracle WM (Wayland) | SDDM |
| Cinnamon | `fedora-cinnamon_edition.yaml` | `ps5-fedora-cinnamon_edition` | 148 | Cinnamon (X11) | LightDM + autologin |
| Budgie | `fedora-budgie_edition.yaml` | `ps5-fedora-budgie_edition` | 148 | Budgie (Wayland labwc, Xorg available) | SDDM + autologin |
| Minimal | `fedora-minimal_setup.yaml` | `ps5-fedora-minimal_setup` | 72 | none at first (CLI + desktop installer menu) | console (autologin) / SSH |
| Server | `fedora-server_setup.yaml` | `ps5-fedora-server_setup` | 69 | none (console + SSH server) | console (autologin) / SSH |

Package counts are what the **final YAML lists** (what [`build.difference.md`](../build.difference.md)
shows); they include the shared `common.yaml` packages and the `common_gnome_extra.yml`
extras for Base and Workstation. The alternative desktops (COSMIC, Plasma, Sway, Niri,
Miracle WM) are installed from their comps group in `post-packages`, so the final image
contains far more than those 137 packages.


## Shared Fedora base

Present in **every** Fedora image, whatever the edition:

- Fedora 45 x86_64 (`image.release: "45"`, `kojipkgs.fedoraproject.org`), rootfs built by
  distrobuilder.
- **PS5 kernel** compiled from `ps5-linux-patches` (tag `kernel-7.3.3-faffc7a`, see
  `PATCHES_REF` in `build_image.sh`), packaged as `.rpm` and installed into the image from
  `/opt/rpms` in `post-files`.
- **Shared base**: packages from the `base` (47) and `desktop` (90) groups in
  `distros/fedora-src/common.yaml`, reusable `{{name}}` script blocks.
- User `ps5` / password `ps5`, member of `wheel` with passwordless `sudo`, `root` locked
  (`passwd -l root`), SSH enabled (`PermitRootLogin no`, `PasswordAuthentication yes`).
- Networking: `NetworkManager`, `avahi`, `iw`/`wpa_supplicant`/`wireless-regdb`,
  `linux-firmware`, SSH.
- **Internal IW620 WiFi**: `ps5-iw620.service` copies the firmware from the ESP, unloads
  `moal` when needed and re-enables the radio.
- **Fan ON + Boost ON**: `ps5fan.service` (`ps5_control --fan on`) and `ps5boost.service`
  (`ps5_control --boost on`), oneshot units identical to `ps5-linux-tools` (names used by
  PS5 Fedora Manager), built from `ps5-linux-tools`.
- Growable rootfs (`grow-rootfs.service`), zram = half the RAM with zstd, SELinux disabled.
- XWayland (`xorg-x11-server-Xwayland`) for X11 apps, polkit, portals, fonts,
  `bash-completion`.
- Every session is **Wayland**; there is no full X11 session.

Shared by all **except `minimal_setup` and `server_setup`**:

- RPM Fusion free + nonfree and codecs (`ffmpeg`, `gstreamer1-plugins-bad-freeworld`,
  `gstreamer1-plugins-ugly`), **Flathub** and **Flatpark** Flatpak repositories, Balena
  Etcher, 32-bit Mesa drivers (Steam/i686).
- **PS5 Fedora Manager** (GTK4 app) and **PS5 Fedora Gaming Center**, installed under
  `/usr/share/applications`.

On GNOME editions (`image` and `fedora-workstation_gnome_edition`), `common_gnome_extra.yml`
adds 5 packages (`dconf`, `unzip`, `gnome-menus`, `gnome-shell-extension-appindicator`,
`libgtop2`) and preinstalls the GNOME extensions: ArcMenu, Bluetooth Battery Monitor
(active), Blur my Shell, Clipboard Indicator (active), Dash to Dock (active), Dhruva,
EasyEffects Preset Selector (skipped without a GNOME 51 release), Just Perfection
(active), Tiling Shell (active), Vitals (active), AppIndicator Support and GSConnect.

## GNOME family

These two builds share the desktop block (GNOME Shell + GDM), the
`common_gnome_extra.yml` extras and the same autologin: `/etc/gdm/custom.conf` with
`AutomaticLogin=ps5`, plus the `gnome-initial-setup-done` marker so the wizard is skipped
on first boot.

### Base — `editions/image.yaml` → `ps5-fedora` (199 packages)

The reference: full GNOME, GNOME apps, mobile connectivity (GSConnect, MTP, SSHFS,
ADB/Fastboot), printing/scanning, codecs, the full development toolchain, the gaming
stack (Steam, Decky Loader), GNOME extensions, **PS5 Fedora Gaming Center** and **PS5
Fedora Manager**. It publishes to the `ps5-fedora-latest` release.

### Workstation — `editions/fedora-workstation_gnome_edition.yaml` → `ps5-fedora-workstation_gnome_edition` (199 packages)

The reference Fedora Workstation on PS5: GNOME comes from its official comps group
`@workstation-product-environment` (the same way KDE, Cinnamon and Budgie use theirs),
with an explicit check that `gnome-shell` is present. On top: Steam, Gamescope, MangoHud,
GameMode, 32-bit Mesa, RPM Fusion codecs, Flathub, Flatpark, Balena Etcher, GNOME
extensions, **PS5 Fedora Manager**, **PS5 Fedora Gaming Center**, **PS5 Hardware Control**
(PyQt6 UI) and fan/boost enabled at boot. Pick it for "the complete Workstation".

Guaranteed fan ordering: `ps5-linux-tools` is built (`make`) and its binary copied to
`/usr/local/sbin/ps5_control` in `post-packages` (its `install.sh` is not used: it runs
`systemctl daemon-reload`/`enable --now`, which cannot work in the build chroot). The
binary therefore exists before `post-files` enables `ps5fan.service` and `ps5boost.service` (`--fan on` and `--boost on`); both steps fail loudly
if it is missing. PS5 Hardware Control, whose
installer refuses to run as root, is installed in `post-files` as `ps5` with `--force`.

It needs a **16 GB** image (instead of the 12 GB default): the complete Workstation
environment does not fit in a 12 GB image's root partition (`No space left on device`
while copying the rootfs). `build_image.sh` applies that size on its own; an explicit
`--img-size` still wins.

## Alternative Wayland family (137 listed packages)

These five builds share an identical base: desktop infrastructure (portals, GVfs, polkit,
PipeWire/WirePlumber, Mesa, NetworkManager and plugins), printing/scanning, mobile
connectivity, the dev toolchain, FR/EN localisation + ibus, fonts, Firefox, Flatpak, and
the whole PS5 `post-files` (fan/boost, manager, kernel rpm, internal WiFi, zram).
**GNOME is entirely absent** (no `gnome-shell`, `gdm`, `nautilus`, `gnome-keyring`, no
GNOME apps).

The desktop is installed from a comps group in `post-packages`, then a Wayland session is
enabled with `ps5` autologin:

| Edition | Installation | Session / autologin |
|---|---|---|
| COSMIC | `@cosmic-desktop-environment` + `cosmic-greeter cosmic-session cosmic-settings` | `cosmic-greeter.service` (greetd), `[initial_session] command = "cosmic-session"` in `/etc/greetd/cosmic-greeter.toml` |
| KDE | `@kde-desktop-environment` + `sddm-wayland-plasma` | `sddm`, `/etc/sddm.conf.d/autologin.conf` → `Session=plasma` |
| Sway | `@sway-desktop-environment` + Waybar/foot/fuzzel/mako/grim/slurp, `xdg-desktop-portal-wlr`, `xwayland-satellite` | `sddm` (+ `sddm-wayland-sway`), `Session=sway` |
| Niri | `niri` + the same tooling | `sddm`, `Session=niri` |
| Miracle WM | `@miraclewm-desktop-environment` + the same tooling | `sddm`, `Session=miracle-wm` |

Worth knowing:

- Each edition checks that the session binary exists (`startplasma-wayland`, `sway`,
  `niri`, `miracle-wm`) and **fails loudly** otherwise: no desktop-less image.
- `xorg-x11-server-Xorg` is installed as a fallback for SDDM if it drops back to its X11
  greeter; X11 apps still run through XWayland.
- The value in `Session=` must match a file in `/usr/share/wayland-sessions/` (without
  `.desktop`). That line is what changes if you want another default session.
- Unlike the GNOME family, these builds do not install the Flatpak Extension Manager
  (a GNOME app).

How to choose: **KDE** for the Qt ecosystem and graphical settings, **COSMIC** for a
modern GNOME-like desktop, **Sway/Miracle WM** for i3-style tiling, **Niri** for
scrollable tiling.

## X11 / Budgie family (148 listed packages)

Two builds that start from the Wayland family base (portals, GVfs, PipeWire/WirePlumber,
Mesa, printing, dev toolchain, `gtk4`/`libadwaita`) and add the full X11 stack plus the
graphical polkit agent `pkexec` needs:

| Edition | Installation | Session / autologin |
|---|---|---|
| Cinnamon | `@cinnamon-desktop-environment` + `lightdm`/`slick-greeter`, `mate-polkit` | LightDM, `user-session=cinnamon` (X11 session), `ps5` autologin (`autologin` group) |
| Budgie | `@budgie-desktop-environment` + `budgie-desktop-apps`, SDDM, `mate-polkit` | SDDM, `Session=` detected in `/usr/share/wayland-sessions` (labwc) or `/usr/share/xsessions` |

- **X11 and XWayland**: `xorg-x11-server-Xorg`, the `amdgpu` driver and XWayland are
  installed in both editions. Cinnamon runs an X11 session like the Fedora spin; Budgie
  starts on Wayland (labwc) and runs X11 apps through XWayland.
- The session name is not hard-coded: `post-files` reads the installed `.desktop` files and
  writes the value into the display manager config
  (`/etc/lightdm/lightdm.conf.d/50-ps5-autologin.conf` or
  `/etc/sddm.conf.d/autologin.conf`).
- Each edition **fails loudly** if the desktop is missing: no image without a graphical
  session.

## Minimal — `fedora-minimal_setup.yaml` → 72 packages

No graphical session out of the box: SSH, NetworkManager (+ WiFi and `nmtui`), PS5
kernel, fan/boost, internal WiFi, zram, grow-rootfs, `git`/`make`/`gcc` (needed to build
`ps5_control`), console fonts, FR/EN localisation, network tools (`ip`, `ping`, `ethtool`,
`dhcp-client`), `whiptail` and **the PS5 AMD graphics stack** (`mesa-dri-drivers`,
`mesa-libEGL`, `mesa-libgbm`, `mesa-libGL`, `mesa-vulkan-drivers`, `mesa-va-drivers`,
`libinput`, `vulkan-tools`, `mesa-demos`, `xorg-x11-server-Xorg`,
`xorg-x11-server-Xwayland`, `xorg-x11-drv-amdgpu`, `xorg-x11-drv-libinput`,
`xorg-x11-xinit`). No Flatpak, no codecs, no manager.

The PS5 kernel puts the console on `ttyTitania0`, not on a classic VT: the `ps5` autologin
is therefore set on the `getty@.service` **template** (and `serial-getty@.service`) so every
instance is covered, `tty1`/`tty2`/`tty3` keep autologin for `Ctrl+Alt+F2`, and the
`ps5-console` service starts an `agetty` when no getty is visible on the active console.
Networking is auto-configured at boot by `ps5-network-setup` (autoconnect DHCP profile per
wired NIC, WiFi radio enabled, `dhclient` fallback, log in `/var/log/ps5-network.log`).
Boot lands directly on a `ps5` shell (passwordless sudo) with a welcome screen and the
network state. On first login a **desktop installation menu**
(`sudo ps5-desktop-setup`) offers the 15 Fedora comps groups — Workstation/GNOME, KDE,
Cinnamon, MATE, Xfce, LXDE, LXQt, Budgie, COSMIC, i3, Sway, Miracle WM, Sugar, Phosh,
basic desktop — plus a `nmtui` entry for networking.

Picking an environment installs the group (`dnf install -y @<group>`, log in
`/var/log/ps5-desktop-setup.log`), enables the display manager that came with it (`gdm`
first, otherwise `sddm`/`lightdm`/`greetd`, using `systemctl enable --force`), sets
`graphical.target` as the default, adds GDM autologin for `ps5` and re-applies
`ps5-no-sleep`. The “stay on console” entry restores `multi-user.target`. The menu stops
showing once a choice is made; `sudo ps5-desktop-setup` opens it again at any time and
`--reset` re-arms it for the next login.

If `whiptail` cannot draw on the console (no usable terminal size), the installer falls
back to a numbered plain-text menu: never a black screen without a way to choose.

Same thing without the menu (network required):

```bash
sudo ps5-desktop-setup --list
sudo ps5-desktop-setup --install workstation-product-environment
sudo reboot
```

## Server — `fedora-server_setup.yaml` → 69 packages

Desktop-less server image (`ps5` console + SSH), meant for Runtipi or Cosmos Cloud. It
keeps the Minimal base without the Xorg stack: console on `ttyTitania0` (`ps5` autologin,
`Ctrl+Alt+F2`), NetworkManager + automatic DHCP at boot (`ps5-network-setup`, log in
`/var/log/ps5-network.log`), `nmtui`, chrony, SSH, **custom PS5 kernel** (Docker/network
options from the `kernel` branch, downloaded from the fixed-tag pre-release
`ps5-fedora-kernel-custom`), fan/boost ON, internal WiFi, zram, grow-rootfs, SELinux
disabled and sleep disabled. Graphically it keeps only Mesa/Vulkan/VA-API
(`mesa-dri-drivers`, `mesa-libEGL`, `mesa-libGL`, `mesa-vulkan-drivers`,
`mesa-va-drivers`, `vulkan-tools`, `libva`, `libva-utils`, `mesa-libgbm`) for hardware
transcoding, with no Xorg server. Docker (`docker-ce`) and the Compose plugin are
preinstalled from the official repository; the `docker` service is enabled and `ps5` is
added to the `docker` group.

On first login the `ps5-server-setup` menu (whiptail, plain-text fallback) offers:
install **Runtipi** (official script `https://setup.runtipi.io`, in `/root/runtipi`) or
**Cosmos Cloud** (official script `https://cosmos-cloud.io/get.sh`, `CosmosCloud`
service) — both use ports 80/443, so the menu warns when the other app is already
installed. It also handles networking (status, static IP, back to DHCP, `nmtui`), Fedora
updates (`dnf upgrade --refresh`, no automatic reboot), server status, logs, backup
(`/var/backups/ps5`), reboot and power off.

Preinstalled commands: `sudo ps5-net` (status, static IP, back to DHCP), `sudo ps5-update`,
`ps5-status`, `ps5-logs [service]`, `sudo ps5-backup` and `sudo ps5-server-setup` (menu,
shown again on first login; `--reset` re-arms it). WiFi is configured with `nmtui` or
`sudo nmcli device wifi connect <SSID>`.

## One-line chooser

| Need | Edition |
|---|---|
| Everything GNOME | Base (`ps5-fedora`) |
| Complete Fedora Workstation (GNOME comps) | Workstation |
| Non-GNOME Wayland desktop | KDE, COSMIC, Sway, Niri or Miracle WM |
| Classic X11 desktop | Cinnamon |
| Budgie desktop (Wayland on labwc) | Budgie |
| Web server (Runtipi or Cosmos Cloud), console/SSH | Server |
| Console only, or a base to turn into a desktop | Minimal |

## Building one edition

```bash
./build_image.sh --distro fedora --variant fedora-sway_edition
# -> output/ps5-fedora-sway_edition.img  (12 GB by default)
```

- `--variant` takes the **file name without `.yaml`**. An unknown variant lists the
  available editions and exits with an error.
- `--print-name` only prints the resolved image name (used by CI).
- `--img-size` changes the image size, `--clean` starts from scratch.
- Budget ~30 GB free: each edition keeps its chroot in
  `work/chroot-fedora-<edition>/` plus the 12 GB image.
- Through GitHub Actions everything builds automatically (see [`ci_en.md`](ci_en.md)); the
  *Run workflow* form lets you tick the editions to build, or use `variant` /
  `skip_editions`.

## Editing an edition

Two ways, both detailed in [`editor_en.md`](editor_en.md):

1. **Graphical editor** (`python3 tools/edition_editor.py`): tick/untick packages and
   `# --- … ---` blocks, add repositories, RPM packages, flatpaks, commands and scripts,
   then save the source; the tool regenerates the final YAML and `build.difference.md`.
2. **By hand**: edit the source in `distros/fedora-src/editions/` (or `common.yaml` for
   the shared base), then regenerate with
   `python3 tools/assemble_fedora_yaml.py --validate`. Script blocks are delimited by
   `# --- Title ---` markers; keeping those markers lets the editor keep recognising them.

The `sync-check.yml` workflow verifies that final YAML files stay in sync with the
sources. After a change, `git push` to `main` triggers a rebuild (unless the commit only
touches `tools/**`, `doc/**`, `**.md` or `.gitignore`).

## Known limitations

- Images are **not signed** and the Fedora source verification is disabled
  (`skip_verification: true`): the chain relies on HTTPS and on the checksums published in
  each release.
- The `ps5` password is public: change it after the first boot if the machine is exposed.
- Only Cinnamon opens a full X11 session; the others run Wayland, where XWayland covers
  most X11 applications. The Xorg server ships in the GNOME family, Cinnamon and Budgie for
  the remaining cases.
- Old releases are pruned to 5 (`KEEP_RELEASES`, one release per run), and CI artifacts
  expire after 7 days.
