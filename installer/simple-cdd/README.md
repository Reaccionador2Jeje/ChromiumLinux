# ChromiumLinux Debian Installer profile

This is a Simple-CDD profile for a customized Debian Installer network image. The ISO build then applies the ChromiumLinux GTK banner and color theme directly to the graphical installer's initrd.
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

## ISO size policy

The builder rejects an output below 100 MiB or at/above 1 GiB. The intended
release is a hundreds-of-megabytes network installer. KDE Plasma and Chromium
are installed from the configured Debian mirror during installation; the ISO
must not be described as a full offline desktop image. The first successful
build must be inspected to confirm the actual size and package contents.
