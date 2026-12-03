# OS-anything Architecture

## Mission
A Debian-based desktop for ageing x86 computers. Priorities: reliability, low resource use, simple defaults and free software. The visual identity is classic near-black, white and Debian red.

## 32-bit x86 strategy
The first target is i386 and legacy BIOS. Debian 13 no longer provides an official i386 kernel or installer for 32-bit-only PCs. The initial base is Debian 12 Bookworm i386. Publish a security-support and migration plan before Bookworm support ends.

## System layers
1. GRUB bootloader, initially legacy BIOS.
2. Debian Bookworm i386 kernel and minimal initramfs.
3. Debian base, APT, systemd, udev and standard utilities.
4. X.Org for older graphics compatibility.
5. Openbox, Tint2, PCManFM and small configuration tools.
6. Small default application set; heavier apps optional.
7. OS-anything tools: C system information utility, shell-based hardware suitability report and safe administration helpers.

## Performance-first engineering
- C for small low-level utilities; Rust for safe standalone tools; shell for orchestration.
- Reuse the Debian kernel and drivers; do not rewrite them without a measurable reason.
- No compositor, animations, blur, telemetry or background indexing by default.
- Enable only necessary services and avoid duplicate daemons.
- Keep optional applications out of the minimal base.
- Never trade security updates or memory protections for marginal speed.
- Avoid -march=native so binaries run on older supported CPUs.

See [performance policy](performance.md).

## Live image configuration
The repository now contains `config/package-lists/base.list.chroot` and `config/package-lists/desktop.list.chroot`, plus `scripts/configure-live-build.sh` and `scripts/build-live-iso.sh`. The initial image targets Debian 12 Bookworm i386, a BIOS-compatible hybrid ISO using the bootloader selected by live-build (Syslinux/ISOLINUX for ISO images). The installed-system bootloader still needs end-to-end testing. It uses the `686-pae` kernel flavour, so CPUs without PAE are outside this first build target. Build on a Debian 12 host with `live-build`; run the scripts as root. The configuration is a starting point and still requires a real ISO build, boot test and package-resolution review.

## Desktop defaults
The image seeds new users with Openbox keyboard shortcuts and an application menu, a compact near-black Tint2 panel with Debian-red active-task accents, and dark GTK settings with animations disabled. The desktop root background is near-black. LightDM selects the Openbox session and does not enable automatic login. The panel, desktop manager, NetworkManager tray applet and lightweight PolicyKit authentication agent are started by the Openbox session. No compositor is started by default. Obconf and LXAppearance are included for basic user customization. These defaults still require validation in a built image.

## Optional applications
Web (`firefox-esr`), office (`abiword`, `gnumeric`), media (`mpv`, `audacious`), development (`geany`, `git`, `python3`, `make`, `gcc`) and audio (`pipewire-audio`, `pipewire-pulse`, `wireplumber`, `pavucontrol`) tools are separated into opt-in package profiles under `profiles/`. The optional tools profile includes Synaptic, LXRandR and Smartmontools. GVfs and UDisks are included in the desktop package list for removable-drive integration in PCManFM. The listed application packages have been checked against Debian's Bookworm package directory for i386. Full dependency resolution in the project's exact live-build environment, installation and runtime testing are still pending. None of these applications is included in the default image. Enable one with `sh scripts/enable-profile.sh web` (replace `web` with the profile name), then build. Remove the corresponding `config/package-lists/<profile>.list.chroot` file to disable it.

The desktop includes a terminal-based OS-anything Control Centre with a dialog interface and plain-terminal fallback, a user-home backup utility, read-only Recovery Diagnostics and a read-only Hardware Compatibility Check. The hardware report shows CPU architecture, whether a PAE flag is visible, memory and root-filesystem space. It is a first-pass suitability aid, not a complete driver test or compatibility guarantee. The backup utility archives only the current user's home directory to an existing writable destination and verifies the archive listing; it does not encrypt backups. Recovery Diagnostics only reads system status and does not attempt automatic repairs.

## Free software
The default edition uses Debian main and project-created free software. Non-free firmware and proprietary drivers are not silently included. NetworkManager includes wpa_supplicant for Wi-Fi authentication, but some wireless adapters still need non-free firmware that is not included in the default image.

## Compatibility
Publish tested hardware with CPU, RAM, graphics, storage, firmware mode and network adapter. Never promise universal compatibility.

## Installer and release engineering
The live-build configuration requests Debian Installer live integration. This must be confirmed in the built image; configuration alone does not prove the installer launcher is present or functional. See [the installation and release checklist](release-checklist.md). The latest i386 ISO has been built and structurally inspected. Its extracted live kernel/initramfs reached LightDM in QEMU TCG after approximately 105 seconds. This verifies the virtual live-kernel path only; the ISO bootloader, visible graphical greeter, installer, installed-system boot and physical hardware remain unverified. The project includes non-destructive prerequisite checks, static shell/XML/package-list checks, a checksum and release-metadata generator, a release-notes template and a hardware compatibility matrix. The release generator records package-list inputs, not exact installed package versions. No release is considered tested until the live ISO, installer, installed bootloader, hardware and recovery steps have actually been exercised.

## Release gate
Test live session, installer, installed system, package manager, networking, audio, shutdown/reboot, upgrades and recovery. Publish checksums, an exact installed-package manifest, known issues and license notices. The current helper's package-input list is not a substitute for the exact installed-package manifest.

## System utilities
The Control Centre groups appearance, window manager, display, keyboard/mouse, desktop wallpaper, Tint2 panel, keyboard shortcuts, startup applications, network, audio, system reports, hardware checks, software, updates, backup and recovery. LXRandR, LXInput, Synaptic and Pavucontrol are optional and checked before launch. See [Control Centre guide](control-centre.md).\n\nThe image includes a read-only system report launcher that reads `/etc/os-release`, `/proc`, `uname`, and available `lsblk`, `lspci`, and `lsusb` tools. It does not change hardware settings. The update helper requires administrator privileges, runs `apt-get update`, then starts the normal interactive `apt-get upgrade`; users must review and confirm package changes themselves. The Software Manager launcher starts Synaptic when installed and otherwise explains how to add the optional profile. Larger optional tools are listed in `profiles/optional-tools.list.chroot` and are deliberately excluded from the default image. To include them in a custom build, copy that list into `config/package-lists/optional-tools.list.chroot` before building.
