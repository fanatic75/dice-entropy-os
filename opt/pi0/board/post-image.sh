#!/bin/bash
# Build the SD image: one FAT partition holding the GPU firmware, DTBs and
# zImage. The root filesystem is an initramfs inside zImage, so there is no
# second partition and nothing is mounted from the card once Linux is up.
#
# Same shape as SeedSigner's post-image-seedsigner.sh, but sized from the
# actual payload and assembled with genimage rather than sfdisk + loop mounts.

set -e

BOARD_DIR="$(dirname "$0")"
GENIMAGE_CFG="${BINARIES_DIR}/genimage.cfg"
GENIMAGE_TMP="${BUILD_DIR}/genimage.tmp"

FILES=()
for i in "${BINARIES_DIR}"/*.dtb "${BINARIES_DIR}"/rpi-firmware/*; do
	FILES+=( "${i#${BINARIES_DIR}/}" )
done

KERNEL=$(sed -n 's/^kernel=//p' "${BINARIES_DIR}/rpi-firmware/config.txt")
FILES+=( "${KERNEL}" )

payload_kb=0
for f in "${FILES[@]}"; do
	payload_kb=$(( payload_kb + $(du -sk "${BINARIES_DIR}/${f}" | cut -f1) ))
done

# Slack covers FAT metadata and per-file cluster rounding; the 4 MiB rounding
# just keeps the reported image size tidy. genimage fails loudly rather than
# silently truncating if this ever turns out to be too small.
boot_mb=$(( (payload_kb + 1023) / 1024 + 8 ))
boot_mb=$(( ((boot_mb + 3) / 4) * 4 ))

printf 'post-image: %s KiB of boot files -> %sM FAT partition\n' \
	"${payload_kb}" "${boot_mb}"

BOOT_FILES=$(printf '\\t\\t\\t"%s",\\n' "${FILES[@]}")
sed -e "s|#BOOT_FILES#|${BOOT_FILES}|" \
    -e "s|#BOOT_SIZE#|${boot_mb}M|" \
    "${BOARD_DIR}/genimage.cfg.in" > "${GENIMAGE_CFG}"

# genimage copies rootpath wholesale, and we have no rootfs to insert, so hand
# it an empty directory.
trap 'rm -rf "${ROOTPATH_TMP}"' EXIT
ROOTPATH_TMP="$(mktemp -d)"

rm -rf "${GENIMAGE_TMP}"

genimage \
	--rootpath "${ROOTPATH_TMP}"   \
	--tmppath "${GENIMAGE_TMP}"    \
	--inputpath "${BINARIES_DIR}"  \
	--outputpath "${BINARIES_DIR}" \
	--config "${GENIMAGE_CFG}"

exit $?
