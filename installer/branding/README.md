# ChromiumLinux Debian Installer branding

This directory contains the GTK 2 banner and color theme injected into the
**graphical Debian Installer initrd** during ISO creation.

- `banner.svg` is rendered to the exact 800×75 PNG banner path used by
  `rootskel-gtk`: `/usr/share/graphics/logo_debian.png`.
- `gtkrc` replaces the Clearlooks GTK 2 theme file in the installer initrd
  with ChromiumLinux navy/blue colors.
- `apply-installer-branding.sh` appends these files to the graphical
  installer initrd and replays the ISO boot metadata while replacing it.

This does not replace Debian Installer's screens or workflow: it brands the
existing GTK installer while preserving its tested partitioning and hardware
detection behavior. The text-mode newt frontend is not restyled by this GTK
overlay.

The build fails if the expected graphical initrd or required tools are absent,
rather than silently publishing an unbranded ISO.
