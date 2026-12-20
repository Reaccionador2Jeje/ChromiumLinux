#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
PROFILE_DIR="$ROOT/installer/server/profiles"
OUT="$ROOT/dist/server"

if [[ "$EUID" -ne 0 ]]; then
  echo "Run as root in a Debian 13 Trixie amd64 build environment." >&2
  echo "Usage: sudo bash installer/server/build-iso.sh" >&2
  exit 1
fi

if [[ ! -r /etc/os-release ]]; then
  echo "Cannot identify the build host: /etc/os-release is missing." >&2
  exit 1
fi

. /etc/os-release
[[ "${ID:-}" == debian ]] || { echo "Build host must be Debian." >&2; exit 1; }
[[ "${VERSION_CODENAME:-}" == trixie ]] || { echo "Build host must be Debian 13 Trixie." >&2; exit 1; }
[[ "$(dpkg --print-architecture)" == amd64 ]] || { echo "The initial server image targets amd64." >&2; exit 1; }

for suffix in conf description packages preseed; do
  [[ -s "$PROFILE_DIR/chromiumlinux-server.$suffix" ]] || {
    echo "Missing or empty server profile file: chromiumlinux-server.$suffix" >&2
    exit 1
  }
done

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
  simple-cdd debian-cd xorriso isolinux syslinux-utils dpkg-dev ca-certificates

WORK="$(mktemp -d)"
cleanup() {
  rm -rf "$WORK"
}
trap cleanup EXIT

mkdir -p "$WORK/profiles" "$OUT"
cp "$PROFILE_DIR"/chromiumlinux-server.* "$WORK/profiles/"

cat > "$WORK/simple-cdd.conf" <<'CONF'
profiles="chromiumlinux-server"
server="deb.debian.org"
debian_mirror="https://deb.debian.org/debian"
mirror_components="main contrib non-free-firmware"
CONF

cd "$WORK"
build-simple-cdd \
  --conf simple-cdd.conf \
  --dist trixie \
  --profiles chromiumlinux-server \
  --locale es_CL.UTF-8 \
  --keyboard latam \
  --keyring /usr/share/keyrings/debian-archive-keyring.gpg

shopt -s nullglob
images=("$WORK"/images/*.iso)
if (("${#images[@]}" == 0)); then
  echo "Simple-CDD did not produce a server ISO. Review the build log." >&2
  exit 1
fi

for image in "${images[@]}"; do
  filename="ChromiumLinux-Server-13-amd64.iso"
  destination="$OUT/$filename"
  cp -v "$image" "$destination"

  size_bytes="$(stat -c '%s' "$destination")"
  size_mib="$((size_bytes / 1024 / 1024))"
  if (( size_bytes < 100 * 1024 * 1024 || size_bytes >= 1024 * 1024 * 1024 )); then
    echo "Unexpected netinst size: $size_mib MiB (expected 100 MiB to under 1 GiB)." >&2
    exit 1
  fi

  (cd "$OUT" && sha256sum "$filename" > "$filename.sha256")
  echo "Built $destination ($size_mib MiB)"
done

echo "Server network installer and SHA-256 checksum are in $OUT"
