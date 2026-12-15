#!/bin/bash
set -e

export DOCKER_DEFAULT_PLATFORM=linux/amd64

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DISTRO="ubuntu2604"
VARIANT="image"
KERNEL_SRC=""
CLEAN=false
IMG_SIZE=12000
KERNEL_ONLY=false
PRINT_NAME=false
PATCHES_REF="kernel-7.3.3-da36fbe"
PATCHES_REF_SET=false
KERNEL_SRC_SET=false

# Noyau experimental (edition fedora-exp uniquement) : entrees epinglees.
# - ps5-bazzite-deck : les 30 patchs noyau de la serie (Linux 7.3.9).
# - ps5-linux-patches-rmux : le patch PS5 de rmux (branche shitshow).
# - ps5-linux-mwifiex : pilote Wi-Fi fixe, avec les 3 patchs IW620 en plus.
EXPERIMENTAL_BAZZITE_REPO="https://github.com/VivaLaVent/ps5-bazzite-deck.git"
EXPERIMENTAL_BAZZITE_REF="e8cd0a44dd231196db727dd3f2240e428e0035fa"
EXPERIMENTAL_MWIFIEX_REF="1ce8d66"
EXPERIMENTAL_PATCHES_REPO="https://github.com/VivaLaVent/ps5-linux-patches-rmux.git"
EXPERIMENTAL_PATCHES_REF="8de2aff32314686792fb69b05ff2ebf8c120f67e"
# Le .config de rmux annonce encore Linux 7.3.1 : le noyau experimental est
# epingle sur v7.3.9, comme ps5-bazzite-deck.
EXPERIMENTAL_LINUX_BRANCH="v7.3.9"

MULTI_DISTROS="ubuntu2604 arch cachyos"

usage() {
    echo "Usage: $0 [--distro <distro>] [--kernel <path>] [--img-size <MB>] [--clean]"
    echo ""
    echo "Options:"
    echo "  --distro     Distribution to build: ubuntu2604, arch, cachyos, fedora, fedora-exp, proxmox, debian, bazzite, bazzite-deck, batocera, all (default: ubuntu2604)"
    echo "  --variant    Edition YAML to build: distros/<distro>/<variant>.yaml (default: image)"
    echo "  --kernel     Path to kernel source directory (default: auto-clone to work/linux/)"
    echo "  --img-size   Disk image size in MB (default: 12000, 16000 for the Workstation GNOME edition, 32000 for --distro all)"
    echo "  --clean      Remove all cached build artifacts and start from scratch"
    echo "  --clean-only Remove all cached build artifacts and exit"
    echo "  --kernel-only  Build and package the kernel only, then exit"
    echo "  --patches-ref  Branch, tag, or commit SHA for patches (default: v1.2)"
    echo "  --print-name   Print the image name resolved from the YAML, then exit"
    exit 1
}

while [[ $# -gt 0 ]]; do
    case $1 in
        --distro)    DISTRO="$2";          shift 2 ;;
        --variant)   VARIANT="${2:-image}"; shift 2 ;;
        --kernel)    KERNEL_SRC="$2"; KERNEL_SRC_SET=true; shift 2 ;;
        --img-size)  IMG_SIZE="$2";        shift 2 ;;
        --clean)     CLEAN=true;           shift ;;
        --clean-only) CLEAN=true; CLEAN_EXIT=true; shift ;;
        --kernel-only) KERNEL_ONLY=true;   shift ;;
        --patches-ref) [ -n "$2" ] && { PATCHES_REF="$2"; PATCHES_REF_SET=true; }; shift 2 ;;
        --print-name) PRINT_NAME=true;      shift ;;
        -h|--help)   usage ;;
        *) echo "Unknown option: $1"; usage ;;
    esac
done

LINUX_REPO="https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git"
LINUX_DEFAULT_DIR="$SCRIPT_DIR/work/linux"

PATCHES_REPO="https://github.com/ps5-linux/ps5-linux-patches.git"
PATCHES_DIR="$SCRIPT_DIR/work/ps5-linux-patches"

if [ -z "$KERNEL_SRC" ]; then
    KERNEL_SRC="$LINUX_DEFAULT_DIR"
fi

KERNEL_OUT="$SCRIPT_DIR/linux-bin"
OUTPUT_DIR="$SCRIPT_DIR/output"
CHROOT_DIR="$SCRIPT_DIR/work/chroot"   # may be overridden per edition below
CACHE_DIR="$SCRIPT_DIR/work/cache"
CCACHE_DIR="${CCACHE_DIR:-$SCRIPT_DIR/ccache}"
LOG_FILE="$SCRIPT_DIR/build.log"
DOCKER_NAME="ps5-build-$$"

# --- Resolve the edition (variant) YAML and the image name -------------------
# Each build is described by one YAML file in distros/<distro>/. The image name
# comes from `image.name` inside that YAML, so every edition produces its own
# ps5-<edition>.img, its own archives and its own release.
[ -n "$VARIANT" ] || VARIANT="image"

if [ "$DISTRO" = "all" ]; then
    VARIANT="all"
    IMAGE_YAML=""
    IMG_NAME="ps5-multi"
else
    DISTRO_DIR="$SCRIPT_DIR/distros/$DISTRO"
    [ -d "$DISTRO_DIR" ] || { echo "Unknown distro: $DISTRO (no $DISTRO_DIR)"; exit 1; }
    IMAGE_YAML="$DISTRO_DIR/$VARIANT.yaml"
    if [ ! -f "$IMAGE_YAML" ]; then
        echo "Unknown edition '$VARIANT' for $DISTRO. Available editions:"
        for f in "$DISTRO_DIR"/*.yaml; do
            [ -f "$f" ] && echo "  $(basename "$f" .yaml)"
        done
        exit 1
    fi
    IMG_NAME=$(awk '
        /^image:/            { in_image = 1; next }
        /^[^[:space:]#]/     { in_image = 0 }
        in_image && $1 == "name:" { print $2; exit }
    ' "$IMAGE_YAML" | tr -d "\"'")
    if [ -z "$IMG_NAME" ]; then
        if [ "$VARIANT" = "image" ]; then
            IMG_NAME="ps5-${DISTRO}"
        else
            IMG_NAME="ps5-${DISTRO}-${VARIANT}"
        fi
    fi
    IMG_NAME=$(printf '%s' "$IMG_NAME" | tr -c 'A-Za-z0-9._-' '-')
    # One chroot cache per edition; the base edition keeps work/chroot.
    CHROOT_KEY="$DISTRO"
    [ "$VARIANT" = "image" ] || CHROOT_KEY="${DISTRO}-${VARIANT}"
    CHROOT_DIR="$SCRIPT_DIR/work/chroot-${CHROOT_KEY}"
fi

# --- Kernel flavour ---------------------------------------------------------
# fedora-exp is the experimental Fedora GNOME edition: it builds and packages
# its own kernel (Linux 7.3.9 + rmux patch + ps5-bazzite-deck patch series)
# with its own extra config, work directories and output directory
# (linux-bin-experimental). Every other edition keeps the standard official
# kernel; none of its files change.
KERNEL_FLAVOR="standard"
if [ "$DISTRO" = "fedora-exp" ]; then
    KERNEL_FLAVOR="experimental"
    LINUX_DEFAULT_DIR="$SCRIPT_DIR/work/linux-experimental"
    PATCHES_DIR="$SCRIPT_DIR/work/ps5-linux-patches-experimental"
    PATCHES_REPO="$EXPERIMENTAL_PATCHES_REPO"
    [ "$PATCHES_REF_SET" = true ] || PATCHES_REF="$EXPERIMENTAL_PATCHES_REF"
    [ "$KERNEL_SRC_SET" = true ] || KERNEL_SRC="$LINUX_DEFAULT_DIR"
    KERNEL_OUT="$SCRIPT_DIR/linux-bin-experimental"
fi

if [ "$PRINT_NAME" = true ]; then
    echo "$IMG_NAME"
    exit 0
fi

if [ "$DISTRO" = "all" ] && [ "$IMG_SIZE" = "12000" ]; then
    IMG_SIZE=32000
fi

# Bazzite assembles the OCI rootfs + an embedded /sysroot/ostree/repo/objects
# (a deduplicated second copy of the same content) + the linux-ps5 kernel —
# 12 GB is not enough headroom. Bump the default for any bazzite* target.
# Batocera unsquashes to ~6 GB; 12 GB is tight once kernel + initrd +
# /userdata defaults are added. Bump to 16 GB.
case "$DISTRO" in
    bazzite*)
        if [ "$IMG_SIZE" = "12000" ]; then
            IMG_SIZE=24000
        fi
        ;;
    batocera*)
        if [ "$IMG_SIZE" = "12000" ]; then
            IMG_SIZE=16000
        fi
        ;;
esac

# Fedora Workstation GNOME ajoute tout l'environnement comps
# workstation-product-environment par-dessus le socle : le chroot ne tient plus
# dans la partition racine d'une image de 12 Go (« No space left on device »
# pendant la copie du rootfs). 16 Go laissent la marge nécessaire.
if [ "$DISTRO" = "fedora" ] && [ "$VARIANT" = "fedora-workstation_gnome_edition" ] \
    && [ "$IMG_SIZE" = "12000" ]; then
    IMG_SIZE=16000
fi

# L'edition experimentale est une Workstation GNOME complete elle aussi.
if [ "$DISTRO" = "fedora-exp" ] && [ "$IMG_SIZE" = "12000" ]; then
    IMG_SIZE=16000
fi

if [ -z "$FORMAT" ]; then
    case "$DISTRO" in
        arch|cachyos|steamos) FORMAT="arch" ;;
        fedora*|bazzite*)    FORMAT="rpm"  ;;
        all)                 FORMAT="all"  ;;
        *)                   FORMAT="deb"  ;;
    esac
fi

KERNEL_BUILDER_PLATFORM="linux/amd64"
case "$(uname -m)" in
    aarch64|arm64) KERNEL_BUILDER_PLATFORM="linux/arm64" ;;
esac

# --- Signal trap: clean up docker containers and background jobs on exit ---
BUILD_PID=""

cleanup() {
    trap - INT TERM EXIT
    echo ""
    echo "Cleaning up..."
    docker kill "$DOCKER_NAME" 2>/dev/null || true
    [ -n "$BUILD_PID" ] && kill "$BUILD_PID" 2>/dev/null || true
    wait "$BUILD_PID" 2>/dev/null || true
}
trap cleanup INT TERM EXIT

# --- Clean ---
if [ "$CLEAN" = true ]; then
    echo "Cleaning all build artifacts..."
    for dir in "$SCRIPT_DIR/work" "$KERNEL_OUT" "$SCRIPT_DIR/linux-bin-experimental" "$SCRIPT_DIR/cache" "$OUTPUT_DIR"; do
        [ -d "$dir" ] && docker run --rm \
            -v "$(dirname "$dir")":/parent \
            alpine rm -rf "/parent/$(basename "$dir")"
    done
    echo "Done."
    [ "$CLEAN_EXIT" = true ] && exit 0
    echo ""
fi

# --- Auto-detect what can be skipped ---
SKIP_KERNEL=false
SKIP_CHROOT=false

case "$FORMAT" in
    arch) ls "$KERNEL_OUT"/*.pkg.tar.zst 1>/dev/null 2>&1 && SKIP_KERNEL=true ;;
    rpm)  ls "$KERNEL_OUT"/*.rpm 1>/dev/null 2>&1 && SKIP_KERNEL=true ;;
    all)  ls "$KERNEL_OUT"/*.deb 1>/dev/null 2>&1 && \
          ls "$KERNEL_OUT"/*.pkg.tar.zst 1>/dev/null 2>&1 && SKIP_KERNEL=true ;;
    *)    ls "$KERNEL_OUT"/*.deb 1>/dev/null 2>&1 && SKIP_KERNEL=true ;;
esac

if [ "$DISTRO" = "all" ]; then
    SKIP_CHROOT=true
    for d in $MULTI_DISTROS; do
        [ -d "$SCRIPT_DIR/work/chroot-$d/bin" ] || SKIP_CHROOT=false
    done
else
    [ -d "$CHROOT_DIR/bin" ] && SKIP_CHROOT=true
fi

# --- Custom kernel options (optional) ---------------------------------------
# CUSTOM_CONFIG points to a file of extra CONFIG_* lines (kernel-custom/*.config).
# When set, the kernel is built with those options, the package is named
# linux-ps5-custom, and the compile cache is not reused.
CUSTOM_ARGS=()
CUSTOM_PKG_ARGS=()
EXTRA_CONFIG_FILE=""
if [ "$KERNEL_FLAVOR" = "experimental" ]; then
    [ -f "$SCRIPT_DIR/kernel-custom/netfilter.config" ] || { echo "Missing kernel-custom/netfilter.config"; exit 1; }
    [ -f "$SCRIPT_DIR/kernel-experimental/experimental.config" ] || { echo "Missing kernel-experimental/experimental.config"; exit 1; }
    # One /extra-config for the builder: network/firewall options (netfilter,
    # shared with the custom kernel) then the experimental ones. The
    # LOCALVERSION line of netfilter.config is dropped: experimental.config sets
    # the suffix (-experimental), and the builder verifies every line.
    EXTRA_CONFIG_FILE="$SCRIPT_DIR/work/extra-config-experimental"
    mkdir -p "$SCRIPT_DIR/work"
    {
        grep -v '^CONFIG_LOCALVERSION=' "$SCRIPT_DIR/kernel-custom/netfilter.config"
        cat "$SCRIPT_DIR/kernel-experimental/experimental.config"
    } > "$EXTRA_CONFIG_FILE"
    CUSTOM_ARGS=(-v "$EXTRA_CONFIG_FILE":/extra-config:ro
                 -e EXPERIMENTAL=1
                 -e MWIFIEX_REF="$EXPERIMENTAL_MWIFIEX_REF")
    CUSTOM_PKG_ARGS=(-e CUSTOM=experimental)
elif [ -n "${CUSTOM_CONFIG:-}" ]; then
    [ -f "$CUSTOM_CONFIG" ] || { echo "CUSTOM_CONFIG not found: $CUSTOM_CONFIG"; exit 1; }
    CUSTOM_CONFIG="$(cd "$(dirname "$CUSTOM_CONFIG")" && pwd)/$(basename "$CUSTOM_CONFIG")"
    CUSTOM_ARGS=(-v "$CUSTOM_CONFIG":/extra-config:ro)
    CUSTOM_PKG_ARGS=(-e CUSTOM=1)
    SKIP_KERNEL=false
fi

# --- Build plan summary ---
echo ""
echo "PS5 Linux Image Builder"
echo "======================="
if [ "$KERNEL_ONLY" = true ]; then
    echo "  Mode:         kernel only"
    echo "  Format:       $FORMAT"
else
    echo "  Distro:       $DISTRO"
    [ "$DISTRO" = "all" ] && echo "                ($MULTI_DISTROS)"
    echo "  Edition:      $VARIANT"
    echo "  Image name:   $IMG_NAME"
    if [ -n "$IMAGE_YAML" ]; then
        echo "  YAML:         ${IMAGE_YAML#"$SCRIPT_DIR"/}"
    fi
    echo "  Image size:   ${IMG_SIZE}MB"
fi
if [ "$KERNEL_FLAVOR" = "experimental" ]; then
    echo "  Kernel:       EXPERIMENTAL (Linux 7.3.9 + rmux + ps5-bazzite-deck patches)"
    echo "  Config:       kernel-custom/netfilter.config + kernel-experimental/experimental.config"
    echo "  Package:      linux-ps5-experimental -> ${KERNEL_OUT#"$SCRIPT_DIR"/}"
elif [ -n "${CUSTOM_CONFIG:-}" ]; then
    echo "  Custom config: ${CUSTOM_CONFIG#"$SCRIPT_DIR"/}"
fi
if [ -f "$PATCHES_DIR/.config" ]; then
    LINUX_BRANCH="v$(sed -nE 's/^# Linux\/[^ ]+ ([0-9]+\.[0-9]+(\.[0-9]+)?) .*/\1/p' "$PATCHES_DIR/.config" | head -1)"
    echo "  Kernel:       $LINUX_BRANCH"
else
    echo "  Kernel:       (will fetch)"
fi
echo "  Kernel src:   $KERNEL_SRC"
echo ""
echo "Stages:"
if [ "$SKIP_KERNEL" = true ]; then
    echo "  1. Kernel            cached"
elif [ -d "$KERNEL_SRC/.git" ]; then
    echo "  1. Kernel            build (source cached)"
else
    echo "  1. Kernel            clone + build"
fi
if [ "$KERNEL_ONLY" = false ]; then
    if [ "$SKIP_CHROOT" = true ]; then
        echo "  2. Root filesystem   cached"
    else
        echo "  2. Root filesystem   build"
    fi
    echo "  3. Disk image        build"
fi
echo ""
echo "Logs: $LOG_FILE"
echo ""

# --- Logging + stage runner ---
: > "$LOG_FILE"

SPIN_CHARS='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'

run_stage() {
    local name="$1"
    shift

    if [ "${CI:-}" = "true" ]; then
        echo "::group::$name"
        local rc=0
        "$@" || rc=$?
        echo "::endgroup::"
        if [ $rc -ne 0 ]; then
            echo "::error::Build failed at: $name"
            exit $rc
        fi
        return
    fi

    local status_msg="$name"
    local spin_i=0

    # Record log position so we only scan new lines for status updates
    local log_start
    log_start=$(wc -l < "$LOG_FILE")

    # Run command in background
    "$@" >> "$LOG_FILE" 2>&1 &
    BUILD_PID=$!

    # Spinner loop — pick up === status lines from the log
    while kill -0 "$BUILD_PID" 2>/dev/null; do
        if (( spin_i % 10 == 0 )); then
            local new
            new=$(tail -n +$((log_start + 1)) "$LOG_FILE" 2>/dev/null \
                | sed -nE 's/^=== (.*) ===$/\1/p' | tail -1)
            [ -n "$new" ] && status_msg="$new"
        fi
        printf "\r  %s %-60s" "${SPIN_CHARS:spin_i%${#SPIN_CHARS}:1}" "$status_msg"
        spin_i=$((spin_i + 1))
        sleep 0.1
    done

    local rc=0
    wait "$BUILD_PID" || rc=$?
    BUILD_PID=""

    if [ $rc -eq 0 ]; then
        printf "\r  ✓ %-60s\n" "$name"
    else
        printf "\r  ✗ %-60s\n" "$status_msg"
        echo ""
        echo "Build failed at: $status_msg"
        echo "Logs: $LOG_FILE"
        echo "Try running with --clean to start fresh."
        exit 1
    fi
}

# --- Setup directories ---
mkdir -p "$KERNEL_OUT" "$OUTPUT_DIR" "$CHROOT_DIR" "$CACHE_DIR" "$CCACHE_DIR"
if [ "$DISTRO" = "all" ]; then
    for d in $MULTI_DISTROS; do
        mkdir -p "$SCRIPT_DIR/work/chroot-$d"
    done
fi

# --- Step 1: Kernel ---
if [ "$SKIP_KERNEL" = true ]; then
    printf "  ✓ %-60s\n" "Kernel packages (cached)"
else
    if [ ! -d "$KERNEL_SRC/.git" ]; then
        REPO_URL="$PATCHES_REPO"
        [ -n "$PATCHES_TOKEN" ] && REPO_URL="${PATCHES_REPO/https:\/\//https:\/\/${PATCHES_TOKEN}@}"

        if [ "$KERNEL_FLAVOR" = "experimental" ]; then
            EXPERIMENTAL_PATCH_DIR="$SCRIPT_DIR/work/ps5-bazzite-deck"
            mkdir -p "$EXPERIMENTAL_PATCH_DIR"
            run_stage "Fetch ps5-bazzite-deck ($EXPERIMENTAL_BAZZITE_REF)" bash -c '
                cd "'"$EXPERIMENTAL_PATCH_DIR"'"
                [ ! -d .git ] && git init -q && git remote add origin "'"$EXPERIMENTAL_BAZZITE_REPO"'"
                git fetch --depth 1 origin "'"$EXPERIMENTAL_BAZZITE_REF"'" || git fetch origin "'"$EXPERIMENTAL_BAZZITE_REF"'"
                git reset --hard FETCH_HEAD
            '
        fi

        mkdir -p "$PATCHES_DIR"
        run_stage "Fetch PS5 patches ($PATCHES_REF)" bash -c '
            cd "'"$PATCHES_DIR"'"
            if [ ! -d .git ]; then
                git init -q
                git remote add origin "'"$REPO_URL"'"
            fi
            git fetch --depth 1 origin "'"$PATCHES_REF"'" || git fetch origin "'"$PATCHES_REF"'"
            git reset --hard FETCH_HEAD
        '
        LINUX_TMP_DIR="${LINUX_DEFAULT_DIR}.tmp"
        for dir in "$LINUX_TMP_DIR" "$LINUX_DEFAULT_DIR"; do
            [ -d "$dir" ] && docker run --rm \
                -v "$(dirname "$dir")":/parent \
                alpine rm -rf "/parent/$(basename "$dir")"
        done
        LINUX_BRANCH="v$(sed -nE 's/^# Linux\/[^ ]+ ([0-9]+\.[0-9]+(\.[0-9]+)?) .*/\1/p' "$PATCHES_DIR/.config" | head -1)"
        if [ "$KERNEL_FLAVOR" = "experimental" ]; then
            LINUX_BRANCH="$EXPERIMENTAL_LINUX_BRANCH"
        fi

        run_stage "Clone kernel $LINUX_BRANCH" \
            git clone --branch "$LINUX_BRANCH" --depth 1 "$LINUX_REPO" "$LINUX_TMP_DIR"

        if [ "$KERNEL_FLAVOR" = "experimental" ]; then
            # Meme ordre que ps5-bazzite-deck/kernel/build.sh : le linux.patch
            # de rmux sans les fichiers que Linux 7.3.6-7.3.8 a modifies, puis
            # les 30 patchs de sa serie (ps5-rmux.patch porte sa partie).
            run_stage "Apply experimental patches" bash -c '
                set -e
                SRC="'"$LINUX_TMP_DIR"'"
                PATCHES="'"$EXPERIMENTAL_PATCH_DIR"'/kernel/patches"
                AMD=drivers/gpu/drm/amd
                echo "Applying rmux PS5 patch (linux.patch)"
                git -C "$SRC" apply --exclude=Makefile \
                    --exclude=drivers/bluetooth/btusb.c \
                    --exclude=$AMD/amdgpu/vcn_v2_0.c \
                    --exclude=$AMD/display/amdgpu_dm/amdgpu_dm.c \
                    --exclude=$AMD/display/amdgpu_dm/amdgpu_dm_connector.c \
                    --exclude=drivers/usb/host/xhci-ring.c \
                    "'"$PATCHES_DIR"'/linux.patch"
                while read -r p; do
                    [ -n "$p" ] || continue
                    echo "Applying $p"
                    git -C "$SRC" apply "$PATCHES/$p"
                done < <(sed -n "/^[[:space:]]*#/d; /^[[:space:]]*$/d; s/^[[:space:]]*\([^[:space:]]*\).*/\1/p" "$PATCHES/series")
                # Patchs Wi-Fi de ps5-bazzite-deck, copies dans $PATCHES_DIR
                # (monte en /ps5-linux-patches) pour que le builder les applique
                # apres ses patchs habituels.
                cp "$PATCHES"/mwifiex/*.patch "'"$PATCHES_DIR"'/"
            '
        else
            run_stage "Apply patches" bash -c '
                set -e; shopt -s nullglob
                patches=("'"$PATCHES_DIR"'"/*.patch)
                [ ${#patches[@]} -eq 0 ] && { echo "No .patch files found in '"$PATCHES_DIR"'"; exit 1; }
                for p in "${patches[@]}"; do
                    echo "Applying $p"
                    git -C "'"$LINUX_TMP_DIR"'" apply --exclude=Makefile "$p"
                done'
        fi

        run_stage "Copy kernel config" \
            cp "$PATCHES_DIR/.config" "$LINUX_TMP_DIR/.config"

        if [ "$KERNEL_FLAVOR" = "experimental" ]; then
            # Commit + tag sur HEAD : scripts/setlocalversion ajoute « + » a la
            # version d'un arbre non tague ; la version doit rester
            # 7.3.9-experimental.
            run_stage "Commit experimental kernel tree" bash -c '
                set -e
                cd "'"$LINUX_TMP_DIR"'"
                git add -A
                git -c user.name="PS5 builder" -c user.email="ps5-builder@localhost" \
                    commit -qm "PS5 experimental kernel (Linux 7.3.9 + patches)"
                git -c user.name="PS5 builder" -c user.email="ps5-builder@localhost" \
                    tag -f -a "v7.3.9-ps5-experimental" -m "PS5 experimental kernel"
            '
        fi

        mv "$LINUX_TMP_DIR" "$LINUX_DEFAULT_DIR"
        KERNEL_SRC="$LINUX_DEFAULT_DIR"
    else
        printf "  ✓ %-60s\n" "Kernel source (cached)"
    fi

    KERNEL_SRC="$(cd "$KERNEL_SRC" && pwd)"

    rm -f "$KERNEL_OUT"/*.deb "$KERNEL_OUT"/*.pkg.tar.zst "$KERNEL_OUT"/*.rpm

    run_stage "Build kernel builder image" \
        docker build --platform "$KERNEL_BUILDER_PLATFORM" -t ps5-kernel-builder \
            -f "$SCRIPT_DIR/docker/kernel-builder/Dockerfile" "$SCRIPT_DIR"

    run_stage "Compile kernel" \
        docker run --rm --platform "$KERNEL_BUILDER_PLATFORM" --name "$DOCKER_NAME" \
            -v "$KERNEL_SRC":/src \
            -v "$KERNEL_OUT":/out \
            -v "$CCACHE_DIR":/ccache \
            -v "$PATCHES_DIR":/ps5-linux-patches \
            "${CUSTOM_ARGS[@]}" \
            ps5-kernel-builder

    ls "$KERNEL_OUT/staging/lib/modules/" | head -1 > "$KERNEL_OUT/VERSION"

    case "$FORMAT" in deb|all)
        run_stage "Package kernel (.deb)" \
            docker run --rm --platform "$KERNEL_BUILDER_PLATFORM" --name "$DOCKER_NAME" \
                -v "$KERNEL_SRC":/src \
                -v "$KERNEL_OUT":/out \
                -v "$CCACHE_DIR":/ccache \
                "${CUSTOM_PKG_ARGS[@]}" \
                ps5-kernel-builder \
                /package-deb.sh
    esac

    case "$FORMAT" in arch|all)
        run_stage "Build arch packager image" \
            docker build -t ps5-kernel-packager-arch \
                -f "$SCRIPT_DIR/docker/kernel-builder-arch/Dockerfile" "$SCRIPT_DIR"
        run_stage "Package kernel (.pkg.tar.zst)" \
            docker run --rm --name "$DOCKER_NAME" \
                -v "$KERNEL_OUT":/out \
                ps5-kernel-packager-arch
    esac

    case "$FORMAT" in rpm)
        run_stage "Build rpm packager image" \
            docker build -t ps5-kernel-packager-rpm \
                -f "$SCRIPT_DIR/docker/kernel-builder-rpm/Dockerfile" "$SCRIPT_DIR"
        run_stage "Package kernel (.rpm)" \
            docker run --rm --name "$DOCKER_NAME" \
                -v "$KERNEL_OUT":/out \
                "${CUSTOM_PKG_ARGS[@]}" \
                ps5-kernel-packager-rpm
    esac
fi

if [ "$KERNEL_ONLY" = true ]; then
    KVER=$(cat "$KERNEL_OUT/VERSION" 2>/dev/null || echo "unknown")
    echo ""
    echo "Done! Kernel $KVER packages in $KERNEL_OUT/"
    exit 0
fi

# --- Step 2: Build distribution image ---
# Rebuild when the builder inputs change, and weekly; parallel jobs reuse it.
BUILDER_KEY=$(cat "$SCRIPT_DIR"/docker/image-builder/* | sha256sum | cut -c1-12)
BUILDER_IMAGE="ps5-image-builder:${BUILDER_KEY}-$(date -u +%G%V)"

build_builder_image() {
    local lock="${TMPDIR:-/tmp}/ps5-image-builder.lock" rc=0
    exec 9>"$lock"
    if command -v flock >/dev/null 2>&1; then
        flock 9
    fi
    if docker image inspect "$BUILDER_IMAGE" >/dev/null 2>&1; then
        echo "Reusing $BUILDER_IMAGE"
    else
        docker build --pull -t "$BUILDER_IMAGE" \
            -f "$SCRIPT_DIR/docker/image-builder/Dockerfile" "$SCRIPT_DIR" || rc=$?
    fi
    if [ "$rc" -eq 0 ]; then
        docker tag "$BUILDER_IMAGE" ps5-image-builder:latest
        # Remove older builder images.
        docker image ls ps5-image-builder --format '{{.Repository}}:{{.Tag}}' |
            grep -vxF -e "$BUILDER_IMAGE" -e ps5-image-builder:latest |
            xargs -r docker image rm >/dev/null 2>&1 || true
    fi
    exec 9>&-
    return "$rc"
}

run_stage "Build image builder image" build_builder_image

if [ "$DISTRO" = "all" ]; then
    DOCKER_ARGS=(
        docker run --rm --privileged --name "$DOCKER_NAME"
        --entrypoint /entrypoint-multi.sh
        -v "$SCRIPT_DIR":/repo:ro
        -v "$KERNEL_OUT":/kernel-debs:ro
        -v "$OUTPUT_DIR":/output
        -v "$CACHE_DIR":/build/cache
        -e IMG_SIZE="$IMG_SIZE"
        -e SKIP_CHROOT="$SKIP_CHROOT"
        -e "DISTROS=$MULTI_DISTROS"
    )
    for d in $MULTI_DISTROS; do
        DOCKER_ARGS+=(-v "$SCRIPT_DIR/work/chroot-$d:/build/chroot-$d")
    done
    DOCKER_ARGS+=("$BUILDER_IMAGE")

    run_stage "Build multi-distro image (${IMG_SIZE}MB)" "${DOCKER_ARGS[@]}"

    IMG_PATH="$OUTPUT_DIR/ps5-multi.img"
else
    run_stage "Build $DISTRO image (${IMG_SIZE}MB)" \
        docker run --rm --privileged --name "$DOCKER_NAME" \
            -v "$SCRIPT_DIR":/repo:ro \
            -v "$KERNEL_OUT":/kernel-debs:ro \
            -v "$OUTPUT_DIR":/output \
            -v "$CHROOT_DIR":/build/chroot \
            -v "$CACHE_DIR":/build/cache \
            -e DISTRO="$DISTRO" \
            -e IMAGE_YAML="/repo/distros/${DISTRO}/${VARIANT}.yaml" \
            -e IMG_NAME="$IMG_NAME" \
            -e IMG_SIZE="$IMG_SIZE" \
            -e SKIP_CHROOT="$SKIP_CHROOT" \
            "$BUILDER_IMAGE"

    IMG_PATH="$OUTPUT_DIR/${IMG_NAME}.img"
fi

echo ""
echo "Done! Image: $IMG_PATH"
echo "Flash: sudo dd if=$IMG_PATH of=/dev/sdX bs=4M status=progress"
