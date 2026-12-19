#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
THEME="$ROOT/theme"
PLASMOID="$ROOT/plasma/org.chromiumlinux.shelf"
if [[ "$EUID" -eq 0 ]]; then
  echo "Run this script as your desktop user, not with sudo." >&2
  exit 1
fi
for cmd in plasma-apply-colorscheme kbuildsycoca6 qdbus6 xdg-settings; do
  command -v "$cmd" >/dev/null || { echo "Missing command: $cmd" >&2; exit 1; }
done
PLASMA5SUPPORT_PACKAGE="qml6-module-org-kde-plasma-plasma5support"
if ! dpkg-query -W -f='${Status}' "$PLASMA5SUPPORT_PACKAGE" 2>/dev/null | grep -q "install ok installed"; then
  echo "Installing the QML compatibility module required by ChromiumLinux Shelf..."
  sudo apt-get update
  sudo apt-get install -y "$PLASMA5SUPPORT_PACKAGE"
fi
mkdir -p "$HOME/.local/share/color-schemes" "$HOME/.local/share/icons" \
  "$HOME/.local/share/plasma/plasmoids" "$HOME/.local/share/wallpapers/ChromiumLinux"
install -m 0644 "$THEME/ChromiumLinux.colors" "$HOME/.local/share/color-schemes/ChromiumLinux.colors"
rm -rf "$HOME/.local/share/icons/ChromiumLinux"
cp -a "$THEME/icons/ChromiumLinux" "$HOME/.local/share/icons/"
rm -rf "$HOME/.local/share/plasma/plasmoids/org.chromiumlinux.shelf"
cp -a "$PLASMOID" "$HOME/.local/share/plasma/plasmoids/"
install -m 0644 "$THEME/wallpaper.svg" "$HOME/.local/share/wallpapers/ChromiumLinux/wallpaper.svg"
plasma-apply-colorscheme ChromiumLinux
kwriteconfig6 --file kdeglobals --group Icons --key Theme ChromiumLinux
kbuildsycoca6 --noincremental
xdg-settings set default-web-browser chromium.desktop || true
WALLPAPER_URI="file://$HOME/.local/share/wallpapers/ChromiumLinux/wallpaper.svg"
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
  var d = allDesktops[i];
  d.wallpaperPlugin = 'org.kde.image';
  d.currentConfigGroup = ['Wallpaper', 'org.kde.image', 'General'];
  d.writeConfig('Image', '$WALLPAPER_URI');
}

// Rebuild the panel layout from scratch. Keeping Debian's original panel was
// the cause of the duplicated bottom bars on freshly installed desktops.
var oldPanels = panels();
for (var p = oldPanels.length - 1; p >= 0; p--) {
  oldPanels[p].remove();
}

var shelfPanel = new Panel;
shelfPanel.location = 'bottom';
shelfPanel.height = 64;
shelfPanel.lengthMode = 'fill';
shelfPanel.floating = true;

// ChromeOS-inspired layout: app menu at the left, centered app shelf,
// and status/clock widgets at the right. Do not add a second task manager.
shelfPanel.addWidget('org.kde.plasma.kickoff');
shelfPanel.addWidget('org.kde.plasma.panelspacer');
shelfPanel.addWidget('org.chromiumlinux.shelf');
shelfPanel.addWidget('org.kde.plasma.panelspacer');
shelfPanel.addWidget('org.kde.plasma.systemtray');
shelfPanel.addWidget('org.kde.plasma.digitalclock');
"
echo "ChromiumLinux icon theme enabled: ChromiumLinux."
echo "ChromiumLinux Desktop V3 applied: one rebuilt ChromeOS-inspired panel."
echo "The previous Plasma panels were removed to prevent duplicate bars."
echo "Log out and back in if Plasma does not refresh the panel."
