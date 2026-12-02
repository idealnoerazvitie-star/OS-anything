# Part I — Getting started and installation preparation

**OS-anything User Manual — development edition**

This part is written for the planned Debian 12 Bookworm i386 edition. Check the release notes before using version-specific instructions. Installation, hardware and package behavior must be verified against an actual release.

## 1. Introduction

OS-anything is a Debian-based Linux distribution project intended to make older computers useful with a restrained desktop and a small default software set. This manual explains the design and safe ways to prepare, use and troubleshoot a future release. It is written for beginners, but it does not pretend that unbuilt features already work. The repository is the source of truth for current status. Check the release notes for the exact version, architecture, package choices and known issues before following any release-specific instruction.

**Practical checks**

Read the project status and release notes first. Confirm that the manual matches the ISO version you intend to use. Treat any feature labelled planned or untested as unavailable until verified.

## 2. What OS-anything is

A Linux distribution combines a kernel, system services, libraries, applications, package repositories, boot configuration and a desktop. OS-anything reuses Debian components rather than replacing the Linux kernel. Its project work focuses on package selection, desktop defaults, helper utilities, documentation and release engineering. This approach avoids duplicating mature driver and security work. The desktop target is intentionally modest: X.Org, Openbox, Tint2 and PCManFM, with optional applications kept separate so a small installation need not include everything.

**Practical checks**

Distinguish the project from the Linux kernel and from Debian itself. When diagnosing a problem, identify whether it belongs to hardware, Debian, the desktop component or OS-anything configuration.

## 3. Free and open-source software

The project aims to publish its own code and documentation under free licences. That does not mean every file on a computer has one licence. Debian packages retain their individual copyright and licence terms, fonts and artwork may have separate conditions, and firmware can have special redistribution terms. The default image is intended to use Debian main and free software. A user should not assume that optional repositories or third-party downloads are approved by the project.

**Practical checks**

Prefer packages from configured Debian repositories. Read licence notices when redistributing a modified image. Keep attribution and copyright notices with artwork and code. Report missing licence information before a release.

## 4. Hardware support and limitations

The initial target is 32-bit x86, commonly called i386 in Debian package architecture names. The planned kernel flavour is 686-pae, which requires a processor with PAE support. This excludes some very old CPUs even if they are described as 32-bit. Graphics, Wi-Fi, sound and storage controllers also need compatible drivers. A computer may boot the live system but still be too slow for current websites or high-resolution video. No universal hardware guarantee is possible.

**Practical checks**

Record the exact CPU model and check PAE capability. The Hardware Compatibility Check utility displays the detected architecture, PAE flag, memory and root-filesystem space. It is informational, not a full compatibility test or benchmark. Compare the machine with the project's tested hardware matrix. Test the live environment before installation and do not infer compatibility from a similar model number.

## 5. Understanding 32-bit x86

32-bit x86 describes a processor instruction-set family and software environment, not a promise that all programs will run. Some current applications are distributed only for 64-bit systems, and some web services are demanding even when a 32-bit browser exists. Address-space limits also constrain individual processes. A 32-bit operating system can be useful on suitable legacy hardware, but it is not a way to make an unsupported processor modern.

**Practical checks**

Check the architecture of every application before installing it. Avoid mixing packages from different Debian releases. If a required program has no i386 build, look for a supported alternative rather than forcing an incompatible package.

## 6. Debian Bookworm and support

The initial legacy build is based on Debian 12 Bookworm i386 because Debian 13 no longer provides the same regular installer and kernel support for 32-bit-only PCs. This is a compatibility decision, not a claim that Bookworm is a permanent base. Older releases eventually leave security support. Before installing a long-lived system, review the current Debian support policy and OS-anything's own migration notice. A distribution must not promise security maintenance it cannot deliver.

**Practical checks**

Check the current support status before installing or exposing the machine to untrusted networks. Apply available security updates. Do not use an obsolete image as a permanent internet-facing server.

## 7. Choosing a test computer

A useful test machine should have a known CPU, working memory, a storage device that can be safely erased if installer testing is needed, and a network connection for package tests. Record the computer model and component identifiers. A machine with a failing disk or unstable power supply can produce misleading operating-system errors. For the first test, boot from removable media without modifying internal storage.

**Practical checks**

Write down CPU, RAM, graphics, disk capacity, network adapter and firmware mode. Check disk health if possible. Use a spare computer or a disposable disk for installation experiments.

## 8. Back up important files

Installation and USB-writing operations can destroy data. A backup is useful only if it is separate from the device being changed and can be read again. Copy documents, photos, browser exports and configuration files to another disk or trusted storage location. Do not rely on a single copy on the same computer. The OS-anything home-backup helper creates a compressed archive, but it does not encrypt it and does not replace a complete system backup.

**Practical checks**

Copy important files to a separate device. Open a sample of copied documents and photos. Keep the backup disconnected during disk partitioning. Protect archives because they may contain private information.

## 9. Understanding ISO images

An ISO image is a sector-oriented image containing boot files and a filesystem. It is not installed by double-clicking it like an ordinary application. A hybrid image may be written to a USB device and booted on compatible firmware. Always obtain images from a trusted project release location and compare the checksum published alongside the image. A matching checksum detects accidental corruption and helps confirm that the downloaded file matches the published file.

**Practical checks**

Download the ISO and its SHA-256 checksum from the same trusted release. Run sha256sum on Linux or an equivalent trusted checksum utility. Compare the full value character by character before writing the image.

## 10. Creating bootable USB media

Writing an ISO to USB overwrites the selected device. A mistaken selection can erase an external hard drive. Identify the USB stick by capacity and model, not by an assumption that it will always be /dev/sdb. Close file-manager windows using the drive and unmount its partitions before writing. Use a reputable image-writing tool and follow its instructions. The project should publish a verified tool recommendation only after testing the release media.

**Practical checks**

Back up the USB stick first. Disconnect unrelated external drives. Confirm the target device in the writing tool. Re-check the device name and capacity immediately before starting. Wait for the write and verification process to finish.

## 11. BIOS and UEFI

Firmware initializes hardware and chooses a boot device. Legacy BIOS and UEFI have different boot mechanisms and partition expectations. The initial OS-anything image targets legacy BIOS boot. Do not assume UEFI boot works merely because the ISO is hybrid. Secure Boot can also prevent an unsigned boot chain from starting. Firmware menus vary by manufacturer and model.

**Practical checks**

Find the firmware mode in the computer setup utility. Read the release's supported boot modes. Do not change disk partition tables or disable firmware security settings without understanding why the change is required.

## 12. Opening the boot-device menu

Many computers show a temporary boot menu when a key is pressed immediately after power-on. The key varies: common examples include F12, F11, Esc or F8, but the manufacturer's documentation is authoritative. Select the USB device once it appears. If it does not appear, check whether the image was written correctly, try another port and review firmware boot settings. Do not change unrelated settings at random.

**Practical checks**

Read the computer or motherboard manual for the correct key. Insert the USB before powering on. Choose the USB entry that matches the supported firmware mode. If boot fails, record the exact message and hardware details.

## 13. Live sessions and safe testing

A live session runs the operating system from removable media and memory. It is a convenient way to check whether the display, keyboard, pointer, network and sound work before installing. Changes may not persist after shutdown unless a release explicitly supports persistence. A live session is not proof that the installer works or that the installed system will boot from the internal disk.

**Practical checks**

Choose the live option only if it is present in the tested image. Check hardware without opening the installer. Shut down cleanly and remove the USB only when the system has powered off.

## 14. Installer status and safe expectations

The repository currently requests Debian Installer live integration in its build configuration. That request is not proof that the resulting ISO contains a complete installer, or that partitioning and bootloader installation work. The release checklist requires checking the actual image and testing on a disposable disk. Until a release has passed those tests, treat installation instructions as preparation guidance rather than a guarantee.

**Practical checks**

Do not start installation on a disk containing important data. Confirm that the installer is present in the exact ISO. Stop if the installer shows an unexpected disk layout or proposes erasing a disk you did not select.

## 15. Partitions and filesystems

A partition is a defined region of a storage device. A filesystem organises files and directories within a partition. Linux installations commonly use an ext-family filesystem for the root filesystem, while swap may be configured separately. Partitioning can erase data and the correct layout depends on firmware, disk size and whether another operating system must remain installed. Never copy a partition recipe from a different machine without checking device names and firmware mode.

**Practical checks**

Identify disks by model and capacity. Read every proposed create, delete and format operation. Keep a backup outside the computer. If the installer layout is unclear, cancel rather than guessing.
