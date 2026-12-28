#!/bin/bash
# Switch Kaze's colors and wallpaper, for example: theme.sh gold
# Each file in themes/ is one theme. To make a new one, copy a file and change it.

config="$HOME/.config"

# "theme.sh menu" shows the themes in a list (Cmd+O)
if [ "$1" = menu ]; then
    # While it is open, moving the mouse must not change the window
    swaymsg -q focus_follows_mouse no
    choice=$(ls "$config/sway/themes" | fuzzel --dmenu --placeholder "Choose a theme")
    swaymsg -q focus_follows_mouse yes
    [ -n "$choice" ] && exec "$0" "$choice"
    exit
fi

theme="$config/sway/themes/$1"

if [ ! -f "$theme" ]; then
    echo "Choose a theme:"
    ls "$config/sway/themes"
    exit 1
fi

source "$theme"

# ---- Windows and wallpaper
# \$bg writes the name, $bg writes the value
cat > "$config/sway/colors.conf" <<EOF
set \$bg        #$bg
set \$line      #$line
set \$quiet     #$quiet
set \$accent    #$accent
set \$alert     #$alert
set \$wallpaper ~/.config/sway/../wallpapers/$wallpaper
EOF

# ---- Bar and lock screen
cat > "$config/waybar/colors.css" <<EOF
@define-color bg      #$bg;
@define-color text    #$text;
@define-color quiet   #$quiet;
@define-color line    #$line;
@define-color accent  #$accent;
@define-color accent2 #$accent2;
@define-color alert   #$alert;
EOF

cp "$config/waybar/colors.css" "$config/gtklock/colors.css"
ln -sf "../wallpapers/$wallpaper" "$config/gtklock/wallpaper.jpg"

# ---- Terminal
cat > "$config/kitty/colors.conf" <<EOF
background #$bg
foreground #$text
cursor #$accent
selection_background #$accent
selection_foreground #$bg

color0 #$color0
color1 #$color1
color2 #$color2
color3 #$color3
color4 #$color4
color5 #$color5
color6 #$color6
color7 #$color7
color8 #$color8
color9 #$color9
color10 #$color10
color11 #$color11
color12 #$color12
color13 #$color13
color14 #$color14
color15 #$color15
EOF

# ---- App menu
# The last two characters are how solid it is: ff is solid, 33 is faint.
# ${bg} is the same as $bg, but keeps the name apart from the letters after it.
cat > "$config/fuzzel/colors.ini" <<EOF
[colors]
background=${bg}f2
text=${text}ff
prompt=${accent}ff
placeholder=${quiet}ff
input=${text}ff
match=${accent}ff
selection=${accent}33
selection-text=${text}ff
selection-match=${accent}ff
border=${line}ff
EOF

# ---- Notifications
cat > "$config/mako/colors" <<EOF
background-color=#$bg
text-color=#$text
border-color=#$accent

[urgency=low]
border-color=#$line

[urgency=critical]
border-color=#$alert
EOF

# ---- Thunar and other GTK apps (they change when you open them again)
gtk="$config/gtk-3.0"
mkdir -p "$gtk"
cat > "$gtk/kaze.css" <<EOF
@define-color accent_color #$accent;
@define-color accent_bg_color #$accent2;
@define-color accent_fg_color #$bg;
@define-color window_bg_color #$bg;
@define-color view_bg_color #$bg;
@define-color headerbar_bg_color #$bg;
@define-color sidebar_bg_color #$bg;
@define-color popover_bg_color #$line;
EOF
if ! grep -qs kaze.css "$gtk/gtk.css"; then
    old=$(cat "$gtk/gtk.css" 2>/dev/null)
    printf '@import "kaze.css";\n%s\n' "$old" > "$gtk/gtk.css"
fi

# ---- Show it. fuzzel and gtklock read their colors each time they open.
if [ -n "$SWAYSOCK" ]; then
    swaymsg -q reload
    makoctl reload
fi
pkill -USR1 -x kitty

echo "Theme: $1"
