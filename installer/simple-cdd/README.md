# ChromiumLinux Debian Installer profile

This Simple-CDD profile builds the ChromiumLinux 13 amd64 network installer from Debian 13 (Trixie). The ISO contains the installer and profile metadata; desktop packages are fetched from the configured Debian mirror during installation.

## Boot menu identity

The build converts `branding/chromiumlinux-splash.svg` to a 640x480, 16-colour PNG and exports it as `SPLASHPNG`. Simple-CDD documents this override as the alternative splash shown at the installer boot prompt. The build also sets `DISKINFO` to `ChromiumLinux 13 amd64 Network Installer` for the media label.

The build inspects the generated ISO with xorriso and fails if it cannot find `splash.png`. This validates that the splash is present in the image; it does not claim that every bootloader screen or every installer screen has been replaced.

## Installer identity and limitations

The profile is named **ChromiumLinux Desktop** and its description is shown in the Debian Installer profile-selection step. The installer uses Debian's built-in dark theme. Debian's documented GTK/newt frontends only provide the built-in `dark` alternative; this is not a custom ChromiumLinux theme.

A fully rebranded graphical installer (custom header artwork, buttons, progress screens and ChromiumLinux-specific wording throughout) requires building and integrating a custom Debian Installer frontend/theme or maintaining installer udebs. The current profile does not pretend that this work is complete.

## Installation defaults

The profile presets Spanish (Chile), a Latin American keyboard and the Santiago timezone. Disk partitioning remains fully interactive: the installer asks the user to choose and confirm the target disk. No unattended disk-writing recipe is included.

Selecting **ChromiumLinux Desktop** installs KDE Plasma, Chromium and the ChromiumLinux desktop package from the network mirror. These packages are not bundled as an offline desktop image.

## ISO validation

The builder checks that the ISO is between 100 MiB and 1 GiB, verifies the custom splash exists inside the generated image, writes a SHA-256 checksum, and names the output `chromiumlinux-13-amd64-netinst.iso`.
