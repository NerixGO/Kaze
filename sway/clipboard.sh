#!/bin/bash
# Choose something I copied before

# Small previews of copied pictures go here. It is emptied when I log out.
previews="$XDG_RUNTIME_DIR/kaze-clipboard"
mkdir -p "$previews"

# cliphist prints "number<Tab>text". For pictures the text is
# "[[ binary data 280 KiB png 1694x1512 ]]", so show a nice name and the picture.
show_list() {
    printf 'delete\tDelete all history\0icon\x1fuser-trash-full\n'
    cliphist list | head -100 | while IFS=$'\t' read -r number text; do
        if [[ "$text" =~ ^"[[ binary data".*" "([0-9]+x[0-9]+)" ]]"$ ]]; then
            picture="$previews/$number.png"
            [ -f "$picture" ] || cliphist decode "$number" > "$picture"
            printf '%s\tPicture %s\0icon\x1f%s\n' "$number" "${BASH_REMATCH[1]}" "$picture"
        else
            printf '%s\t%s\n' "$number" "$text"
        fi
    done
}

# While the list is open, moving the mouse must not change the window
swaymsg -q focus_follows_mouse no
# --with-nth=2 hides the number, but fuzzel still gives it back
# --select-index=1 starts on the newest copy, not on "Delete all history"
choice=$(show_list | fuzzel --config="$HOME/.config/fuzzel/clipboard.ini" --dmenu --with-nth=2 --select-index=1 --placeholder "Clipboard history")
code=$?
# Ask first, because it cannot be undone
if [[ "$choice" == delete$'\t'* ]]; then
    answer=$(printf 'Keep it\nDelete everything\n' | fuzzel --dmenu --lines=2 --placeholder "Delete all history?")
fi
swaymsg -q focus_follows_mouse yes

[ -z "$choice" ] && exit

if [[ "$choice" == delete$'\t'* ]]; then
    if [ "$answer" = "Delete everything" ]; then
        cliphist wipe
        rm -f "$previews"/*.png
        notify-send "Clipboard history deleted"
    fi
    exit
fi

if [ "$code" = 10 ]; then
    echo "${choice%%$'\t'*}" | cliphist delete
    exec "$0"
fi

# The number is everything before the Tab
cliphist decode "${choice%%$'\t'*}" | wl-copy
