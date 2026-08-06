# Dice Entropy OS

Minimal air‑gapped SD card OS for [dice-entropy](https://github.com/fanatic75/dice-entropy).

Boots a Pi Zero / Zero W straight into the Waveshare 1.3" dice UI. Built with our own Buildroot defconfig.

## Supported hardware (v0.1)

| Board | Flag | Notes |
|-------|------|--------|
| Raspberry Pi Zero W (incl. v1.1) | `--pi0` | Same image as Pi Zero |
| Raspberry Pi Zero 1.3 | `--pi0` | Preferred for airgap (no Wi‑Fi silicon) |

Display: Waveshare **1.3" 240×240** LCD HAT (ST7789) + joystick.  
Same panel SeedSigner documents — [1.3inch LCD HAT](https://www.waveshare.com/wiki/1.3inch_LCD_HAT). Wrong resolution won’t work.

App-side hardware notes: [dice-entropy/docs/hardware.md](https://github.com/fanatic75/dice-entropy/blob/main/docs/hardware.md).

## Why not Raspberry Pi OS Lite?

Lite is fine for hacking on the UI. It’s a bad place to type funded-seed rolls (networking, SSH, package managers, huge attack surface).

This image aims for:

- No Wi‑Fi / Bluetooth userspace or networking init
- App starts on the Waveshare panel
- Small Buildroot rootfs you can actually look at

Pi Zero W still has radio **hardware**. We just don’t enable those stacks. Use a Pi Zero **1.3** if that bothers you.

## What’s on the card

One FAT partition, sized to fit its contents:

```text
bootcode.bin, start.elf, fixup.dat   GPU firmware
bcm2708-rpi-zero*.dtb, overlays/     device tree
config.txt, cmdline.txt              boot config
zImage                               kernel, with the whole rootfs inside it
```

There is no root partition. The rootfs is a compressed cpio archive linked into `zImage` and unpacked into RAM at boot, so the running system never touches the card and nothing you type survives a power cycle. The kernel is also built without loadable module support, which drops the ~1250 drivers `bcmrpi_defconfig` would otherwise ship for hardware a Pi Zero with one SPI display will never see.

Both choices follow [SeedSigner](https://github.com/SeedSigner/seedsigner-os). See [docs/security.md](docs/security.md).

## Build yourself (recommended)

Needs Docker, ~25–40 GB free for the **build** (final `.img` is small), and a sibling checkout of `dice-entropy`:

```bash
# e.g.
#   ~/Documents/dice-entropy/
#   ~/Documents/dice-entropy-os/

cd ~/Documents/dice-entropy-os
./scripts/init_buildroot.sh
./scripts/prepare_rootfs.sh
VERSION=0.1.0 ./scripts/build_pi0.sh
```

Output:

```text
images/dice_entropy_os.<version>.pi0.img
images/dice_entropy_os.<version>.pi0.img.sha256
```

Flash with Raspberry Pi Imager or Balena Etcher → Pi + Waveshare → power on (no HDMI).

On Apple Silicon, local Docker is slow (amd64 emulation). Prefer **Actions → Build pi0 image** on this repo, or a real x86_64 Linux box. Details: [docs/building.md](docs/building.md).

## Pre-built images

CI builds attach `.img` + SHA256 to [Releases](https://github.com/fanatic75/dice-entropy-os/releases) on `v*` tags. Building yourself is still the better trust model — see [dice-entropy/docs/releases.md](https://github.com/fanatic75/dice-entropy/blob/main/docs/releases.md).

## Repo layout

```text
opt/
  buildroot/       # submodule → github.com/fanatic75/buildroot
  pi0/             # BR2_EXTERNAL (defconfig + board files)
  rootfs-overlay/  # start script + app files (app copied at build time)
  build.sh
Dockerfile
docker-compose.yml
images/            # local .img output (not committed)
scripts/
```

## Security

[docs/security.md](docs/security.md)

## Credits / license

- Buildroot via [fanatic75/buildroot](https://github.com/fanatic75/buildroot)
- App: [dice-entropy](https://github.com/fanatic75/dice-entropy) (MIT)
- This OS layer: MIT — [LICENSE](LICENSE)
- Thanks to [SeedSigner](https://github.com/SeedSigner/seedsigner) for the Pi Zero + Waveshare airgap approach
