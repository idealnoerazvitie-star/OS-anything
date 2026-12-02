# OS-anything Architecture

## Mission
A Debian-based desktop distribution for ageing x86 computers. Priorities: reliability, low resource use, simple defaults and free software.

## 32-bit x86 strategy
The first target is i386 and legacy BIOS. Debian 13 no longer provides an official i386 kernel or installer for 32-bit-only PCs. The initial base must therefore be Debian 12 Bookworm i386. This creates a maintenance responsibility: publish an end-of-support and migration plan before Bookworm support ends. Do not silently switch the 32-bit edition to Debian 13.

## System layers
1. GRUB bootloader, initially targeting legacy BIOS.
2. Debian Bookworm i386 kernel and minimal initramfs.
3. Debian base, APT, systemd, udev and standard utilities.
4. X.Org for older graphics compatibility.
5. Openbox, Tint2, PCManFM and small configuration tools.
6. Small default application set; heavier apps optional.
7. OS-anything welcome, hardware-report, update and documentation tools.

## Low-resource rules
- No compositor, animations, blur or transparency by default.
- No telemetry or background indexing by default.
- Simple wallpaper and small icon set.
- Enable services only when needed.
- Provide text-mode recovery.
- Explain that swap is slower than RAM and cannot replace it.
- Keep default image small; make application bundles optional.

## Planned desktop
| Role | Component |
|---|---|
| Window manager | Openbox |
| Panel | Tint2 |
| File manager | PCManFM |
| Terminal | LXTerminal |
| Text editor | Mousepad |
| Display server | X.Org |
| Audio | ALSA; add services only when required |
| Display manager | LightDM, optional |

Package availability must be verified against Bookworm i386 before inclusion.

## Optional application groups
Web: Firefox ESR where supported, Links2. Office: AbiWord, Gnumeric. Media: mpv, Audacious. Graphics: mtPaint and a small image viewer. Development: Geany, GCC, make, Git, Python 3. Accessibility: high-contrast themes, keyboard navigation and compatible assistive tools. Nothing is advertised as included until it is in the package manifest and tested.

## Free software policy
Default edition uses Debian main and project-created free software. Non-free firmware, codecs and proprietary drivers are not silently included. Any optional firmware image must be clearly labeled and not called fully free.

## Security
Use Debian security repositories while supported. Keep APT sources explicit. Do not disable security updates to save resources. Avoid unnecessary root privileges. Validate downloads with checksums.

## Compatibility tiers
A: boot, install, graphics, keyboard, storage and networking tested.
B: boots and provides desktop, with some optional devices unsupported.
C: text-mode or recovery-only.
Untested: no compatibility claim.

Record CPU, RAM, graphics, storage controller, firmware mode and network adapter for every test machine.

## Release gate
Test live session, installer, installed system, package manager, network, audio, shutdown/reboot, upgrades and recovery. Publish checksums, package manifest, known issues and license notices.
