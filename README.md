# CLA Linux

Debian Stable-based enterprise Linux concept with three independent editions: Desktop, Server and Kiosk, targeting amd64 and arm64.

> **Unofficial concept:** This is an independent project proposal. It is not affiliated with, endorsed by, or an official product of Caja Los Andes. Do not use its trademarks, logos or protected assets without permission.

## Status

Initial implementation scaffold. Build profiles and CI workflows are provided, but generated images are experimental and are not production-ready. Calamares configuration requires validation against the installed Debian package version.

## Editions

| Edition | Purpose | Main environment |
|---|---|---|
| Desktop | General workstation | KDE Plasma |
| Server | Minimal server | Headless |
| Kiosk | Restricted terminal | X11 + Openbox |

## Supported architectures

- amd64
- arm64 (compatible UEFI hardware/VMs; not a universal image for all ARM devices)

## Build

On a Debian 13 (Trixie) build host:

```bash
sudo apt update
sudo apt install --yes live-build debootstrap xorriso squashfs-tools \
  grub-pc-bin grub-efi-amd64-bin grub-efi-arm64-bin mtools dosfstools \
  isolinux syslinux-common ca-certificates
sudo ./build/build-iso.sh desktop amd64
```

Choose `desktop`, `server` or `kiosk`, and `amd64` or `arm64`.

Output: `build-output/CLA-<Edition>-trixie-<Architecture>.iso` plus SHA-256 checksum.

## CLA Central

CLA Central is a planned management platform. The API, agent, enrollment, identity and audit services are **not implemented** in this initial version. No remote management or telemetry is enabled by default.

## Safety and readiness

Do not install this experimental image on a computer containing important data. Test only in disposable virtual machines until boot, partitioning, installation, recovery, security and hardware compatibility have been independently verified.

See [Legal Notice](docs/LEGAL.md), [Architecture](docs/ARCHITECTURE.md), [Security](docs/SECURITY.md), [Roadmap](docs/ROADMAP.md) and [Contributing](CONTRIBUTING.md).
