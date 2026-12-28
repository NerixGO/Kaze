#!/bin/bash

# Switch between tiling and floating mode

state="$XDG_RUNTIME_DIR/kaze-floating"

if [ -e "$state" ]; then
    # It is on: turn it off
    rm "$state"
    swaymsg reload
    swaymsg '[floating] floating disable'
else
    # It is off: turn it on
    touch "$state"
    swaymsg 'for_window [all] "floating enable, resize set 800 550, move position center"'
    swaymsg '[tiling] floating enable, resize set 800 550, move position center'
fi
