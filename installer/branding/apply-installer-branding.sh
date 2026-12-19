#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
ISO="${1:?Usage: apply-installer-branding.sh path/to/image.iso}"
ISO="$(realpath "$ISO")"
[[ -f "$ISO" ]] || { echo "ISO not found: $ISO" >&2; exit 1; }

for tool in xorriso cpio gzip; do
  command -v "$tool" >/dev/null 2>&1 || {
    echo "Missing required tool: $tool" >&2
    exit 1
  }
done

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
UNPACKED="$WORK/initrd"
NEW_INITRD="$WORK/initrd.gz"
OVERLAY="$WORK/overlay"
REBUILT="$WORK/rebuilt.iso"
mkdir -p "$OVERLAY"

echo "[ChromiumLinux] Extracting graphical Debian Installer initrd..."
xorriso -osirrox on -indev "$ISO" \
  -extract /install.amd/gtk/initrd.gz "$WORK/original-initrd.gz" >/dev/null
[[ -s "$WORK/original-initrd.gz" ]] || {
  echo "The ISO has no /install.amd/gtk/initrd.gz; refusing to publish an unbranded image." >&2
  exit 1
}

gzip -t "$WORK/original-initrd.gz"
gzip -dc "$WORK/original-initrd.gz" > "$UNPACKED"

echo "[ChromiumLinux] Installing the Debian 13 GTK banner assets..."
install -d "$OVERLAY/usr/share/graphics"
install -m 0644 "$ROOT/installer/branding/banner.svg" \
  "$OVERLAY/usr/share/graphics/logo_debian_ceratopsian.svg"
install -m 0644 "$ROOT/installer/branding/banner.svg" \
  "$OVERLAY/usr/share/graphics/logo_debian_ceratopsian_dark.svg"

echo "[ChromiumLinux] Applying GTK 2 installer colors..."
install -D -m 0644 "$ROOT/installer/branding/gtkrc" \
  "$OVERLAY/usr/share/themes/Clearlooks/gtk-2.0/gtkrc"

# Debian Installer initrds are gzip-compressed cpio archives. Append a second
# newc archive so the overlay wins when the initrd is unpacked at boot.
(
  cd "$OVERLAY"
  find usr -print0 | cpio --null --create --format=newc --owner=0:0
) >> "$UNPACKED"

gzip -9n -c "$UNPACKED" > "$NEW_INITRD"
gzip -t "$NEW_INITRD"

echo "[ChromiumLinux] Rebuilding ISO while replaying its boot metadata..."
xorriso -indev "$ISO" -outdev "$REBUILT" \
  -boot_image any replay \
  -map "$NEW_INITRD" /install.amd/gtk/initrd.gz \
  -commit >/dev/null

[[ -s "$REBUILT" ]] || {
  echo "xorriso did not produce a rebuilt ISO." >&2
  exit 1
}
xorriso -indev "$REBUILT" -report_el_torito plain >/dev/null 2>&1 || {
  echo "The rebuilt ISO failed the El Torito boot-image check." >&2
  exit 1
}

mv -f "$REBUILT" "$ISO"
echo "[ChromiumLinux] Installer branding applied:"
echo "  - ChromiumLinux GTK banner (normal and dark variants)"
echo "  - ChromiumLinux navy/blue GTK 2 palette"
echo "  - ISO boot metadata preserved"
