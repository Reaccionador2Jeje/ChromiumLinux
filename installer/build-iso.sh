#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/dist"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

if [[ "$EUID" -ne 0 ]]; then
  echo "Run as root in a Debian 13 Trixie amd64 build environment." >&2
  exit 1
fi
. /etc/os-release
[[ "$ID" == debian && "${VERSION_CODENAME:-}" == trixie ]] || {
  echo "Build host must be Debian 13 Trixie." >&2
  exit 1
}
[[ "$(dpkg --print-architecture)" == amd64 ]] || {
  echo "The first ChromiumLinux Live target is amd64." >&2
  exit 1
}

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
  live-build xorriso squashfs-tools dosfstools mtools grub-pc-bin grub-efi-amd64-bin \
  dpkg-dev ca-certificates

# Build the existing desktop package so the Live and installed systems share
# the exact same ChromiumLinux desktop payload.
PKGROOT="$ROOT/packaging/chromiumlinux-desktop"
chmod 0755 "$PKGROOT/DEBIAN/postinst"
chmod 0755 "$PKGROOT/usr/bin/chromiumlinux-launcher"
chmod 0755 "$PKGROOT/usr/bin/chromiumlinux-updater"
chmod 0755 "$PKGROOT/usr/lib/chromiumlinux/chromiumlinux-updater-backend"
PKG_VERSION="$(sed -n 's/^Version: //p' "$PKGROOT/DEBIAN/control" | head -n1)"
[[ -n "$PKG_VERSION" ]] || { echo "Desktop package has no Version field." >&2; exit 1; }
DESKTOP_DEB="$WORK/chromiumlinux-desktop_${PKG_VERSION}_all.deb"
dpkg-deb --build --root-owner-group "$PKGROOT" "$DESKTOP_DEB"
dpkg-deb --info "$DESKTOP_DEB" >/dev/null

# A fresh live-build workspace prevents stale Debian Installer artifacts.
cp -a "$ROOT/installer/live-build/config" "$WORK/config"
mkdir -p "$WORK/config/includes.chroot/tmp"
install -m 0644 "$DESKTOP_DEB" "$WORK/config/includes.chroot/tmp/chromiumlinux-desktop.deb"
find "$WORK/config/hooks" -type f -name '*.hook.chroot' -exec chmod 0755 {} +
mkdir -p "$OUT"
cd "$WORK"

lb config \
  --distribution trixie \
  --architectures amd64 \
  --binary-images iso-hybrid \
  --archive-areas "main contrib non-free-firmware" \
  --debian-installer false \
  --apt-recommends true \
  --memtest none \
  --bootappend-live "boot=live components username=chromiumlinux hostname=chromiumlinux locales=es_CL.UTF-8 keyboard-layouts=latam" \
  --mirror-bootstrap https://deb.debian.org/debian/ \
  --mirror-chroot https://deb.debian.org/debian/ \
  --mirror-binary https://deb.debian.org/debian/

lb build

shopt -s nullglob
images=("$WORK"/live-image-amd64.hybrid.iso "$WORK"/live-image-amd64.iso "$WORK"/binary.hybrid.iso)
image=""
for candidate in "${images[@]}"; do
  if [[ -s "$candidate" ]]; then image="$candidate"; break; fi
done
[[ -n "$image" ]] || {
  echo "live-build completed without producing a recognized amd64 ISO." >&2
  find "$WORK" -maxdepth 3 -type f -name '*.iso' -print >&2
  exit 1
}

# Validate the actual medium, not merely the build command's exit status.
xorriso -indev "$image" -find /live -type f -print > "$WORK/iso-live-files.txt"
grep -Eq 'filesystem\.squashfs' "$WORK/iso-live-files.txt" || {
  echo "ISO is missing the Live filesystem." >&2
  cat "$WORK/iso-live-files.txt" >&2
  exit 1
}
if xorriso -indev "$image" -find /install.amd -type f -print 2>/dev/null | grep -q .; then
  echo "Unexpected Debian Installer payload found in the Live ISO." >&2
  exit 1
fi

output="$OUT/chromiumlinux-13-amd64-live.iso"
install -m 0644 "$image" "$output"
sha256sum "$output" > "$output.sha256"
echo "ChromiumLinux Live ISO created: $output"
du -h "$output"
