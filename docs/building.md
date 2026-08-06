# Building Dice Entropy OS (Pi Zero / Zero W)

## Board

Pi Zero and Pi Zero W (including **v1.1**) use the `--pi0` build.

## Prerequisites

- Docker Desktop (macOS) or Docker Engine (Linux) — **required on Apple Silicon**; Bootlin toolchains only load when the build host is Linux `x86_64` (our compose sets `linux/amd64`)
- ~25–40 GB free **build** disk (downloads + `output/`; the final `.img` is small)
- Sibling checkout of `dice-entropy` (default: `../dice-entropy`)
- Git submodule initialized (`./scripts/init_buildroot.sh`)

## Steps

```bash
cd dice-entropy-os
./scripts/init_buildroot.sh
./scripts/prepare_rootfs.sh   # optional; build.sh prepares if omitted
VERSION=0.1.0 ./scripts/build_pi0.sh
```

### What each piece does

1. **`init_buildroot.sh`** — checks out [fanatic75/buildroot](https://github.com/fanatic75/buildroot) at a pinned release commit under `opt/buildroot`.
2. **`prepare_rootfs.sh`** — copies the Dice Entropy app into `opt/rootfs-overlay/opt/`.
3. **`build_pi0.sh`** — Docker image runs `opt/build.sh --pi0`, which configures `dice_entropy_pi0_defconfig` and builds the SD card image.

## Output

```text
images/dice_entropy_os.<version>.pi0.img
images/dice_entropy_os.<version>.pi0.img.sha256
```

## Flash

1. Raspberry Pi Imager or Balena Etcher
2. Write the `.img` to a MicroSD card
3. Insert into Pi Zero / Zero W with Waveshare 1.3" 240×240 HAT
4. Power on — no HDMI required

## Publishing images

After a successful build, attach `images/dice_entropy_os.<version>.pi0.img` and its `.sha256` to the matching [dice-entropy release](https://github.com/fanatic75/dice-entropy/releases) (and optionally mirror them here). Don’t commit large `.img` files to git.

## Buildroot pin

Default pin is Buildroot **2025.11.3** (`ffbffaea9f3fa08a5bdbad772441ee8e0e506401`). Override with:

```bash
BUILDROOT_REF=<commit> ./scripts/init_buildroot.sh
```

Keep your Buildroot fork updated with upstream tags when you intentionally bump the pin.
