# OS-anything reference diagrams

These are conceptual diagrams, not screenshots of a boot-tested system.

## System layers

```mermaid
flowchart TB
  FW[Legacy BIOS firmware] --> GRUB[Bootloader]
  GRUB --> K[Debian Linux kernel 686-pae]
  K --> U[Debian base system and services]
  U --> X[X.Org display server]
  X --> O[Openbox window manager]
  O --> T[Tint2 panel]
  O --> P[PCManFM file manager]
  O --> A[Applications and OS-anything tools]
```

## Safe installation decision

```mermaid
flowchart TD
  A[Start] --> B{Stable, verified ISO available?}
  B -- No --> C[Do not install; wait for tested release]
  B -- Yes --> D[Back up important files]
  D --> E[Verify checksum and hardware support]
  E --> F[Boot live media without changing disk]
  F --> G{Live hardware test passes?}
  G -- No --> H[Record issue; do not install]
  G -- Yes --> I[Use disposable test disk]
  I --> J[Read every partition and bootloader confirmation]
  J --> K[Install and test boot from disk]
```

## Optional application profile flow

```mermaid
flowchart LR
  P[profiles/*.list.chroot] --> E[scripts/enable-profile.sh]
  E --> C[config/package-lists/*.list.chroot]
  C --> L[live-build]
  L --> I[Custom ISO]
  I --> T[Resolve, install and test packages]
```

A successful diagram flow is not evidence that the build or installation has passed testing.
