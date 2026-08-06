#!/usr/bin/env bash
# Build pi0 image via Docker + opt/build.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="${VERSION:-0.1.0-dev}"

if [[ ! -f "${ROOT}/opt/buildroot/Makefile" ]]; then
  echo "Buildroot submodule missing. Run:" >&2
  echo "  git submodule update --init --recursive" >&2
  exit 1
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker is required." >&2
  exit 1
fi

mkdir -p "${ROOT}/images" "${ROOT}/output" "${ROOT}/.buildroot_dl" \
  "${ROOT}/.ccache" "${ROOT}/.buildroot-ccache"

export DOCKER_DEFAULT_PLATFORM="${DOCKER_DEFAULT_PLATFORM:-linux/amd64}"
export VERSION
export BUILD_ARGS="${BUILD_ARGS:---pi0}"

echo "Building Dice Entropy OS ${VERSION} (${BUILD_ARGS})..."
echo "This can take 30 minutes to 2+ hours and needs ~25–40 GB disk."

cd "${ROOT}"
docker compose up --build --force-recreate --abort-on-container-exit --exit-code-from build-images

echo
echo "Look for images under ${ROOT}/images/"
ls -lh "${ROOT}/images/"/*.img* 2>/dev/null || true
