# ChromiumLinux Netinst (Calamares)

ChromiumLinux Netinst is a separate, small network installer image. It boots a
minimal Openbox desktop, brings up NetworkManager, and launches the ChromiumLinux
branded Calamares installer. It does not use Debian Installer, d-i, anna,
cdebconf, Simple-CDD, or debian-cd.

## Installation flow

1. Boot the minimal Live installer.
2. Connect to the network from the NetworkManager tray applet.
3. Launch **Install ChromiumLinux**.
4. Calamares partitions and mounts the selected target.
5. A Calamares shellprocess job runs the Netinst bootstrap in the Live system.
6. The bootstrap uses debootstrap to create a Debian 13 Trixie base, installs
   the Linux kernel, KDE Plasma, Chromium and required system packages, then
   downloads and installs the matching `chromiumlinux-desktop.deb` release asset.
7. Calamares configures the account, locale, display manager, initramfs and
   GRUB bootloader.

The Netinst release includes the desktop package as a separate asset. The ISO
embeds the exact release URL so that it installs a matching desktop package,
rather than an unrelated or moving "latest" build.

## Build

The dedicated workflow is
`.github/workflows/build-netinst-iso.yml`. It builds the desktop Debian
package, builds the small Live installer using live-build, validates the ISO
and checksum, and publishes both assets in a prerelease.

For a local build, provide the matching release asset URL:

```bash
export CHROMIUMLINUX_DESKTOP_DEB_URL="https://github.com/Reaccionador2Jeje/ChromiumLinux/releases/download/RELEASE_TAG/chromiumlinux-desktop.deb"
sudo bash installer/netinst/build-netinst.sh
```

Output: `dist/chromiumlinux-13-amd64-netinst.iso` and its SHA256 checksum.

## Validation status

Configuration and shell syntax are checked in GitHub Actions. A successful ISO
build is not proof that the installation works on hardware. Before publishing
as a recommended installer, test the ISO in a UEFI VM and a BIOS VM, including
network bootstrap, partitioning, first boot, Plasma login, and ChromiumLinux
desktop integration.
