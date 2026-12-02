# OS-anything User Guide
**Development manuscript. Not yet release-specific.**

This is the table of contents for the planned 50–60 page beginner's manual. It will be expanded with tested instructions and screenshots after the first bootable OS exists.

## Contents — 56 chapters
1 Introduction
2 What OS-anything is
3 Free and open-source software
4 Hardware support and limitations
5 Understanding 32-bit x86
6 Debian Bookworm
7 Choosing a test computer
8 Backing up files
9 Understanding ISO images
10 Creating bootable USB media
11 BIOS and UEFI
12 Boot-device menu
13 Live sessions
14 Installer overview
15 Disk partitions
16 Dual boot
17 First boot
18 User accounts
19 Desktop overview
20 Openbox
21 Panel and application menu
22 Files and folders
23 Wired networking
24 Wi-Fi
25 Sound
26 Display settings
27 Keyboard and language
28 APT package manager
29 System updates
30 Removing applications
31 Web browsing on old hardware
32 Documents and spreadsheets
33 Photos and image editing
34 Music and video
35 USB drives
36 Printers and scanners
37 Power management
38 Accessibility
39 Terminal basics
40 Useful commands
41 Hardware reports
42 Storage management
43 Swap and memory
44 Backups and restore
45 Security
46 Firewall basics
47 Startup troubleshooting
48 Graphics troubleshooting
49 Sound and network troubleshooting
50 Package repair
51 GRUB recovery
52 Bug reports
53 Contributing
54 Licenses
55 Glossary
56 Support and further reading

---

## 1. Introduction
OS-anything is being designed for computers that struggle with modern resource-heavy systems. It aims to provide a simple desktop, essential tools and access to Debian software while keeping background activity low. This manuscript is not a substitute for release-specific instructions.

## 2. What OS-anything is
It is a Linux distribution assembled from Debian components: a Linux kernel, Debian user-space packages, a lightweight desktop and project configuration. It is not a new kernel.

## 3. Free software
The project intends to publish its own source code and use free software. Individual applications may have different licenses; the OS license does not replace component licenses.

## 4. Hardware limits
The first target is older 32-bit x86 PCs. Graphics, Wi-Fi, storage and firmware vary. No universal compatibility guarantee is possible. Check the tested hardware list and back up data.

## 5. 32-bit x86
i386 describes a 32-bit x86 instruction set and software ABI. It does not guarantee every old processor can run every modern application.

## 6. Debian Bookworm
The legacy edition plans to use Debian 12 because Debian 13 no longer supplies a regular installer and kernel for 32-bit-only PCs. Read OS-anything's security and support notices before installation.

## 7. Choosing a computer
Record CPU, RAM, graphics, disk and network adapter. A machine may boot a live system yet be too slow for modern websites.

## 8. Backups
Copy documents, photos and important files to a separate device. Open several backed-up files to verify the copy.

## 9. ISO images
An ISO is a disk image, not an ordinary Windows or macOS application. Use official downloads and verify published checksums.

## 10. Bootable USB
Writing an image erases the selected USB drive. The final manual will list verified tools after an OS-anything ISO exists.

## 11. BIOS and UEFI
These firmware interfaces start the computer and load a bootloader. Very old PCs often use legacy BIOS. Each OS release must state supported modes.

## 12. Boot menu
Select USB using the computer's boot-device menu. The key varies by manufacturer. If USB is missing, check the written image, port and firmware settings.

## 13. Live sessions
A live session runs from removable media without immediately installing to the internal disk. It is useful for compatibility checks; persistence is not guaranteed.

## 14. Installer
The installer is planned but is not a released feature. Never follow guessed installer steps on a disk containing important data.

## 15. Partitions
A partition is a defined region of a storage device. Linux commonly uses an EFI System Partition on UEFI systems and a root filesystem. The final layout depends on firmware and installer design.

## 16. Dual boot
Dual boot can be risky on old disks and unusual bootloaders. Back up first. The final guide must explain supported layouts and recovery.

## 17. First boot
Verify startup, keyboard, display, disk detection and login. Connect to a network only when the adapter is supported.

## 18. Accounts
Use a normal account daily and administrator privileges only for system changes. Never share passwords in bug reports.

## 19. Desktop
The planned desktop uses Openbox, a small panel and file manager. Actual screenshots will be added after a release exists.

## 20. Openbox
Openbox is a lightweight window manager controlling windows, menus, focus and shortcuts. It is not a complete desktop by itself.

## 21. Panel
Tint2 is planned for application menu, open windows and system indicators. Release documentation will explain customization.

## 22. Files
Linux paths begin at /. Personal files normally live in the home directory. Avoid changing system directories without understanding the consequences.

## 23. Ethernet
Wired Ethernet is often easiest. If no address is assigned, check cable, router port and driver support.

## 24. Wi-Fi
Some old adapters need firmware not included in a fully free default installation. Any optional firmware must be clearly documented.

## 25. Sound
The plan uses ALSA. Check output device, volume and mute state. Audio support varies by chipset.

## 26. Display
The graphics driver and monitor determine available resolutions. Use documented recovery options if the screen is blank or distorted.

## 27. Keyboard and language
Verify the active layout before entering passwords, especially after changing language.

## 28. APT
APT is Debian's package manager. Install from configured Debian repositories, not random download sites. Package availability varies by release and architecture.

## 29. Updates
Security updates are essential. Use the documented update workflow and do not interrupt package configuration.

## 30. Removing applications
Remove software through the package manager. Review the removal list before confirming; do not delete libraries manually.

## 31. Web browsing
Modern sites can require substantial CPU and memory. A lightweight browser cannot make every site fast. Limit tabs on low-memory machines.

## 32. Documents
A lightweight office suite is planned as an optional group. Complex documents may not render perfectly. Keep originals before editing.

## 33. Photos
Large images use memory. Edit copies rather than overwriting originals.

## 34. Media
Playback depends on format, codecs and hardware acceleration. Older CPUs may not decode high-resolution video smoothly.

## 35. USB drives
Safely unmount or eject before removal. Removing a drive during a write can corrupt data.

## 36. Printers
Support depends on model and available free drivers. Proprietary drivers are not part of the fully free default edition.

## 37. Power
Suspend and hibernation depend on firmware and drivers. They will be advertised only after testing.

## 38. Accessibility
The project intends to support keyboard navigation, high contrast, adjustable fonts and compatible assistive tools.

## 39. Terminal
Commands run with the current user's permissions. Be cautious with commands copied from the internet, especially those that delete files or write to disks.

## 40. Commands
uname -a shows kernel information, free -h memory, df -h filesystem space and lspci PCI devices when installed. Remove private information before sharing output.

## 41. Hardware report
Collect CPU, RAM, graphics, storage and network information. A future report helper should let users review data before sharing.

## 42. Storage
Check free disk space before updates. Keep space for temporary files and package operations.

## 43. Swap
Swap is storage used as slower overflow for memory. It cannot replace physical RAM and can make old hard disks feel unresponsive.

## 44. Backups
Keep a backup separate from the computer and test restoring files. A backup on the same failing disk is not reliable.

## 45. Security
Install updates, use a normal account, choose strong passwords and install trusted packages. Old hardware may no longer receive vendor firmware updates.

## 46. Firewall
A firewall controls network traffic. The project will document its default policy and safe inspection methods.

## 47. Startup recovery
Note the last visible error and recent changes. Disconnect unnecessary USB devices and follow release-specific recovery steps.

## 48. Graphics
A black screen or low resolution may indicate unsupported hardware or a driver issue. Record the exact chipset.

## 49. Sound and network
Check cables, mute state, selected devices and hardware model. For Wi-Fi, record whether the adapter is detected and firmware is missing.

## 50. Package repair
Do not delete package database files. Use Debian's documented repair procedures and back up data before major repairs.

## 51. GRUB
Recovery depends on BIOS/UEFI mode and partition layout. Use instructions written for the exact OS-anything release.

## 52. Bug reports
Include OS version, CPU, RAM, graphics adapter, logs and reproduction steps. Remove passwords, serial numbers and private network details.

## 53. Contributing
Keep contributions small, documented and tested. Prefer Debian packages and established tools. Include licensing for new code, fonts and artwork.

## 54. Licenses
Project code is intended for GPL-3.0-or-later unless stated otherwise. Debian packages retain their own licenses. Releases need license notices and package inventory.

## 55. Glossary
APT: Debian package tools. BIOS: legacy firmware. Debian: free OS project. i386: 32-bit x86. ISO: disk image. Kernel: OS core. Openbox: window manager. Swap: storage used for memory pages. UEFI: modern firmware. X.Org: display server.

## 56. Support
Use Debian documentation for general administration and OS-anything release notes for project-specific behavior. Do not assume another Debian version's instructions apply unchanged.
