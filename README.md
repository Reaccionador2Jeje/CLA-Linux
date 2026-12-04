# CALDRIX Linux

**The Business Computing Platform**

CALDRIX Linux is an independent Debian Stable-based operating system platform designed for organizations of different sizes and industries. It provides three focused editions—Desktop, Server and Kiosk—for amd64 and arm64 systems.

## Project identity

CALDRIX is an independent community software project. It is not affiliated with, endorsed by, sponsored by, or an official product of any company or institution. The name and visual identity are original project branding and must not imply third-party sponsorship.

## Status

Initial implementation scaffold. Build profiles and CI workflows are provided, but generated images are experimental and are not production-ready. Calamares configuration requires validation against the installed Debian package version.

## Editions

| Edition | Purpose | Main environment |
|---|---|---|
| CALDRIX Desktop | General workstation | KDE Plasma |
| CALDRIX Server | Minimal server | Headless |
| CALDRIX Kiosk | Restricted terminal | X11 + Openbox |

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
sudo bash ./build/build-iso.sh desktop amd64
```

Choose `desktop`, `server` or `kiosk`, and `amd64` or `arm64`.

Output: `build-output/CALDRIX-<Edition>-trixie-<Architecture>.iso` plus SHA-256 checksum.

## CALDRIX Central

CALDRIX Central is a planned management platform. The API, agent, enrollment, identity and audit services are **not implemented** in this initial version. No remote management or telemetry is enabled by default.

## Safety and readiness

Do not install this experimental image on a computer containing important data. Test only in disposable virtual machines until boot, partitioning, installation, recovery, security and hardware compatibility have been independently verified.

See [Legal Notice](docs/LEGAL.md), [Architecture](docs/ARCHITECTURE.md), [Security](docs/SECURITY.md), [Roadmap](docs/ROADMAP.md) and [Contributing](CONTRIBUTING.md).
