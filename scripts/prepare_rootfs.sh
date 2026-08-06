#!/usr/bin/env bash
# Copy dice-entropy into opt/rootfs-overlay/opt for the image build.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_SRC="${APP_SRC:-$(cd "${ROOT}/../dice-entropy" && pwd)}"
VERSION="${VERSION:-0.1.0-dev}"
OVERLAY="${ROOT}/opt/rootfs-overlay"

if [[ ! -d "${APP_SRC}/src/dice_entropy" ]]; then
  echo "App not found at ${APP_SRC}. Set APP_SRC=..." >&2
  exit 1
fi

echo "Using app: ${APP_SRC}"
rm -rf "${OVERLAY}/opt"
mkdir -p "${OVERLAY}/opt/src" "${OVERLAY}/opt/ui" "${OVERLAY}/opt/wordlists"

rsync -a --delete \
  --exclude '__pycache__' --exclude '*.pyc' --exclude '.pytest_cache' \
  "${APP_SRC}/src/dice_entropy/" "${OVERLAY}/opt/src/dice_entropy/"

rsync -a --delete \
  --exclude '__pycache__' --exclude '*.pyc' \
  "${APP_SRC}/ui/" "${OVERLAY}/opt/ui/"

if [[ ! -f "${OVERLAY}/opt/ui/fonts/OpenSans-Regular.ttf" ]]; then
  echo "Missing bundled OpenSans fonts under ui/fonts/ — text will look like garbage on the Pi." >&2
  exit 1
fi

cp -a "${APP_SRC}/wordlists/english.txt" "${OVERLAY}/opt/wordlists/english.txt"
printf '%s\n' "${VERSION}" > "${OVERLAY}/opt/VERSION"

# -B keeps __pycache__ out of the overlay, which would otherwise be baked into
# the image with build-host paths embedded in it.
PYTHONPATH="${OVERLAY}/opt/src" python3 -B - <<'PY'
from dice_entropy import coin_to_mnemonic, dice_to_mnemonic

w = dice_to_mnemonic("65515223131652132161133154444123616466443112153441")
assert w[0] == "hole" and w[-1] == "path", w

c = coin_to_mnemonic("01" * 64)
assert c[0] == "fetch" and c[-1] == "problem", c

print("overlay math OK: dice", w[0], "/ coin", c[0])
PY

chmod 0755 "${OVERLAY}/start.sh" "${OVERLAY}/etc/init.d/S99dice-entropy"
echo "Overlay prepared at ${OVERLAY}/opt"
echo "Next: ./scripts/build_pi0.sh"
