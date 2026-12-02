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
- docs/user-guide.md — user manual manuscript
- website/ — project website

The desktop includes a NetworkManager tray applet, read-only system reporting, an interactive administrator-only APT update helper, a small settings centre, home-directory backup and read-only recovery diagnostics. Optional web, office, media, development and management tools are separated into package profiles under `profiles/`. Synaptic and other larger management tools are available as an opt-in package profile. A first Debian 12 i386 live-build configuration and package lists are now present. The ISO has not yet been built or boot-tested. The installer, hardware compatibility matrix and automated test suite are not complete. Project-created code/documentation are intended for GPL-3.0-or-later unless stated otherwise. Third-party packages retain their own licenses.
