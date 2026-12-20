# ChromiumLinux Server tools

Run chromiumlinux-server help for core host administration. The OPERATIONS.md
file documents all seven additional management areas.

- Storage: chromiumlinux-storage lists devices and filesystems and can query SMART health.
- Dashboard: chromiumlinux-dashboard.service provides a read-only local status page on 127.0.0.1:8787.
- Network: chromiumlinux-network inspects interfaces, routes and configuration files without applying changes.
- Applications: chromiumlinux-app uses a curated package catalog and does not automatically enable installed services.
- Backups: chromiumlinux-backup creates timestamped copies on mounted filesystems and verifies SHA-256 manifests.
- Remote hosts: chromiumlinux-remote uses strict HostName/User/Port profiles under /etc/chromiumlinux/hosts.d.
- First boot: chromiumlinux-firstboot guides initial setup without partitioning disks or changing firewall rules.

Cockpit is restricted to 127.0.0.1:9090. Reach management interfaces through
SSH forwarding, never by exposing their ports directly to the Internet.
No default credentials, unattended disk partitioning, or automatic public
firewall openings are configured.
