# Development

## Principles

- Debian 13 Trixie is the base.
- KDE Plasma is the desktop shell foundation.
- Chromium is the primary browser.
- Desktop customization stays separate from package installation.
- No unattended disk formatting or partitioning.
- Hardware support claims require real-device testing.

## Milestones

### Desktop foundation
- [x] ChromiumLinux color scheme and icon theme.
- [x] Plasma shelf applet and searchable launcher.
- [x] Desktop package installation script.
- [x] Desktop apply script and default-browser integration.

### Installer
- [x] Simple-CDD Debian Installer profile.
- [x] Spanish (Chile) and Latin American keyboard defaults.
- [x] Network-based package installation profile.
- [x] ISO builder and SHA-256 output.
- [ ] Build and boot-test the ISO in a virtual machine.
- [ ] Test installation on the ThinkPad E430.

### Hardware validation
- [ ] Intel HD 3000 rendering and video playback.
- [ ] Broadcom BCM4313 Wi-Fi.
- [ ] Realtek Ethernet and audio.
- [ ] Suspend/resume, brightness, battery, and external display.

## Known limitations

The first shelf is a Plasma applet, not a replacement compositor or a new
window manager. The launcher is a small searchable menu over installed
.desktop entries. The installer profile is based on Debian Installer and
Simple-CDD; ISO size and package availability depend on the Debian mirror.
