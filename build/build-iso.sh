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
if [[ "$EDITION" == "desktop" || "$EDITION" == "kiosk" ]]; then
  mkdir -p "$WORK_DIR/config/includes.chroot/etc/calamares/branding/caldrix"
  cp "$ROOT_DIR/installer/calamares/calamares.conf" "$WORK_DIR/config/includes.chroot/etc/calamares/calamares.conf"
  cp "$ROOT_DIR/installer/calamares/branding/caldrix/branding.desc" "$WORK_DIR/config/includes.chroot/etc/calamares/branding/caldrix/branding.desc"
fi
mkdir -p "$WORK_DIR/config/includes.chroot/etc"
cat > "$WORK_DIR/config/includes.chroot/etc/caldrix-release" <<EOF
NAME="CALDRIX Linux"
EDITION="$EDITION"
VERSION="0.1.0"
DEBIAN_SUITE="$DEBIAN_SUITE"
ARCHITECTURE="$ARCH"
EOF
cd "$WORK_DIR"
lb config --distribution "$DEBIAN_SUITE" --architectures "$ARCH" --binary-images iso-hybrid --archive-areas "main contrib non-free non-free-firmware" --apt-recommends true --debian-installer false --iso-application "CALDRIX Linux $EDITION" --iso-publisher "CALDRIX Linux Project" --iso-volume "CALDRIX_${EDITION^^}_$ARCH" --bootappend-live "boot=live components username=caldrix hostname=caldrix-$EDITION locales=es_CL.UTF-8 keyboard-layouts=latam"
lb build
ISO_SOURCE="$(find . -maxdepth 1 -type f -name '*.iso' -print -quit)"
[[ -n "$ISO_SOURCE" ]] || { echo "No ISO was produced." >&2; exit 1; }
ISO_NAME="CALDRIX-${EDITION^}-$DEBIAN_SUITE-$ARCH.iso"
cp "$ISO_SOURCE" "$OUTPUT_DIR/$ISO_NAME"
(cd "$OUTPUT_DIR" && sha256sum "$ISO_NAME" > "$ISO_NAME.sha256")
echo "Built: $OUTPUT_DIR/$ISO_NAME"
