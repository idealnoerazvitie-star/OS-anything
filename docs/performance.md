# Performance policy

OS-anything targets responsiveness on older 32-bit x86 computers, not benchmark scores on modern PCs.

## Language choices
- C11: small low-level utilities and hardware-facing code.
- Rust: standalone tools where memory safety is valuable and the target is supported.
- POSIX shell: installation, startup glue and administration. Keep scripts short; avoid polling loops and needless subprocesses.
- Debian kernel, drivers and core libraries: reuse maintained upstream components instead of rewriting them.

## Runtime rules
1. Openbox without a compositor by default.
2. No animations, blur, transparency, indexing or telemetry by default.
3. Start only services required by the selected installation.
4. Avoid duplicate network, audio and power-management daemons.
5. Keep browser, office and media apps optional.
6. Prefer event-driven behavior over periodic polling.
7. Never disable security updates or memory protections for marginal speed.
8. Do not apply opaque sysctl or scheduler tweaks without hardware tests and rollback instructions.

## 32-bit compatibility
The primary legacy target is Debian 12 Bookworm i386. Build every shipped binary for the target architecture and check CPU instruction compatibility. Do not use -march=native for distributable binaries. Rust tools should use a supported i686 Linux target and avoid unnecessary dependencies.

## Measurement
Record idle RAM, boot-to-login time, idle CPU, disk footprint and responsiveness on named test machines. Compare changes on the same machine under the same conditions. Never claim perfect compatibility or speed; publish test results and limitations.
