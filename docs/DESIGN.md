# CALDRIX visual and installation design

## Product identity
CALDRIX Linux uses an original navy, teal and blue visual system. Its identity is independent and must not suggest sponsorship or affiliation with another company.

## System identity
The image installs CALDRIX release metadata at /etc/caldrix-release, a CALDRIX login banner and a branded MOTD. Debian remains the upstream base and its copyright/trademark notices are preserved.

## Desktop
The Desktop profile uses KDE Plasma with a dark CALDRIX color scheme, a custom SVG wallpaper and a dedicated application-menu launcher named "Instalar CALDRIX Linux". The launcher starts Calamares through PolicyKit; the installer still requires a working graphical authorization agent in the live session.

## Installer
Calamares is configured to load the CALDRIX branding directory and show a branded welcome identity. Partitioning, user creation, bootloader and service modules remain Calamares modules; they must be validated against the exact Debian Calamares build before production use.

## Not yet complete
- A full Plasma shell layout, panel/menu arrangement and SDDM login theme.
- Plymouth boot and shutdown artwork/theme integration.
- Calamares slideshow, translated copy and validated logo rendering on the target package version.
- Kiosk autologin/lockdown policy and kiosk browser session.
- End-to-end install, bootloader and post-install hardware tests.
