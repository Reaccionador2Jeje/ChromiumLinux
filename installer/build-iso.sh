#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/dist"

if [[ "$EUID" -ne 0 ]]; then
  echo "Run as root in a Debian 13 build environment: sudo bash installer/build-iso.sh" >&2
  exit 1
fi
. /etc/os-release
[[ "$ID" == debian ]] || { echo "Build host must be Debian." >&2; exit 1; }
[[ "$VERSION_CODENAME" == trixie ]] || { echo "Use Debian 13 Trixie as the build host." >&2; exit 1; }
[[ "$(dpkg --print-architecture)" == amd64 ]] || { echo "The first builder target is amd64." >&2; exit 1; }

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y simple-cdd debian-cd xorriso isolinux syslinux-utils dpkg-dev
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/profiles" "$WORK/pkgroot/DEBIAN" "$WORK/pkgroot/usr/share/chromiumlinux" "$OUT"
cp "$ROOT"/installer/simple-cdd/profiles/chromiumlinux.* "$WORK/profiles/"
cp "$ROOT/packaging/chromiumlinux-desktop/DEBIAN/control" "$WORK/pkgroot/DEBIAN/control"
cp -a "$ROOT/desktop" "$ROOT/theme" "$ROOT/plasma" "$WORK/pkgroot/usr/share/chromiumlinux/"
install -Dm0755 "$ROOT/desktop/launcher/chromiumlinux-launcher" "$WORK/pkgroot/usr/bin/chromiumlinux-launcher"
install -Dm0644 "$ROOT/desktop/launcher/chromiumlinux-launcher.desktop" "$WORK/pkgroot/usr/share/applications/chromiumlinux-launcher.desktop"
install -Dm0755 "$ROOT/packaging/chromiumlinux-desktop/usr/bin/chromiumlinux-apply-desktop" "$WORK/pkgroot/usr/bin/chromiumlinux-apply-desktop"
chmod 0755 "$WORK/pkgroot/usr/share/chromiumlinux/desktop/plasma/apply-desktop.sh"
dpkg-deb --build --root-owner-group "$WORK/pkgroot" "$WORK/chromiumlinux-desktop_0.1.0_all.deb"

cat > "$WORK/simple-cdd.conf" <<CONF
profiles="chromiumlinux"
server="deb.debian.org"
debian_mirror="https://deb.debian.org/debian"
mirror_components="main contrib non-free-firmware"
CONF

cd "$WORK"
build-simple-cdd --conf simple-cdd.conf --dist trixie --profiles chromiumlinux \
  --local-packages "$WORK/chromiumlinux-desktop_0.1.0_all.deb" \
  --locale es_CL.UTF-8 --keyboard latam --keyring /usr/share/keyrings/debian-archive-keyring.gpg

shopt -s nullglob
images=("$WORK"/images/*.iso)
if (("${#images[@]}" == 0)); then
  echo "Simple-CDD did not produce an ISO. Inspect the build log above." >&2
  exit 1
fi
for image in "${images[@]}"; do
  cp -v "$image" "$OUT/"
  sha256sum "$OUT/$(basename "$image")" > "$OUT/$(basename "$image").sha256"
done
du -h "$OUT"/*.iso
echo "Network installer image(s) are in $OUT"
