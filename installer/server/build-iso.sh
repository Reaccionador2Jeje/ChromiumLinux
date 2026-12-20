#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
PROFILE_DIR="$ROOT/installer/server/profiles"
PACKAGE_ROOT="$ROOT/installer/server/package"
OUT="$ROOT/dist/server"
PACKAGE_VERSION="${SERVER_TOOLS_VERSION:-0.1.0}"

fail() { echo "ERROR: $*" >&2; exit 1; }

[[ "$EUID" -eq 0 ]] || fail "Run as root in a Debian 13 Trixie amd64 build environment."
[[ -r /etc/os-release ]] || fail "/etc/os-release is missing."
. /etc/os-release
[[ "${ID:-}" == debian ]] || fail "Build host must be Debian."
[[ "${VERSION_CODENAME:-}" == trixie ]] || fail "Build host must be Debian 13 Trixie."
[[ "$(dpkg --print-architecture)" == amd64 ]] || fail "The initial server image targets amd64."

for suffix in conf description packages preseed; do
  [[ -s "$PROFILE_DIR/chromiumlinux-server.$suffix" ]] || fail "Missing profile file: chromiumlinux-server.$suffix"
done
[[ -s "$PACKAGE_ROOT/DEBIAN/control" ]] || fail "Custom tools package control file is missing."
[[ -s "$PACKAGE_ROOT/usr/sbin/chromiumlinux-server" ]] || fail "Server administration command is missing."
[[ -s "$PACKAGE_ROOT/usr/libexec/chromiumlinux-server/health-check" ]] || fail "Health-check command is missing."

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
  simple-cdd debian-cd xorriso isolinux syslinux-utils dpkg-dev \
  distro-info-data ca-certificates

WORK="$(mktemp -d)"
cleanup() { rm -rf "$WORK"; }
trap cleanup EXIT

mkdir -p "$WORK/profiles" "$WORK/local-packages" "$OUT"
cp "$PROFILE_DIR"/chromiumlinux-server.* "$WORK/profiles/"
cp -a "$PACKAGE_ROOT" "$WORK/package-root"

sed -i "s/^Version: .*/Version: $PACKAGE_VERSION/" "$WORK/package-root/DEBIAN/control"
chmod 0755 \
  "$WORK/package-root/DEBIAN/postinst" \
  "$WORK/package-root/usr/sbin/chromiumlinux-server" \
  "$WORK/package-root/usr/libexec/chromiumlinux-server/health-check"

dpkg-deb --build --root-owner-group "$WORK/package-root" \
  "$WORK/local-packages/chromiumlinux-server-tools_${PACKAGE_VERSION}_all.deb"

cat > "$WORK/simple-cdd.conf" <<CONF
profiles="chromiumlinux-server"
auto_profiles="chromiumlinux-server"
server="deb.debian.org"
debian_mirror="https://deb.debian.org/debian"
mirror_components="main contrib non-free-firmware"
local_packages="$WORK/local-packages"
locale="es_CL.UTF-8"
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
(("${#images[@]}" > 0)) || fail "Simple-CDD did not produce an ISO."

filename="ChromiumLinux-Server-13-amd64.iso"
destination="$OUT/$filename"
cp -v "${images[0]}" "$destination"
size_bytes="$(stat -c '%s' "$destination")"
size_mib="$((size_bytes / 1024 / 1024))"
(( size_bytes >= 100 * 1024 * 1024 && size_bytes < 1024 * 1024 * 1024 )) || fail "Unexpected ISO size: $size_mib MiB."
(cd "$OUT" && sha256sum "$filename" > "$filename.sha256")
echo "Built $destination ($size_mib MiB)"
echo "SHA-256: $OUT/$filename.sha256"
