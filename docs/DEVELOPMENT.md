# Development

## Principles

- Debian 13 Trixie is the base.
- KDE Plasma 6 is the desktop shell foundation.
- Chromium is the primary browser.
- Desktop customization stays separate from package installation.
- No unattended disk formatting or partitioning.
- Hardware support claims require real-device testing.

## Desktop foundation
- [x] ChromiumLinux color scheme, icon theme, and wallpaper.
- [x] Plasma 6 shelf applet with application shortcuts.
- [x] Searchable application launcher.
- [x] Chromium installation and default-browser integration.
- [x] Desktop apply script that avoids duplicating the shelf.

## Installer
- [x] Simple-CDD Debian Installer profile and profile-selection entry.
- [x] Spanish (Chile), Latin American keyboard, Santiago timezone.
- [x] Local `chromiumlinux-desktop` Debian package.
- [x] Network-oriented ISO builder and SHA-256 output.
- [ ] Build and boot-test the ISO in a virtual machine.
- [ ] Verify that the profile-selection screen and local package install work end-to-end.

## Hardware validation
- [ ] Intel HD 3000 rendering and video playback.
- [ ] Broadcom BCM4313 Wi-Fi.
- [ ] Realtek Ethernet and audio.
- [ ] Suspend/resume, brightness, battery, and external display.

## Known limitations

The first shell is a KDE Plasma 6 applet, not a replacement compositor or
window manager. The launcher searches installed `.desktop` applications.
The installer is based on Debian Installer and Simple-CDD; it is a network
installer, not a live desktop ISO. ISO size depends on the Debian installer
components and selected package set. The build has not yet been executed in
a clean Debian 13 VM, and hardware support has not yet been revalidated.
