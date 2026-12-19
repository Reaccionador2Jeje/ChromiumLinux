#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
THEME="$ROOT/theme"
PLASMOID="$ROOT/plasma/org.chromiumlinux.shelf"

if [[ "${EUID}" -eq 0 ]]; then
  echo "Run this script as your desktop user, not with sudo." >&2
  exit 1
fi

for cmd in plasma-apply-colorscheme kbuildsycoca6 qdbus6 xdg-settings; do
  command -v "$cmd" >/dev/null || { echo "Missing command: $cmd" >&2; exit 1; }
done

mkdir -p "$HOME/.local/share/color-schemes" "$HOME/.local/share/icons" "$HOME/.local/share/plasma/plasmoids"
install -m 0644 "$THEME/ChromiumLinux.colors" "$HOME/.local/share/color-schemes/ChromiumLinux.colors"
rm -rf "$HOME/.local/share/icons/ChromiumLinux"
cp -a "$THEME/icons/ChromiumLinux" "$HOME/.local/share/icons/"
rm -rf "$HOME/.local/share/plasma/plasmoids/org.chromiumlinux.shelf"
cp -a "$PLASMOID" "$HOME/.local/share/plasma/plasmoids/"

plasma-apply-colorscheme ChromiumLinux
kbuildsycoca6 --noincremental
xdg-settings set default-web-browser chromium.desktop || true

WALLPAPER="$THEME/wallpaper.svg"
WALLPAPER_URI="file://$WALLPAPER"
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
  var d = allDesktops[i];
  d.wallpaperPlugin = 'org.kde.image';
  d.currentConfigGroup = ['Wallpaper', 'org.kde.image', 'General'];
  d.writeConfig('Image', '$WALLPAPER_URI');
}
var allPanels = panels();
var hasShelf = false;
var bottom = null;
for (var pIndex = 0; pIndex < allPanels.length; pIndex++) {
  var panel = allPanels[pIndex];
  if (panel.location === 'bottom' && bottom === null) bottom = panel;
  var widgets = panel.widgets();
  for (var wIndex = 0; wIndex < widgets.length; wIndex++) {
    if (widgets[wIndex].type === 'org.chromiumlinux.shelf') hasShelf = true;
  }
}
if (!hasShelf) {
  if (bottom === null) {
    bottom = new Panel;
    bottom.location = 'bottom';
    bottom.height = 54;
    bottom.lengthMode = 'fit';
    bottom.addWidget('org.chromiumlinux.shelf');
    bottom.addWidget('org.kde.plasma.taskmanager');
    bottom.addWidget('org.kde.plasma.systemtray');
    bottom.addWidget('org.kde.plasma.digitalclock');
  } else {
    bottom.addWidget('org.chromiumlinux.shelf');
  }
}
"

echo "ChromiumLinux desktop theme, wallpaper, and bottom shelf installed."
echo "Log out and back in if Plasma does not refresh the new applet."
