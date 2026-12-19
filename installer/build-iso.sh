#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/dist"
ARCH="${ARCH:-amd64}"

if [[ "$EUID" -ne 0 ]]; then
  echo "Run as root in a Debian 13 build environment: sudo bash installer/build-iso.sh" >&2
  exit 1
fi
. /etc/os-release
[[ "$ID" == debian ]] || { echo "Build host must be Debian." >&2; exit 1; }
[[ "$VERSION_CODENAME" == trixie ]] || { echo "Use Debian 13 Trixie as the build host." >&2; exit 1; }

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y simple-cdd debian-cd xorriso isolinux syslinux-utils
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/profiles" "$OUT"
cp "$ROOT"/installer/simple-cdd/profiles/chromiumlinux.* "$WORK/profiles/"
cat > "$WORK/simple-cdd.conf" <<CONF
profiles="chromiumlinux"
auto_profiles="chromiumlinux"
server="https://deb.debian.org/debian"
debian_mirror="https://deb.debian.org/debian"
mirror_components="main contrib non-free-firmware"
CONF

cd "$WORK"
build-simple-cdd --conf simple-cdd.conf --dist trixie --profiles chromiumlinux \
  --auto-profiles chromiumlinux --locale es_CL.UTF-8 --keyboard latam --keyring \
  /usr/share/keyrings/debian-archive-keyring.gpg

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
