#!/bin/sh
# Run from the dotfiles checkout. Optionally pass a local v0.12.7 source checkout.
set -eu
test "$(pacman -Q swaync)" = 'swaync 0.12.7-1' || {
    echo 'Check whether the new SwayNC release still needs this fix first.' >&2
    exit 1
}
patch_dir=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
git clone --quiet --depth 1 --branch v0.12.7 "${1:-https://github.com/ErikReider/SwayNotificationCenter.git}" "$work/source"
cd "$work/source"
test "$(git rev-parse HEAD)" = 25044b7ba9880df4e443385516a7aabe8868e953

# Keep artist + album formatting, even for players which omit the album.
player=src/controlCenter/widgets/mpris/mpris_player.vala
sed -i '/private void update_sub_title/,/sub_title.set_text/ s/string result = "";/string result = artist ?? "";/' "$player"
grep -Fq 'string result = artist ?? "";' "$player"

# Reuse the package's compiled GTK templates and system CSS.
for ui in data/ui/*.blp; do
    name=$(basename "$ui" .blp)
    gresource extract /usr/bin/swaync "/org/erikreider/swaync/ui/$name.ui" > "data/ui/$name.ui"
done
sed -i "/^style_files =/,/^app_resources += gnome.compile_resources/{ /^app_resources += gnome.compile_resources/!d; }; /dependencies: \[style_files, blueprints\]/d" data/meson.build
meson setup build --prefix=/usr --sysconfdir=/etc --buildtype=release -Dman-pages=false
meson compile -C build swaync
meson test -C build --print-errorlogs
install -Dm755 build/src/swaync "$HOME/.local/libexec/swaync-mpris"
install -Dm644 "$patch_dir/artist-subtitle.conf" \
    "$HOME/.config/systemd/user/swaync.service.d/artist-subtitle.conf"
