# OS-anything installation and release checklist

This document describes the release gate. It does not claim that the installer or ISO has passed these tests.

## Current target

- Debian 12 Bookworm i386
- Linux kernel flavour: `686-pae` (the CPU must support PAE)
- Initial boot target: legacy BIOS hybrid ISO
- Desktop: X.Org, Openbox, Tint2 and PCManFM

The Debian 12 i386 base is a legacy target. Establish a security-maintenance and migration plan before publishing a long-lived release. Do not promise compatibility with every 32-bit processor.


## Latest development evidence

The [2026-12-03 development build record](releases/2026-12-03-development-build.md) documents the latest successful ISO build, structural inspection and SHA-256. The inspector found the Debian Installer launcher package and the Control Centre files in the live filesystem. The QEMU TCG test passed: the extracted live kernel/initramfs started and systemd reached LightDM after approximately 105 seconds. This does not test the ISO bootloader, visible graphical greeter, installer completion or physical hardware. Keep the corresponding release checkboxes below open until those tests have actually passed.

## Installer behavior

The live-build configuration requests Debian Installer live integration using `--debian-installer live`. The built ISO inspection checks the `debian-installer-launcher` package, executable, desktop entry, privilege helper and the installer initrd path required by the live launcher. This confirms payload presence only: the launcher has not yet been exercised and a complete installation has not been verified.

Before installation:
1. Back up all important data to a separate drive and verify that the backup can be read.
2. Confirm that the machine's CPU supports PAE.
3. Confirm that the firmware can boot the selected legacy BIOS media.
4. Test the live desktop and input devices before changing disks.
5. Disconnect drives that must not be touched, where practical.
6. Identify the target disk by model and capacity, not only by device name.

During installation:
1. Read every partitioning and formatting screen carefully.
2. Do not select automatic erase/format unless the user explicitly intends to erase that disk.
3. Confirm the destination disk and bootloader target before accepting changes.
4. Do not interrupt partitioning, package installation or bootloader installation.
5. Keep the installer log and record any errors.

After installation:
1. Remove the installation media and confirm that the machine boots from its internal drive.
2. Test login, Openbox session, keyboard, mouse/touchpad and display resolution.
3. Test wired and wireless networking, sound, USB and storage.
4. Test package index refresh and a normal package upgrade.
5. Test shutdown and reboot.
6. Record CPU model, RAM, graphics, storage, firmware mode and test results.

## Release build

Use a clean Debian 12 build host and record its version, architecture, live-build version and enabled optional profiles. Run:

    sudo sh scripts/check-release-prerequisites.sh
    sh scripts/test-project.sh
    sudo sh scripts/build-live-iso.sh

Review the complete build log. Do not ignore package resolution failures or warnings that affect boot, installer or hardware support.

After a successful build, create metadata:

    sh scripts/prepare-release.sh 0.1.0 live-image-i386.hybrid.iso installed-packages.tsv

Replace the example ISO path with the actual generated file. The script copies the image into `releases/0.1.0/`, computes SHA-256 and records the package-list inputs. When the third argument is supplied, it also copies the exact installed-package manifest and includes its checksum. `PACKAGE-INPUTS.txt` remains a record of requested package names, not installed versions.

Verify the checksum after copying the ISO to its distribution location:

    cd releases/0.1.0
    sha256sum -c SHA256SUMS

## Required release tests

- [x] QEMU TCG live-kernel/initramfs smoke test reaches LightDM (virtual kernel path only).
- [ ] Boot the ISO through its actual El Torito/legacy BIOS bootloader and menu in a virtual machine.
- [ ] ISO identified as ISO 9660 and checksum verified.
- [ ] QEMU legacy BIOS boot-menu screenshot/OCR test passes against the latest ISO.
- [ ] Legacy BIOS boot tested on at least one physical PAE-capable computer.
- [ ] Live desktop starts and shuts down cleanly.
- [ ] Installer is present, launches and completes on a disposable test disk.
- [ ] Installed system boots from disk and installs GRUB successfully.
- [ ] Network, audio, graphics, USB and storage tested.
- [ ] APT update and upgrade tested.
- [ ] Backup and recovery tools tested.
- [ ] Default and each advertised optional profile dependency-resolve and install.
- [ ] Idle RAM, boot time and installed disk usage measured.
- [ ] Exact installed package/version manifest, known issues, hardware matrix, checksums and release notes published.

A release is not stable until the applicable checks have been completed and their results recorded. Never test destructive installation on a disk containing data you need.
