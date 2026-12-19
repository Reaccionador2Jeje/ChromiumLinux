#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
THEME="$ROOT/theme"
if [[ "$EUID" -eq 0 ]]; then
  echo "Run this script as your desktop user, not with sudo." >&2
  exit 1
fi
for cmd in plasma-apply-colorscheme lookandfeeltool kbuildsycoca6 qdbus6 xdg-settings kwriteconfig6; do
  command -v "$cmd" >/dev/null || { echo "Missing command: $cmd" >&2; exit 1; }
done

mkdir -p "$HOME/.local/share/color-schemes" "$HOME/.local/share/icons" \
  "$HOME/.local/share/wallpapers/ChromiumLinux"
# Remove the obsolete custom applet from earlier builds; the native Plasma taskbar replaces it.
rm -rf "$HOME/.local/share/plasma/plasmoids/org.chromiumlinux.shelf"
install -m 0644 "$THEME/ChromiumLinux.colors" "$HOME/.local/share/color-schemes/ChromiumLinux.colors"
rm -rf "$HOME/.local/share/icons/ChromiumLinux"
cp -a "$THEME/icons/ChromiumLinux" "$HOME/.local/share/icons/"
install -m 0644 "$THEME/wallpaper.svg" "$HOME/.local/share/wallpapers/ChromiumLinux/wallpaper.svg"

lookandfeeltool -a org.kde.breeze.desktop
plasma-apply-colorscheme ChromiumLinux
kwriteconfig6 --file kdeglobals --group Icons --key Theme ChromiumLinux
kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Breeze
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

// Rebuild ChromiumLinux's ChromeOS-inspired panel. The native Plasma task
// manager provides real launchers, running-app indicators and right-click pinning.
var oldPanels = panels();
for (var p = oldPanels.length - 1; p >= 0; p--) {
  oldPanels[p].remove();
}

var shelfPanel = new Panel;
shelfPanel.location = 'bottom';
shelfPanel.height = 64;
shelfPanel.lengthMode = 'fill';
shelfPanel.floating = true;

shelfPanel.addWidget('org.kde.plasma.kickoff');
shelfPanel.addWidget('org.kde.plasma.panelspacer');
var taskManager = shelfPanel.addWidget('org.kde.plasma.icontasks');
taskManager.currentConfigGroup = ['General'];
taskManager.writeConfig('launchers',
  'applications:chromium.desktop,applications:org.kde.dolphin.desktop,applications:org.kde.konsole.desktop,applications:org.kde.discover.desktop,applications:systemsettings.desktop');
taskManager.writeConfig('showOnlyCurrentScreen', false);
taskManager.writeConfig('separateLaunchers', true);
taskManager.reloadConfig();
shelfPanel.addWidget('org.kde.plasma.panelspacer');
shelfPanel.addWidget('org.kde.plasma.systemtray');
shelfPanel.addWidget('org.kde.plasma.digitalclock');
"
echo "ChromiumLinux icon theme enabled."
echo "ChromiumLinux Desktop V4 applied: native task manager with pinned core apps."
echo "Right-click an app icon in the panel and choose 'Keep in Task Manager' to pin it."
echo "Log out and back in if Plasma does not refresh the panel."
