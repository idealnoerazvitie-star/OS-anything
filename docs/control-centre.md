# OS-anything Control Centre

The Control Centre is the central settings and maintenance menu for the Openbox desktop. It is a small shell program rather than a large desktop environment. Open it from the application menu, the OS-anything Control Centre application entry, or **Super + I**.

## Menu interface
The default image includes the small Debian dialog package for a keyboard-navigable text interface. If dialog is unavailable, the program falls back to a plain numbered terminal menu. This keeps the Control Centre usable without an additional menu library.

## Desktop settings
- **Appearance and GTK themes:** opens LXAppearance when installed.
- **Window manager:** opens Obconf for Openbox themes and behavior.
- **Display and resolution:** opens optional LXRandR.
- **Keyboard and mouse:** opens optional LXInput.
- **Desktop and wallpaper:** opens PCManFM desktop preferences.
- **Panel appearance:** opens the current user's Tint2 configuration in Mousepad.
- **Keyboard shortcuts:** opens the current user's Openbox rc.xml configuration.
- **Startup applications:** opens the current user's Openbox autostart file.

Configuration editors operate on the current user's files under ~/.config. Make a backup before manual edits. Invalid Openbox XML or Tint2 syntax can affect the next desktop session.

## Connectivity and audio
- **Network connections:** opens NetworkManager's connection editor.
- **Audio mixer:** opens Pavucontrol when the optional audio profile is installed; otherwise it falls back to ALSA's terminal mixer. The optional profile adds PipeWire and Pavucontrol; it is not required for basic ALSA controls.

## System and maintenance
- **System information:** runs the read-only system report.
- **Hardware compatibility:** runs the read-only architecture, PAE, memory and root-space check. A PAE-capable processor is required by the current 686-pae kernel.
- **Software manager:** opens Synaptic only when the optional administration profile is installed.
- **System updates:** requests administrator authentication and starts the existing interactive APT update helper. Read the proposed package changes before confirming them.
- **Home backup:** runs the home-directory archive helper as the logged-in user. Choose an existing destination outside the home directory, such as a mounted external drive. Archives are not encrypted.
- **Recovery diagnostics:** prints read-only filesystem, block-device, systemd, journal and network information. It does not repair disks or change system settings.

## Installer launcher
The Openbox application menu also contains **Install OS-anything**. It invokes Debian's `debian-installer-launcher` through `su-to-root` so the installer can request administrator privileges. The Debian package is intended for Debian Live systems. The ISO inspection checks the launcher files and verifies that an installer initrd exists at `install/gtk/initrd.gz` or `install/initrd.gz`, the paths used by Debian's live launcher. The live kernel and installer kernel must also be compatible. Launching the installer and completing an installation are still unverified. Do not proceed with partitioning unless you have a verified backup and have identified a disposable target disk.

## Optional components
LXRandR, LXInput and Synaptic are in the optional administration package profile. Pavucontrol is in the optional audio profile. The Control Centre checks for each command before starting it and displays an explanation if it is missing. The default desktop remains intentionally small.

## Troubleshooting
- If the menu does not open, start os-anything-settings from LXTerminal to see terminal output.
- If a menu option reports that a command is missing, install the corresponding Debian package or enable the relevant optional profile in a custom image build.
- If a graphical utility does not appear, check that the desktop session is running and that the command exists.
- If you edit Openbox configuration, validate the XML before restarting the session. Keep a backup of the original file.

The Control Centre is included in the project source and image configuration. Its static structure is tested by CI; interactive operation still needs testing in a booted i386 desktop.
