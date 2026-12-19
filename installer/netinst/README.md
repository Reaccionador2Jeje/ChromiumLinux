# ChromiumLinux Netinst (Calamares)

This directory defines the small network installer edition. It is a separate
boot image from the full Live ISO.

## Design

The Netinst medium must boot a minimal ChromiumLinux installer environment,
start a lightweight graphical session, and run Calamares. It must not boot
Debian Installer, d-i, anna, cdebconf, Simple-CDD, or debian-cd.

Calamares must install the actual ChromiumLinux system from a network
repository or a verified install image. A Netinst image is not complete until
that install source, its signing key, package metadata, and Calamares
unpackfs/package-install workflow are configured and tested.

## Current implementation boundary

The first Netinst milestone is a minimal Debian 13 Live boot environment with
Xorg, a lightweight window manager, NetworkManager, Calamares and its
partitioning modules. This keeps the download image smaller than the KDE Live
edition. The full ChromiumLinux desktop is fetched during installation.

Do not publish this ISO as installable until the project package repository
and Calamares install-source modules have been configured and an installation
has been tested in a VM.
