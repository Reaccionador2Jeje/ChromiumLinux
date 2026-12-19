# ChromiumLinux Debian Installer profile

This is a Simple-CDD profile for a customized Debian Installer network image.
It downloads the selected desktop packages from Debian mirrors during
installation instead of bundling a complete installed operating system.

The profile presets Spanish (Chile), a Latin American keyboard, and the
Santiago timezone. Disk partitioning remains interactive: the installer asks
the user to choose and confirm the target disk. No unattended disk-writing
recipe is included.

The Debian Installer profile-selection menu displays **ChromiumLinux Desktop**.
Selecting it installs the lightweight KDE Plasma desktop, Chromium, the
ChromiumLinux Shelf, launcher, color scheme, icon theme, and wallpaper.

The ISO builder creates the local `chromiumlinux-desktop` Debian package and
passes it to Simple-CDD as a local package. The profile's `.packages` list
therefore includes that package alongside Debian packages.
