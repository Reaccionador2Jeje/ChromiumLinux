# ChromiumLinux network installer profile

This profile is consumed by `simple-cdd` to build a Debian Installer image.
It downloads packages from Debian mirrors during installation; it does not bundle
a complete installed desktop into the ISO.

The preseed currently sets Spanish (Chile), Latin American keyboard, Santiago
timezone, and a KDE Plasma desktop task. Partitioning directives are destructive
when used on a real disk. The production profile must be changed to interactive
partitioning before public release; this repository intentionally does not ship
an unattended disk-erasing installer.

The package name `chromiumlinux-desktop` is a future metapackage and must be
built/published before the preseed can be used unchanged. For initial testing,
remove it from pkgsel/include and use the packages profile instead.
