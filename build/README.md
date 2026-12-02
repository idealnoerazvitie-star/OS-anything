# Native utility build

The repository contains starter utilities, not a replacement kernel or complete OS.

## Requirements
- C compiler and make (Debian: build-essential).
- Rust/Cargo are optional for the Rust compatibility utility.

## Build for the current host
Run:

    sh scripts/build-tools.sh

The C utility uses conservative optimization and compiler warnings. The Rust tool uses release optimization, LTO and stripping.

## Build for 32-bit x86
A 64-bit build host does not automatically produce i386 binaries. Install a working i686 Linux C cross-toolchain and Rust target/toolchain, then run:

    RUST_TARGET=i686-unknown-linux-gnu sh scripts/build-tools.sh

Set CC to the matching cross-compiler when invoking make:

    make clean all CC=i686-linux-gnu-gcc

Verify binary architecture with file and test on the oldest supported CPU. Do not use -march=native.

This script only builds utilities. It does not create an ISO, add utilities to a live image, or prove hardware compatibility.
