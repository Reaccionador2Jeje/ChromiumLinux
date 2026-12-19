#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ "$EUID" -ne 0 ]]; then
  echo "Run with sudo: sudo bash scripts/install-desktop.sh"
  exit 1
fi
. /etc/os-release
[[ "$ID" == debian && "${VERSION_CODENAME:-}" == trixie ]] || {
  echo "ChromiumLinux targets Debian 13 Trixie."
  exit 1
}
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  plymouth sddm qml6-module-qtquick qml6-module-qtquick-controls qml6-module-qtquick-layouts \
  plasma-workspace plasma-desktop plasma-nm systemsettings dolphin konsole ark \
  chromium plasma-discover kdialog xdg-desktop-portal-kde fonts-noto fonts-noto-color-emoji \
  papirus-icon-theme breeze-gtk-theme breeze-cursor-theme qdbus-qt6 xdg-utils \
  python3 python3-gi gir1.2-gtk-3.0 desktop-file-utils curl ca-certificates tar pkexec polkit-kde-agent-1
install -Dm0755 "$ROOT/desktop/launcher/chromiumlinux-launcher" /usr/bin/chromiumlinux-launcher
install -Dm0644 "$ROOT/desktop/launcher/chromiumlinux-launcher.desktop" /usr/share/applications/chromiumlinux-launcher.desktop
install -Dm0644 "$ROOT/desktop/launcher/chromium-desktop.desktop" /usr/share/applications/chromium-desktop.desktop
install -Dm0755 "$ROOT/desktop/launcher/chromiumlinux-updater" /usr/bin/chromiumlinux-updater
install -Dm0755 "$ROOT/packaging/chromiumlinux-desktop/usr/lib/chromiumlinux/chromiumlinux-updater-backend" /usr/lib/chromiumlinux/chromiumlinux-updater-backend
install -Dm0644 "$ROOT/desktop/launcher/chromiumlinux-updater.desktop" /usr/share/applications/chromiumlinux-updater.desktop
install -Dm0644 "$ROOT/packaging/chromiumlinux-desktop/usr/share/sddm/themes/chromiumlinux/theme.conf" /usr/share/sddm/themes/chromiumlinux/theme.conf
install -Dm0644 "$ROOT/packaging/chromiumlinux-desktop/usr/share/sddm/themes/chromiumlinux/Main.qml" /usr/share/sddm/themes/chromiumlinux/Main.qml
install -Dm0644 "$ROOT/packaging/chromiumlinux-desktop/etc/sddm.conf.d/10-chromiumlinux.conf" /etc/sddm.conf.d/10-chromiumlinux.conf
install -Dm0644 "$ROOT/packaging/chromiumlinux-desktop/usr/share/plymouth/themes/chromiumlinux/chromiumlinux.plymouth" /usr/share/plymouth/themes/chromiumlinux/chromiumlinux.plymouth
install -Dm0644 "$ROOT/packaging/chromiumlinux-desktop/usr/share/plymouth/themes/chromiumlinux/chromiumlinux.script" /usr/share/plymouth/themes/chromiumlinux/chromiumlinux.script
install -Dm0644 "$ROOT/packaging/chromiumlinux-desktop/etc/default/grub.d/99-chromiumlinux.cfg" /etc/default/grub.d/99-chromiumlinux.cfg
if command -v plymouth-set-default-theme >/dev/null 2>&1; then plymouth-set-default-theme chromiumlinux; fi
if command -v update-initramfs >/dev/null 2>&1; then update-initramfs -u; fi
if command -v update-grub >/dev/null 2>&1; then update-grub; fi
install -Dm0644 "$ROOT/packaging/chromiumlinux-desktop/etc/xdg/autostart/chromiumlinux-desktop.desktop" /etc/xdg/autostart/chromiumlinux-desktop.desktop
desktop-file-validate /usr/share/applications/chromiumlinux-launcher.desktop /usr/share/applications/chromium-desktop.desktop /usr/share/applications/chromiumlinux-updater.desktop
update-desktop-database /usr/share/applications
echo "ChromiumLinux Desktop installed without the Plasma5Support compatibility module."
echo "As your normal desktop user, run: bash scripts/apply-desktop.sh"
