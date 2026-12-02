# Native utility build

The repository contains starter utilities, not a replacement kernel or complete OS.

## Requirements
- C compiler and make (Debian: build-essential).
- Rust/Cargo are optional for the Rust compatibility utility.

## Build for the current host
Run:

    sh scripts/build-tools.sh

The C utility uses conservative optimization and compiler warnings. The Rust tool uses release optimization, LTO and stripping.

## Build for 32-bit x86
A 64-bit build host does not automatically produce i386 binaries. Install a working i686 Linux C cross-toolchain and Rust target/toolchain, then run:

    RUST_TARGET=i686-unknown-linux-gnu sh scripts/build-tools.sh

Set CC to the matching cross-compiler when invoking make:

    make clean all CC=i686-linux-gnu-gcc

Verify binary architecture with file and test on the oldest supported CPU. Do not use -march=native.

This script only builds utilities. It does not create an ISO, add utilities to a live image, or prove hardware compatibility.


## Build the live ISO

Use a Debian 12 build host with `live-build` installed. The target is Debian 12 Bookworm i386 with the `686-pae` kernel (PAE-capable CPU required). The hybrid ISO uses the boot method selected by live-build; ISO images use Syslinux/ISOLINUX. From the repository root:

    sudo sh scripts/build-live-iso.sh

The build script first runs `scripts/check-release-prerequisites.sh` and `scripts/test-project.sh`, then runs the configuration step automatically. These are host/static checks only and do not validate package resolution or bootability. To configure without starting the build, run `sudo sh scripts/configure-live-build.sh` separately.

The build script configures the project and runs `lb build`. It may download packages and requires sufficient disk space and a working network connection. The generated ISO has not yet been built or boot-tested by this project. Do not distribute it as a tested release until BIOS boot, live session, networking, installation/recovery and shutdown have been checked.


## System report and updates

The desktop menu provides a read-only System Report and an interactive System Update action. The report shows distribution, kernel, CPU, memory, storage, PCI/USB devices and uptime using available standard tools. The updater requires sudo, refreshes package indexes, then presents Debian's normal upgrade confirmation flow. Optional larger utilities are kept outside the default image in `profiles/optional-tools.list.chroot` to preserve the small base.


## Optional application profiles

Optional profiles are stored in `profiles/` and are not included in the minimal image by default. From the repository root, enable one before building:

    sh scripts/enable-profile.sh web
    sudo sh scripts/build-live-iso.sh

Available profiles: `optional-tools`, `web`, `office`, `media`, `development`. Enable only what you need; the packages increase image size and memory use. To disable a profile, remove its copied file from `config/package-lists/`. Use `--force` with the helper only when you intentionally want to replace an already enabled profile file. Individual package entries have been checked against Debian's Bookworm package directory for i386; full dependency resolution for each complete profile still needs a real live-build test.

## Backup and recovery tools

Home Backup archives the current user's home directory into an existing writable directory (such as a mounted USB drive), then checks that the archive can be listed. It does not encrypt the archive. Recovery Diagnostics is read-only: it reports filesystem space, block devices, failed systemd units, recent warnings and network addresses. It does not perform repairs or write to disks.

The Settings centre opens existing desktop tools for appearance, Openbox, display, network and optional audio settings. Display and audio tools may be absent unless the optional profile is installed.


## Release preparation

Read [the release checklist](../docs/release-checklist.md) before attempting installation or distribution. Run the static checks with:

    sh scripts/test-project.sh

The ISO build script runs the prerequisite checks and static checks automatically before calling live-build. Once an ISO has actually been built, create release metadata with:

    sh scripts/prepare-release.sh 0.1.0 path/to/generated.iso

The helper checks that the input looks like an ISO 9660 image, copies it into `releases/0.1.0/`, calculates SHA-256 and records enabled package-list inputs. It refuses to overwrite an existing release directory. The package-input list is not an exact inventory of installed package versions. See [the hardware compatibility matrix](../docs/hardware-compatibility.md) and [release notes template](../docs/releases/0.1.0-template.md).

GitHub Actions runs shell syntax, XML parsing and package-list duplicate checks on pushes and pull requests. It does not build an ISO or boot a virtual machine.
