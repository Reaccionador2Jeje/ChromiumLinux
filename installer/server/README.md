# ChromiumLinux Server

A headless Debian 13 (Trixie) amd64 server installation profile for repurposed
desktop computers and small home servers. It uses the existing ChromiumLinux
Simple-CDD build system but is kept separate from the KDE desktop edition.

## Included system

- Debian 13 Trixie amd64 network installer.
- Text console; no desktop environment or display manager.
- OpenSSH server and sudo.
- Nginx, installed but deliberately disabled until the administrator enables it.
- Cockpit web administration, bound to 127.0.0.1:9090 only.
- Fail2ban, nftables, unattended-upgrades, Chrony and SMART monitoring tools.
- Git, rsync, hardware inspection, network diagnostics and common CLI utilities.
- ChromiumLinux Server tools package with `chromiumlinux-server` command.
- Daily system health report stored in the system journal.
- Interactive account creation and disk partitioning.

No default password is created. No disk is automatically repartitioned. No
public-facing management dashboard is enabled. The firewall is not silently
reconfigured; review the network and firewall policy before exposing services.

## Build

Run the builder in a disposable Debian 13 Trixie amd64 environment with
Internet access and sufficient free disk space:

```sh
sudo bash installer/server/build-iso.sh
```

The builder creates a small local Debian package for ChromiumLinux Server
tools, includes it in the Simple-CDD package repository, builds the installer,
and writes:

- `dist/server/ChromiumLinux-Server-13-amd64.iso`
- `dist/server/ChromiumLinux-Server-13-amd64.iso.sha256`

The first build may take several minutes and requires several gigabytes of
temporary disk space. GitHub Actions builds the ISO independently of the
physical HP Compaq.

## Administration

After installation and first login:

```sh
chromiumlinux-server status
chromiumlinux-server doctor
chromiumlinux-server services
chromiumlinux-server disks
chromiumlinux-server network
chromiumlinux-server updates
```

Install updates only after reviewing them:

```sh
sudo chromiumlinux-server upgrade
```

Enable web hosting only when you are ready to configure its content and
network exposure:

```sh
sudo chromiumlinux-server enable nginx
```

The supported `enable` targets are `ssh`, `nginx`, `fail2ban`,
`cockpit.socket` and `chromiumlinux-health.timer`.

## Cockpit access

Cockpit is restricted to loopback (127.0.0.1:9090). To administer it from
another trusted computer, create an SSH tunnel:

```sh
ssh -L 9090:127.0.0.1:9090 USER@SERVER
```

Then open `http://127.0.0.1:9090` on the client. Do not expose port 9090
directly to the LAN or Internet.

## Backups

The built-in backup command copies a directory to the root of an already
mounted backup filesystem. It refuses destinations that are not mount points
and does not delete files from the destination:

```sh
sudo chromiumlinux-server backup /home /mnt/backup
```

Use a separate physical disk, verify backups regularly, and keep another copy
somewhere else. A backup on the same disk is not protection against disk
failure.

## Hardware validation

The first physical test target is the recovered HP Compaq. Its exact model,
CPU, RAM, BIOS mode, storage controller and Ethernet chipset must be identified
before installation. AMD64 support does not guarantee that every legacy BIOS
or network controller will work. Test the ISO on a spare disk first and keep
existing data disconnected or backed up.

## Automatic releases

The GitHub Actions workflow builds and validates the ISO on pull requests.
After changes are merged, pushing a version tag matching `server-v*` builds
the image and publishes a GitHub Release with the ISO and SHA-256 checksum.

```sh
git tag server-v0.1.0
git push origin server-v0.1.0
```

Use a new immutable version tag for each release. Manual workflow runs upload
a temporary Actions artifact and do not publish a Release.
