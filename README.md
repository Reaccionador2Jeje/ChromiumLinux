# ChromiumLinux

**A ChromeOS-inspired Linux desktop built on Debian 13 and KDE Plasma.**

ChromiumLinux aims to provide a simple, fast, keyboard-friendly desktop experience inspired by ChromeOS while remaining a real Debian system. It is not ChromeOS, ChromiumOS, or an official Google product.

## Project goals

- Debian 13 (Trixie) as the base.
- KDE Plasma as the desktop environment.
- Chromium as the primary browser.
- A clean, ChromeOS-inspired desktop workflow.
- Sensible defaults and optional visual customization.
- Compatibility testing on older x86_64 laptops, starting with the Lenovo ThinkPad E430.

## Current development status

The repository is in its early setup stage. The first milestone provides safe system checks and a package installer for an existing Debian 13 + KDE Plasma installation. It does not create an ISO or replace the host operating system.

## Quick start

On a fresh Debian 13 installation with KDE Plasma:

```bash
git clone https://github.com/Reaccionador2Jeje/ChromiumLinux.git
cd ChromiumLinux
bash scripts/check-system.sh
sudo bash scripts/install-packages.sh
```

Review the installer before running it. It uses APT to install Chromium and desktop utilities; it does not repartition disks, format drives, change bootloaders, or remove existing packages.

## Repository layout

```text
ChromiumLinux/
├── docs/
│   └── DEVELOPMENT.md
├── scripts/
│   ├── check-system.sh
│   └── install-packages.sh
├── LICENSE
└── README.md
```

## Hardware target: ThinkPad E430

Initial test machine:

- Intel Core i5-2520M (x86_64)
- Intel HD Graphics 3000
- 4 GB RAM
- Broadcom BCM4313 Wi-Fi
- Realtek RTL8111/8168 Ethernet

Hardware support is not guaranteed. Wi-Fi, graphics acceleration, suspend/resume, audio, and power management must be tested on real devices.

## Safety and scope

ChromiumLinux is currently a desktop customization project, not an installable distribution image. Keep a working backup and do not run experimental disk or bootloader commands on your daily installation.

## License

GPL-2.0. See [LICENSE](LICENSE).
