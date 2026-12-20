# ChromiumLinux Server

ChromiumLinux Server is a headless server installation profile for the
ChromiumLinux project. It is based on Debian 13 (Trixie) and is built with
Simple-CDD, independently of the KDE desktop profile.

## Initial scope

- amd64 network installer.
- No desktop environment, display manager, browser, or desktop branding stack.
- OpenSSH server for remote administration.
- Essential command-line administration and hardware inspection tools.
- nftables available for host firewall configuration.
- Chrony for time synchronization.
- Interactive account creation and interactive disk partitioning.
- Spanish (Chile), Latin American keyboard, and America/Santiago timezone.

The profile does not create a default user or password, enable passwordless
remote access, expose services to the public Internet, or automatically
partition a disk. Configure network exposure and firewall policy deliberately
after installation.

## Build

Use a disposable Debian 13 Trixie amd64 build environment with Internet access:

```sh
sudo bash installer/server/build-iso.sh
```

The output is written to `dist/server/` with a SHA-256 checksum.

## First boot

The installer asks the operator to create the administrator account and choose
the target disk. After installation, connect the machine to a trusted local
network and sign in at its console. Check the network interface and SSH service
before attempting remote administration.

Useful checks:

```sh
ip -brief address
systemctl status ssh --no-pager
systemctl status chrony --no-pager
sudo nft list ruleset
```

SSH is installed by the profile. The operator must configure authorized keys,
firewall rules, and any static DHCP reservation appropriate to their network
before relying on remote access.

## Hardware target

The first physical validation target is the recovered HP Compaq desktop.
Its exact model, CPU, RAM, storage controller, Ethernet chipset, BIOS mode, and
successful boot status are not yet confirmed. Compatibility must be verified
on the actual machine; the amd64 build target alone does not guarantee that
every old PC can boot it.

## Automatic GitHub Releases

The `Build and publish ChromiumLinux Server` workflow builds the ISO whenever
a version tag matching `server-v*` is pushed. After the ISO and checksum pass
validation, GitHub Actions creates a GitHub Release and attaches both files.

To publish a version from a checkout with the release changes merged into the
default branch:

```sh
git tag server-v0.1.0
git push origin server-v0.1.0
```

Use a new version tag for every release; published tags should not be moved or
reused. A manual workflow dispatch builds and optionally uploads a temporary
Actions artifact, but does not create a public Release.
