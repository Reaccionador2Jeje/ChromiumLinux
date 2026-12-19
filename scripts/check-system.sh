#!/usr/bin/env bash
set -Eeuo pipefail

echo "== ChromiumLinux system check =="

if [[ ! -r /etc/os-release ]]; then
  echo "ERROR: /etc/os-release is unavailable." >&2
  exit 1
fi

. /etc/os-release
printf 'OS: %s\n' "${PRETTY_NAME:-unknown}"
printf 'Architecture: %s\n' "$(dpkg --print-architecture 2>/dev/null || uname -m)"
printf 'Kernel: %s\n' "$(uname -r)"
printf 'Desktop: %s\n' "${XDG_CURRENT_DESKTOP:-not detected}"
printf 'Session: %s\n' "${XDG_SESSION_TYPE:-not detected}"

if command -v lscpu >/dev/null 2>&1; then
  lscpu | awk -F: '/Model name/ {gsub(/^[ \t]+/, "", $2); print "CPU: " $2; exit}'
fi

if command -v free >/dev/null 2>&1; then
  free -h | awk '/^Mem:/ {print "RAM: " $2 " total, " $7 " available"}'
fi

if command -v lspci >/dev/null 2>&1; then
  echo
  echo "== Graphics and network devices =="
  lspci -nn | grep -Ei 'VGA|3D controller|Display controller|Network controller|Ethernet controller' || true
fi

echo
echo "== Desktop tools =="
for tool in chromium chromium-browser kwriteconfig6 kreadconfig6; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf '%-20s %s\n' "$tool" "available"
  else
    printf '%-20s %s\n' "$tool" "not installed"
  fi
done

if [[ "${ID:-}" != "debian" ]]; then
  echo
  echo "WARNING: ChromiumLinux development currently targets Debian 13."
elif [[ "${VERSION_CODENAME:-}" != "trixie" ]]; then
  echo
  echo "WARNING: This project currently targets Debian 13 (trixie)."
fi

echo
echo "System check complete. No system settings were changed."
