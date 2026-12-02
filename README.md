# OS-anything

A lightweight, free and open-source Debian-based Linux distribution for older computers.

**Status: early development. No stable installable ISO is available yet.**

## Goals
- Target legacy 32-bit x86 (i386) computers first.
- Use Debian packages and tools.
- Keep the base small; make heavier applications optional.
- Classic black, white and green design.
- Performance-first: minimal services, low idle memory and responsive applications.
- C for small low-level utilities, Rust for safe standalone tools, shell for orchestration.
- Publish source, website and a comprehensive manual.

## Debian/i386 constraint
Debian 13 no longer provides an official kernel or installer for 32-bit-only i386 computers. The initial legacy edition plans to use Debian 12 Bookworm i386 and needs a security-maintenance plan. See https://www.debian.org/ports/i386/.

No OS can guarantee perfect operation on every computer. Hardware and workload matter.

## Code
- src/ — C utilities
- rust/ — Rust tools
- scripts/ — POSIX shell helpers
- profiles/ — opt-in package bundles
- docs/performance.md — performance engineering policy
- docs/architecture.md — system architecture
- docs/roadmap.md — development stages
- docs/user-guide.md — expanded 61-chapter manual index
- docs/manual/ — four manual parts and conceptual diagrams
- docs/release-checklist.md — safe installation and release testing
- docs/hardware-compatibility.md — tested hardware matrix
- docs/releases/0.1.0-template.md — release notes template
- website/ — project website and documentation portal

The desktop includes a NetworkManager tray applet, read-only system reporting, an interactive administrator-only APT update helper, a small settings centre, home-directory backup and read-only recovery diagnostics. Optional web, office, media, development and management tools are separated into package profiles under `profiles/`. Synaptic and other larger management tools are available as an opt-in package profile. A first Debian 12 i386 live-build configuration and package lists are now present. The ISO has not yet been built or boot-tested. Stage 6 adds preflight checks, static tests, release checksum generation and documentation; it does not establish that the installer or GRUB works. GitHub Actions runs static checks on pushes and pull requests. Project-created code/documentation are intended for GPL-3.0-or-later unless stated otherwise. Third-party packages retain their own licenses.


## User manual and website

The expanded beginner manual contains 61 chapters in four parts. Start at [docs/user-guide.md](docs/user-guide.md), or open the [website documentation portal](website/docs.html). The manual covers safe preparation, the planned desktop, applications, APT, backups, security and recovery. It is a development-edition manual, not evidence that the installer or every described component has passed runtime testing. Genuine screenshots are intentionally deferred until a bootable ISO and desktop have been tested. A print-ready PDF and verified 50–60-page pagination remain outstanding.
