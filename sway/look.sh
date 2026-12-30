#!/bin/bash
# Sway and GNOME share some settings. This gives each one its own look at login.
#   look.sh kaze    Sway runs this (sway/config)
#   look.sh gnome   GNOME runs this (~/.config/autostart/kaze-look.desktop)

for gtk in "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"; do
    [ -f "$gtk/kaze.css" ] || continue
    if [ "$1" = gnome ]; then
        # Put the Kaze colors away, but remember them
        [ -s "$gtk/kaze.css" ] && cp "$gtk/kaze.css" "$gtk/kaze.saved"
        : > "$gtk/kaze.css"
    elif [ ! -s "$gtk/kaze.css" ] && [ -f "$gtk/kaze.saved" ]; then
        cp "$gtk/kaze.saved" "$gtk/kaze.css"
    fi
done

# Sway sets these two again by itself, in look.conf
if [ "$1" = gnome ]; then
    gsettings reset org.gnome.desktop.interface gtk-theme
    gsettings reset org.gnome.desktop.interface icon-theme
fi
