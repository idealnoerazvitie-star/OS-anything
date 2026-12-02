# Part IV — Security, recovery and reference

**OS-anything User Manual — development edition**

This part is written for the planned Debian 12 Bookworm i386 edition. Check the release notes before using version-specific instructions. Installation, hardware and package behavior must be verified against an actual release.

## 1. Backups and restoration

A backup should be separate from the original device and tested by restoring sample files. The OS-anything backup helper archives the current user's home directory into an existing writable destination and checks that the archive can be listed. It does not encrypt the archive, include every system setting or create a bootable recovery image. Anyone who can read the archive may be able to read its contents.

**Practical checks**

Choose a mounted external drive as the destination. Keep the drive disconnected after backup. Test extraction of a few files into a temporary folder before relying on the archive.

## 2. Security basics

Use a supported operating-system release, install security updates, choose strong unique passwords and avoid running unknown programs. Keep administrator access limited. Physical access can bypass many software protections, so protect laptops and removable backups. Old hardware may no longer receive firmware updates from its manufacturer. A low-resource system still needs security controls; performance is not a reason to disable them.

**Practical checks**

Update from trusted repositories. Lock the session when unattended. Remove software you do not use. Do not run commands or scripts whose purpose you do not understand.

## 3. Firewall concepts

A firewall filters network traffic according to rules. A desktop computer behind a home router may already receive some network protection, but that does not replace host security. Firewall rules can also block file sharing, printing or remote access. OS-anything should document its default firewall policy only after that policy is implemented and tested; this manual does not claim that a firewall is preconfigured.

**Practical checks**

Check whether a firewall service is installed and active before assuming protection. Do not copy a server firewall recipe to a desktop. Record required network services before changing rules.

## 4. Startup troubleshooting

A boot problem can originate in firmware, boot media, GRUB, the kernel, initramfs, filesystem or a hardware fault. Note the last message shown and whether the failure occurs before or after the boot menu. Disconnect unnecessary USB devices and try the known-good boot media again. Avoid repeatedly attempting filesystem repairs on a disk that may be failing.

**Practical checks**

Photograph or transcribe the exact error. Record firmware mode and recent changes. Use recovery instructions for the exact OS-anything release, not a random command sequence from another distribution.

## 5. Graphics troubleshooting

A blank screen, distorted image or low resolution can result from a cable, monitor input, unsupported graphics chipset or driver issue. If the machine boots but the desktop does not start, a text console may still be available. Do not install random binary drivers. Record the graphics adapter and the point at which the display fails.

**Practical checks**

Check monitor input and cable first. Record the graphics chipset and monitor model. If changing a display setting makes the screen unusable, restore the previous configuration from a text console or another account.

## 6. Sound and network troubleshooting

For sound, check mute state, physical controls and selected output before assuming the driver is missing. For networking, check cable or radio state, adapter detection, IP configuration and DNS separately. A connected interface without internet access may be a router or DNS issue. Save the exact error messages rather than describing the problem only as 'does not work'.

**Practical checks**

Test one connection path at a time. Record device models and whether they appear in the system report. Remove passwords and private addresses from any public report.

## 7. Package repair

APT can become interrupted if power fails during package configuration. The correct repair depends on the exact error and package state. Do not delete files under /var/lib/dpkg or manually edit package database records. Avoid running multiple package managers simultaneously. If the disk is full, free safe space before attempting repair.

**Practical checks**

Read the full APT error and save it. Check free space and network connectivity. Use Debian's documented recovery commands for the specific error and review every proposed package change.

## 8. GRUB and bootloader recovery

GRUB loads the Linux kernel. Recovery depends on whether the computer uses legacy BIOS or UEFI, which disk contains the bootloader and how partitions are arranged. A command that is correct for one layout can overwrite another system's boot code. The current OS-anything installer and installed bootloader path have not yet been proven in a released ISO.

**Practical checks**

Identify firmware mode and disk layout first. Use a disposable test disk when validating repair instructions. Do not run grub-install against a guessed device. Keep installation media and a verified backup available.

## 9. Read-only recovery diagnostics

The OS-anything Recovery Diagnostics helper reports filesystem space, block devices, failed systemd units, recent warnings and network addresses. It is intended to gather clues without modifying disks or repairing services. Some information may be unavailable if a command is not installed or permissions are restricted. A warning in the journal is not automatically the cause of a problem.

**Practical checks**

Run the diagnostics helper and review the output. Note which sections are unavailable. Share only the relevant lines after removing private details.

## 10. Bug reports that help

A useful bug report states the OS version, ISO or Git commit, CPU, RAM, graphics adapter, storage, firmware mode and exact steps that reproduce the problem. Include the relevant error message and whether the problem happens every time. Avoid attaching full logs without checking for passwords, usernames, serial numbers, public IP addresses or private filenames.

**Practical checks**

Use a short descriptive title. State what you expected and what happened. Include only relevant logs and explain any changes made before the problem started.

## 11. Contributing safely

Contributions should be focused, documented and tested. Prefer Debian packages and established tools instead of writing replacements without a measured need. Shell scripts should quote variables, validate inputs and avoid destructive defaults. Desktop configuration should be checked for valid XML. New artwork, fonts and code need clear licensing and attribution.

**Practical checks**

Open a small change with a clear explanation. Run scripts/test-project.sh. Do not mark hardware or installer work complete without testing it. Update the manual and roadmap when behavior changes.

## 12. Licences and third-party components

The project intends its own code and documentation to use GPL-3.0-or-later unless a file says otherwise. Third-party applications, themes, icons and fonts keep their own licences. A distribution release should include the required copyright notices and an accurate installed-package inventory. The package-input list generated by the release helper is only a record of requested package names, not a complete installed-package manifest.

**Practical checks**

Check licences before redistributing modified components. Preserve notices and source offers where required. Do not describe the entire distribution as one licence if components have different terms.

## 13. Glossary

APT is Debian's package-management tool. BIOS is legacy system firmware. Debian is a free operating-system project. GRUB is a bootloader. i386 is Debian's 32-bit x86 architecture name. ISO is a disk-image format. Kernel is the core of the operating system. Openbox is a window manager. PAE is an x86 memory-address extension required by the selected 686-pae kernel. Swap is disk-backed memory. UEFI is modern firmware. X.Org provides the display server used by the planned desktop.

**Practical checks**

When reading an error, identify the component named in the message. Search documentation for that component and the Debian release in use. Do not assume that similarly named tools have identical options.

## 14. Support and further reading

For Debian package and system administration questions, use documentation matching Debian Bookworm. For OS-anything-specific behavior, consult the repository README, release notes, roadmap, release checklist and hardware matrix. A support request should include the exact release and hardware details but never passwords or private keys. If no stable release exists, treat the project as development software and avoid installing it on a computer needed for daily work.

**Practical checks**

Check the repository for the latest status before testing. Search existing issues before opening a new one. State whether the issue is reproducible on a clean live session or installed system.

## 15. Release checklist and known limitations

A release is ready only after its ISO has been built, checksummed, booted and tested. The installer must be present and complete on a disposable disk; the installed system must boot through its bootloader; networking, sound, graphics, storage, updates, backup and recovery must be exercised. Optional profiles must resolve and install. Hardware results should list exact tested machines. A successful static code check is useful but cannot replace these tests.

**Practical checks**

Before distributing an ISO, complete every required item in docs/release-checklist.md. Publish known issues and checksums. Never call a release stable while required installer, boot or hardware tests remain unchecked.
