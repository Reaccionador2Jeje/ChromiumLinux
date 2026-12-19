# ChromiumLinux Debian Installer branding

This directory contains the GTK theme and banner overlay for Debian 13
(Trixie)'s graphical Debian Installer.

The Trixie `rootskel-gtk` package provides these assets:

- `/usr/share/graphics/logo_debian_ceratopsian.svg`
- `/usr/share/graphics/logo_debian_ceratopsian_dark.svg`
- `/usr/share/themes/Clearlooks/gtk-2.0/gtkrc`

The build overlay replaces both light/dark banner variants and the Clearlooks
GTK 2 rc file inside `/install.amd/gtk/initrd.gz`. The SVG banner is sized
800×75 and uses ChromiumLinux navy/blue branding.

`apply-installer-branding.sh` appends a newc cpio overlay to the graphical
installer initrd, then uses xorriso to replace that initrd while replaying
the original ISO boot metadata.

This brands the existing GTK installer without replacing Debian Installer's
installation logic, disk partitioning, hardware detection, or package
installation workflow. It does not yet restyle the text-mode newt frontend.

The build fails if the expected graphical initrd or required tools are absent,
rather than silently publishing an unbranded ISO.
