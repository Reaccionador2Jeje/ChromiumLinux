#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd)"
PKG="$ROOT/installer/server/package"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

bash -n "$ROOT/installer/server/build-iso.sh"
bash -n "$PKG/usr/sbin/chromiumlinux-server"
bash -n "$PKG/usr/libexec/chromiumlinux-server/health-check"
sh -n "$PKG/DEBIAN/postinst"

test -s "$PKG/DEBIAN/control"
test -s "$PKG/DEBIAN/postinst"
test -s "$PKG/usr/lib/systemd/system/chromiumlinux-health.service"
test -s "$PKG/usr/lib/systemd/system/chromiumlinux-health.timer"
test -s "$PKG/usr/lib/systemd/system/cockpit.socket.d/10-local-only.conf"

chmod 0755 "$PKG/DEBIAN/postinst" "$PKG/usr/sbin/chromiumlinux-server" "$PKG/usr/libexec/chromiumlinux-server/health-check"
dpkg-deb --build --root-owner-group "$PKG" "$TMP/chromiumlinux-server-tools.deb" >/dev/null
test "$(dpkg-deb -f "$TMP/chromiumlinux-server-tools.deb" Package)" = "chromiumlinux-server-tools"
test "$(dpkg-deb -f "$TMP/chromiumlinux-server-tools.deb" Architecture)" = "all"
dpkg-deb --contents "$TMP/chromiumlinux-server-tools.deb" | grep -q 'usr/sbin/chromiumlinux-server'
dpkg-deb --contents "$TMP/chromiumlinux-server-tools.deb" | grep -q 'chromiumlinux-health.timer'

echo "ChromiumLinux Server source and package checks passed."
