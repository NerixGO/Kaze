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
for gtk in "$config/gtk-3.0" "$config/gtk-4.0"; do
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
@define-color dialog_bg_color #$bg;
@define-color window_fg_color #$text;
@define-color view_fg_color #$text;
@define-color headerbar_fg_color #$text;
@define-color sidebar_fg_color #$text;
@define-color popover_fg_color #$text;
@define-color dialog_fg_color #$text;
EOF
    if ! grep -qs kaze.css "$gtk/gtk.css"; then
        old=$(cat "$gtk/gtk.css" 2>/dev/null)
        printf '@import "kaze.css";\n%s\n' "$old" > "$gtk/gtk.css"
    fi
done

# ---- Pictures
mkdir -p "$config/imv"
cat > "$config/imv/config" <<EOF
# Written by theme.sh. Keys: arrows next, +/- zoom, F full screen, Q close
[options]
background = $bg
overlay_font = JetBrains Mono:11
overlay_text_color = $text
overlay_background_color = $bg
EOF

# ---- PDFs
mkdir -p "$config/zathura"
cat > "$config/zathura/colors" <<EOF
set default-bg "#$bg"
set default-fg "#$text"
set statusbar-bg "#$bg"
set statusbar-fg "#$quiet"
set inputbar-bg "#$bg"
set inputbar-fg "#$text"
set notification-bg "#$bg"
set notification-fg "#$text"
set notification-error-bg "#$bg"
set notification-error-fg "#$alert"
set completion-bg "#$bg"
set completion-fg "#$text"
set completion-highlight-bg "#$accent2"
set completion-highlight-fg "#$bg"
set index-bg "#$bg"
set index-fg "#$text"
set index-active-bg "#$accent2"
set index-active-fg "#$bg"
set highlight-color "#${accent}80"
set highlight-active-color "#${accent2}b0"
set recolor-lightcolor "#$bg"
set recolor-darkcolor "#$text"
EOF

# ---- Videos
mkdir -p "$config/mpv"
cat > "$config/mpv/colors.conf" <<EOF
osd-color='#$accent'
osd-border-color='#$bg'
background-color='#$bg'
EOF

# ---- Password window (it changes after the next login)
mkdir -p "$config/lxqt/kaze"
conf="$config/lxqt/lxqt.conf"
if ! grep -qs "^theme=$config/lxqt/kaze$" "$conf"; then
    # Keep the other settings in that file, change only these two
    old=$(grep -v -e '^\[General\]' -e '^theme=' -e '^icon_theme=' "$conf" 2>/dev/null)
    printf '[General]\ntheme=%s\nicon_theme=Papirus-Dark\n%s\n' "$config/lxqt/kaze" "$old" > "$conf"
fi
cat > "$config/lxqt/kaze/lxqt-policykit-agent.qss" <<EOF
* { font-family: "JetBrains Mono"; font-size: 10pt; color: #$text; }
QDialog, QMessageBox { background: #$bg; min-width: 460px; }
QDialogButtonBox { dialogbuttonbox-buttons-have-icons: 0; }

QLineEdit, QComboBox {
    background: #$line;
    border: 1px solid #$line;
    border-radius: 8px;
    padding: 8px 12px;
}
QLineEdit:focus { border-color: #$accent; }
QComboBox::drop-down { border: none; width: 24px; }
QComboBox QAbstractItemView { background: #$line; selection-background-color: #$accent2; selection-color: #$bg; }

QPushButton { background: #$line; border: none; border-radius: 8px; padding: 8px 18px; min-width: 70px; }
QPushButton:hover { background: #$quiet; color: #$bg; }
QPushButton:default { background: #$accent2; color: #$bg; }
QPushButton:default:hover { background: #$accent; }
EOF

# ---- Show it. fuzzel and gtklock read their colors each time they open.
if [ -n "$SWAYSOCK" ]; then
    swaymsg -q reload
    makoctl reload
fi
pkill -USR1 -x kitty

echo "Theme: $1"
