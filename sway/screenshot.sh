#!/bin/bash
# Select an area, save the picture and copy it

area=$(slurp)

# Escape was pressed: stop
[ -z "$area" ] && exit

file="$HOME/Pictures/$(date +%Y-%m-%d_%H-%M-%S).png"

mkdir -p "$HOME/Pictures"
grim -g "$area" "$file"

wl-copy < "$file"
notify-send "Screenshot saved $file"
