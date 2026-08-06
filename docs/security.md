# Security model

## Goals

- Boot a **minimal** Linux that drives the Waveshare panel and runs Dice Entropy
- **No** networking stack, SSH, package manager, or browser in the image
- Small enough to audit relative to Raspberry Pi OS Lite

## What this image removes / avoids

- No Wi‑Fi / Bluetooth userspace
- No HDMI-oriented desktop
- No dropbear/openssh in the defconfig
- App autostarts on the SPI display

## Nothing is written to the SD card

The root filesystem is a compressed cpio archive linked into the kernel image and unpacked into RAM at boot. The card carries a single FAT partition, and the GPU firmware reads it *before* Linux starts. Once the app is running nothing mounts it, and there is no writable filesystem anywhere on the system.

So your rolls, the entropy they produce, and the resulting words live only in RAM. Cut the power and they are gone — there is no log, no swap, no shell history, and no partition anyone can image afterwards to recover them.

This is the same design SeedSigner uses, and it is the main reason to prefer this over a general-purpose distro on identical hardware.

## Pi Zero W v1.1 caveat

The board **has** Wi‑Fi and Bluetooth silicon. This OS does not enable those stacks, but the radio hardware is still present. Prefer a **Pi Zero 1.3** (no wireless) with the same `pi0` image if that matters to you.

## Threats this does **not** magically solve

- A malicious or substituted `.img` download
- Compromised build machine / Docker image
- Bugs in the Python app or display driver
- Someone watching you enter dice rolls

## Recommendations

1. Prefer building the image yourself ([building.md](building.md))
2. Check SHA256 on anything you download from [dice-entropy releases](https://github.com/fanatic75/dice-entropy/releases)
3. Use only test vectors until you trust the build / download path
4. Physical dice only; never invent rolls on-device
