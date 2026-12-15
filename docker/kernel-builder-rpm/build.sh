#!/bin/bash
# Packages pre-built kernel artifacts as an rpm.
# Runs inside Docker as root.
# Expects build artifacts staged in /out/staging by the kernel build step.
set -e

if [ ! -f /out/staging/boot/bzImage ]; then
    echo "Error: no staged artifacts in /out/staging — run the kernel build step first"
    exit 1
fi

# Determine version from staged modules directory
KVER=$(ls /out/staging/lib/modules/)

# CUSTOM=1 builds the "extra options" kernel: different package name and spec,
# full version string (7.3.3-custom) so it installs beside linux-ps5.
# rpm does not like a dash inside Version: 7.3.3-custom becomes
# Version 7.3.3 + Release custom.
if [ "${CUSTOM:-0}" = 1 ]; then
    PKGNAME="linux-ps5-custom"
    SPEC=/linux-ps5-custom.spec
    VERSION=${KVER%%-*}
    RELEASE=custom
elif [ "${CUSTOM:-0}" = experimental ]; then
    # Experimental kernel (fedora-exp edition): Linux 7.3.9 + Bazzite patches,
    # own package name so it never replaces linux-ps5.
    PKGNAME="linux-ps5-experimental"
    SPEC=/linux-ps5-experimental.spec
    VERSION=${KVER%%-*}
    RELEASE=1
else
    PKGNAME="linux-ps5"
    SPEC=/linux-ps5.spec
    VERSION=${KVER%%-*}
    RELEASE=1
fi
RPMFILE="${PKGNAME}-${VERSION}-${RELEASE}.x86_64.rpm"

echo "==> Packaging kernel $KVER as rpm ($RPMFILE)"

RPMROOT=$(mktemp -d)
STAGE="$RPMROOT/stage"

# Copy staged boot artifacts
mkdir -p "$STAGE/boot"
cp /out/staging/boot/bzImage "$STAGE/boot/vmlinuz-$KVER"
cp /out/staging/System.map   "$STAGE/boot/System.map-$KVER"
cp /out/staging/.config      "$STAGE/boot/config-$KVER"

# Copy pre-installed modules (Fedora uses /usr/lib/modules)
mkdir -p "$STAGE/usr/lib/modules"
cp -a "/out/staging/lib/modules/$KVER" "$STAGE/usr/lib/modules/"

# Build headers for out-of-tree module builds. UAPI headers (/usr/include)
# are intentionally excluded — they would conflict with Fedora's
# kernel-headers package.
if [ -d "/out/staging/headers/lib/modules/$KVER/build" ]; then
    cp -a "/out/staging/headers/lib/modules/$KVER/build" \
          "$STAGE/usr/lib/modules/$KVER/build"
fi

# Userspace bits staged by kernel-builder at /out/staging/{etc,usr/local}:
# ps5-stage-firmware.service + ps5-bt-quiet.service + their /usr/local/sbin
# helpers + /etc/modprobe.d/moal.conf + /etc/modules-load.d/moal. Without
# these, moal loads but request_firmware() returns -2 (firmware still on
# ESP, never staged) and there's no boot-time BT phantom-hci cleanup. The
# .deb and .pkg.tar.zst packagers already copy these; this was the missing
# symmetric step on the rpm side.
for d in etc usr/local; do
    if [ -d "/out/staging/$d" ]; then
        mkdir -p "$STAGE/$d"
        cp -a "/out/staging/$d/." "$STAGE/$d/"
    fi
done

rpmbuild -bb \
    --define "_topdir $RPMROOT/rpmbuild" \
    --define "stagedir $STAGE" \
    --define "kver $KVER" \
    --define "ver $VERSION" \
    --define "rel $RELEASE" \
    "$SPEC"

cp "$RPMROOT/rpmbuild/RPMS/x86_64/${RPMFILE}" /out/ || {
    echo "ERROR: rpmbuild did not produce ${RPMFILE}"
    ls -R "$RPMROOT/rpmbuild/RPMS" || true
    exit 1
}

echo "==> Done: /out/${RPMFILE}"
