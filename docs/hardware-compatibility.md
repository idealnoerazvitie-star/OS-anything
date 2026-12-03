# Hardware compatibility matrix

No hardware is marked compatible until a test has actually been performed. Add one row per machine and record the exact configuration.

| Model | CPU / PAE | RAM | Graphics | Storage | Firmware / boot | Network | Result / notes |
|---|---|---:|---|---|---|---|---|
| No physical systems tested yet | — | — | — | — | — | — | Not tested |

## Current minimum compatibility gate

The first image targets Debian 12 Bookworm i386 with the Linux `686-pae` kernel flavour. The processor must support PAE. A 32-bit x86 CPU without PAE is not supported by this first configuration. The live environment also needs sufficient memory to unpack and run the desktop; the project has not established a tested minimum RAM figure yet. The base includes wpa_supplicant, but some Wi-Fi chipsets need non-free firmware that is not bundled by default.

The Hardware Compatibility Check utility reports the CPU model when available, kernel architecture, the PAE flag visible in `/proc/cpuinfo`, memory and root filesystem space. It is a quick screening tool only. It does not test graphics acceleration, Wi-Fi firmware, sound, suspend, USB controllers or installer compatibility.

## Test procedure

1. Record the exact computer model and CPU. Confirm PAE support.
2. Record RAM, graphics adapter, storage controller and network adapters.
3. Record whether the firmware is legacy BIOS or UEFI.
4. Boot the live ISO without installing.
5. Test display, keyboard, pointer, networking, audio, USB and storage.
6. If installation is tested, use a disposable disk and record partitioning and GRUB results.
7. Boot the installed system, test package updates, shutdown and reboot.
8. Record failures and workarounds, not just successful results.

A result applies only to the recorded configuration. Similar model names do not guarantee identical hardware.

## Virtual-machine boot validation

The ISO build workflow runs a QEMU TCG smoke test after structural ISO inspection. It extracts the live kernel and initramfs from the ISO, boots them with the ISO attached as a virtual CD-ROM, and checks whether systemd starts the graphical display manager. This directly boots the extracted live kernel and initramfs under QEMU TCG with the ISO attached as a virtual CD-ROM. It does not exercise the ISO bootloader or firmware menu and does not write to a virtual hard disk.

A passing QEMU test does not prove that the desktop renders correctly, that the installer works, or that the image supports physical hardware. The current kernel flavour is `686-pae`; real processors must support PAE. Test legacy machines individually and keep backups before attempting installation.
