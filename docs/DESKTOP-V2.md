# ChromiumLinux Desktop V2

Desktop V2 keeps KDE Plasma 6 as the shell foundation and adds a more complete ChromeOS-inspired workflow without replacing the window manager.

## Changes
- The bottom Shelf is a compact row of icon-only launchers with tooltips and accessibility names.
- The panel setup adds KDE Kickoff, the ChromiumLinux Shelf, Task Manager, System Tray, and Digital Clock. Existing widgets are detected to avoid duplicates.
- KDE System Tray provides real NetworkManager, audio, Bluetooth (when supported), battery, and notification controls. ChromiumLinux does not draw fake hardware toggles.
- The wallpaper is copied into the user's local wallpaper directory so it no longer depends on the source checkout.
- The launcher filters hidden applications, checks TryExec, respects desktop visibility hints, searches names and categories, and starts parsed commands without a shell.

## Apply
On Debian 13 with KDE Plasma 6:
sudo bash scripts/install-desktop.sh
bash scripts/apply-desktop.sh

Run the second command as the logged-in desktop user, not with sudo. Log out and back in if Plasma does not reload the applet.

## Limitations
The application menu is KDE Kickoff, not a replacement shell. Quick settings are KDE System Tray modules, which control actual services through native Plasma integrations. Exact controls depend on hardware and installed Plasma modules. The searchable KDialog launcher remains available as a fallback.
