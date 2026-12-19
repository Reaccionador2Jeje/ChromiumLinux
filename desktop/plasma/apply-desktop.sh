#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
THEME="$ROOT/theme"
PLASMOID="$ROOT/plasma/org.chromiumlinux.shelf"

if [[ "${EUID}" -eq 0 ]]; then
  echo "Run this script as your desktop user, not with sudo." >&2
  exit 1
fi

for cmd in plasma-apply-colorscheme kbuildsycoca6 qdbus6; do
  command -v "$cmd" >/dev/null || { echo "Missing command: $cmd" >&2; exit 1; }
done

mkdir -p "$HOME/.local/share/color-schemes" "$HOME/.local/share/icons" "$HOME/.local/share/plasma/plasmoids"
install -m 0644 "$THEME/ChromiumLinux.colors" "$HOME/.local/share/color-schemes/ChromiumLinux.colors"
cp -a "$THEME/icons/ChromiumLinux" "$HOME/.local/share/icons/"
rm -rf "$HOME/.local/share/plasma/plasmoids/org.chromiumlinux.shelf"
cp -a "$PLASMOID" "$HOME/.local/share/plasma/plasmoids/"

plasma-apply-colorscheme ChromiumLinux
kbuildsycoca6 --noincremental

# Add a bottom panel only when one does not already exist. Plasma's scripting
# API is used instead of replacing the user's complete panel configuration.
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
var panels = panels();
if (panels.length === 0) {
  var p = new Panel;
  p.location = "bottom";
  p.height = 48;
  p.addWidget("org.kde.plasma.kickoff");
  p.addWidget("org.kde.plasma.pager");
  p.addWidget("org.kde.plasma.taskmanager");
  p.addWidget("org.kde.plasma.systemtray");
  p.addWidget("org.kde.plasma.digitalclock");
}
'

echo "ChromiumLinux desktop theme installed. Log out and back in if icons do not refresh."
