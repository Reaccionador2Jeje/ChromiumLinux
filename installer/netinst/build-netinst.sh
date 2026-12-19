#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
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
  echo "The first ChromiumLinux Netinst target is amd64." >&2
  exit 1
}

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
  live-build xorriso squashfs-tools dosfstools mtools grub-pc-bin grub-efi-amd64-bin

cp -a "$ROOT/installer/netinst/live-build/config" "$WORK/config"
: "${CHROMIUMLINUX_DESKTOP_DEB_URL:?Set CHROMIUMLINUX_DESKTOP_DEB_URL to the release asset URL for chromiumlinux-desktop.deb}"
[[ "$CHROMIUMLINUX_DESKTOP_DEB_URL" == https://github.com/Reaccionador2Jeje/ChromiumLinux/releases/download/*/chromiumlinux-desktop.deb ]] || {
  echo "Invalid ChromiumLinux desktop package URL." >&2
  exit 1
}
sed -i "s|@CHROMIUMLINUX_DESKTOP_DEB_URL@|$CHROMIUMLINUX_DESKTOP_DEB_URL|g" \
  "$WORK/config/includes.chroot/usr/share/chromiumlinux-netinst/netbootstrap"
find "$WORK/config/hooks" -type f -name '*.hook.chroot' -exec chmod 0755 {} +
cd "$WORK"

lb config \
  --distribution trixie \
  --architectures amd64 \
  --binary-images iso-hybrid \
  --archive-areas "main contrib non-free-firmware" \
  --debian-installer false \
  --apt-recommends false \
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
  echo "live-build did not produce the Netinst ISO." >&2
  find "$WORK" -maxdepth 3 -type f -name '*.iso' -print >&2
  exit 1
}

xorriso -indev "$image" -find /live -type f -print > "$WORK/iso-files.txt"
grep -Eq 'filesystem\.squashfs' "$WORK/iso-files.txt" || {
  echo "Netinst ISO is missing its minimal Live filesystem." >&2
  exit 1
}
if xorriso -indev "$image" -find /install.amd -type f -print 2>/dev/null | grep -q .; then
  echo "Debian Installer payload unexpectedly exists in Netinst." >&2
  exit 1
fi

mkdir -p "$OUT"
output="$OUT/chromiumlinux-13-amd64-netinst.iso"
install -m 0644 "$image" "$output"
sha256sum "$output" > "$output.sha256"
echo "ChromiumLinux Netinst ISO created: $output"
du -h "$output"
