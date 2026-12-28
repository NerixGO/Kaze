#!/bin/bash
# Take a screenshot
#   screenshot.sh [area|window|screen] [save|copy]
#   screenshot.sh menu    choose from a list (Cmd+Alt+P)
# "save" makes a file in ~/Pictures and copies it. "copy" only copies it.

what=${1:-area}
where=${2:-save}

if [ "$what" = menu ]; then
    # While the list is open, moving the mouse must not change the window
    swaymsg -q focus_follows_mouse no
    # Each line is "words for this script<Tab>text". Only the text is shown.
    choice=$(printf '%s\t%s\n' \
        "area save"   "Area" \
        "window save" "Window" \
        "screen save" "Full screen" \
        "area copy"   "Area, only copy" \
        "window copy" "Window, only copy" \
        "screen copy" "Full screen, only copy" |
        fuzzel --dmenu --with-nth=2 --accept-nth=1 --lines=6 --placeholder "Screenshot")
    swaymsg -q focus_follows_mouse yes
    [ -z "$choice" ] && exit
    read -r what where <<< "$choice"
    # Let the list disappear first, or it will be in the picture
    sleep 0.3
fi

# Where to cut, written like slurp does: "412,230 600x340"
size='"\(.x),\(.y) \(.width)x\(.height)"'
case "$what" in
    area)   box=$(slurp) ;;
    window) box=$(swaymsg -t get_tree | jq -r ".. | select(.focused? == true and .pid?) | .rect | $size") ;;
    screen) box=$(swaymsg -t get_outputs | jq -r ".[] | select(.focused) | .rect | $size") ;;
esac

# Escape was pressed, or there is no window: stop
[ -z "$box" ] && exit

if [ "$where" = copy ]; then
    grim -g "$box" - | wl-copy --type image/png
    notify-send "Screenshot copied"
else
    file="$HOME/Pictures/$(date +%Y-%m-%d_%H-%M-%S).png"
    mkdir -p "$HOME/Pictures"
    grim -g "$box" "$file"
    wl-copy --type image/png < "$file"
    notify-send "Screenshot saved" "$file"
fi
