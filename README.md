# OS-anything

A lightweight, free and open-source Debian-based Linux distribution project for older computers.

**Status: early development. The i386 ISO has been built and structurally inspected, and its live kernel/initramfs reached LightDM in QEMU. The ISO bootloader, installer, visible desktop and physical hardware remain unverified.**

## Goals
- Target legacy 32-bit x86 (i386) computers first, while documenting CPU and hardware limits.
- Use Debian packages and familiar Linux tools rather than reinventing the kernel.
- Keep the default installation small; offer heavier applications as opt-in profiles.
- Use a classic **black, white and Debian-red** visual identity.
- Prefer a simple Openbox desktop, few background services and no default compositor.
- Provide useful maintenance tools for system information, settings, backup and read-only recovery diagnostics.
- Publish source code, a website, a beginner manual and transparent test results.

## Desktop and appearance
The planned desktop uses X.Org, Openbox, Tint2, PCManFM, LXTerminal and Mousepad. The panel uses a near-black background with Debian-red active-window accents. GTK applications use the dark Adwaita theme by default; Openbox and GTK settings can be customized with the included settings tools. GVfs and UDisks are included to support removable-drive access in PCManFM. WPA supplicant and rfkill are included for Wi-Fi authentication and radio-block diagnostics; some adapters still need non-free firmware, which is not bundled in the default image.

Default keyboard shortcuts:
- **Super + Enter** — terminal
- **Super + E** — file manager
- **Super + I** — OS-anything Control Centre
- **Super + Escape** — Openbox application menu
- **Alt + F4** — close the focused window

The desktop configuration is present in the source tree, but the actual desktop still needs to be tested from a built ISO.

## OS-anything Control Centre
The Control Centre is a lightweight terminal-based settings hub. It uses Debian's small dialog menu when available and includes a plain-text fallback. It groups appearance, Openbox, display, keyboard/mouse, desktop wallpaper, Tint2 panel, shortcuts, startup applications, network, audio, system reports, hardware checks, software management, updates, backup and recovery. Optional tools are checked before launch so missing packages produce a clear message rather than a broken menu. See [the Control Centre guide](docs/control-centre.md).

## Included project utilities
- **System report** — read-only CPU, memory, kernel, uptime and system information.
- **Hardware check** — reports CPU architecture, PAE capability, memory and filesystem space; it does not change hardware or partitions.
- **Package resolver** — uses temporary APT state to simulate the default and each optional profile against signed Debian Bookworm i386 repositories without changing the build host.
- **ISO inspector** — checks ISO9660, BIOS boot metadata, live boot files and the installer launcher package inside a built image; it does not replace a VM boot test.
- **Control Centre** — central access to desktop configuration and existing maintenance utilities; optional tools are detected before launch.
- **Install OS-anything** — Openbox menu entry for Debian's live installer launcher; presence is checked in the ISO, but installer operation is not yet verified.
- **Home backup** — creates and verifies a compressed archive of the user's home directory. It does not encrypt the archive.
- **Recovery diagnostics** — read-only filesystem, block-device, systemd, journal and network information.
- **Update helper** — runs APT metadata refresh and interactive package upgrades with administrator privileges.

Optional profiles under `profiles/` cover web, office, media, development, audio and additional administration tools. The audio profile adds PipeWire, PulseAudio compatibility and Pavucontrol. Profiles are not installed in the default image unless explicitly enabled.

Enable an optional profile before building:

    sh scripts/enable-profile.sh audio

Remove the copied `config/package-lists/audio.list.chroot` file to disable it again. See [the build environment guide](docs/build-environment.md) for the profile list and build preparation.

## Debian and i386 constraint
Debian 13 no longer provides the regular kernel and installer path needed for 32-bit-only i386 PCs. The initial legacy edition is configured for Debian 12 Bookworm i386 with the `686-pae` kernel flavour. **A PAE-capable CPU is required.** Some very old 32-bit processors are therefore not supported by this configuration.

The project still needs a security-maintenance and migration plan for its Debian 12 base. No OS can guarantee perfect operation on every computer; graphics, wireless, sound and other hardware require testing.

## Repository layout
- `src/` — small C utilities
- `rust/` — optional standalone Rust tools
- `scripts/` — POSIX shell build, test and maintenance helpers
- `profiles/` — opt-in package bundles
- `config/` — live-build package lists and desktop configuration
- `docs/` — architecture, roadmap, compatibility and release notes
- `docs/manual/` — four parts of the 62-chapter user manual
- `website/` — project website and documentation portal

## Testing and release status
The Debian Bookworm i386 hybrid ISO was built successfully and passed structural inspection. Its extracted live kernel/initramfs then passed a QEMU TCG smoke test: systemd reached LightDM after approximately 105 seconds with 2 GiB virtual RAM and a PAE-capable virtual CPU. [Download the temporary ISO artifact and view its build evidence](https://github.com/idealnoerazvitie-star/OS-anything/actions/runs/47111880589/artifacts/15723127861); artifact retention is 14 days. SHA-256: `773ed998b1d89121665f37b504cb9b44665b7cab2659dbd03ebdaaebe197e847`. This does not verify the ISO bootloader, visible graphical session, installer, installed-system boot or physical hardware.

Static checks validate shell syntax, XML, desktop-entry metadata, launcher paths, package-list syntax, Control Centre menu entries and selected read-only utilities. Package resolution checks the default image and optional profiles against signed Debian Bookworm i386 repositories. They cannot prove graphics, networking, installer operation or physical hardware compatibility.

Do not install this development image on a computer containing important data. A release requires BIOS and live-session boot tests, installer and installed-system tests, package manifest, checksum and documented hardware results.

## Documentation and links
- [User manual index](docs/user-guide.md)
- [Download the 60+ page manual PDF (latest workflow artifact)](https://github.com/idealnoerazvitie-star/OS-anything/actions/workflows/manual-pdf.yml)
- [Control Centre guide](docs/control-centre.md)
- [Build environment and package validation](docs/build-environment.md)
- [Website](https://idealnoerazvitie-star.github.io/OS-anything/)
- [Documentation portal](website/docs.html)
- [Architecture](docs/architecture.md)
- [Development roadmap](docs/roadmap.md)
- [Performance policy](docs/performance.md)
- [Hardware compatibility](docs/hardware-compatibility.md)
- [Development ISO build record](docs/releases/2026-12-03-development-build.md)
- [Release checklist](docs/release-checklist.md)

Project-created code and documentation are intended for GPL-3.0-or-later unless stated otherwise. Third-party packages retain their own licences.
