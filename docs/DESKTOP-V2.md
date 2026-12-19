# ChromiumLinux Desktop — ChromeOS-inspired Plasma shell

ChromiumLinux uses KDE Plasma 6 as the compositor and window manager, a native
bottom shelf for pinned applications, and a standalone GTK 3 full-screen
application launcher. The visual treatment applies ChromiumLinux's light
ChromeOS-inspired surfaces, wallpaper, icon theme, color scheme and GTK settings.

## Features
- Dark blue ChromiumLinux visual style with a responsive application grid.
- Live search across application name, description, executable and desktop categories.
- Category sidebar for Internet, Office, Development, Graphics, Multimedia, Games, System and Utilities.
- Application icons and names are read from installed desktop application metadata.
- Hidden and desktop-inappropriate entries are filtered through Gio DesktopAppInfo.
- Launching uses Gio DesktopAppInfo.launch(), preserving the application's declared command, environment and launch handling instead of executing a string through a shell.
- Enter opens the first search result, Ctrl+L focuses search, and Escape closes the launcher.
- Installed as /usr/bin/chromiumlinux-launcher with a desktop menu entry.

## Runtime
Debian 13 packages:
```bash
sudo apt install python3-gi gir1.2-gtk-3.0
```

Install the complete desktop from the repository:
```bash
sudo bash scripts/install-desktop.sh
```

Open **ChromiumLinux Launcher** from the application menu or run:
```bash
chromiumlinux-launcher
```

## GitHub Actions
CI compiles the Python source, imports GTK/Gio using Debian's system Python, validates the desktop entry and builds the Debian package staging tree. The package build marks the launcher executable before assembling the .deb.

### Diagnostic commands

The launcher also supports headless diagnostics for CI and troubleshooting:

```bash
chromiumlinux-launcher --version
chromiumlinux-launcher --check
chromiumlinux-launcher --list
```

`--check` verifies the GTK/Gio runtime and reports how many visible desktop applications were discovered. `--list` prints their display names without opening a window.
