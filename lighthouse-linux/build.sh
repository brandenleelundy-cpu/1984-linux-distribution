#!/bin/bash
# Builds the ISO.  Usage: sudo ./build.sh [--config-only]
#   --config-only   prepare build/ so you can look at it, but don't build
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"
ROOT=$PWD
die() { echo "Error: $*" >&2; exit 1; }

CONFIG_ONLY=no
case "${1:-}" in
    "") ;;
    --config-only) CONFIG_ONLY=yes ;;
    *) die "unknown option $1 (the only option is --config-only)" ;;
esac

# --- Checks -----------------------------------------------------------------
# shellcheck source=distro.conf
. ./distro.conf
[[ $ID =~ ^[a-z0-9][a-z0-9._-]*$ ]] || die "ID in distro.conf must be lowercase, with no spaces"
[[ $VERSION =~ ^[A-Za-z0-9._-]+$ ]] || die "VERSION in distro.conf has unsupported characters"
[[ $ACCENT =~ ^#[0-9A-Fa-f]{6}$ ]] || die "ACCENT must look like #5fb3b3"
for v in NAME TAGLINE HOMEPAGE PUBLISHER; do
    [[ ${!v} != *[\"\'\\\$\`\|\&\<\>]* ]] || die "$v in distro.conf can't contain quotes or any of \\ \$ \` | & < >"
done
[[ -n $NAME ]] || die "NAME in distro.conf is empty"
[[ $ROOT != *[[:space:]]* ]] || die "move this project to a path without spaces"
[[ $EUID -eq 0 ]] || die "run this with sudo"
command -v lb >/dev/null || die "live-build is missing. Run: sudo apt install live-build"

if [[ $CONFIG_ONLY == no ]]; then
    HOST=$(. /etc/os-release; echo "${ID:-} ${VERSION_CODENAME:-}")
    [[ $HOST == "debian $SUITE" ]] ||
        die "build on Debian $SUITE (a virtual machine is fine). This is: $HOST"
    FREE_GB=$(( $(df -Pk "$ROOT" | awk 'NR==2 {print $4}') / 1048576 ))
    (( FREE_GB >= 20 )) || die "need about 20 GB free here, found $FREE_GB GB"

    # Catch misspelled package names now rather than halfway through the build
    while IFS= read -r p; do
        apt-cache show "$p" >/dev/null 2>&1 ||
            echo "Warning: this computer's package index has no '$p'. Check the spelling, or run: sudo apt update" >&2
    done < <(sed 's/#.*//' packages/*.list | awk 'NF {print $1}')
fi

# --- Prepare build/ ---------------------------------------------------------
fill() {  # replace @NAME@ and friends in the given files
    sed -i -e "s|@NAME@|$NAME|g" -e "s|@ID@|$ID|g" -e "s|@VERSION@|$VERSION|g" \
        -e "s|@SUITE@|$SUITE|g" -e "s|@TAGLINE@|$TAGLINE|g" \
        -e "s|@HOMEPAGE@|$HOMEPAGE|g" -e "s|@ACCENT@|$ACCENT|g" "$@"
}

mkdir -p build
cd build
if [[ -d config ]]; then lb clean; fi     # keeps downloaded packages in cache/
rm -rf config auto

# Optional: MIRROR=http://localhost:3142 ./build.sh downloads through a local cache.
# The finished system still uses Debian's own servers.
MIRRORS=()
if [[ -n ${MIRROR:-} ]]; then
    MIRRORS=(--mirror-bootstrap "$MIRROR/debian/" --mirror-chroot "$MIRROR/debian/"
        --mirror-chroot-security "$MIRROR/debian-security/"
        --mirror-debian-installer "$MIRROR/debian/"
        --mirror-binary "http://deb.debian.org/debian/"
        --mirror-binary-security "http://security.debian.org/debian-security/")
fi

VOLUME="$NAME $VERSION"
lb config "${MIRRORS[@]}" \
    --distribution "$SUITE" \
    --architecture "$ARCH" \
    --archive-areas "$AREAS" \
    --debian-installer live \
    --firmware-chroot false \
    --bootappend-live "boot=live components quiet splash hostname=$ID" \
    --image-name "$ID-$VERSION" \
    --iso-volume "${VOLUME:0:32}" \
    --iso-application "$NAME" \
    --iso-publisher "$PUBLISHER"

mkdir -p config/package-lists config/hooks/normal config/includes.chroot config/bootloaders
for list in ../packages/*.list; do
    cp "$list" "config/package-lists/$(basename "$list").chroot"
done

# Files copied straight into the new system
cp -a ../overlay/. config/includes.chroot/
chown -R root:root config/includes.chroot
find config/includes.chroot -depth -name '*@ID@*' | while IFS= read -r f; do
    mv "$f" "$(dirname "$f")/$(basename "$f" | sed "s/@ID@/$ID/g")"
done
grep -rlIE '@(NAME|ID|VERSION|SUITE|TAGLINE|HOMEPAGE|ACCENT)@' config/includes.chroot |
    while IFS= read -r f; do fill "$f"; done || true
install -Dm644 ../branding/wallpaper.png \
    "config/includes.chroot/usr/share/backgrounds/$ID/wallpaper.png"
install -Dm644 ../branding/wallpaper.edc \
    "config/includes.chroot/usr/share/backgrounds/$ID/wallpaper.edc"

# Scripts run inside the new system
for hook in ../hooks/*.hook.*; do
    install -m755 "$hook" config/hooks/normal/
    fill "config/hooks/normal/$(basename "$hook")"
done

# Boot screen: take live-build's menus and swap in our picture
cp -a /usr/share/live/build/bootloaders/. config/bootloaders/
SPLASHES=0
while IFS= read -r f; do
    rm -f "$f"
    cp ../branding/splash.svg "$f"
    fill "$f"
    SPLASHES=$((SPLASHES + 1))
done < <(find config/bootloaders -name 'splash.svg*')
(( SPLASHES > 0 )) || echo "Warning: no boot splash template found, keeping Debian's" >&2

if [[ $CONFIG_ONLY == yes ]]; then
    echo "Prepared build/config. Nothing was built."
    exit 0
fi

# --- Build ------------------------------------------------------------------
lb build 2>&1 | tee build.log
ISO=$(find . -maxdepth 1 -name "$ID-$VERSION*.iso" | head -n1)
[[ -n $ISO ]] || die "no ISO was produced. Look near the end of build/build.log"

mkdir -p ../out
OUT="$ID-$VERSION-$ARCH.iso"
mv "$ISO" "../out/$OUT"
cd ../out
sha256sum "$OUT" > "$OUT.sha256"
if [[ -n ${SUDO_UID:-} ]]; then chown -R "$SUDO_UID:$SUDO_GID" .; fi
echo
echo "Done: out/$OUT ($(du -h "$OUT" | cut -f1))"
echo "Try it with: ./test.sh"
