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

qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
var current = panels();
if (current.length === 0) {
  var p = new Panel;
  p.location = "bottom";
  p.height = 52;
  p.addWidget("org.chromiumlinux.shelf");
  p.addWidget("org.kde.plasma.pager");
  p.addWidget("org.kde.plasma.taskmanager");
  p.addWidget("org.kde.plasma.systemtray");
  p.addWidget("org.kde.plasma.digitalclock");
}
'

echo "ChromiumLinux desktop theme and bottom shelf installed."
echo "If Plasma does not load the new shelf immediately, log out and back in."
