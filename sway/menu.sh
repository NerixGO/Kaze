#!/bin/bash
# Open or close the app menu
#   menu.sh        toggle it
#   menu.sh press  Super went down: remember when
#   menu.sh tap    Super came up: toggle, but only after a quick tap

note="$XDG_RUNTIME_DIR/kaze-super"
now=$(date +%s%3N)

if [ "$1" = press ]; then
    echo "$now" > "$note"
    exit
fi

if [ "$1" = tap ] && [ $(( now - $(cat "$note") )) -gt 300 ]; then
    exit
fi

# Already open: close it
pkill -x fuzzel && exit

# While it is open, moving the mouse must not change the window
swaymsg focus_follows_mouse no
fuzzel
swaymsg focus_follows_mouse yes
