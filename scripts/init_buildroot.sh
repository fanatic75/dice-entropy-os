#!/usr/bin/env bash
# Initialize opt/buildroot from https://github.com/fanatic75/buildroot at a pinned tag.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# 2025.11.3 release commit (annotated tag object → commit)
BUILDROOT_REF="${BUILDROOT_REF:-ffbffaea9f3fa08a5bdbad772441ee8e0e506401}"

cd "${ROOT}"

if [[ ! -f .gitmodules ]] || ! grep -q 'opt/buildroot' .gitmodules 2>/dev/null; then
  echo "Expected .gitmodules entry for opt/buildroot" >&2
  exit 1
fi

git submodule sync --recursive
git submodule update --init --recursive

git -C opt/buildroot fetch --tags origin 2>/dev/null || true
git -C opt/buildroot checkout "${BUILDROOT_REF}"

echo "Buildroot at $(git -C opt/buildroot rev-parse --short HEAD)"
echo "Next: ./scripts/prepare_rootfs.sh && ./scripts/build_pi0.sh"
