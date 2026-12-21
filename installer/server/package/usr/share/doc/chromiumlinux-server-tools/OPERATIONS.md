# Server operations

## Seven administration areas

- Storage: chromiumlinux-storage lists block devices and filesystems; SMART checks require an explicit device path.
- Web dashboard: chromiumlinux-dashboard.service serves read-only host status on 127.0.0.1:8787. Use SSH forwarding: ssh -L 8787:127.0.0.1:8787 USER@SERVER.
- Network: chromiumlinux-network reports interfaces/routes and inspects a config file without applying it.
- Applications: chromiumlinux-app uses a curated package/unit catalog. Installing never enables a service automatically; removal requires an exact confirmation.
- Backups: chromiumlinux-backup creates timestamped copies on a mounted destination and writes SHA-256 manifests.
- Remote hosts: chromiumlinux-remote reads strict HostName/User/Port profiles from /etc/chromiumlinux/hosts.d; it never evaluates profile contents as shell.
- First boot: chromiumlinux-firstboot displays a safe checklist and can refresh package metadata after confirmation. It does not repartition disks or alter firewall rules.

## Dashboard

The dashboard is read-only and binds only to loopback. Enable it deliberately:
systemctl enable --now chromiumlinux-dashboard.service

From a trusted workstation:
ssh -L 8787:127.0.0.1:8787 USER@SERVER
Open http://127.0.0.1:8787/ locally on that workstation.

## Remote host profile example

Create /etc/chromiumlinux/hosts.d/lab.conf with:
HostName=192.0.2.10
User=admin
Port=22

Protect the directory and files so only administrators can edit them.
