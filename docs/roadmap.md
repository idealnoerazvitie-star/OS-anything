# OS-anything Roadmap

This is a plan, not a claim that features already work.

## Stage 1 — Foundation
- [x] Define lightweight Debian-based 32-bit x86 target.
- [x] Record Debian i386 support constraint.
- [x] Establish black/white/green visual direction.
- [ ] Confirm reproducible build environment and add automated checks.

## Stage 2 — Minimal base
- [ ] Create Debian 12 Bookworm i386 live-build configuration.
- [ ] Build minimal image and verify legacy BIOS boot.
- [ ] Test installation, partitioning, GRUB and recovery.
- [ ] Publish minimum requirements based on measured results.

## Stage 3 — Desktop
- [ ] Add X.Org, Openbox, Tint2, PCManFM and LXTerminal.
- [ ] Implement classic black/white/green theme.
- [ ] Add keyboard shortcuts and menu.
- [ ] Measure idle RAM and boot time on weak hardware.

## Stage 4 — Applications
- [ ] Add editor, archive manager, image viewer and system tools.
- [ ] Add optional web, office, media, graphics and development bundles.
- [ ] Verify package availability for Bookworm i386.
- [ ] Test launch, file associations and removal.

## Stage 5 — OS utilities
- [ ] Welcome/first-run setup.
- [ ] Hardware information and compatibility report.
- [ ] Safe APT update helper.
- [ ] Settings shortcuts, documentation launcher and recovery tools.

## Stage 6 — Installer and release
- [ ] Accessible installer; test BIOS and supported UEFI.
- [ ] Checksums, package manifest and release notes.
- [ ] Reproducibility checks and automated smoke tests.
- [ ] Test a published matrix of older computers.

## Stage 7 — Website and manual
- [x] Initial website.
- [x] User-guide manuscript.
- [ ] Expand into a complete 50–60 page manual.
- [ ] Add screenshots from actual releases.
- [ ] Publish support and end-of-support policies.

A feature is complete only when implemented, dependency-declared, tested and documented accurately.
