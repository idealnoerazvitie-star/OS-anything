# Part III — Packages, maintenance and security

**OS-anything User Manual — development edition**

This part is written for the planned Debian 12 Bookworm i386 edition. Check the release notes before using version-specific instructions. Installation, hardware and package behavior must be verified against an actual release.

## 1. APT and Debian packages

APT installs and removes software using configured repositories and package metadata. It resolves dependencies and tracks installed versions. Packages should come from repositories intended for the installed Debian release and architecture. Mixing stable, testing and third-party repositories can replace core libraries and make a system difficult to repair. A package name in an optional profile is not proof that the complete profile has been installed successfully.

**Practical checks**

Check /etc/os-release and dpkg --print-architecture before following package instructions. Read the package manager's proposed changes. Do not add repositories copied from unrelated tutorials.

## 2. Installing software safely

Install applications through the configured package manager. Search for the package name, check its description and verify that it is built for the system architecture. Optional OS-anything profiles are source package lists that can be enabled before building a custom image; they are not a one-click installer for an already running system. Package availability can change as Debian repositories evolve.

**Practical checks**

Prefer Debian's official package index. Review dependencies and disk space before confirming. If APT reports unresolved dependencies, stop and diagnose repository configuration rather than forcing installation.

## 3. System updates

Updates fix bugs and security issues. The OS-anything update helper refreshes package indexes and then starts an interactive upgrade, allowing the administrator to review package changes. Read the proposed removals and replacements before accepting. Keep the computer connected to reliable power and avoid interrupting package configuration. A successful command does not mean every application is supported indefinitely.

**Practical checks**

Back up important data before major upgrades. Run updates from a trusted network. Review package prompts and reboot when a kernel or critical system component requires it.

## 4. Removing applications

Removing a package may also remove dependent software. APT displays the proposed changes before proceeding. Do not delete program files manually to uninstall an application: doing so leaves package records and dependencies inconsistent. Configuration files may remain after ordinary removal, which can be useful if you later reinstall the program.

**Practical checks**

Read the complete removal list. Cancel if core desktop, network or boot packages are unexpectedly listed. Keep user documents separate from package-managed program files.

## 5. Optional application profiles

OS-anything keeps larger applications out of the default image. Separate profiles group web, office, media, development, audio and optional administration tools. The enable-profile helper copies one profile into the live-build package-list directory. That affects a future image build; it does not install packages into the running computer. Enabling multiple profiles increases ISO size, disk use and memory pressure when applications run.

**Practical checks**

From the repository root, run the helper with a documented profile name, for example `sh scripts/enable-profile.sh audio`. Review the copied package list before building. Remove the copied list to disable a profile. Run live-build and verify package resolution before advertising the result.

## 6. Web browsing on older computers

Modern websites often use large scripts, images, video and background workers. A lightweight operating system cannot eliminate the CPU and memory cost of a complex page. Firefox ESR is proposed as an optional browser profile, but actual i386 package resolution and runtime performance must be verified for each release. Browser support and security updates are especially important; do not use an obsolete browser for sensitive activity.

**Practical checks**

Keep the browser updated. Limit open tabs and extensions. Avoid downloading executable files from unknown sources. If a website is too slow, try a simpler view rather than disabling browser security features.

## 7. Documents and spreadsheets

AbiWord and Gnumeric are included in the optional office profile proposal. They can handle many common word-processing and spreadsheet tasks, but complex formatting, macros and newer proprietary file features may not transfer perfectly. Keep the original file and save an editable working copy. For important documents, export a PDF and compare its appearance before sharing.

**Practical checks**

Test the actual file format needed by your school or workplace. Check page breaks, fonts, formulas and charts. Do not assume that every Microsoft Office feature is supported.

## 8. Music, video and image files

The optional media profile proposes MPV and Audacious. Playback depends on file format, codec availability, audio output and CPU capability. High-resolution video can exceed the decoding capacity of older processors. Image editors and large photos can also consume substantial memory. Keep original media files before converting or editing.

**Practical checks**

Test a short sample before converting a large collection. Use a resolution and format appropriate to the hardware. Do not install codec packs from untrusted download sites.

## 9. USB storage and safe removal

USB storage may contain a mounted filesystem while applications still have files open. Removing the device during writes can corrupt data. Use the file manager's eject or unmount action and wait for confirmation. If a drive does not appear, check the cable, port and system device list before formatting it. Formatting destroys existing filesystem contents.

**Practical checks**

Copy a small test file first. Unmount before unplugging. Never accept a format prompt until you have confirmed the device identity and made a backup.

## 10. Power management

Suspend and hibernation depend on firmware, kernel drivers, swap configuration and hardware support. A laptop may wake with a blank screen or lose network connectivity if a device driver has a bug. Do not advertise power-management features as supported until tested on the exact model. On a machine used for important work, save files before trying suspend.

**Practical checks**

Test suspend with no unsaved work. Check keyboard, display, network and audio after resume. If the system fails to wake, record the model and logs and use normal shutdown procedures when possible.

## 11. Accessibility and readability

A usable desktop should support readable text, keyboard operation and sufficient contrast. Some assistive technologies require additional packages or services. Increasing font size can improve readability but may cause older applications to use more screen space. Keyboard navigation varies by application. Accessibility should be tested with real users and hardware rather than assumed from theme settings.

**Practical checks**

Try keyboard-only navigation through menus and dialogs. Choose a high-contrast theme and comfortable font size. Document any application that cannot be operated without a mouse.

## 12. Terminal fundamentals

A terminal runs commands using the permissions of the current account. Commands can inspect files, launch applications and administer the system. A command copied from a website may have side effects that are not obvious. Read each command before running it, especially when it uses sudo, pipes, redirection, recursive deletion or raw disk devices.

**Practical checks**

Start with read-only commands such as uname, free, df and lsblk. Ask what a command does before running unfamiliar instructions. Never paste a password into a terminal command.

## 13. Useful diagnostic commands

uname -a reports kernel information. free -h shows memory and swap. df -h reports mounted filesystem usage. lsblk -f lists block devices and filesystem information. ip address shows network interfaces. lspci lists PCI devices when the package is installed. Some commands may be absent from a minimal image or restricted by permissions. Diagnostic output can contain device identifiers and network details.

**Practical checks**

Run only the command needed for the problem. Read output before sharing it. Remove serial numbers, public addresses, usernames and other private details from reports.

## 14. System and hardware reports

The OS-anything system report helper collects operating-system, kernel, CPU, memory, storage and available device information. Its output is intended for troubleshooting, not for public posting without review. Hardware tools may be missing on a minimal installation, so a report can contain unavailable notices. A hardware report cannot prove that every device is fully functional.

**Practical checks**

Run the report from its desktop launcher or command. Read the output and redact private information before sharing. Include the computer model and exact problem description.

## 15. Storage space and health

A nearly full root filesystem can prevent updates, logins or application launches. df reports mounted filesystem space; lsblk describes block devices and partitions. SMART tools can inspect supported storage devices, but not every USB bridge exposes health data. A drive that clicks, disconnects or reports read errors may be failing. Repeated tests can worsen a failing disk, so prioritise copying important data.

**Practical checks**

Check free space before updates. Remove only files you recognise. If a disk shows signs of failure, stop unnecessary writes and copy irreplaceable files to another device.

## 16. Memory and swap

RAM holds active program data. Swap provides slower backing storage when memory is under pressure, usually on disk. Swap can prevent some out-of-memory failures but cannot make a machine with very little RAM feel fast. On a mechanical hard drive, heavy swapping can make the desktop extremely slow. Browser tabs, office documents and video are common sources of memory pressure.

**Practical checks**

Use free -h to inspect memory and swap. Close applications that are no longer needed. Do not create or resize swap partitions using guessed commands; follow release-specific instructions and back up data first.
