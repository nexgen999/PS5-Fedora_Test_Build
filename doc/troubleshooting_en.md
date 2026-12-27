# Troubleshooting

Guide by symptom. Always start from the **first error** in the log: the ones after it are
almost always consequences.

- Build catalogue: [`editions_en.md`](editions_en.md)
- CI pipeline: [`ci_en.md`](ci_en.md)
- Local builder: [`builder_en.md`](builder_en.md)
- Version française : [`troubleshooting_fr.md`](troubleshooting_fr.md)

## Where to look

| Context | Place |
|---|---|
| Local build | terminal output + `build.log` (all the verbose detail) |
| CI | the red step log, then the run *Summary* |
| Installed system | `journalctl -b`, `systemctl --failed` on the PS5 |

## Local build

| Symptom | Cause | Fix |
|---|---|---|
| `permission denied` on `docker` | user not in the docker group | `sudo usermod -aG docker $USER` then `newgrp docker` |
| `Unknown edition 'x' for fedora` | the YAML does not exist | the message lists editions; `--variant` takes the name **without** `.yaml` |
| `dnf` fails on Steam/GameScope | packages installed before RPM Fusion | keep the block order: RPM Fusion first, gaming later |
| `ps5-linux-tools` fails to compile | `git`/`make`/`gcc` missing | add those packages to the edition (`minimal_setup` has them) |
| Inconsistent rootfs after an edit | stale `work/chroot-…` cache | rerun with `--clean` (wipes `work/`, `linux-bin/`, `cache/`, `output/`) |
| `no space left on device` | chroot + 12 GB image per edition (16 GB for Workstation GNOME) | free space or lower `--img-size` |
| The kernel rebuilds every time | `linux-bin/*.rpm` missing | expected after `--clean`; otherwise the script reuses the existing `.rpm` |

## CI / GitHub Actions

| Symptom | Cause | Fix |
|---|---|---|
| Nothing starts after a push | `paths-ignore` (`tools/**`, `doc/**`, `**.md`, `.gitignore`, maintenance workflows) | touch `distros/**` or dispatch the workflow manually |
| `Sync check` fails on a Fedora YAML | `distros/fedora-src/` changed without regenerating `distros/fedora/` | run `python3 tools/assemble_fedora_yaml.py --validate`, then `--check --validate` |
| Only one edition is red, the others published | intended isolation | fix the YAML and rerun with `variant` |
| `::error::Edition X failed to build` | the `build` step failed | open the "Build X image" log: the first error is the cause |
| `Failed to enable unit: Unit x.service does not exist` | the script enables a service whose package is not installed | already handled by `enable_unit` (unit skipped); add the package to really enable it |
| `ERREUR: cosmic-session absent` / `sway absent` / `niri absent` / `miracle-wm absent` | comps group or package unavailable for that Fedora release | check `dnf environment list` / `dnf list` on Fedora 45, fix the name, rerun |
| `no .rpm produced in image/linux-bin` | kernel packaging failed | read the `kernel` job log; rerun after fixing |
| Kernel artifact `EACCES` | uploading the `linux-bin/staging/` tree (root-owned files) | never upload `linux-bin/`: the workflow copies the `.rpm` to `kernel-pkg/` |
| `An error has occurred during zip creation for the artifact` | same cause: `upload-artifact` zips unreadable files | keep the `kernel-pkg/` path |
| The `kernel` job does not recompile | valid cache (same patches tag and recipes) | intended; to force it, delete the `kernel-rpm-…` cache in Actions → Caches |
| `No build output for edition X; skipping its release` | failed build or missing artifact | fix the build; the run's release still contains the other editions |
| `fatal error: zlib.h: No such file or directory` (ps5-linux-tools `make` step) | the edition installs `ps5-linux-tools` without the zlib headers | add `zlib-devel` to the toolchain block (`m2_init.c` includes `<zlib.h>`, the Makefile links `-lz`) — fixed for `minimal_setup` |
| The screen turns off or the PS5 sleeps | desktop settings or `systemd-logind` | run `sudo ps5-no-sleep` (masks `sleep`/`suspend`/`hibernate`, stops screen blanking on GNOME/Cinnamon/Budgie/KDE); it also runs at every login |
| `fatal: not a git repository` in `publish` | job without `checkout`, `gh` cannot infer the repository | `gh release create/upload` pass `--repo "$GITHUB_REPOSITORY"` |
| Release rejected / tag already exists | two runs within the same second | the tag carries seconds (`HHMMSS`); rerun |
| The run takes long | 10 editions to build | the kernel is cached; builds run in parallel |

## YAML and the graphical editor

| Symptom | Cause | Fix |
|---|---|---|
| "locked mode" | the YAML has scripts absent from `image.yaml` (e.g. `minimal_setup`) | intended: scripts are kept verbatim, only packages and recognised blocks change |
| Additions are not written in locked mode | limitation of that mode | a warning is shown; edit the YAML by hand in that case |
| A block does not show up in the editor | missing `# --- Title ---` marker | add the marker above the block |
| `--check` does not list a block as `[commun]` | content differs from `image.yaml` | expected for an edition-specific block (it shows as `[optionnel]`) |
| `build.difference.md` looks stale | it is a generated file | run `python3 tools/edition_editor.py --difference` |

## On the PS5, once booted

| Symptom | Diagnosis | Lead |
|---|---|---|
| No graphical session | `systemctl --failed`, `journalctl -b -u sddm` | check that the greeter is enabled and the session exists |
| SDDM black screen | `journalctl -b -u sddm`, `ls /usr/share/wayland-sessions` | wrong session name in `autologin.conf`, or an X11 greeter without an X server: `sddm-wayland-sway` / `sddm-wayland-plasma` |
| COSMIC does not start | `systemctl status cosmic-greeter`, `cat /etc/greetd/cosmic-greeter.toml` | the greeter uses `greetd`; autologin is an `[initial_session]` block |
| GNOME asks for the setup wizard again | missing marker | `/home/ps5/.config/gnome-initial-setup-done` must exist |
| X11 apps do not start | `echo $XDG_SESSION_TYPE`, `ls /usr/bin/Xwayland` | XWayland is installed; check the `xorg-x11-server-Xwayland` package |
| No internal WiFi | `systemctl status ps5-iw620`, `dmesg | grep -i moal` | firmware expected in the ESP (`nxp/pcieuartiw620_combo_v1.bin`); `nmcli radio wifi on` |
| Minimal console frozen on the boot log (cursor, no command) | `systemctl status ps5-console getty@tty1`, `journalctl -b -u ps5-console`, `cat /sys/class/tty/console/active` | the PS5 console is `ttyTitania0`, not a VT: autologin is set on the `getty@.service`/`serial-getty@.service` template and `ps5-console` starts an `agetty` when none is running; fallback `Ctrl+Alt+F2` (tty2) then `ps5`/`ps5` |
| No network on the minimal edition | `cat /var/log/ps5-network.log`, `nmcli -t -f STATE general`, `nmcli device status` | `ps5-network-setup` creates an autoconnect DHCP profile per wired NIC at boot (`dhclient` as fallback); otherwise the first-boot “Network” entry or `sudo nmtui`; internal WiFi via `systemctl status ps5-iw620` |
| Desktop installation fails from the menu | `dnf` has no Internet or the group is unavailable | `sudo ps5-desktop-setup --list`, log `/var/log/ps5-desktop-setup.log`, `sudo dnf makecache` then retry |
| Fan/boost inactive | `systemctl status ps5fan ps5boost`, `ps5_control --fan on` | on desktop images First Run Assistant installs them (its “PS5 Essentiel” page); binary in `/usr/local/sbin/ps5_control`, oneshot services |
| PS5 Fedora apps missing (First Run Assistant, Gaming Center, System Manager) | `ls /usr/share/applications | grep -i ps5` | the install blocks are in `post-files`; `update-desktop-database`; start with `ps5-first-run`, `emu-center`, `ps5-system-manager` |
| Sinty Desktop does not start | `systemctl status singularity-greeter`, `ls /usr/share/wayland-sessions` | `[initial_session]` autologin in `/usr/share/singularity/greetd.toml` (`command = "/usr/bin/singularity-session compositor"`, `user = "ps5"`), `singularity-desktop` package present, `adwaita-icon-theme` installed; log `journalctl -b -u singularity-greeter` |
| Wrong resolution / no Vulkan | `vulkaninfo --summary`, `journalctl -b -u gdm` (or `-u sddm`) | the Mesa/amdgpu stack is part of the minimal base since this version; a “failed to create GBM buffer” means a Mesa package is missing |

Useful diagnostics:

```bash
systemctl --failed
journalctl -b -p err
ls /usr/share/wayland-sessions/     # names usable in Session=
nmcli device status
ip -br addr
df -h /
free -h
```

## Archives and releases

| Symptom | Cause | Fix |
|---|---|---|
| Extraction fails | missing volume | download **all** `*.7z.00N` into one directory, then `7z x …001` |
| Checksum mismatch | interrupted download | compare with `meta/<image>.sha256` published in the release body |
| Old release disappeared | automatic pruning | `KEEP_RELEASES` = 5 releases (one per run); get a newer one |
| An edition is missing from the release | its build failed in that run | see the "not published" section of the release body, then the linked run |
| One release per edition in the old format | releases created before the switch to one release per run | they are not pruned; delete them by hand once the new releases are verified |
