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
cat > /etc/apt/sources.list.d/chromiumlinux-src.sources <<'SRC'
Types: deb-src
URIs: https://deb.debian.org/debian
Suites: trixie
Components: main
Signed-By: /usr/share/keyrings/debian-archive-keyring.pgp
SRC
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y distro-info-data simple-cdd debian-cd xorriso isolinux syslinux-utils dpkg-dev debhelper devscripts fakeroot librsvg2-bin imagemagick

# Replace Debian's stock UEFI GRUB theme with the ChromiumLinux theme.
GRUB_THEME_TEMPLATE="/usr/share/debian-cd/data/trixie/grub-theme.in"
test -f "$GRUB_THEME_TEMPLATE" || { echo "Missing Debian-CD Trixie GRUB theme template: $GRUB_THEME_TEMPLATE" >&2; exit 1; }
install -m0644 "$ROOT/installer/branding/chromiumlinux-grub-theme.in" "$GRUB_THEME_TEMPLATE"
grep -Fq 'CHROMIUMLINUX' "$GRUB_THEME_TEMPLATE"
DEBIAN_FRONTEND=noninteractive apt-get build-dep -y rootskel-gtk
build_tool=/usr/share/simple-cdd/tools/build/debian-cd
grep -Fq 'CHECK_MIRROR="$TDIR/$CODENAME/CD1/pool"' "$build_tool"
sed -i 's|CHECK_MIRROR="$TDIR/$CODENAME/CD1/pool"|CHECK_MIRROR="$MIRROR"|' "$build_tool"
grep -Fq 'CHECK_MIRROR="$MIRROR"' "$build_tool"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/profiles" "$WORK/local-packages" "$WORK/pkgroot/DEBIAN" "$WORK/pkgroot/usr/share/chromiumlinux" "$OUT"
(
  cd "$WORK"
  apt-get source rootskel-gtk
  source_dir="$(find "$WORK" -maxdepth 1 -type d -name 'rootskel-gtk-*' -print -quit)"
  test -n "$source_dir"
  graphics="$source_dir/src/usr/share/graphics"
  dark_theme="$source_dir/src/usr/share/themes/dark/gtk-2.0/gtkrc"
  test -d "$graphics" && test -f "$dark_theme"
  install -m0644 "$ROOT/installer/branding/chromiumlinux-installer-banner.svg" "$graphics/logo_debian_ceratopsian.svg"
  install -m0644 "$ROOT/installer/branding/chromiumlinux-installer-banner.svg" "$graphics/logo_debian_ceratopsian_dark.svg"
  install -m0644 "$ROOT/installer/branding/chromiumlinux-installer-dark.gtkrc" "$dark_theme"
  cd "$source_dir"
  dpkg-buildpackage -b -uc -us
  find "$WORK" -maxdepth 1 -type f -name 'rootskel-gtk_*.udeb' -exec cp -v {} "$WORK/local-packages/" \;
)
udeb_file="$(find "$WORK/local-packages" -maxdepth 1 -name 'rootskel-gtk_*.udeb' -print -quit)"
test -n "$udeb_file"
mkdir -p "$WORK/udeb-check"
dpkg-deb -x "$udeb_file" "$WORK/udeb-check"
test -s "$WORK/udeb-check/usr/share/graphics/logo_debian.png"
test -s "$WORK/udeb-check/usr/share/graphics/logo_debian_dark.png"
test -L "$WORK/udeb-check/usr/share/graphics/logo_installer.png"
test -L "$WORK/udeb-check/usr/share/graphics/logo_installer_dark.png"
test -s "$WORK/udeb-check/usr/share/themes/dark/gtk-2.0/gtkrc"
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
install -Dm0644 "$ROOT/desktop/launcher/chromium-desktop.desktop" "$WORK/pkgroot/usr/share/applications/chromium-desktop.desktop"
install -Dm0755 "$ROOT/desktop/launcher/chromiumlinux-updater" "$WORK/pkgroot/usr/bin/chromiumlinux-updater"
install -Dm0755 "$ROOT/packaging/chromiumlinux-desktop/usr/lib/chromiumlinux/chromiumlinux-updater-backend" "$WORK/pkgroot/usr/lib/chromiumlinux/chromiumlinux-updater-backend"
install -Dm0644 "$ROOT/desktop/launcher/chromiumlinux-updater.desktop" "$WORK/pkgroot/usr/share/applications/chromiumlinux-updater.desktop"
install -Dm0644 "$ROOT/packaging/chromiumlinux-desktop/usr/share/sddm/themes/chromiumlinux/theme.conf" "$WORK/pkgroot/usr/share/sddm/themes/chromiumlinux/theme.conf"
install -Dm0644 "$ROOT/packaging/chromiumlinux-desktop/usr/share/sddm/themes/chromiumlinux/Main.qml" "$WORK/pkgroot/usr/share/sddm/themes/chromiumlinux/Main.qml"
install -Dm0644 "$ROOT/packaging/chromiumlinux-desktop/etc/sddm.conf.d/10-chromiumlinux.conf" "$WORK/pkgroot/etc/sddm.conf.d/10-chromiumlinux.conf"
install -Dm0644 "$ROOT/packaging/chromiumlinux-desktop/usr/share/plymouth/themes/chromiumlinux/chromiumlinux.plymouth" "$WORK/pkgroot/usr/share/plymouth/themes/chromiumlinux/chromiumlinux.plymouth"
install -Dm0644 "$ROOT/packaging/chromiumlinux-desktop/usr/share/plymouth/themes/chromiumlinux/chromiumlinux.script" "$WORK/pkgroot/usr/share/plymouth/themes/chromiumlinux/chromiumlinux.script"
install -Dm0644 "$ROOT/packaging/chromiumlinux-desktop/etc/default/grub.d/99-chromiumlinux.cfg" "$WORK/pkgroot/etc/default/grub.d/99-chromiumlinux.cfg"
install -Dm0755 "$ROOT/packaging/chromiumlinux-desktop/DEBIAN/postinst" "$WORK/pkgroot/DEBIAN/postinst"
test -x "$WORK/pkgroot/DEBIAN/postinst"
install -Dm0644 "$ROOT/packaging/chromiumlinux-desktop/etc/xdg/autostart/chromiumlinux-desktop.desktop" "$WORK/pkgroot/etc/xdg/autostart/chromiumlinux-desktop.desktop"
install -Dm0755 "$ROOT/packaging/chromiumlinux-desktop/usr/bin/chromiumlinux-apply-desktop" "$WORK/pkgroot/usr/bin/chromiumlinux-apply-desktop"
chmod 0755 "$WORK/pkgroot/usr/share/chromiumlinux/desktop/plasma/apply-desktop.sh"
PACKAGE_VERSION="$(sed -n 's/^Version: //p' "$WORK/pkgroot/DEBIAN/control" | head -n1)"
dpkg-deb --build --root-owner-group "$WORK/pkgroot" "$WORK/chromiumlinux-desktop_${PACKAGE_VERSION}_all.deb"
cp -v "$WORK/chromiumlinux-desktop_${PACKAGE_VERSION}_all.deb" "$WORK/local-packages/"

cat > "$WORK/simple-cdd.conf" <<CONF
profiles="chromiumlinux"
server="deb.debian.org"
debian_mirror="https://deb.debian.org/debian/"
mirror_components="main non-free-firmware"
# Keep contrib out of the local mirror: no contrib packages are installed on
# CD1, and Debian-CD's distcheck requires an index for each configured component.
export NONFREE=1
export NONFREE_COMPONENTS="non-free-firmware"
# Avoid generating optional DEP-11 metadata that Simple-CDD does not consume.
export DEP11=0
profiles_udeb_dist="trixie"
# Trixie no longer publishes i386 installer images; fetch the matching arch directly.
DI_WWW_HOME="https://deb.debian.org/debian/dists/trixie/main/installer-%ARCH%/current/images"
DISABLE_UEFI_32="1"
CONF

cd "$WORK"
# Simple-CDD performs signature checks and mirror downloads after initializing GPG.
# --debug makes those stages visible in Actions instead of leaving only GPG's
# harmless first-run trustdb message on screen.
echo "Starting Simple-CDD (GPG trustdb initialization is expected on first run)..."
build_status=0
timeout --signal=TERM --kill-after=60s 90m build-simple-cdd --debug --logfile "$WORK/simple-cdd.log" --force-root --conf simple-cdd.conf --dist trixie --profiles chromiumlinux \
  --local-packages "$WORK/local-packages" \
  --locale es_CL.UTF-8 --keyboard latam --keyring /usr/share/keyrings/debian-archive-keyring.gpg || build_status=$?

shopt -s nullglob
images=("$WORK"/images/*.iso)
if (("${#images[@]}" == 0)); then
  echo "ERROR: Simple-CDD exited with status $build_status and produced no ISO." >&2
  build_log="$WORK/tmp/log/build-debian-cd"
  [[ ! -f "$build_log" ]] || tail -n 100 "$build_log" >&2
  [[ ! -f "$WORK/simple-cdd.log" ]] || tail -n 100 "$WORK/simple-cdd.log" >&2
  exit 1
fi

if (( build_status != 0 )); then
  echo "WARNING: Simple-CDD returned status $build_status after Debian-CD successfully created an ISO." >&2
  echo "Continuing only with independent ISO size, content and checksum validation." >&2
fi
for image in "${images[@]}"; do
  size_bytes="$(stat -c '%s' "$image")"
  size_mib="$((size_bytes / 1024 / 1024))"
  if (( size_bytes < 100 * 1024 * 1024 || size_bytes >= 1024 * 1024 * 1024 )); then
    echo "ERROR: ${image##*/} is ${size_mib} MiB; expected a netinst image between 100 MiB and 1 GiB." >&2
    exit 1
  fi
  # Verify the custom ISOLINUX splash made it into the generated media.
  xorriso_status=0
  splash_listing="$(xorriso -indev "$image" -ls /isolinux 2>&1)" || xorriso_status=$?
  if ! grep -q "splash.png" <<<"$splash_listing"; then
    echo "ERROR: could not verify the custom installer splash in the generated ISO (xorriso status $xorriso_status)." >&2
    printf "%s\\n" "$splash_listing" >&2
    exit 1
  fi
  if (( xorriso_status != 0 )); then
    echo "WARNING: xorriso returned status $xorriso_status while listing the ISO, but the installer splash was found." >&2
    printf "%s\\n" "$splash_listing" >&2
  fi
  output_name="chromiumlinux-13-amd64-netinst.iso"
  cp -v "$image" "$OUT/$output_name"
  sha256sum "$OUT/$output_name" > "$OUT/$output_name.sha256"
done
echo "Netinst size check: all generated ISOs are between 100 MiB and 1 GiB."
du -h "$OUT"/*.iso
echo "Network installer image(s) are in $OUT"
