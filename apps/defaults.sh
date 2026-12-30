#!/bin/bash
# Which app opens which files when you double-click them
# To see the type of a file:  gio info -a standard::content-type FILE

apps="$HOME/.local/share/applications"
mkdir -p "$apps"
here=$(dirname "$(readlink -f "$0")")
cp "$here/kaze-edit.desktop" "$apps/"
# These two need the full path of the Kaze folder
kaze=$(dirname "$here")
sed "s#@KAZE@#$kaze#" "$here/kitty.desktop" > "$apps/kitty.desktop"
# GNOME keeps its own look (see sway/look.sh)
mkdir -p "$HOME/.config/autostart"
sed "s#@KAZE@#$kaze#" "$here/kaze-look.desktop" > "$HOME/.config/autostart/kaze-look.desktop"

use() {
    app=$1; shift
    for type in "$@"; do gio mime "$type" "$app" > /dev/null; done
}

use thunar.desktop inode/directory
use imv-dir.desktop image/{png,jpeg,gif,webp,svg+xml,bmp,tiff,heif,avif,jxl}
use org.pwmt.zathura-pdf-mupdf.desktop application/pdf application/epub+zip
use mpv.desktop video/{mp4,x-matroska,webm,quicktime,x-msvideo,mpeg} \
    audio/{mpeg,flac,ogg,x-wav,vnd.wave,mp4,aac,x-opus+ogg,x-vorbis+ogg}
use org.gnome.FileRoller.desktop application/{zip,x-tar,x-compressed-tar,x-xz-compressed-tar,x-bzip-compressed-tar,x-zstd-compressed-tar,x-7z-compressed,vnd.rar,gzip}
use org.mozilla.firefox.desktop text/html x-scheme-handler/{http,https}
use kaze-edit.desktop text/{plain,markdown,css,x-python,x-csrc,x-chdr,x-c++src,x-lua,x-java,x-log,csv,rust,javascript} \
    application/{json,x-shellscript,toml,yaml,xml,javascript}
