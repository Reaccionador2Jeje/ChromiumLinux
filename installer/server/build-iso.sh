#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
PROFILE_DIR="$ROOT/installer/server/profiles"
PACKAGE_ROOT="$ROOT/installer/server/package"
OUT="$ROOT/dist/server"
PACKAGE_VERSION="${SERVER_TOOLS_VERSION:-0.1.0}"
fail(){ echo "ERROR: $*" >&2; exit 1; }
[[ "$EUID" -eq 0 ]] || fail "Run as root in Debian 13 Trixie amd64."
[[ -r /etc/os-release ]] || fail "Missing /etc/os-release."
. /etc/os-release
[[ "${ID:-}" == debian && "${VERSION_CODENAME:-}" == trixie ]] || fail "Build host must be Debian 13 Trixie."
[[ "$(dpkg --print-architecture)" == amd64 ]] || fail "Target architecture is amd64."
id nobody >/dev/null 2>&1 || fail "The unprivileged nobody account is required."
command -v runuser >/dev/null 2>&1 || fail "runuser is required."
for suffix in conf description packages preseed; do
  [[ -s "$PROFILE_DIR/chromiumlinux-server.$suffix" ]] || fail "Missing server profile: $suffix"
done
[[ -s "$PACKAGE_ROOT/DEBIAN/control" ]] || fail "Missing Debian package control."
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends simple-cdd debian-cd xorriso isolinux syslinux-utils dpkg-dev distro-info-data ca-certificates
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/profiles" "$WORK/local-packages" "$WORK/home" "$OUT"
cp "$PROFILE_DIR"/chromiumlinux-server.* "$WORK/profiles/"
cp -a "$PACKAGE_ROOT" "$WORK/package-root"
sed -i "s/^Version: .*/Version: $PACKAGE_VERSION/" "$WORK/package-root/DEBIAN/control"
chmod 0755 "$WORK/package-root/DEBIAN/postinst"
find "$WORK/package-root/usr/sbin" "$WORK/package-root/usr/libexec" -type f -exec chmod 0755 {} +
chmod 0755 "$WORK/package-root/usr/lib/chromiumlinux-server/dashboard.py"
dpkg-deb --build --root-owner-group "$WORK/package-root" "$WORK/local-packages/chromiumlinux-server-tools_${PACKAGE_VERSION}_all.deb"
cat > "$WORK/simple-cdd.conf" <<CONF
profiles="chromiumlinux-server"
auto_profiles="chromiumlinux-server"
server="deb.debian.org"
debian_mirror="https://deb.debian.org/debian/"
mirror_components="main contrib non-free-firmware"
local_packages="$WORK/local-packages"
locale="es_CL.UTF-8"
CONF
# Simple-CDD intentionally refuses to run as root. Keep package preparation
# privileged, then hand the complete disposable build tree to an unprivileged
# account for the actual installer/ISO build.
chown -R nobody:nogroup "$WORK"
chmod 0755 "$WORK"
runuser -u nobody -- env HOME="$WORK/home" USER=nobody LOGNAME=nobody \
  bash -c 'cd "$1" && build-simple-cdd --conf simple-cdd.conf --dist trixie --profiles chromiumlinux-server --locale es_CL.UTF-8 --keyboard latam --keyring /usr/share/keyrings/debian-archive-keyring.gpg' _ "$WORK"
shopt -s nullglob
images=("$WORK"/images/*.iso)
(("${#images[@]}" > 0)) || fail "Simple-CDD did not produce an ISO."
filename="ChromiumLinux-Server-13-amd64.iso"
cp -v "${images[0]}" "$OUT/$filename"
bytes="$(stat -c '%s' "$OUT/$filename")"
(( bytes >= 100*1024*1024 && bytes < 1024*1024*1024 )) || fail "Unexpected ISO size: $((bytes/1024/1024)) MiB."
(cd "$OUT" && sha256sum "$filename" > "$filename.sha256")
echo "Built $OUT/$filename"
