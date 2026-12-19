# ChromiumLinux

**A ChromeOS-inspired Debian desktop and graphical live installer.**

ChromiumLinux combines Debian 13 (Trixie), KDE Plasma, Chromium, and a custom
ChromeOS-inspired desktop workflow. It is an independent community project,
not ChromeOS, ChromiumOS, or an official Google product.

## Current components

- Debian 13 Trixie base.
- KDE Plasma desktop and Chromium browser.
- ChromiumLinux shelf, launcher, theme, icons and wallpaper.
- ChromiumLinux login and boot branding.
- Graphical system updater.
- Bootable Live ISO with a ChromiumLinux-branded Calamares installer.

## Install the desktop on Debian 13

```bash
git clone https://github.com/Reaccionador2Jeje/ChromiumLinux.git
cd ChromiumLinux
sudo bash scripts/install-desktop.sh
bash scripts/apply-desktop.sh
```

Run the second command as your regular desktop user, **not with sudo**.

## Build the graphical installer ISO

Use a Debian 13 Trixie amd64 build machine with a stable Internet connection.
The builder uses live-build to create a bootable Live environment. It does not
use Debian Installer, Simple-CDD, or debian-cd. Calamares runs from the live
ChromiumLinux Plasma session and installs the live system to the selected disk.

```bash
git clone https://github.com/Reaccionador2Jeje/ChromiumLinux.git
cd ChromiumLinux
sudo bash installer/build-iso.sh
```

The ISO and SHA256 checksum are written to `dist/`.

## Hardware target

Initial validation target: Lenovo ThinkPad E430, Intel Core i5-2520M,
Intel HD Graphics 3000, 4 GB RAM, Broadcom BCM4313 Wi-Fi, and Realtek Ethernet.
Hardware support is not considered confirmed until tested on the actual device.

## Safety

Calamares presents the disk layout and installation summary before writing to
storage. Review the selected target disk and partitioning choices carefully.

## License

GPL-2.0. See [LICENSE](LICENSE).
