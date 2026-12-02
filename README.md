# OS-anything

A lightweight, free and open-source Debian-based Linux distribution for older computers.

**Status: early development. No stable installable ISO is available yet.**

## Goals
- Target legacy 32-bit x86 (i386) computers first.
- Use Debian packages and tools.
- Keep the base small; make heavier applications optional.
- Classic black, white and green design. No AI-style visuals, gradients or unnecessary animation.
- Publish source code, website and a comprehensive user guide.
- Test compatibility and document limitations honestly.

## Important Debian/i386 note
Debian 13 no longer provides an official kernel or installer for 32-bit-only i386 computers. The initial legacy edition therefore needs a Debian 12 (Bookworm) i386 base and a clear security-maintenance/end-of-support plan. See https://www.debian.org/ports/i386/ and https://www.debian.org/releases/trixie/release-notes/.

No OS can guarantee perfect operation on every computer. CPU features, RAM, graphics, storage, firmware and network adapters affect compatibility.

## Planned desktop
Openbox, Tint2, PCManFM, LXTerminal, Mousepad and optional web, office, media, graphics and development applications.

## Repository map
- docs/architecture.md — technical design
- docs/roadmap.md — development stages
- docs/user-guide.md — user manual manuscript
- website/ — project website
- build/ — Debian build configuration and package lists
- scripts/ — development helpers

The installer, bootable ISO, compatibility matrix and automated test suite are not complete. Project-created code/documentation are intended for GPL-3.0-or-later unless a file states otherwise. Third-party packages retain their own licenses.
