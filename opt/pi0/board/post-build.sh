#!/bin/sh
set -eu

# Drop HDMI serial getty if the stock raspberrypi post-build added one — Waveshare is primary UI.
if [ -e "${TARGET_DIR}/etc/inittab" ]; then
	sed -i '/tty1::respawn:\/sbin\/getty/d' "${TARGET_DIR}/etc/inittab" || true
fi

# Ensure our app launcher is executable
chmod 0755 "${TARGET_DIR}/start.sh" 2>/dev/null || true
chmod 0755 "${TARGET_DIR}/etc/init.d/S99dice-entropy" 2>/dev/null || true

# Stamp version into the image rootfs if prepare wrote one
if [ -f "${TARGET_DIR}/opt/VERSION" ]; then
	echo "Dice Entropy OS $(cat "${TARGET_DIR}/opt/VERSION")"
fi
