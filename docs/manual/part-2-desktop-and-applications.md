# Part II — Desktop, settings and applications

**OS-anything User Manual — development edition**

This part is written for the planned Debian 12 Bookworm i386 edition. Check the release notes before using version-specific instructions. Installation, hardware and package behavior must be verified against an actual release.

## 1. Dual boot planning

Dual boot means keeping more than one operating system on a computer. It adds complexity: bootloaders, partition tables, filesystem resizing and firmware mode must agree. An update to one system can affect the boot menu. The safest beginner approach is to test OS-anything on a separate disk first. If sharing a disk, create a verified backup and use documentation written for the exact operating systems involved.

**Practical checks**

Record the existing partition layout before making changes. Confirm which system owns the bootloader. Never format a partition merely because its label looks unfamiliar.

## 2. First boot checks

After a successful first boot, check basic operation before installing extra software. Confirm that the keyboard layout is correct, the pointer responds, the screen is readable and the home directory is writable. Check that the system clock is sensible. If networking is unavailable, note the adapter model rather than repeatedly changing settings. A first-boot checklist helps separate configuration issues from hardware incompatibility.

**Practical checks**

Test keyboard, pointer, display, storage and network. Open the file manager and terminal. Shut down and reboot once to check basic startup consistency.

## 3. User accounts and privileges

Use a normal user account for everyday tasks. Administrative privileges allow software installation, service changes and disk operations, so they should be used only when needed. Do not run desktop applications as root to work around a permission problem. Choose a strong, unique password and never include it in a screenshot, log or support request. If multiple people use the computer, give each person a separate account.

**Practical checks**

Lock the session when leaving the computer. Enter administrator credentials only into trusted system prompts. Review the command before running it with sudo or another privilege mechanism.

## 4. Desktop overview

The planned desktop is intentionally small. Openbox manages windows and desktop menus; Tint2 provides a panel; PCManFM manages files and can provide desktop icons. LXTerminal provides a terminal. These components are separate projects, so each has its own settings and documentation. The final appearance may change between development builds. Screenshots should be added to the manual only after they are captured from a real, identified release.

**Practical checks**

Learn the application menu, panel, window controls and file manager first. If an icon or menu entry is missing, check whether the corresponding package is installed.

## 5. Openbox window manager

Openbox is a window manager: it controls window placement, focus, borders, keyboard shortcuts and menus. It does not provide every service normally associated with a full desktop environment. OS-anything seeds an Openbox configuration for new users. Existing accounts may retain older settings in their home directory and therefore may not automatically receive later defaults.

**Practical checks**

Open the desktop menu with the configured mouse action or keyboard shortcut. Use Obconf, when installed, to inspect supported window settings. Back up configuration files before editing XML by hand.

## 6. Panel and application menu

Tint2 displays running windows and system indicators in a compact panel. Its configuration is stored in the user's home configuration directory. The Openbox menu is a separate XML file. A malformed menu file can prevent expected entries from appearing, so make one small change at a time and keep a backup. Menu items only work if their command and application are installed.

**Practical checks**

Use the menu's reload option after a configuration change. If the panel disappears, restart the session or launch tint2 from a terminal to view errors. Restore the backup if the menu no longer parses.

## 7. Files and folders

Linux uses a single directory tree beginning at /. Your personal files are normally stored in your home directory. System configuration is commonly under /etc, installed programs under /usr, and temporary files in designated temporary locations. Do not treat every folder as a place to store personal documents. File names are case-sensitive on typical Linux filesystems.

**Practical checks**

Use the file manager for ordinary copying and moving. Check the destination before replacing files. Avoid deleting hidden configuration folders unless you know which application owns them.

## 8. Wired networking

Wired Ethernet is usually straightforward when the adapter is supported. NetworkManager manages network connections and the panel applet can show status and available controls. A cable link does not always mean internet access: the router, DHCP service, DNS and upstream connection can fail independently. Record whether the interface is detected and whether it receives an IP address.

**Practical checks**

Check the cable and router port. Open the network menu and inspect connection state. If still offline, record the adapter model and the output of ip address and ip route, removing public IPs if privacy matters.

## 9. Wi-Fi and firmware

Wi-Fi support depends on the adapter chipset and its driver. Some devices need firmware that may not be included in a fully free default image. A missing Wi-Fi network list does not necessarily mean the radio is broken. Identify the exact adapter and check Debian's documentation and the project's policy for firmware. Do not download random driver installers from file-sharing sites.

**Practical checks**

Check whether the wireless adapter appears in hardware reports. Record the chipset and any firmware error messages. Use only trusted, documented firmware sources and understand their licensing.

## 10. Sound devices and volume

Sound can involve several layers: the hardware codec, kernel driver, ALSA device, audio server and desktop volume controls. A muted output or wrong selected device can look like a driver failure. Older machines may have multiple audio outputs or unusual analogue jacks. The default desktop includes basic ALSA command-line utilities. A separate optional audio profile adds PipeWire, its PulseAudio compatibility service, WirePlumber and Pavucontrol. Enable it in the source checkout with `sh scripts/enable-profile.sh audio` before building; this does not install audio packages into a running system.

**Practical checks**

Check physical volume controls and mute switches. Inspect the selected output device. Test headphones and speakers separately. Record the sound chipset and error messages if no device appears.

## 11. Display resolution and graphics

The graphics driver and monitor determine available resolutions. Older integrated graphics may have limited acceleration or incomplete support. A display that works at a low resolution may still be using a fallback mode. The optional LXRandR utility can provide display controls when installed. Do not install proprietary drivers from untrusted sources to fix a display issue.

**Practical checks**

Check the monitor cable and input. Use the display tool only if it is installed. Record the graphics adapter and current resolution before changing settings.

## 12. Keyboard layout and language

Keyboard layout controls which characters are produced by each key. It is easy to mistype a password after switching layouts. Language settings may affect application menus, date formats and text rendering, but do not necessarily change every application immediately. Some language packs are optional and can increase disk use.

**Practical checks**

Test special characters in a harmless text editor before entering credentials. Keep a note of the active layout indicator. Log out and back in if an application needs a new language environment.

## 13. Appearance and themes

LXAppearance manages GTK themes, icons and related desktop preferences when installed. A theme changes presentation but should not be confused with a system-wide performance improvement. Very elaborate themes can use more memory or render poorly on older graphics hardware. Keep a simple, high-contrast theme available so controls remain readable.

**Practical checks**

Open Appearance from the settings centre if the tool is installed. Change one setting at a time. If text or controls become difficult to read, restore the default theme.

## 14. Window and display settings

Obconf exposes Openbox settings such as window placement and theme choices. Display settings are handled separately. A setting change can affect all windows in a session, so save the current configuration before experimenting. The OS-anything settings centre is a small launcher menu rather than a new settings framework; it opens existing tools and reports when an optional tool is absent.

**Practical checks**

Try one setting and check its effect before changing another. Keep a backup of ~/.config/openbox. If the desktop becomes unusable, use a terminal or another account to restore the saved configuration.

## 15. Printers, scanners and peripherals

Printer support varies by model, protocol and available driver. Some printers work with standard network protocols while others need vendor software that may not support 32-bit Linux. Scanners have similar compatibility limits. USB devices can require firmware or kernel support. Check Debian's hardware documentation and the exact device model before purchasing hardware for an old computer.

**Practical checks**

Connect one device at a time. Check whether it appears in the system report or device list. Do not install unsigned drivers from unknown websites. Record model numbers and connection type when seeking help.


## 16. OS-anything Control Centre

The Openbox menu includes an **Install OS-anything** entry. It starts Debian's `debian-installer-launcher` through the `su-to-root` privilege helper. This package is designed for Debian Live systems. The ISO inspector checks the entry, executable and Debian Installer initrd payload at the path expected by Debian's live launcher (`install/gtk/initrd.gz` or `install/initrd.gz`). The live and installer kernels must be compatible. The installer has not yet been launched or validated through a complete installation. Never continue to disk partitioning unless your backup is verified and the selected target disk is disposable.


The OS-anything Control Centre is the central menu for desktop settings and common maintenance tools. On the current desktop configuration, press **Super + I** or choose **Control Centre** from the Openbox application menu. The menu uses the small Debian `dialog` program when available. If it is missing or the text mode is requested, the tool provides a numbered terminal menu instead.

The categories group appearance and GTK themes, Openbox window settings, display resolution, keyboard and mouse settings, desktop wallpaper, Tint2 panel configuration, keyboard shortcuts, startup applications, network connections, audio, system reports, hardware suitability, software management, updates, backups and recovery diagnostics. Some settings applications are optional and are checked before launch. If a message says that a tool is missing, enable the appropriate optional package profile in a custom image build rather than assuming the feature is broken.

The audio option opens Pavucontrol when the optional audio profile is installed. Otherwise it falls back to the ALSA terminal mixer. Display and keyboard/mouse settings may require the optional administration profile. Synaptic is optional and requires administrator authentication for package changes.

Some categories open configuration files in the text editor. These files affect the next desktop session. Incorrect XML or Tint2 syntax can prevent settings from loading. Make a copy before editing, change one setting at a time and keep the original file so it can be restored. The Control Centre does not silently change system-wide configuration when you open these editors.

**Practical checks**

- Try **Super + I** and confirm that the Control Centre menu opens.
- Select an optional tool only after checking that its package is installed.
- Use the system report and hardware check as read-only diagnostics.
- Review package changes before confirming an update or software installation.
- Back up configuration files before editing them manually.
- Do not treat the presence of a menu entry as proof that a hardware device or installer is supported.
