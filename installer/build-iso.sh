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
DEBIAN_FRONTEND=noninteractive apt-get install -y distro-info-data simple-cdd debian-cd xorriso isolinux syslinux-utils dpkg-dev librsvg2-bin imagemagick
build_tool=/usr/share/simple-cdd/tools/build/debian-cd
grep -Fq 'CHECK_MIRROR="$TDIR/$CODENAME/CD1/pool"' "$build_tool"
sed -i 's|CHECK_MIRROR="$TDIR/$CODENAME/CD1/pool"|CHECK_MIRROR="$MIRROR"|' "$build_tool"
grep -Fq 'CHECK_MIRROR="$MIRROR"' "$build_tool"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/profiles" "$WORK/pkgroot/DEBIAN" "$WORK/pkgroot/usr/share/chromiumlinux" "$OUT"
rsvg-convert --width 640 --height 480 --output "$WORK/chromiumlinux-splash.png" "$ROOT/installer/branding/chromiumlinux-splash.svg"
convert "$WORK/chromiumlinux-splash.png" -colors 16 -depth 4 "PNG8:$WORK/chromiumlinux-splash-indexed.png"
mv "$WORK/chromiumlinux-splash-indexed.png" "$WORK/chromiumlinux-splash.png"
test -s "$WORK/chromiumlinux-splash.png"
# Apply documented debian-cd overrides through Simple-CDD.
export SPLASHPNG="$WORK/chromiumlinux-splash.png"
export DISKINFO="ChromiumLinux 13 amd64 Network Installer"
cp "$ROOT"/installer/simple-cdd/profiles/chromiumlinux.* "$WORK/profiles/"
cp "$ROOT/packaging/chromiumlinux-desktop/DEBIAN/control" "$WORK/pkgroot/DEBIAN/control"
cp -a "$ROOT/desktop" "$ROOT/theme" "$ROOT/plasma" "$WORK/pkgroot/usr/share/chromiumlinux/"
install -Dm0755 "$ROOT/desktop/launcher/chromiumlinux-launcher" "$WORK/pkgroot/usr/bin/chromiumlinux-launcher"
install -Dm0644 "$ROOT/desktop/launcher/chromiumlinux-launcher.desktop" "$WORK/pkgroot/usr/share/applications/chromiumlinux-launcher.desktop"
install -Dm0755 "$ROOT/packaging/chromiumlinux-desktop/usr/bin/chromiumlinux-apply-desktop" "$WORK/pkgroot/usr/bin/chromiumlinux-apply-desktop"
chmod 0755 "$WORK/pkgroot/usr/share/chromiumlinux/desktop/plasma/apply-desktop.sh"
PACKAGE_VERSION="$(sed -n 's/^Version: //p' "$WORK/pkgroot/DEBIAN/control" | head -n1)"
dpkg-deb --build --root-owner-group "$WORK/pkgroot" "$WORK/chromiumlinux-desktop_${PACKAGE_VERSION}_all.deb"

cat > "$WORK/simple-cdd.conf" <<CONF
profiles="chromiumlinux"
server="deb.debian.org"
debian_mirror="https://deb.debian.org/debian/"
mirror_components="main contrib non-free-firmware"
profiles_udeb_dist="trixie"
# Trixie no longer publishes i386 installer images; fetch the matching arch directly.
DI_WWW_HOME="https://deb.debian.org/debian/dists/trixie/main/installer-%ARCH%/current/images"
DISABLE_UEFI_32="1"
CONF

cd "$WORK"
if ! build-simple-cdd --logfile "$WORK/simple-cdd.log" --force-root --conf simple-cdd.conf --dist trixie --profiles chromiumlinux \
  --local-packages "$WORK/chromiumlinux-desktop_${PACKAGE_VERSION}_all.deb" \
  --locale es_CL.UTF-8 --keyboard latam --keyring /usr/share/keyrings/debian-archive-keyring.gpg; then
  build_log="$WORK/tmp/log/build-debian-cd"
  if [[ -f "$build_log" ]]; then
    echo "Last 80 lines of the Debian-CD build log:" >&2
    tail -n 80 "$build_log" >&2
  fi
  if [[ -f "$WORK/simple-cdd.log" ]]; then
    echo "Last 80 lines of the Simple-CDD log:" >&2
    tail -n 80 "$WORK/simple-cdd.log" >&2
  fi
  exit 1
fi

shopt -s nullglob
images=("$WORK"/images/*.iso)
if (("${#images[@]}" == 0)); then
  echo "Simple-CDD did not produce an ISO. Inspect the build log above." >&2
  exit 1
fi
for image in "${images[@]}"; do
  size_bytes="$(stat -c '%s' "$image")"
  size_mib="$((size_bytes / 1024 / 1024))"
  if (( size_bytes < 100 * 1024 * 1024 || size_bytes >= 1024 * 1024 * 1024 )); then
    echo "ERROR: ${image##*/} is ${size_mib} MiB; expected a netinst image between 100 MiB and 1 GiB." >&2
    exit 1
  fi
  # Verify the custom ISOLINUX splash made it into the generated media.
  splash_listing="$(xorriso -indev "$image" -find / -name splash.png -print 2>&1)"
  if ! grep -q "splash.png" <<<"$splash_listing"; then
    echo "ERROR: custom installer splash is missing from the generated ISO." >&2
    printf "%s\\n" "$splash_listing" >&2
    exit 1
  fi
  output_name="chromiumlinux-13-amd64-netinst.iso"
  cp -v "$image" "$OUT/$output_name"
  sha256sum "$OUT/$output_name" > "$OUT/$output_name.sha256"
done
echo "Netinst size check: all generated ISOs are between 100 MiB and 1 GiB."
du -h "$OUT"/*.iso
echo "Network installer image(s) are in $OUT"
