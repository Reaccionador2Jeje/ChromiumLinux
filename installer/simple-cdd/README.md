# ChromiumLinux Debian Installer profile

This is a Simple-CDD profile for a customized Debian Installer network image.
It downloads the selected desktop packages from Debian mirrors during
installation instead of bundling a complete installed operating system.

## ChromiumLinux installer identity

The ISO builder renders `branding/chromiumlinux-splash.svg` as a 640x480,
16-color PNG and exports it through Simple-CDD's supported `SPLASHPNG`
setting. Debian's Syslinux/ISOLINUX installer boot prompt uses this branded
splash as its background. The media label is set to
`ChromiumLinux 13 amd64 Network Installer`.

The preseed selects Debian Installer's built-in dark theme. This changes the
installer's supported color theme; it does not replace Debian Installer's
internal GTK artwork or every wizard screen with a ChromiumLinux skin.
ChromiumLinux branding is shown on the installer boot splash, while the
installation workflow remains the standard Debian Installer.

## Installation defaults

The profile presets Spanish (Chile), a Latin American keyboard, and the
Santiago timezone. Disk partitioning remains interactive: the installer asks
the user to choose and confirm the target disk. No unattended disk-writing
recipe is included.

The Debian Installer profile-selection menu displays **ChromiumLinux Desktop**.
Selecting it installs the lightweight KDE Plasma desktop, Chromium, the
ChromiumLinux Shelf, launcher, color scheme, icon theme, and wallpaper.

The ISO builder creates the local `chromiumlinux-desktop` Debian package and
passes it to Simple-CDD as a local package. The profile queues this small
metapackage for installation; Debian Installer fetches its desktop dependencies
from the configured network mirror instead of bundling the desktop on the ISO.

## ISO size policy

The builder rejects an output below 100 MiB or at/above 1 GiB. The intended
release is a hundreds-of-megabytes network installer. KDE Plasma and Chromium
are installed from the configured Debian mirror during installation; the ISO
must not be described as a full offline desktop image. The first successful
build must be inspected to confirm the actual size and package contents.
