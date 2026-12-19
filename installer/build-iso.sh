#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/dist"
PROFILE="$ROOT/installer/simple-cdd/profiles"
ARCH="${ARCH:-amd64}"

if [[ "$EUID" -ne 0 ]]; then
  echo "Run as root in a Debian 13 build environment: sudo bash installer/build-iso.sh" >&2
  exit 1
fi
. /etc/os-release
[[ "$ID" == debian ]] || { echo "Build host must be Debian." >&2; exit 1; }
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y simple-cdd debian-cd xorriso isolinux syslinux-utils
mkdir -p "$OUT"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cp -a "$PROFILE" "$WORK/profiles"
# Build a network installer from Debian repositories. No full root filesystem
# is copied into the image; package payloads are fetched by the installer.
cd "$WORK"
build-simple-cdd --profiles chromiumlinux --dist trixie --arch "$ARCH" \
  --locale es_CL.UTF-8 --keyring /usr/share/keyrings/debian-archive-keyring.gpg
find "$WORK" -maxdepth 3 -type f \( -name '*.iso' -o -name '*.img' \) -exec cp -v {} "$OUT/" \;
shopt -s nullglob
images=("$OUT"/*.iso)
if (("${#images[@]}" == 0)); then
  echo "No ISO was produced. Check simple-cdd output above and profile configuration." >&2
  exit 1
fi
du -h "${images[@]}"
echo "Build complete. Images are in $OUT"
