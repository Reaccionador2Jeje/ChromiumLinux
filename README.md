# ChromiumLinux

**A ChromeOS-inspired Debian desktop and network installer.**

ChromiumLinux combines Debian 13 (Trixie), KDE Plasma, Chromium, and a custom
ChromeOS-inspired desktop workflow. It is an independent community project,
not ChromeOS, ChromiumOS, or an official Google product.

## Current components

- KDE Plasma desktop base.
- Chromium as the default browser.
- ChromiumLinux light ChromeOS-inspired bottom shelf.
- Full-screen searchable GTK application launcher.
- Native pinned Chromium, Files, Terminal, Discover and System Settings launchers.
- Light ChromiumLinux color scheme, Plasma desktop theme, cursor and icon theme.
- Matching GTK 3/4 theme settings and wallpaper.
- Login-time Plasma desktop application for repeatable session restyling.
- Debian Installer profile built with Simple-CDD.
- Network-oriented ISO builder: packages are downloaded during installation.

## Install the desktop on Debian 13

```bash
git clone https://github.com/Reaccionador2Jeje/ChromiumLinux.git
cd ChromiumLinux
sudo bash scripts/install-desktop.sh
bash scripts/apply-desktop.sh
```

Run the second command as your regular desktop user, **not with sudo**. Then
log out and back in if Plasma does not refresh the panel.

## Build the network installer ISO

Use a Debian 13 Trixie amd64 build machine with a stable Internet connection.
The builder installs Debian's Simple-CDD tooling and creates an ISO in
`dist/`:

```bash
git clone https://github.com/Reaccionador2Jeje/ChromiumLinux.git
cd ChromiumLinux
sudo bash installer/build-iso.sh
```

The ISO is a Debian Installer network image, not a preinstalled live system.
The build rejects images smaller than 100 MiB or at least 1 GiB; the target is a hundreds-of-megabytes netinst image, not a multi-gigabyte live system:
the installer downloads KDE, Chromium, and dependencies from Debian mirrors.
Partitioning remains interactive; review the disk selection and confirmation
screens carefully before installing.

## Hardware target

Initial validation target: Lenovo ThinkPad E430, Intel Core i5-2520M,
Intel HD Graphics 3000, 4 GB RAM, Broadcom BCM4313 Wi-Fi, and Realtek Ethernet.
Hardware support is not considered confirmed until tested on the actual device.

## Safety

Desktop scripts do not repartition disks, format storage, or change bootloader
settings. The ISO builder only creates build artifacts under `dist/`; the
installer itself asks the user to make disk-partitioning choices.

## License

GPL-2.0. See [LICENSE](LICENSE).
