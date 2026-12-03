# Build environment and package validation

## Recommended build host

Use a disposable or dedicated Debian 12 Bookworm machine or virtual machine. Keep at least 10 GiB of free disk space; more is recommended for package caches and intermediate build data. Do not build as an ordinary desktop user with broad sudo permissions scattered through individual commands: use the documented root invocation for the live-build process.

Install the build tools on the Debian 12 host:

    sudo apt update
    sudo apt install live-build debootstrap xorriso squashfs-tools xz-utils debian-archive-keyring       dosfstools mtools syslinux-common syslinux-utils isolinux       ca-certificates gnupg2 file rsync

The exact host dependencies may vary with the live-build version. The default base explicitly includes `wpasupplicant` for Wi-Fi authentication and `rfkill` for checking radio blocks. Some wireless chipsets still require non-free firmware, which is intentionally not bundled in the default free-software image. The project preflight checks for the core commands but does not install packages or modify APT sources.

## Architecture

The initial target is Bookworm i386 with the 686-pae kernel flavour. The kernel requires a PAE-capable processor. A 64-bit build host does not make a non-PAE target CPU compatible. Do not add `-march=native` to distributed binaries.

The build configuration requests i386 output. Cross-architecture live-build behavior depends on the host's debootstrap, binfmt and QEMU setup; it has not yet been verified for this project. Prefer a clean Debian 12 build environment whose architecture and foreign-architecture configuration are explicitly recorded. Do not assume that setting `--architecture i386` alone proves a successful cross-build.

## Package profiles

The default image reads package names from `config/package-lists/base.list.chroot` and `config/package-lists/desktop.list.chroot`. Optional package bundles live under `profiles/` and are not included until enabled.

Available profiles:
- `web` — Firefox ESR.
- `office` — AbiWord and Gnumeric.
- `media` — MPV and Audacious.
- `development` — Geany, Git, Python 3, Make and GCC.
- `audio` — PipeWire audio, PulseAudio compatibility and Pavucontrol.
- `optional-tools` — Synaptic, LXRandR, LXInput and Smartmontools.

Enable a profile for the next build:

    sh scripts/enable-profile.sh audio

The helper copies that profile into `config/package-lists/`. Disable it by removing the corresponding copied file from that directory. Review the copied package list before building.

## Pre-build checks

Run the safe checks first:

    sh scripts/test-project.sh
    sh scripts/check-package-lists.sh
    sudo sh scripts/check-release-prerequisites.sh

These checks validate local source syntax, configuration and package-list structure. Run `sh scripts/check-package-resolution.sh` to refresh isolated Debian Bookworm i386 indexes and simulate installation of the default packages together with all optional profiles. The resolver uses temporary APT state and does not alter the host's APT sources, installed packages or package database. It requires network access. A successful simulation is stronger evidence than syntax checking, but still does not prove that the live-build installer, bootloader or resulting ISO works.

## First build

Only after the preflight checks pass, run:

    sudo sh scripts/build-live-iso.sh

Review the full build output. The one-time GitHub Actions build workflow also runs `scripts/inspect-live-iso.sh` against the generated image. That inspection checks ISO9660, an El Torito boot record, the live kernel, initramfs, squashfs and the Debian Installer desktop-launcher package in the live filesystem. It is an image-content check, not a boot test. Do not publish an ISO if package resolution fails or if the installer, bootloader or initramfs is missing. Record the exact build host, live-build version, enabled profiles, build log and resulting ISO checksum.

A first Debian Bookworm i386 hybrid ISO build completed successfully in GitHub Actions on 2026-12-03. Structural inspection found the ISO9660 filesystem, El Torito boot metadata, live kernel, initramfs, squashfs, Debian Installer launcher package and Stage 11 Control Centre files. The SHA-256 was `eb3fa44b431248226b9da415255c4b51a1669d6fc4271ef394b466adb1153016`. [Build log and ISO artifact](https://github.com/idealnoerazvitie-star/OS-anything/actions/runs/47107292554). This structural inspection is not a boot test. A QEMU TCG live-kernel smoke test is integrated into the ISO build workflow. The current run is tracked at [the QEMU-enabled ISO workflow](https://github.com/idealnoerazvitie-star/OS-anything/actions/runs/47111880589); record its final result before treating virtual boot as verified. Installer operation, bootloader startup, graphical rendering and physical hardware remain unverified.
