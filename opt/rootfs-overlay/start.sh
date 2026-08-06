#!/bin/sh
# Boots the Waveshare dice-entropy UI.
cd /opt
export DICE_ENTROPY_HW=waveshare
export PYTHONPATH=/opt/src:/opt
exec /usr/bin/python3 -m ui.main
