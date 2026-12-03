# OS-anything development build — 2026-12-03

This is a development build record, not a stable release announcement.

## Build result

- Build: successful in GitHub Actions using Debian 12 Bookworm live-build
- Architecture: i386
- ISO: `live-image-i386.hybrid.iso`
- Workflow run: [47111880589](https://github.com/idealnoerazvitie-star/OS-anything/actions/runs/47111880589)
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

## What this does not prove

This build record does not claim that the ISO bootloader starts, that the graphical desktop renders, that the installer launches or completes, or that the installed system boots. Physical hardware, networking, audio, graphics and suspend have not been validated.

A QEMU TCG test was run against this ISO. It booted the extracted live kernel/initramfs and systemd reached the graphical display manager after approximately 105 seconds. This confirms the virtual live-kernel boot path; it does not exercise the ISO bootloader or complete an installation.

The selected `686-pae` kernel requires a PAE-capable CPU. Do not install this development image on a disk containing data you need.

## Documentation artifact

The beginner manual now contains 62 chapters across four parts. GitHub Actions generated and checked a 63-page A4 PDF: [manual PDF workflow](https://github.com/idealnoerazvitie-star/OS-anything/actions/workflows/manual-pdf.yml).

## Latest source-quality verification

The expanded Control Centre and package checks passed in [Project quality checks run 47113185966](https://github.com/idealnoerazvitie-star/OS-anything/actions/runs/47113185966): 62 static/smoke checks and 22 package-list checks, with zero failures. This is source-level CI evidence; it is not a graphical runtime or physical-hardware test.
