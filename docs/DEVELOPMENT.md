# Development

## Development principles

1. Keep the base system Debian 13.
2. Prefer Debian-packaged software and avoid unnecessary third-party repositories.
3. Make scripts idempotent where practical.
4. Never format disks, repartition storage, or modify bootloader settings from desktop setup scripts.
5. Keep visual customization separate from package installation.
6. Test changes on the ThinkPad E430 before describing hardware support as confirmed.

## Milestones

### M0 — Repository foundation
- [x] Define project scope and hardware target.
- [x] Add system diagnostics.
- [x] Add a safe APT package installer.

### M1 — Desktop experience
- [ ] Define the ChromiumLinux visual identity.
- [ ] Create a ChromeOS-inspired KDE Plasma layout.
- [ ] Configure Chromium integration and sensible defaults.
- [ ] Add reversible apply/reset scripts.

### M2 — Hardware validation
- [ ] Test Intel HD 3000 rendering.
- [ ] Test Broadcom BCM4313 Wi-Fi.
- [ ] Test Realtek Ethernet and audio.
- [ ] Test suspend/resume, brightness, battery, and external display.

### M3 — Reproducible image
- [ ] Choose an image-building method compatible with Debian 13.
- [ ] Build and test a live image.
- [ ] Document installation and recovery.
