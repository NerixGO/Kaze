#!/bin/bash
# Switch Kaze's colors and wallpaper, for example: theme.sh gold
# Each file in themes/ is one theme. To make a new one, copy a file and change it.

config="$HOME/.config"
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

# ---- Show it. fuzzel and gtklock read their colors each time they open.
if [ -n "$SWAYSOCK" ]; then
    swaymsg -q reload
    makoctl reload
fi
pkill -USR1 -x kitty

echo "Theme: $1"
