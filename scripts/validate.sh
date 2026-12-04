#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
python3 - <<'PY'
from pathlib import Path
import sys
required = ["README.md", "LICENSE", "config/package-lists/cla-common.list.chroot", "distributions/desktop/packages.list", "distributions/server/packages.list", "distributions/kiosk/packages.list", "build/build-iso.sh", "installer/calamares/calamares.conf"]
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
print("CLA Linux repository validation passed.")
PY
bash -n build/build-iso.sh
bash -n scripts/validate.sh
