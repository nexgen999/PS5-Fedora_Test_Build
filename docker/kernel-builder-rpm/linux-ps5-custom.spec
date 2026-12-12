# Noyau "custom" : memes sources et memes patches que linux-ps5, mais compile
# avec des options en plus (kernel-custom/*.config) et un suffixe de version
# (7.3.3-custom). Il s'installe A COTE du noyau normal : dossier de modules et
# initramfs differents, nom de paquet different.
#
# Il ne fournit volontairement aucun fichier d'espace utilisateur (services,
# helpers /usr/local/sbin, modprobe.d) : le paquet linux-ps5 les possede deja et
# deux rpms ne peuvent pas posseder le meme fichier.
#
# Invoked by build.sh with: stagedir, kver, ver and rel defined.
%global debug_package %{nil}
%global _build_id_links none
%global __os_install_post %{nil}
%global __strip /bin/true

Name:           linux-ps5-custom
Version:        %{ver}
Release:        %{rel}
Summary:        PS5 Linux kernel %{kver} with extra netfilter/Docker options
License:        GPL-2.0-only
URL:            https://kernel.org
ExclusiveArch:  x86_64
AutoReqProv:    no

Provides:       linux-ps5-custom = %{kver}

%description
Linux kernel %{kver} with PlayStation 5 support patches
(https://github.com/ps5-linux/ps5-linux-patches), built with extra options for
Docker, VLAN, ipset and firewall tools. The normal linux-ps5 package stays
installed and untouched.

# Only the kernel itself. The staging tree also holds /etc/modprobe.d,
# /etc/modules-load.d, systemd units and /usr/local/sbin helpers; those belong
# to linux-ps5 and two rpms cannot own the same file.
%install
mkdir -p %{buildroot}/boot %{buildroot}/usr/lib/modules
cp %{stagedir}/boot/vmlinuz-%{kver}    %{buildroot}/boot/
cp %{stagedir}/boot/System.map-%{kver} %{buildroot}/boot/
cp %{stagedir}/boot/config-%{kver}     %{buildroot}/boot/
cp -a %{stagedir}/usr/lib/modules/%{kver} %{buildroot}/usr/lib/modules/

%files
/boot/vmlinuz-%{kver}
/boot/System.map-%{kver}
/boot/config-%{kver}
/usr/lib/modules/%{kver}

%post
echo ">> linux-ps5-custom post-install: kernel %{kver}"
depmod -a %{kver} || true

# Rebuild initramfs (hardware-independent - the build host is not the PS5)
if command -v dracut >/dev/null 2>&1; then
    echo ">> Rebuilding initramfs with dracut for %{kver}"
    dracut --force --no-hostonly "/boot/initrd.img-%{kver}" %{kver}
fi

# Copy kernel + initrd to the EFI partition, after saving the current ones once.
# The .base copies are never overwritten: they are the way back to the original
# kernel without reinstalling anything.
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
    echo ">> Rollback: cp /boot/efi/bzImage.base /boot/efi/bzImage"
    echo ">>           cp /boot/efi/initrd.img.base /boot/efi/initrd.img"
else
    echo ">> /boot/efi not found, skipping EFI deploy"
fi
