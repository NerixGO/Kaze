#!/bin/bash
# Cmd+V: press the paste keys that the current app understands

# The app I am in, for example "kitty"
app=$(swaymsg -t get_tree | jq -r '.. | select(.focused? == true) | .app_id')

# Terminals paste text with Shift+Insert.
# Pictures need Ctrl+V there too, and some terminal programs can read them.
if [[ "$app" == kitty || "$app" == foot ]] && wl-paste --list-types | grep -q '^text/plain'; then
    wtype -M shift -k Insert -m shift
else
    wtype -M ctrl v -m ctrl
fi
