#!/bin/bash
# kitty with its normal look in GNOME, and the Kaze look everywhere else
if [ "$XDG_CURRENT_DESKTOP" = GNOME ]; then
    exec kitty --config NONE "$@"
else
    exec kitty "$@"
fi
