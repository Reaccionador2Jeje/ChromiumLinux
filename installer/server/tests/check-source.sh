#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd)"
PKG="$ROOT/installer/server/package"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
for script in "$ROOT/installer/server/build-iso.sh" "$PKG"/usr/sbin/chromiumlinux-* "$PKG/usr/libexec/chromiumlinux-server/health-check"; do bash -n "$script"; done
sh -n "$PKG/DEBIAN/postinst"
python3 -c "from pathlib import Path; p=Path(\"$PKG/usr/lib/chromiumlinux-server/dashboard.py\"); compile(p.read_text(), str(p), \"exec\")"
test -s "$PKG/usr/lib/systemd/system/chromiumlinux-dashboard.service"
test -s "$PKG/usr/lib/systemd/system/chromiumlinux-health.timer"
test -s "$PKG/usr/share/chromiumlinux-server/apps.tsv"
chmod 0755 "$PKG/DEBIAN/postinst"
find "$PKG/usr/sbin" "$PKG/usr/libexec" -type f -exec chmod 0755 {} +
chmod 0755 "$PKG/usr/lib/chromiumlinux-server/dashboard.py"
dpkg-deb --build --root-owner-group "$PKG" "$TMP/server-tools.deb" >/dev/null
test "$(dpkg-deb -f "$TMP/server-tools.deb" Package)" = chromiumlinux-server-tools
# Save the full listing before searching it. Piping dpkg-deb directly to
# grep -q can close the pipe early and make tar exit with SIGPIPE under pipefail.
dpkg-deb --contents "$TMP/server-tools.deb" > "$TMP/package-files.txt"
grep -q 'chromiumlinux-dashboard.service' "$TMP/package-files.txt"
grep -q 'chromiumlinux-backup' "$TMP/package-files.txt"
grep -q 'chromiumlinux-remote' "$TMP/package-files.txt"
echo "ChromiumLinux Server source and package checks passed."
