# Comparaison des builds PS5 Fedora

Fichier généré par `tools/edition_editor.py` (bouton « Comparatif des builds » ou à chaque enregistrement d'une édition). Ne pas éditer à la main.

## Résumé

| Build | Image | Paquets | Blocs | Dépôts | Paquets ajoutés | Flatpaks | Scripts |
|---|---|--:|--:|--:|--:|--:|--:|
| `base` | `ps5-fedora` | 213 | 26 | 0 | 0 | 0 | 0 |
| `budgie_edition` | `ps5-fedora-budgie_edition` | 162 | 23 | 0 | 0 | 0 | 0 |
| `cinnamon_edition` | `ps5-fedora-cinnamon_edition` | 162 | 23 | 0 | 0 | 0 | 0 |
| `cosmic_edition` | `ps5-fedora-cosmic_edition` | 151 | 23 | 0 | 0 | 0 | 0 |
| `cosmos` | `ps5-fedora-cosmos` | 93 | 20 | 0 | 0 | 0 | 0 |
| `kde_edition` | `ps5-fedora-kde_edition` | 151 | 23 | 0 | 0 | 0 | 0 |
| `minimal_setup` | `ps5-fedora-minimal_setup` | 90 | 18 | 0 | 0 | 0 | 0 |
| `miraclewm_edition` | `ps5-fedora-miraclewm_edition` | 151 | 23 | 0 | 0 | 0 | 0 |
| `niri_edition` | `ps5-fedora-niri_edition` | 151 | 23 | 0 | 0 | 0 | 0 |
| `runtipi` | `ps5-fedora-runtipi` | 89 | 19 | 0 | 0 | 0 | 0 |
| `sinty_edition` | `ps5-fedora-sinty_edition` | 151 | 23 | 0 | 0 | 0 | 0 |
| `sway_edition` | `ps5-fedora-sway_edition` | 151 | 23 | 0 | 0 | 0 | 0 |
| `workstation_gnome_edition` | `ps5-fedora-workstation_gnome_edition` | 213 | 28 | 0 | 0 | 0 | 0 |

## Paquets

| Paquet | `base` | `budgie_edition` | `cinnamon_edition` | `cosmic_edition` | `cosmos` | `kde_edition` | `minimal_setup` | `miraclewm_edition` | `niri_edition` | `runtipi` | `sinty_edition` | `sway_edition` | `workstation_gnome_edition` |
|---|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| `xorg-x11-server-Xwayland` | ✓ | ✓ | ✓ | ✓ |  | ✓ | ✓ | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `mesa-dri-drivers` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `mesa-libEGL` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `mesa-vulkan-drivers` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `mesa-va-drivers` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `vulkan-tools` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `mesa-demos` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `libinput` | ✓ | ✓ | ✓ | ✓ |  | ✓ | ✓ | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `NetworkManager` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `NetworkManager-wifi` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `avahi` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `linux-firmware` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `iw` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `wpa_supplicant` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `wireless-regdb` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `ethtool` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `nmap-ncat` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `bind-utils` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `curl` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `wget` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `util-linux` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `pciutils` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `usbutils` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `zlib-devel` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `git` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `make` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `gcc` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `binutils` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `pkgconf` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `glibc-all-langpacks` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `langpacks-fr` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `langpacks-en` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `xkeyboard-config` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `bash-completion` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `newt` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `openssh-server` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `sudo` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `nano` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `dracut` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `kmod` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `e2fsprogs` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `parted` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `cloud-utils-growpart` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `kexec-tools` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `zram-generator-defaults` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `fontconfig` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `default-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `google-noto-color-emoji-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `google-noto-emoji-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `google-noto-sans-symbols-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `google-noto-sans-symbols-2-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `google-noto-sans-symbols-vf-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `google-noto-sans-math-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `gdouros-symbola-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `unifont-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `dejavu-sans-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `dejavu-serif-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `dejavu-sans-mono-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `liberation-fonts-all` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `adobe-source-code-pro-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `rsms-inter-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `abattis-cantarell-vf-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `stix-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `urw-base35-fonts` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `xorg-x11-fonts-misc` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `pinentry-gnome3` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `xdg-utils` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `xdg-desktop-portal` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `xdg-desktop-portal-gtk` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `xdg-user-dirs-gtk` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gvfs` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gvfs-smb` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gvfs-nfs` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gvfs-fuse` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gvfs-mtp` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gvfs-afc` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gvfs-gphoto2` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gst-thumbnailers` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `librsvg2` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `systemd-oomd-defaults` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `fprintd-pam` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `glib-networking` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `PackageKit-command-not-found` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `PackageKit-gtk3-module` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `polkit` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `bluez` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `bluez-tools` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `pipewire` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `wireplumber` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `pipewire-pulseaudio` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gstreamer1-plugins-base` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gstreamer1-plugins-good` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gstreamer1-plugins-bad-free` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gstreamer1-plugins-ugly-free` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gstreamer1-libav` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `network-manager-applet` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `ModemManager` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `NetworkManager-adsl` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `NetworkManager-libreswan-gnome` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `NetworkManager-openconnect-gnome` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `NetworkManager-openvpn-gnome` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `NetworkManager-ppp` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `NetworkManager-ssh-gnome` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `NetworkManager-wwan` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `cifs-utils` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `samba-client` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `samba` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `nfs-utils` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `python3-PyQt6` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `fuse-sshfs` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `android-tools` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `wl-clipboard` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `cups` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `cups-filters` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `system-config-printer` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `hplip` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gutenprint-cups` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `splix` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `sane-backends` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `sane-backends-drivers-scanners` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `libsane-hpaio` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `simple-scan` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gcc-c++` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gdb` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `cmake` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `ninja-build` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `meson` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `autoconf` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `automake` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `libtool` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `patch` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `pkgconf-pkg-config` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `rpm-build` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `python3-pip` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `python3-pyyaml` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `python3-gobject` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gtk4` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `libadwaita` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `gobject-introspection` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `desktop-file-utils` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `p7zip` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `xhost` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `firefox-langpacks` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `ibus` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `ibus-gtk3` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `ibus-gtk4` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `zenity` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `firefox` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `flatpak` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `fuse` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `fuse-libs` | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| `dconf` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `unzip` | ✓ |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  | ✓ |
| `gnome-menus` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-shell-extension-appindicator` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `libgtop2` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-shell` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-session` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-classic-session` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `ptyxis` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gdm` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `mutter` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `nautilus` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-control-center` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-settings-daemon` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-keyring` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `seahorse` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `xdg-desktop-portal-gnome` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gvfs-goa` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-backgrounds` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-text-editor` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-system-monitor` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-disk-utility` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-calculator` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-tweaks` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-extensions-app` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-software` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-initial-setup` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-boxes` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-calendar` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-characters` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-clocks` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-color-manager` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-connections` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-contacts` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-epub-thumbnailer` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-font-viewer` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-logs` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-maps` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-remote-desktop` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-user-docs` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-user-share` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-weather` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `file-roller` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `loupe` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `papers` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `papers-nautilus` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `baobab` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `sushi` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `showtime` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `decibels` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `snapshot` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `rygel` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `localsearch` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `tinysparql` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `glycin-thumbnailer` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `vte-profile` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-browser-connector` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `yelp` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `toolbox` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-bluetooth` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `gnome-shell-extension-gsconnect` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `nautilus-python` | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| `xorg-x11-server-Xorg` |  | ✓ | ✓ |  |  |  | ✓ |  |  |  |  |  |  |
| `xorg-x11-drv-amdgpu` |  | ✓ | ✓ |  |  |  | ✓ |  |  |  |  |  |  |
| `xorg-x11-drv-libinput` |  | ✓ | ✓ |  |  |  | ✓ |  |  |  |  |  |  |
| `xorg-x11-xinit` |  | ✓ | ✓ |  |  |  | ✓ |  |  |  |  |  |  |
| `xset` |  | ✓ | ✓ |  |  |  |  |  |  |  |  |  |  |
| `xprop` |  | ✓ | ✓ |  |  |  |  |  |  |  |  |  |  |
| `xrandr` |  | ✓ | ✓ |  |  |  |  |  |  |  |  |  |  |
| `xdpyinfo` |  | ✓ | ✓ |  |  |  |  |  |  |  |  |  |  |
| `adwaita-icon-theme` |  | ✓ | ✓ |  |  |  |  |  |  |  |  |  |  |
| `hicolor-icon-theme` |  | ✓ | ✓ |  |  |  |  |  |  |  |  |  |  |
| `glib2` |  | ✓ | ✓ |  |  |  |  |  |  |  |  |  |  |
| `NetworkManager-tui` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `dhcp-client` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `iproute` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `iputils` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `hostname` |  |  |  |  | ✓ |  |  |  |  | ✓ |  |  |  |
| `openssh-clients` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `chrony` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `procps-ng` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `psmisc` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `less` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `findutils` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `gawk` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `sed` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `grep` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `rsync` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `bzip2` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `dnf-plugins-core` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `tar` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `xz` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `tmux` |  |  |  |  | ✓ |  |  |  |  | ✓ |  |  |  |
| `openssl` |  |  |  |  | ✓ |  |  |  |  | ✓ |  |  |  |
| `mesa-libgbm` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `mesa-libGL` |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| `libva` |  |  |  |  | ✓ |  |  |  |  | ✓ |  |  |  |
| `libva-utils` |  |  |  |  | ✓ |  |  |  |  | ✓ |  |  |  |
| `fuse3` |  |  |  |  | ✓ |  |  |  |  |  |  |  |  |
| `avahi-tools` |  |  |  |  | ✓ |  |  |  |  |  |  |  |  |

## Blocs de script (actions)

| Bloc | `base` | `budgie_edition` | `cinnamon_edition` | `cosmic_edition` | `cosmos` | `kde_edition` | `minimal_setup` | `miraclewm_edition` | `niri_edition` | `runtipi` | `sinty_edition` | `sway_edition` | `workstation_gnome_edition` |
|---|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Rafraîchissement des fontes | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| Activation globale de bash-completion pour les sessions Bash | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| RPM Fusion, Codecs & Flathub | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| Steam pilotes graphiques 32 bits | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| Flathub & FlatPark | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| Installation de Balena Etcher uniquement | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| Extensions GNOME préinstallées | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| SSH & Services de base | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| Session graphique (GDM, CUPS, Bluetooth) | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| grow-rootfs | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| SELinux désactivé | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Utilisateur par défaut (ps5/ps5, sudo) | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Autologin GDM | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| Script Nautilus "Ouvrir dans le terminal" + lanceur dossier courant | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| Déverrouillage automatique du trousseau GNOME (fix cookies Opera/Chrome) | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| zram swap | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Mise en veille désactivée (système + écran) | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Écran : X11 / XWayland | ✓ | ✓ | ✓ | ✓ |  | ✓ | ✓ | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| GNOME, Cinnamon, Budgie, MATE : gsettings | ✓ | ✓ | ✓ | ✓ |  | ✓ | ✓ | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| KDE Plasma 6 : PowerDevil + verrouillage d'écran | ✓ | ✓ | ✓ | ✓ |  | ✓ | ✓ | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| Installation Decky Loader | ✓ |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| Installation PS5 Fedora - First Run Assistant | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| Installation PS5 Fedora Gaming Center | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| Installation PS5 Fedora - System Manager | ✓ | ✓ | ✓ | ✓ |  | ✓ |  | ✓ | ✓ |  | ✓ | ✓ | ✓ |
| Install custom kernel rpm | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| PS5 internal WiFi | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Budgie à la place de GNOME |  | ✓ |  |  |  |  |  |  |  |  |  |  |  |
| Session graphique (Budgie, CUPS, Bluetooth) |  | ✓ |  |  |  |  |  |  |  |  |  |  |  |
| Autologin SDDM (Budgie) |  | ✓ |  |  |  |  |  |  |  |  |  |  |  |
| Cinnamon (X11) à la place de GNOME |  |  | ✓ |  |  |  |  |  |  |  |  |  |  |
| Session graphique (Cinnamon X11, CUPS, Bluetooth) |  |  | ✓ |  |  |  |  |  |  |  |  |  |  |
| Autologin LightDM (Cinnamon X11) |  |  | ✓ |  |  |  |  |  |  |  |  |  |  |
| COSMIC Desktop (remplace GNOME) |  |  |  | ✓ |  |  |  |  |  |  |  |  |  |
| Session graphique (COSMIC, CUPS, Bluetooth) |  |  |  | ✓ |  |  |  |  |  |  |  |  |  |
| Autologin COSMIC greeter (greetd) |  |  |  | ✓ |  |  |  |  |  |  |  |  |  |
| SSH & services de base (console / SSH) |  |  |  |  | ✓ |  |  |  |  | ✓ |  |  |  |
| Console directement utilisable |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| Compilation des outils ps5-linux-tools (fan / boost) |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| Docker + plugin Compose |  |  |  |  | ✓ |  |  |  |  | ✓ |  |  |  |
| Dependances optionnelles de Cosmos Cloud |  |  |  |  | ✓ |  |  |  |  |  |  |  |  |
| Commandes d'entretien du serveur |  |  |  |  | ✓ |  |  |  |  | ✓ |  |  |  |
| Shell de la console : accueil + adresse IP |  |  |  |  | ✓ |  |  |  |  | ✓ |  |  |  |
| Accueil |  |  |  |  | ✓ |  |  |  |  | ✓ |  |  |  |
| Service systemd automatique pour Fan ON et Boost ON |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| Noyau custom PS5 (options Docker / reseau) |  |  |  |  | ✓ |  |  |  |  | ✓ |  |  |  |
| Reseau : auto-configuration au boot (DHCP sur toutes les cartes) |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| Console : filet de securite si aucun getty n'est visible |  |  |  |  | ✓ |  | ✓ |  |  | ✓ |  |  |  |
| Cosmos Cloud preinstalle |  |  |  |  | ✓ |  |  |  |  |  |  |  |  |
| KDE Plasma 6 (Wayland) à la place de GNOME |  |  |  |  |  | ✓ |  |  |  |  |  |  |  |
| Session graphique (KDE Plasma Wayland, CUPS, Bluetooth) |  |  |  |  |  | ✓ |  |  |  |  |  |  |  |
| Autologin SDDM (Plasma Wayland) |  |  |  |  |  | ✓ |  |  |  |  |  |  |  |
| SSH & Services de base (console) |  |  |  |  |  |  | ✓ |  |  |  |  |  |  |
| Menu d'installation d'un environnement de bureau |  |  |  |  |  |  | ✓ |  |  |  |  |  |  |
| Shell de la console : accueil + menu au premier login |  |  |  |  |  |  | ✓ |  |  |  |  |  |  |
| Miracle WM (Wayland, tiling) à la place de GNOME |  |  |  |  |  |  |  | ✓ |  |  |  |  |  |
| Session graphique (Miracle WM Wayland, CUPS, Bluetooth) |  |  |  |  |  |  |  | ✓ |  |  |  |  |  |
| Autologin SDDM (Miracle WM) |  |  |  |  |  |  |  | ✓ |  |  |  |  |  |
| Niri (Wayland, scrollable tiling) à la place de GNOME |  |  |  |  |  |  |  |  | ✓ |  |  |  |  |
| Session graphique (Niri Wayland, CUPS, Bluetooth) |  |  |  |  |  |  |  |  | ✓ |  |  |  |  |
| Autologin SDDM (Niri) |  |  |  |  |  |  |  |  | ✓ |  |  |  |  |
| Runtipi preinstalle |  |  |  |  |  |  |  |  |  | ✓ |  |  |  |
| Sinty Desktop (Wayland) à la place de GNOME |  |  |  |  |  |  |  |  |  |  | ✓ |  |  |
| Session graphique (Sinty Wayland, CUPS, Bluetooth) |  |  |  |  |  |  |  |  |  |  | ✓ |  |  |
| Autologin Sinty (greetd) |  |  |  |  |  |  |  |  |  |  | ✓ |  |  |
| Sway (Wayland, tiling) à la place de GNOME |  |  |  |  |  |  |  |  |  |  |  | ✓ |  |
| Session graphique (Sway Wayland, CUPS, Bluetooth) |  |  |  |  |  |  |  |  |  |  |  | ✓ |  |
| Autologin SDDM (Sway) |  |  |  |  |  |  |  |  |  |  |  | ✓ |  |
| Fedora Workstation complet (groupe comps officiel) |  |  |  |  |  |  |  |  |  |  |  |  | ✓ |
| Steam, Gamescope, MangoHud, GameMode (RPM Fusion nonfree) |  |  |  |  |  |  |  |  |  |  |  |  | ✓ |

## Ajouts propres aux éditions

### `budgie_edition` — `ps5-fedora-budgie_edition`

- **Paquets en plus de la base** : `xorg-x11-server-Xorg`, `xorg-x11-drv-amdgpu`, `xorg-x11-drv-libinput`, `xorg-x11-xinit`, `xset`, `xprop`, `xrandr`, `xdpyinfo`, `adwaita-icon-theme`, `hicolor-icon-theme`, `glib2`
- **Paquets retirés de la base** : 62 (voir le tableau)
- **Blocs propres à l'édition** : Budgie à la place de GNOME, Session graphique (Budgie, CUPS, Bluetooth), Autologin SDDM (Budgie)

### `cinnamon_edition` — `ps5-fedora-cinnamon_edition`

- **Paquets en plus de la base** : `xorg-x11-server-Xorg`, `xorg-x11-drv-amdgpu`, `xorg-x11-drv-libinput`, `xorg-x11-xinit`, `xset`, `xprop`, `xrandr`, `xdpyinfo`, `adwaita-icon-theme`, `hicolor-icon-theme`, `glib2`
- **Paquets retirés de la base** : 62 (voir le tableau)
- **Blocs propres à l'édition** : Cinnamon (X11) à la place de GNOME, Session graphique (Cinnamon X11, CUPS, Bluetooth), Autologin LightDM (Cinnamon X11)

### `cosmic_edition` — `ps5-fedora-cosmic_edition`

- **Paquets retirés de la base** : 62 (voir le tableau)
- **Blocs propres à l'édition** : COSMIC Desktop (remplace GNOME), Session graphique (COSMIC, CUPS, Bluetooth), Autologin COSMIC greeter (greetd)

### `cosmos` — `ps5-fedora-cosmos`

- **Paquets en plus de la base** : `NetworkManager-tui`, `dhcp-client`, `iproute`, `iputils`, `hostname`, `openssh-clients`, `chrony`, `procps-ng`, `psmisc`, `less`, `findutils`, `gawk`, `sed`, `grep`, `rsync`, `bzip2`, `dnf-plugins-core`, `tar`, `xz`, `tmux`, `openssl`, `mesa-libgbm`, `mesa-libGL`, `libva`, `libva-utils`, `fuse3`, `avahi-tools`
- **Paquets retirés de la base** : 147 (voir le tableau)
- **Blocs propres à l'édition** : SSH & services de base (console / SSH), Console directement utilisable, Compilation des outils ps5-linux-tools (fan / boost), Docker + plugin Compose, Dependances optionnelles de Cosmos Cloud, Commandes d'entretien du serveur, Shell de la console : accueil + adresse IP, Accueil, Service systemd automatique pour Fan ON et Boost ON, Noyau custom PS5 (options Docker / reseau), Reseau : auto-configuration au boot (DHCP sur toutes les cartes), Console : filet de securite si aucun getty n'est visible, Cosmos Cloud preinstalle

### `kde_edition` — `ps5-fedora-kde_edition`

- **Paquets retirés de la base** : 62 (voir le tableau)
- **Blocs propres à l'édition** : KDE Plasma 6 (Wayland) à la place de GNOME, Session graphique (KDE Plasma Wayland, CUPS, Bluetooth), Autologin SDDM (Plasma Wayland)

### `minimal_setup` — `ps5-fedora-minimal_setup`

- **Paquets en plus de la base** : `xorg-x11-server-Xorg`, `xorg-x11-drv-amdgpu`, `xorg-x11-drv-libinput`, `xorg-x11-xinit`, `NetworkManager-tui`, `dhcp-client`, `iproute`, `iputils`, `openssh-clients`, `chrony`, `procps-ng`, `psmisc`, `less`, `findutils`, `gawk`, `sed`, `grep`, `rsync`, `bzip2`, `dnf-plugins-core`, `tar`, `xz`, `mesa-libgbm`, `mesa-libGL`
- **Paquets retirés de la base** : 147 (voir le tableau)
- **Blocs propres à l'édition** : Console directement utilisable, Compilation des outils ps5-linux-tools (fan / boost), Service systemd automatique pour Fan ON et Boost ON, Reseau : auto-configuration au boot (DHCP sur toutes les cartes), Console : filet de securite si aucun getty n'est visible, SSH & Services de base (console), Menu d'installation d'un environnement de bureau, Shell de la console : accueil + menu au premier login

### `miraclewm_edition` — `ps5-fedora-miraclewm_edition`

- **Paquets retirés de la base** : 62 (voir le tableau)
- **Blocs propres à l'édition** : Miracle WM (Wayland, tiling) à la place de GNOME, Session graphique (Miracle WM Wayland, CUPS, Bluetooth), Autologin SDDM (Miracle WM)

### `niri_edition` — `ps5-fedora-niri_edition`

- **Paquets retirés de la base** : 62 (voir le tableau)
- **Blocs propres à l'édition** : Niri (Wayland, scrollable tiling) à la place de GNOME, Session graphique (Niri Wayland, CUPS, Bluetooth), Autologin SDDM (Niri)

### `runtipi` — `ps5-fedora-runtipi`

- **Paquets en plus de la base** : `NetworkManager-tui`, `dhcp-client`, `iproute`, `iputils`, `hostname`, `openssh-clients`, `chrony`, `procps-ng`, `psmisc`, `less`, `findutils`, `gawk`, `sed`, `grep`, `rsync`, `bzip2`, `dnf-plugins-core`, `tar`, `xz`, `tmux`, `openssl`, `mesa-libgbm`, `mesa-libGL`, `libva`, `libva-utils`
- **Paquets retirés de la base** : 149 (voir le tableau)
- **Blocs propres à l'édition** : SSH & services de base (console / SSH), Console directement utilisable, Compilation des outils ps5-linux-tools (fan / boost), Docker + plugin Compose, Commandes d'entretien du serveur, Shell de la console : accueil + adresse IP, Accueil, Service systemd automatique pour Fan ON et Boost ON, Noyau custom PS5 (options Docker / reseau), Reseau : auto-configuration au boot (DHCP sur toutes les cartes), Console : filet de securite si aucun getty n'est visible, Runtipi preinstalle

### `sinty_edition` — `ps5-fedora-sinty_edition`

- **Paquets retirés de la base** : 62 (voir le tableau)
- **Blocs propres à l'édition** : Sinty Desktop (Wayland) à la place de GNOME, Session graphique (Sinty Wayland, CUPS, Bluetooth), Autologin Sinty (greetd)

### `sway_edition` — `ps5-fedora-sway_edition`

- **Paquets retirés de la base** : 62 (voir le tableau)
- **Blocs propres à l'édition** : Sway (Wayland, tiling) à la place de GNOME, Session graphique (Sway Wayland, CUPS, Bluetooth), Autologin SDDM (Sway)

### `workstation_gnome_edition` — `ps5-fedora-workstation_gnome_edition`

- **Blocs propres à l'édition** : Fedora Workstation complet (groupe comps officiel), Steam, Gamescope, MangoHud, GameMode (RPM Fusion nonfree)

Légende : ✓ = présent dans la build.
