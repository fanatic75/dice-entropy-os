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

cp -a "${APP_SRC}/wordlists/english.txt" "${OVERLAY}/opt/wordlists/english.txt"
printf '%s\n' "${VERSION}" > "${OVERLAY}/opt/VERSION"

PYTHONPATH="${OVERLAY}/opt/src" python3 - <<'PY'
from dice_entropy import dice_to_mnemonic
w = dice_to_mnemonic("65515223131652132161133154444123616466443112153441")
assert w[0] == "hole" and w[-1] == "path", w
print("overlay math OK:", " ".join(w[:3]), "...")
PY

chmod 0755 "${OVERLAY}/start.sh" "${OVERLAY}/etc/init.d/S99dice-entropy"
echo "Overlay prepared at ${OVERLAY}/opt"
echo "Next: ./scripts/build_pi0.sh"
