# OS-anything User Manual

**Development edition — 61 chapters across four parts**

This is the expanded beginner's manual for the OS-anything project. It is designed to become the project's 50–60-page user book when formatted for print. Exact pagination depends on page size, font, margins and screenshots; no final page count is claimed until a PDF is typeset and checked.

> **Important status notice:** OS-anything is still in development. A first Debian 12 Bookworm i386 ISO has been built and structurally inspected, but live boot and installation remain unverified. The initial target is Debian 12 Bookworm i386 with the 686-pae kernel flavour, which requires a PAE-capable processor. The installer, installed-system bootloader, hardware support and all optional application profiles still require real build and hardware testing. Do not install development images on a computer containing data you need.

## Read the manual

1. [Part I — Getting started and installation preparation](manual/part-1-getting-started.md) — project basics, hardware limits, backups, boot media, firmware and installation safety, including use of the read-only hardware suitability report.
2. [Part II — Desktop, settings and applications](manual/part-2-desktop-and-applications.md) — Openbox, Tint2, files, networking, sound, display and peripherals.
3. [Part III — Packages, maintenance and security](manual/part-3-system-maintenance.md) — APT, optional profiles, applications, terminal, hardware reports, storage and memory.
4. [Part IV — Security, recovery and reference](manual/part-4-security-recovery-reference.md) — backups, troubleshooting, GRUB, recovery diagnostics, bug reports, licences and release checks.

## Companion documentation

- [Control Centre guide](control-centre.md)

- [Build environment and package validation](build-environment.md)
- [Release checklist](release-checklist.md)
- [Hardware compatibility matrix](hardware-compatibility.md)
- [Architecture](architecture.md)
- [Roadmap](roadmap.md)
- [Performance policy](performance.md)
- [Release notes template](releases/0.1.0-template.md)

## About screenshots and diagrams

The manual deliberately does not use fabricated screenshots of an operating system that has not yet been built and tested. The current desktop configuration is described in text. Genuine screenshots should be captured from a versioned live ISO after its desktop, installer and utilities have been verified. Each screenshot should include the OS version and the relevant application name. Until then, use the written descriptions and the repository configuration as the source of truth.

## Suggested print layout

For a readable book, use A4 or US Letter paper, 10.5–11 pt body text, 1.15–1.25 line spacing, chapter headings on new pages, code blocks with line wrapping, page numbers, a linked table of contents and a glossary. Add genuine screenshots after hardware validation. A 50–60-page target must be confirmed by exporting and inspecting the final PDF; Markdown source length alone does not establish page count.

## Manual maintenance policy

Every release should identify the manual revision and the OS version it describes. When a menu, package, command or installer screen changes, update the corresponding chapter. Do not turn planned features into instructions until they exist and have been tested.