#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EDITION="${1:-}"
ARCH="${2:-}"
DEBIAN_SUITE="${DEBIAN_SUITE:-trixie}"
OUTPUT_DIR="${OUTPUT_DIR:-$ROOT_DIR/build-output}"
WORK_DIR="$ROOT_DIR/.build/${EDITION}-${ARCH}"
usage() { echo "Usage: sudo $0 <desktop|server|kiosk> <amd64|arm64>" >&2; exit 2; }
[[ "$EUID" -eq 0 ]] || { echo "Run as root (sudo)." >&2; exit 1; }
case "$EDITION" in desktop|server|kiosk) ;; *) usage ;; esac
case "$ARCH" in amd64|arm64) ;; *) usage ;; esac
for cmd in lb debootstrap xorriso; do command -v "$cmd" >/dev/null 2>&1 || { echo "Missing build dependency: $cmd" >&2; exit 1; }; done
mkdir -p "$OUTPUT_DIR" "$WORK_DIR"
rm -rf "$WORK_DIR"/*
cp -a "$ROOT_DIR/config/." "$WORK_DIR/config/"
cp "$ROOT_DIR/distributions/$EDITION/packages.list" "$WORK_DIR/config/package-lists/caldrix-$EDITION.list.chroot"
INCLUDES="$WORK_DIR/config/includes.chroot"
mkdir -p "$INCLUDES/etc" "$INCLUDES/usr/share/caldrix" "$INCLUDES/usr/share/backgrounds/caldrix"
install -m 0644 "$ROOT_DIR/branding/caldrix-wallpaper.svg" "$INCLUDES/usr/share/backgrounds/caldrix/wallpaper.svg"
install -m 0644 "$ROOT_DIR/branding/caldrix-logo.svg" "$INCLUDES/usr/share/caldrix/logo.svg"
cat > "$INCLUDES/etc/caldrix-release" <<EOF
NAME="CALDRIX Linux"
EDITION="$EDITION"
VERSION="0.1.0"
DEBIAN_SUITE="$DEBIAN_SUITE"
ARCHITECTURE="$ARCH"
EOF
cat > "$INCLUDES/etc/issue" <<'EOF'
CALDRIX Linux \\n \\l
The Business Computing Platform
EOF
cat > "$INCLUDES/etc/motd" <<'EOF'
CALDRIX Linux
THE BUSINESS COMPUTING PLATFORM

Independent enterprise computing platform.
Documentation: https://github.com/Reaccionador2Jeje/CALDRIX-Linux
EOF
if [[ "$EDITION" == "desktop" ]]; then
  mkdir -p "$INCLUDES/usr/share/applications" "$INCLUDES/usr/share/caldrix"
  install -m 0644 "$ROOT_DIR/branding/caldrix-installer.desktop" "$INCLUDES/usr/share/applications/caldrix-installer.desktop"
  install -m 0644 "$ROOT_DIR/branding/caldrix-installer.svg" "$INCLUDES/usr/share/caldrix/installer.svg"
  mkdir -p "$INCLUDES/etc/skel/.config"
  install -m 0644 "$ROOT_DIR/branding/caldrix-kdeglobals" "$INCLUDES/etc/skel/.config/kdeglobals"
fi
if [[ "$EDITION" == "desktop" || "$EDITION" == "kiosk" ]]; then
  mkdir -p "$INCLUDES/etc/calamares" "$INCLUDES/usr/share/calamares/branding/caldrix"
  install -m 0644 "$ROOT_DIR/installer/calamares/calamares.conf" "$INCLUDES/etc/calamares/settings.conf"
  install -m 0644 "$ROOT_DIR/installer/calamares/branding/caldrix/branding.desc" "$INCLUDES/usr/share/calamares/branding/caldrix/branding.desc"
  install -m 0644 "$ROOT_DIR/branding/caldrix-logo.svg" "$INCLUDES/usr/share/calamares/branding/caldrix/logo.svg"
fi
cd "$WORK_DIR"
lb config --mode debian --initsystem systemd --distribution "$DEBIAN_SUITE" --architectures "$ARCH" --mirror-bootstrap https://deb.debian.org/debian --mirror-chroot https://deb.debian.org/debian --mirror-binary https://deb.debian.org/debian --security false --binary-images iso-hybrid --archive-areas "main contrib non-free non-free-firmware" --apt-recommends true --debian-installer false --iso-application "CALDRIX Linux $EDITION" --iso-publisher "CALDRIX Linux Project" --iso-volume "CALDRIX_${EDITION^^}_$ARCH" --bootappend-live "boot=live components username=caldrix hostname=caldrix-$EDITION locales=es_CL.UTF-8 keyboard-layouts=latam"
lb build
ISO_SOURCE="$(find . -maxdepth 1 -type f -name '*.iso' -print -quit)"
[[ -n "$ISO_SOURCE" ]] || { echo "No ISO was produced." >&2; exit 1; }
ISO_NAME="CALDRIX-${EDITION^}-$DEBIAN_SUITE-$ARCH.iso"
cp "$ISO_SOURCE" "$OUTPUT_DIR/$ISO_NAME"
(cd "$OUTPUT_DIR" && sha256sum "$ISO_NAME" > "$ISO_NAME.sha256")
echo "Built: $OUTPUT_DIR/$ISO_NAME"
