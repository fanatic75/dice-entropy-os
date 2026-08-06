#!/usr/bin/env bash
# Build Dice Entropy OS images inside Docker (cwd is /opt).
set -euo pipefail

export FORCE_UNSAFE_CONFIGURE=1

OPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "${OPT_DIR}/.." && pwd)"
BUILDROOT="${OPT_DIR}/buildroot"
EXTERNAL="${OPT_DIR}/pi0"
OVERLAY="${OPT_DIR}/rootfs-overlay"
# In Docker: volumes map /output, /images, /buildroot_dl (see docker-compose.yml)
OUTPUT_DIR="${OUTPUT_DIR:-${ROOT_DIR}/output}"
IMAGE_DIR="${IMAGE_DIR:-${ROOT_DIR}/images}"
DL_DIR="${BR2_DL_DIR:-${ROOT_DIR}/.buildroot_dl}"
VERSION="${VERSION:-0.1.0-dev}"
DEFCONFIG="dice_entropy_pi0_defconfig"

usage() {
  cat <<EOF
Usage: build.sh --pi0 [options]

Options:
  --pi0           Build for Raspberry Pi Zero / Zero W (v0.1 board)
  --skip-app      Assume rootfs-overlay/opt is already populated
  --no-clean      Reuse previous Buildroot output directory
  -h, --help      Show this help
EOF
  exit 2
}

SKIP_APP=0
NO_CLEAN=0
BOARD=""

while (($#)); do
  case "$1" in
    --pi0) BOARD=pi0; shift ;;
    --skip-app) SKIP_APP=1; shift ;;
    --no-clean) NO_CLEAN=1; shift ;;
    -h|--help) usage ;;
    --no-op) exec tail -f /dev/null ;;
    *) echo "Unknown argument: $1" >&2; usage ;;
  esac
done

if [[ -z "${BOARD}" ]]; then
  echo "Error: choose a board (e.g. --pi0)" >&2
  usage
fi

if [[ ! -f "${BUILDROOT}/Makefile" ]]; then
  echo "Missing ${BUILDROOT}. Initialize the buildroot submodule first." >&2
  exit 1
fi

prepare_app() {
  local app_src="${APP_SRC:-${ROOT_DIR}/../dice-entropy}"
  if [[ ! -d "${app_src}/src/dice_entropy" ]]; then
    echo "App not found at ${app_src}. Set APP_SRC=..." >&2
    exit 1
  fi
  echo "Preparing overlay from ${app_src}"
  rm -rf "${OVERLAY}/opt"
  mkdir -p "${OVERLAY}/opt/src" "${OVERLAY}/opt/ui" "${OVERLAY}/opt/wordlists"
  rsync -a --delete \
    --exclude '__pycache__' --exclude '*.pyc' --exclude '.pytest_cache' \
    "${app_src}/src/dice_entropy/" "${OVERLAY}/opt/src/dice_entropy/"
  rsync -a --delete \
    --exclude '__pycache__' --exclude '*.pyc' \
    "${app_src}/ui/" "${OVERLAY}/opt/ui/"
  if [[ ! -f "${OVERLAY}/opt/ui/fonts/OpenSans-Regular.ttf" ]]; then
    echo "Missing bundled OpenSans fonts under ui/fonts/" >&2
    exit 1
  fi
  cp -a "${app_src}/wordlists/english.txt" "${OVERLAY}/opt/wordlists/english.txt"
  printf '%s\n' "${VERSION}" > "${OVERLAY}/opt/VERSION"

  # -B keeps __pycache__ out of the overlay, which would otherwise be baked
  # into the image with build-host paths embedded in it.
  PYTHONPATH="${OVERLAY}/opt/src" python3 -B - <<'PY'
from dice_entropy import coin_to_mnemonic, dice_to_mnemonic

w = dice_to_mnemonic("65515223131652132161133154444123616466443112153441")
assert w[0] == "hole" and w[-1] == "path", w

c = coin_to_mnemonic("01" * 64)
assert c[0] == "fetch" and c[-1] == "problem", c

print("overlay math OK: dice", w[0], "/ coin", c[0])
PY
}

if [[ "${SKIP_APP}" -eq 0 ]]; then
  prepare_app
else
  if [[ ! -d "${OVERLAY}/opt/src/dice_entropy" ]]; then
    echo "rootfs-overlay/opt is empty; run without --skip-app or run scripts/prepare_rootfs.sh" >&2
    exit 1
  fi
fi

chmod 0755 "${OVERLAY}/start.sh" "${OVERLAY}/etc/init.d/S99dice-entropy"

if [[ "${NO_CLEAN}" -eq 0 ]]; then
  # Clear contents but keep the directory itself — /output is a Docker volume mount.
  if [[ -d "${OUTPUT_DIR}" ]]; then
    find "${OUTPUT_DIR}" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
  fi
fi
mkdir -p "${OUTPUT_DIR}" "${IMAGE_DIR}" "${DL_DIR}"

export BR2_DL_DIR="${DL_DIR}"
export PATH="/usr/lib/ccache:${PATH:-}"

echo "Configuring ${DEFCONFIG}..."
make -C "${BUILDROOT}" O="${OUTPUT_DIR}" BR2_EXTERNAL="${EXTERNAL}" "${DEFCONFIG}"

echo "Building (this can take a long time)..."
make -C "${BUILDROOT}" O="${OUTPUT_DIR}" BR2_EXTERNAL="${EXTERNAL}"

# Our post-image writes dice_entropy_os.img; sdcard.img is what the stock
# Buildroot raspberrypi post-image used to leave behind.
SRC_IMG=""
for candidate in "${OUTPUT_DIR}/images/dice_entropy_os.img" "${OUTPUT_DIR}/images/sdcard.img"; do
  if [[ -f "${candidate}" ]]; then
    SRC_IMG="${candidate}"
    break
  fi
done

if [[ -z "${SRC_IMG}" ]]; then
  echo "No image found under ${OUTPUT_DIR}/images" >&2
  ls -la "${OUTPUT_DIR}/images" || true
  exit 1
fi

DEST="${IMAGE_DIR}/dice_entropy_os.${VERSION}.${BOARD}.img"
cp -f "${SRC_IMG}" "${DEST}"
( cd "${IMAGE_DIR}" && sha256sum "$(basename "${DEST}")" | tee "$(basename "${DEST}").sha256" )

echo
echo "Built:"
echo "  ${DEST}"
echo "  ${DEST}.sha256"
