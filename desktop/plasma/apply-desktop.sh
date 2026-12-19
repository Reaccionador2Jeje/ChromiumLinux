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
mkdir -p "$HOME/.local/share/color-schemes" "$HOME/.local/share/icons" \
  "$HOME/.local/share/plasma/plasmoids" "$HOME/.local/share/wallpapers/ChromiumLinux"
install -m 0644 "$THEME/ChromiumLinux.colors" "$HOME/.local/share/color-schemes/ChromiumLinux.colors"
rm -rf "$HOME/.local/share/icons/ChromiumLinux"
cp -a "$THEME/icons/ChromiumLinux" "$HOME/.local/share/icons/"
rm -rf "$HOME/.local/share/plasma/plasmoids/org.chromiumlinux.shelf"
cp -a "$PLASMOID" "$HOME/.local/share/plasma/plasmoids/"
install -m 0644 "$THEME/wallpaper.svg" "$HOME/.local/share/wallpapers/ChromiumLinux/wallpaper.svg"
plasma-apply-colorscheme ChromiumLinux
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
var allPanels = panels();
var bottom = null;
for (var p = 0; p < allPanels.length; p++) {
  if (allPanels[p].location === 'bottom') { bottom = allPanels[p]; break; }
}
if (bottom === null) {
  bottom = new Panel;
  bottom.location = 'bottom';
  bottom.height = 58;
  bottom.lengthMode = 'fit';
}
function hasWidget(panel, widgetId) {
  var items = panel.widgets();
  for (var i = 0; i < items.length; i++) {
    if (items[i].type === widgetId) return true;
  }
  return false;
}
var wanted = [
  'org.kde.plasma.kickoff',
  'org.chromiumlinux.shelf',
  'org.kde.plasma.taskmanager',
  'org.kde.plasma.systemtray',
  'org.kde.plasma.digitalclock'
];
for (var w = 0; w < wanted.length; w++) {
  if (!hasWidget(bottom, wanted[w])) bottom.addWidget(wanted[w]);
}
"
echo "ChromiumLinux Desktop V2 applied."
echo "KDE Kickoff and System Tray provide the real app menu and quick settings."
echo "Log out and back in if Plasma does not refresh the panel."
