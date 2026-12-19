#!/usr/bin/env bash
set -Eeuo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run this script with sudo: sudo bash scripts/install-packages.sh" >&2
  exit 1
fi

if [[ ! -r /etc/os-release ]]; then
  echo "ERROR: Cannot identify the operating system." >&2
  exit 1
fi

. /etc/os-release
if [[ "${ID:-}" != "debian" || "${VERSION_CODENAME:-}" != "trixie" ]]; then
  echo "ERROR: This installer targets Debian 13 (trixie)." >&2
  echo "Detected: ${PRETTY_NAME:-unknown}" >&2
  exit 1
fi

if [[ -z "${DE:-}${XDG_CURRENT_DESKTOP:-}" ]]; then
  echo "WARNING: KDE Plasma was not detected in this session."
  echo "The packages can still be installed, but this project targets KDE Plasma."
fi

packages=(
  chromium
  dolphin
  konsole
  ark
  plasma-workspace
  plasma-nm
  systemsettings
  xdg-desktop-portal-kde
  fonts-noto
  fonts-noto-color-emoji
  papirus-icon-theme
  breeze-gtk-theme
)

echo "The following Debian packages will be installed:"
printf '  - %s\n' "${packages[@]}"
echo
echo "This script does not format disks, change partitions, modify bootloaders, or remove packages."

if [[ "${CHROMIUMLINUX_ASSUME_YES:-0}" != "1" ]]; then
  read -r -p "Continue with APT installation? [y/N] " answer
  case "$answer" in
    y|Y|yes|YES) ;;
    *) echo "Cancelled. No packages were installed."; exit 0 ;;
  esac
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install --no-install-recommends -y "${packages[@]}"

echo
echo "ChromiumLinux base packages installed."
echo "Log out and back in if newly installed KDE components are not visible."
