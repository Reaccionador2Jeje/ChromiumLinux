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
  "$HOME/.local/share/wallpapers/ChromiumLinux" "$HOME/.local/share/plasma/desktoptheme" "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"
# Remove the obsolete custom applet from earlier builds; the native Plasma taskbar replaces it.
rm -rf "$HOME/.local/share/plasma/plasmoids/org.chromiumlinux.shelf"
install -m 0644 "$THEME/ChromiumLinux.colors" "$HOME/.local/share/color-schemes/ChromiumLinux.colors"
rm -rf "$HOME/.local/share/icons/ChromiumLinux"
cp -a "$THEME/icons/ChromiumLinux" "$HOME/.local/share/icons/"
install -m 0644 "$THEME/wallpaper.svg" "$HOME/.local/share/wallpapers/ChromiumLinux/wallpaper.svg"

lookandfeeltool -a org.kde.breeze.desktop
rm -rf "$HOME/.local/share/plasma/desktoptheme/ChromiumLinux"
cp -a "$THEME/plasma/ChromiumLinux" "$HOME/.local/share/plasma/desktoptheme/"
kwriteconfig6 --file plasmarc --group Theme --key name ChromiumLinux
plasma-apply-colorscheme ChromiumLinux
kwriteconfig6 --file kdeglobals --group Icons --key Theme ChromiumLinux
kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Breeze
kwriteconfig6 --file kdeglobals --group General --key font "Noto Sans,10,-1,5,50,0,0,0,0,0"
kwriteconfig6 --file kdeglobals --group General --key fixed "Noto Sans Mono,10,-1,5,50,0,0,0,0,0"
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.breeze
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme Breeze
kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme breeze_cursors
for gtkconf in "$HOME/.config/gtk-3.0/settings.ini" "$HOME/.config/gtk-4.0/settings.ini"; do
  kwriteconfig6 --file "$gtkconf" --group Settings --key gtk-theme-name Breeze
  kwriteconfig6 --file "$gtkconf" --group Settings --key gtk-icon-theme-name ChromiumLinux
  kwriteconfig6 --file "$gtkconf" --group Settings --key gtk-font-name "Noto Sans 10"
  kwriteconfig6 --file "$gtkconf" --group Settings --key gtk-cursor-theme-name breeze_cursors
done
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
shelfPanel.height = 72;
shelfPanel.lengthMode = 'fill';
shelfPanel.floating = true;

// ChromeOS-style shelf: app drawer is a first-class pinned launcher.
shelfPanel.addWidget('org.kde.plasma.panelspacer');
var taskManager = shelfPanel.addWidget('org.kde.plasma.icontasks');
taskManager.currentConfigGroup = ['General'];
taskManager.writeConfig('launchers',
  'applications:chromiumlinux-launcher.desktop,applications:chromium-desktop.desktop,applications:org.kde.dolphin.desktop,applications:org.kde.konsole.desktop,applications:org.kde.discover.desktop,applications:systemsettings.desktop,applications:chromiumlinux-updater.desktop');
taskManager.writeConfig('iconSize', 48);
taskManager.writeConfig('showOnlyCurrentScreen', false);
taskManager.writeConfig('separateLaunchers', true);
taskManager.reloadConfig();
shelfPanel.addWidget('org.kde.plasma.panelspacer');
shelfPanel.addWidget('org.kde.plasma.systemtray');
shelfPanel.addWidget('org.kde.plasma.digitalclock');
"
echo "ChromiumLinux Plasma style, icon theme, GTK and KWin visual settings enabled."
echo "ChromiumLinux Desktop V7 applied: centered ChromeOS-style shelf, full-screen app launcher, icons and wallpaper."
echo "Right-click an app icon in the panel and choose 'Keep in Task Manager' to pin it."
echo "Log out and back in if Plasma does not refresh the panel."
