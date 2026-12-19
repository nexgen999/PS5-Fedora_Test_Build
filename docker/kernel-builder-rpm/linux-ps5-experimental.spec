# Noyau EXPERIMENTAL (edition Fedora GNOME experimentale uniquement).
# Linux 7.3.9 + patch rmux + les patchs de ps5-bazzite-deck + options en plus
# (kernel-experimental/experimental.config + kernel-experimental/netfilter.config).
# Paquet et dossier de modules distincts : le noyau normal linux-ps5 des autres
# editions n'est jamais touche.
#
# Invoked by build.sh with: stagedir, kver, ver and rel defined.
%global debug_package %{nil}
%global _build_id_links none
%global __os_install_post %{nil}
%global __strip /bin/true

Name:           linux-ps5-experimental
Version:        %{ver}
Release:        %{rel}
Summary:        PS5 experimental Linux kernel %{kver} (Bazzite patches + extra options)
License:        GPL-2.0-only
URL:            https://kernel.org
ExclusiveArch:  x86_64
AutoReqProv:    no

Provides:       linux-ps5-experimental = %{kver}

%description
Experimental PlayStation 5 kernel %{kver}: Linux 7.3.9 with rmux's PS5 patch
and the VivaLaVent/ps5-bazzite-deck patch series (CPU/GPU governors, Bluetooth,
RTC, fan, display, suspend...), built with extra options for USB autosuspend,
more Bluetooth drivers, Samba/firewall and network. For the experimental Fedora
GNOME image only.

%install
cp -a %{stagedir}/. %{buildroot}/

%files
/boot/vmlinuz-%{kver}
/boot/System.map-%{kver}
/boot/config-%{kver}
/usr/lib/modules/%{kver}
%config(noreplace) /etc/modprobe.d/moal.conf
%config(noreplace) /etc/modprobe.d/ps5-experimental.conf
%config(noreplace) /etc/modules-load.d/moal
/etc/systemd/system/ps5-stage-firmware.service
/etc/systemd/system/ps5-bt-quiet.service
/etc/systemd/system/ps5-stage-gpu-firmware.service
/etc/systemd/system/sysinit.target.wants/ps5-stage-firmware.service
/etc/systemd/system/multi-user.target.wants/ps5-bt-quiet.service
/etc/systemd/system/multi-user.target.wants/ps5-stage-gpu-firmware.service
/usr/local/sbin/ps5-stage-firmware
/usr/local/sbin/ps5-bt-quiet
/usr/local/sbin/ps5-stage-gpu-firmware

%post
echo ">> linux-ps5-experimental post-install: kernel %{kver}"
depmod -a %{kver} || true

# Rebuild initramfs (hardware-independent - the build host is not the PS5)
if command -v dracut >/dev/null 2>&1; then
    echo ">> Rebuilding initramfs with dracut for %{kver}"
    dracut --force --no-hostonly "/boot/initrd.img-%{kver}" %{kver}
fi

# Copy kernel + initrd to EFI partition, saving the previous ones once.
if [ -d /boot/efi ]; then
    if [ -f /boot/efi/bzImage ] && [ ! -f /boot/efi/bzImage.base ]; then
        echo ">> Saving current kernel: /boot/efi/bzImage.base"
        cp /boot/efi/bzImage      /boot/efi/bzImage.base
        cp /boot/efi/initrd.img   /boot/efi/initrd.img.base 2>/dev/null || true
    fi
    echo ">> Copying /boot/vmlinuz-%{kver} -> /boot/efi/bzImage"
    cp "/boot/vmlinuz-%{kver}" /boot/efi/bzImage
    echo ">> Copying /boot/initrd.img-%{kver} -> /boot/efi/initrd.img"
    cp "/boot/initrd.img-%{kver}" /boot/efi/initrd.img
    echo ">> Kernel %{kver} deployed to /boot/efi"
else
    echo ">> /boot/efi not found, skipping EFI deploy"
fi
