# ChromiumLinux Debian Installer profile

ChromiumLinux 13 amd64 network installer based on Debian 13 (Trixie).

## Branding integrated into the installer

- ISOLINUX boot splash: `SPLASHPNG` (640x480, 16-colour PNG).
- Media label: `ChromiumLinux 13 amd64 Network Installer`.
- GTK installer banner: replaces the upstream Debian banner in the `rootskel-gtk` udeb.
- GTK dark palette: replaces the stock Debian dark GTK2 theme with ChromiumLinux navy/blue colours.
- The build fetches the Trixie `rootskel-gtk` source, applies the repository banner and GTK theme, rebuilds the udeb, and selects it through `chromiumlinux.udebs`. The build extracts the resulting udeb and checks that all three branded assets are present before Simple-CDD runs.

This changes the actual graphical installer banner and GTK palette, not just the live desktop theme. Debian Installer still provides the installation workflow and upstream dialog text; this project does not claim to have replaced its navigation logic or translated every upstream message.

## Installation behavior

Spanish (Chile), Latin American keyboard and Santiago timezone are preset. Disk partitioning remains interactive and no automatic disk-writing recipe is shipped. KDE Plasma, Chromium and ChromiumLinux desktop components are fetched from the network mirror; they are not bundled as an offline desktop.

## Validation

The builder checks the ISO size, SHA-256 checksum and presence of the custom ISOLINUX splash. It also checks the locally rebuilt GTK udeb contents. A full ISO rebuild and BIOS/UEFI boot test are still required before declaring the installer visually verified on hardware.
