#!/bin/bash
# Builds a combined linux-ps5 .deb from staged artifacts in /out/staging.
# Runs inside the kernel-builder container; output goes to /out.
#
# CUSTOM=1 builds the "extra options" package instead: name linux-ps5-custom,
# no userspace files (linux-ps5 owns them) and an EFI deploy that saves the
# current kernel once, so both kernels can live side by side.
set -e

STAGING="/out/staging"
KVER=$(ls -1 "$STAGING/lib/modules" | head -1)
VER="${KVER%%-*}"
ARCH=amd64
CUSTOM="${CUSTOM:-0}"

if [ "$CUSTOM" = 1 ]; then
    PKGNAME="linux-ps5-custom"
    BACKUP=1
    DESC="PS5 Linux kernel $KVER with extra netfilter/Docker options"
else
    PKGNAME="linux-ps5"
    BACKUP=0
    DESC="PS5 Linux kernel $KVER (image + modules + headers + libc-dev)"
fi
OUTFILE="/out/${PKGNAME}_${VER}_${ARCH}.deb"

echo "==> Packaging kernel $KVER as ${PKGNAME} ($OUTFILE)"

PKG=$(mktemp -d)
mkdir -p "$PKG/DEBIAN"
mkdir -p "$PKG/boot"
mkdir -p "$PKG/lib/modules"

cp "$STAGING/boot/bzImage"  "$PKG/boot/vmlinuz-$KVER"
cp "$STAGING/System.map"    "$PKG/boot/System.map-$KVER"
cp "$STAGING/.config"       "$PKG/boot/config-$KVER"
cp -a "$STAGING/lib/modules/$KVER" "$PKG/lib/modules/"

# The custom package ships the kernel only: the staged /etc, /usr/local and
# header trees belong to linux-ps5, and two debs cannot own the same file.
if [ "$CUSTOM" != 1 ]; then
    # Userspace bits the kernel-builder staged at /out/staging/{etc,usr/local}:
    # ps5-stage-firmware service + script (bridges nxp blob from /boot/efi),
    # ps5-iw620 modprobe.d options. Without these the WLAN driver loads but
    # request_firmware() returns -2 and wlan_pcie probe fails.
    for d in etc usr/local; do
        [ -d "$STAGING/$d" ] && { mkdir -p "$PKG/$d"; cp -a "$STAGING/$d/." "$PKG/$d/"; }
    done

    # Kernel headers (for out-of-tree module builds)
    if [ -d "$STAGING/headers" ]; then
        # $PKG/usr may already exist from other staged files, so merge contents
        # instead of creating a nested usr/usr/include/ directory.
        mkdir -p "$PKG/usr"
        cp -a "$STAGING/headers/usr/." "$PKG/usr/"
        # Point /lib/modules/$KVER/build at the installed headers
        HDR_DEST="/usr/lib/modules/$KVER/build"
        mkdir -p "$PKG/usr/lib/modules/$KVER"
        cp -a "$STAGING/headers/lib/modules/$KVER/build" "$PKG/usr/lib/modules/$KVER/build"
        ln -sf "$HDR_DEST" "$PKG/lib/modules/$KVER/build"
    fi
fi

if [ "$CUSTOM" = 1 ]; then
cat > "$PKG/DEBIAN/control" << CTRL
Package: $PKGNAME
Version: $VER
Architecture: $ARCH
Maintainer: PS5 Linux
Provides: $PKGNAME
Description: $DESC
 The normal linux-ps5 package stays installed and untouched.
CTRL
else
cat > "$PKG/DEBIAN/control" << CTRL
Package: $PKGNAME
Version: $VER
Architecture: $ARCH
Maintainer: PS5 Linux
Provides: linux-image-$KVER, linux-headers-$KVER, linux-libc-dev
Conflicts: linux-image-$KVER, linux-headers-$KVER, linux-libc-dev
Replaces: linux-image-$KVER, linux-headers-$KVER, linux-libc-dev
Description: $DESC
CTRL
fi

# __KVER__, __PKGNAME__ and __BACKUP__ are filled below: the script must use
# the kernel it ships, not "the newest directory in /lib/modules", otherwise
# installing the custom package next to linux-ps5 picks the wrong kernel.
cat > "$PKG/DEBIAN/postinst" << 'POSTINST'
#!/bin/bash
set -e
KVER="__KVER__"
PKGNAME="__PKGNAME__"
BACKUP=__BACKUP__
echo ">> $PKGNAME postinst: kernel $KVER"

# Rebuild initramfs
if command -v update-initramfs >/dev/null 2>&1; then
    echo ">> Rebuilding initramfs with update-initramfs for $KVER"
    update-initramfs -c -k "$KVER"
elif command -v mkinitcpio >/dev/null 2>&1; then
    echo ">> Rebuilding initramfs with mkinitcpio for $KVER"
    mkinitcpio -k "$KVER" -g "/boot/initrd.img-$KVER"
elif command -v mkinitfs >/dev/null 2>&1; then
    echo ">> Rebuilding initramfs with mkinitfs for $KVER"
    mkinitfs -o "/boot/initrd.img-$KVER" "$KVER"
fi

# Copy kernel + initrd to EFI partition. The custom package saves the current
# pair once (.base), the way the custom rpm does: that copy is the way back to
# the original kernel without reinstalling anything.
if [ -d /boot/efi ]; then
    if [ "$BACKUP" = 1 ] && [ -f /boot/efi/bzImage ] && [ ! -f /boot/efi/bzImage.base ]; then
        echo ">> Saving current kernel: /boot/efi/bzImage.base"
        cp /boot/efi/bzImage /boot/efi/bzImage.base
        cp /boot/efi/initrd.img /boot/efi/initrd.img.base 2>/dev/null || true
    fi
    OLD_BZ=$(ls -l /boot/efi/bzImage 2>/dev/null | awk '{print $5}') || true
    OLD_INITRD=$(ls -l /boot/efi/initrd.img 2>/dev/null | awk '{print $5}') || true
    echo ">> Copying /boot/vmlinuz-$KVER -> /boot/efi/bzImage"
    cp "/boot/vmlinuz-$KVER" /boot/efi/bzImage
    NEW_BZ=$(ls -l /boot/efi/bzImage | awk '{print $5}')
    echo ">>   bzImage: ${OLD_BZ:-<new>} -> $NEW_BZ bytes"
    echo ">> Copying /boot/initrd.img-$KVER -> /boot/efi/initrd.img"
    cp "/boot/initrd.img-$KVER" /boot/efi/initrd.img
    NEW_INITRD=$(ls -l /boot/efi/initrd.img | awk '{print $5}')
    echo ">>   initrd.img: ${OLD_INITRD:-<new>} -> $NEW_INITRD bytes"
    echo ">> Kernel $KVER deployed to /boot/efi"
    if [ "$BACKUP" = 1 ]; then
        echo ">> Rollback: cp /boot/efi/bzImage.base /boot/efi/bzImage"
        echo ">>           cp /boot/efi/initrd.img.base /boot/efi/initrd.img"
    fi
else
    echo ">> /boot/efi not found, skipping EFI deploy"
fi
POSTINST
sed -i "s|__KVER__|$KVER|g; s|__PKGNAME__|$PKGNAME|g; s|__BACKUP__|$BACKUP|g" \
    "$PKG/DEBIAN/postinst"
chmod 755 "$PKG/DEBIAN/postinst"

dpkg-deb --build --root-owner-group "$PKG" "$OUTFILE"
rm -rf "$PKG"

echo "==> Done: $OUTFILE"
