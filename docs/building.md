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

## GitHub Actions (recommended on Apple Silicon)

Local Docker on an M-series Mac forces `linux/amd64` under QEMU and first builds are slow.

Use the **Build pi0 image** workflow instead (real ubuntu amd64 runners):

1. Open [Actions → Build pi0 image](https://github.com/fanatic75/dice-entropy-os/actions/workflows/build-pi0.yml)
2. **Run workflow** (optional: set version / dice-entropy ref; leave **publish_release** on to attach the `.img` to a GitHub Release)
3. Download the artifact, or grab the Release asset

The workflow caches Buildroot downloads + compiler ccache, and tries to restore the previous `output/` tree. When that restore hits, the next build is incremental (`--no-clean`) — usually minutes for an app-only change. A full cold build is still ~1 hour. Toggle **force_clean** if the tree looks wedged.

Tag example:

```bash
git tag v0.1.0
git push origin v0.1.0
```

Tags always publish a Release. Manual runs publish a Release when **publish_release** is enabled (default).

## Publishing images

CI attaches images to [dice-entropy-os Releases](https://github.com/fanatic75/dice-entropy-os/releases) on version tags. You can also mirror the same files onto the matching [dice-entropy release](https://github.com/fanatic75/dice-entropy/releases). Don’t commit large `.img` files to git.

## Buildroot pin

Default pin is Buildroot **2025.11.3** (`ffbffaea9f3fa08a5bdbad772441ee8e0e506401`). Override with:

```bash
BUILDROOT_REF=<commit> ./scripts/init_buildroot.sh
```

Keep your Buildroot fork updated with upstream tags when you intentionally bump the pin.
