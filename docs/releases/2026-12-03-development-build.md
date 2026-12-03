# OS-anything development build — 2026-12-03

This is a development build record, not a stable release announcement.

## Build result

- Build: successful in GitHub Actions using Debian 12 Bookworm live-build
- Architecture: i386
- ISO: `live-image-i386.hybrid.iso`
- QEMU-enabled workflow run: [47111880589](https://github.com/idealnoerazvitie-star/OS-anything/actions/runs/47111880589)
- Artifact: [ISO and build evidence](https://github.com/idealnoerazvitie-star/OS-anything/actions/runs/47111880589/artifacts/15723127861)
- Artifact retention: 14 days from upload
- SHA-256: `773ed998b1d89121665f37b504cb9b44665b7cab2659dbd03ebdaaebe197e847`

## Structural inspection

The generated ISO passed checks for:

- ISO9660 filesystem and El Torito boot metadata
- Live kernel, initramfs and compressed live root filesystem
- Installed `debian-installer-launcher` and `dialog` packages in the live root
- OS-anything Control Centre launcher, script and desktop entry
- Openbox Control Centre menu entry and Super+I keyboard shortcut

## QEMU live-kernel validation

The same workflow then booted the extracted live kernel and initramfs under QEMU TCG with the ISO attached as a virtual CD-ROM. The test used 2 GiB of virtual RAM and a PAE-capable virtual CPU. Systemd reached the graphical display manager after approximately **105 seconds**.

This is a successful virtual live-kernel/initramfs boot test. It does **not** exercise the ISO's El Torito/BIOS bootloader or boot menu. It also does not prove that the graphical greeter or Openbox desktop renders correctly, that the Control Centre works interactively, that the installer launches or completes, or that the installed system boots.

## What remains unverified

- Actual legacy BIOS boot from the ISO bootloader and menu
- Visible graphical greeter and interactive desktop
- Control Centre interactive operation
- Debian Installer launch and complete installation to a disposable disk
- GRUB installation and installed-system boot
- Physical hardware, networking, audio, graphics acceleration, suspend and peripheral support

The selected `686-pae` kernel requires a PAE-capable CPU. Do not install this development image on a disk containing data you need.

## Documentation artifact

The beginner manual contains 62 chapters across four parts. GitHub Actions generated and checked a 63-page A4 PDF: [latest verified manual PDF build](https://github.com/idealnoerazvitie-star/OS-anything/actions/runs/47116750402).

## Latest source-quality verification

The expanded Control Centre, installer menu, BIOS-test hardening and package-manifest checks passed in [Project quality checks run 47116497805](https://github.com/idealnoerazvitie-star/OS-anything/actions/runs/47116497805): 71 static/smoke checks with zero failures. Package resolution also passed for the default image and every optional profile. The latest manual PDF workflow [47117342434](https://github.com/idealnoerazvitie-star/OS-anything/actions/runs/47117342434) completed successfully and verified 63 A4 pages, including the QEMU status, installer initrd path and kernel-compatibility note. This is source-level CI evidence; it is not a graphical runtime or physical-hardware test.
