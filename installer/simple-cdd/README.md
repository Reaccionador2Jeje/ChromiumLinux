# ChromiumLinux network installer profile

This is a Simple-CDD profile for a customized Debian Installer image. The
installer downloads the selected desktop packages from Debian mirrors rather
than carrying a complete installed operating system on the ISO.

The profile presets Spanish (Chile), Latin American keyboard, a ChromiumLinux
hostname, and the Santiago timezone. **Disk partitioning remains interactive**:
the installer must show the normal partitioning screen and ask the user to
confirm disk changes. No unattended partitioning recipe is included.

Simple-CDD adds profile selection to the Debian Installer. The
`chromiumlinux.packages` file lists the packages for the desktop profile.
