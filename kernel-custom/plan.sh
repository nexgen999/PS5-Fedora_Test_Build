#!/bin/bash
# Decides which custom kernel packages must be rebuilt.
#
# A package is rebuilt only when its inputs changed since the last published
# one: the extra-options config, the PS5 patches commit and the packaging
# recipes. The fingerprint is stored in the release as a BUILD_INFO asset, so a
# normal image build can call this workflow without recompiling three kernels
# for nothing.
#
# Usage: kernel-custom/plan.sh
#   FORCE=true            rebuild even when nothing changed
#   CUSTOM_DISTROS="..."  override the list (default: fedora ubuntu2604 proxmox)
#
# Writes `matrix` and `count` to $GITHUB_OUTPUT when set, prints the matrix
# otherwise. The caller's job reads `count` in its `if`: a job `if` is evaluated
# before the matrix expands, so an empty matrix (nothing to rebuild) is skipped
# instead of failing on "matrix must define at least one vector".
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DISTROS="${CUSTOM_DISTROS:-fedora ubuntu2604 proxmox}"
FORCE="${FORCE:-false}"

# Same inputs as the image kernel cache: the PS5 patches commit selected in
# build_image.sh, plus the builder recipes.
ref=$(sed -nE 's/^PATCHES_REF="(.*)"/\1/p' "$ROOT/build_image.sh" | head -1)
[ -n "$ref" ] || { echo "::error::PATCHES_REF not found in build_image.sh"; exit 1; }
psha=$(git ls-remote https://github.com/ps5-linux/ps5-linux-patches "$ref" 2>/dev/null \
       | awk 'NR==1{print $1}')
[ -n "${psha:-}" ] || psha="noref-${ref}"

cfg=$(sha256sum "$SCRIPT_DIR/netfilter.config" | cut -c1-12)
recipe=$(
    {
        cat "$ROOT/docker/kernel-builder/Dockerfile" \
            "$ROOT/docker/kernel-builder/build.sh" \
            "$ROOT/docker/kernel-builder/package-deb.sh" \
            "$ROOT"/docker/kernel-builder-rpm/*
        sed -nE 's/^(PATCHES_REF|PATCHES_REPO|LINUX_REPO)=//p' "$ROOT/build_image.sh"
    } | sha256sum | cut -c1-12
)

# Same mapping as build_image.sh: Fedora packages .rpm, the others .deb.
fmt_for() {
    case "$1" in
        fedora|bazzite*) echo rpm ;;
        *)               echo deb ;;
    esac
}

label_for() {
    case "$1" in
        fedora)     echo "Fedora" ;;
        ubuntu2604) echo "Ubuntu 26.04" ;;
        proxmox)    echo "Proxmox VE 8" ;;
        *)          echo "$1" ;;
    esac
}

items=()
for d in $DISTROS; do
    fmt=$(fmt_for "$d")
    tag="ps5-${d}-kernel-custom"
    asset="${tag}.${fmt}"
    key="custom-${d}-${psha:0:12}-${cfg}-${recipe}"
    reason="nouveau paquet"

    if [ "$FORCE" != "true" ] && command -v gh >/dev/null 2>&1; then
        tmp=$(mktemp -d)
        if gh release download "$tag" --pattern BUILD_INFO --dir "$tmp" --clobber \
                >/dev/null 2>&1; then
            recorded=$(sed -n 's/^key=//p' "$tmp/BUILD_INFO" 2>/dev/null | head -1)
            if gh release view "$tag" --json assets -q '.assets[].name' 2>/dev/null \
                    | grep -qxF "$asset"; then
                have=yes
            else
                have=no
            fi
            if [ "${recorded:-}" = "$key" ] && [ "$have" = yes ]; then
                reason=""
            elif [ "${recorded:-}" = "$key" ]; then
                reason="paquet absent de la release"
            else
                reason="entrees modifiees"
            fi
        fi
        rm -rf "$tmp"
    fi

    if [ -n "$reason" ]; then
        echo "${d}: build (${reason})" >&2
        items+=("{\"distro\":\"${d}\",\"label\":\"$(label_for "$d")\",\"format\":\"${fmt}\",\"tag\":\"${tag}\",\"asset\":\"${asset}\",\"key\":\"${key}\",\"ref\":\"${ref}\",\"psha\":\"${psha}\"}")
    else
        echo "${d}: a jour, rien a faire" >&2
    fi
done

count=${#items[@]}
if [ "$count" -eq 0 ]; then
    # Un matrix vide est une erreur, mais le job est saute par son `if` (calcule
    # avant l'expansion du matrix) : cette valeur n'est jamais lue.
    matrix='{"include":[]}'
else
    matrix='{"include":['
    for i in "${!items[@]}"; do
        [ "$i" -gt 0 ] && matrix+=','
        matrix+="${items[$i]}"
    done
    matrix+=']}'
fi

echo "custom kernels to build: ${count}" >&2
if [ -n "${GITHUB_OUTPUT:-}" ]; then
    {
        echo "matrix=${matrix}"
        echo "count=${count}"
    } >> "$GITHUB_OUTPUT"
else
    echo "$matrix"
fi
