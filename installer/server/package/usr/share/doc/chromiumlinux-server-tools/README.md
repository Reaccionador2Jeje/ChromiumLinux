# ChromiumLinux Server tools

The `chromiumlinux-server` command provides local administration helpers.
Run `chromiumlinux-server help` for the command list.

## Cockpit

Cockpit is installed as an optional web administration interface. Its socket
is configured to listen only on 127.0.0.1:9090, not on the LAN or public
interfaces. To use it remotely, create an SSH tunnel from a trusted client:

```sh
ssh -L 9090:127.0.0.1:9090 USER@SERVER
```

Then open http://127.0.0.1:9090 on that client. Do not remove the loopback
binding or expose port 9090 directly to the Internet.

## Backups

The backup command copies an existing directory to the root of an already
mounted filesystem. It does not delete destination files. Backups should be
stored on a separate physical device and verified regularly. It is not a
substitute for an off-site copy.

## Security defaults

- No default user or password is created by this package.
- No firewall policy is silently installed or enabled.
- Cockpit is restricted to loopback and should be reached through SSH.
- Updates are listed before installation; the upgrade command asks first.
- The health timer records a daily report in the system journal.
