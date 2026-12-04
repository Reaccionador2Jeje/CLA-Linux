#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
python3 - <<'PY'
from pathlib import Path
import sys
required = [
    "README.md", "LICENSE", "docs/LEGAL.md",
    "config/package-lists/caldrix-common.list.chroot",
    "distributions/desktop/packages.list",
    "distributions/server/packages.list",
    "distributions/kiosk/packages.list",
    "build/build-iso.sh",
    "installer/calamares/calamares.conf",
    "installer/calamares/branding/caldrix/branding.desc",\n    "branding/caldrix-logo.svg", "branding/caldrix-wallpaper.svg",\n    "branding/caldrix-installer.desktop", "branding/caldrix-installer.svg",\n    "branding/caldrix-kdeglobals", "docs/DESIGN.md",
]
missing = [p for p in required if not Path(p).is_file()]
if missing:
    print("Missing required files: " + ", ".join(missing), file=sys.stderr)
    raise SystemExit(1)
for edition in ("desktop", "server", "kiosk"):
    path = Path("distributions") / edition / "packages.list"
    packages = [x.strip() for x in path.read_text().splitlines() if x.strip() and not x.lstrip().startswith("#")]
    if not packages or any(any(c.isspace() for c in p) for p in packages):
        print(f"Invalid package profile: {path}", file=sys.stderr)
        raise SystemExit(1)
for path in Path(".").rglob("*"):
    if path.is_file() and path.suffix.lower() in {".md", ".yml", ".yaml", ".sh", ".desc", ".chroot"}:
        try:
            content = path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        legacy_tokens = ("CLA" + " Linux", "Caja" + " Los Andes", "cla-" + "common", "branding/" + "cla")
        if any(token in content for token in legacy_tokens):
            print(f"Legacy project identity remains in: {path}", file=sys.stderr)
            raise SystemExit(1)
conf = Path("installer/calamares/calamares.conf").read_text()
if "branding: caldrix" not in conf or "settings.conf" not in Path("build/build-iso.sh").read_text():
    print("Calamares branding integration is incomplete.", file=sys.stderr)
    raise SystemExit(1)
launcher = Path("branding/caldrix-installer.desktop").read_text()
if "Exec=pkexec calamares" not in launcher or "Name[es]=Instalar CALDRIX Linux" not in launcher:
    print("CALDRIX installer menu launcher is incomplete.", file=sys.stderr)
    raise SystemExit(1)
print("CALDRIX Linux repository validation passed.")
PY
bash -n build/build-iso.sh
bash -n scripts/validate.sh
