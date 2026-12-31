#!/bin/sh
# Run once from a desktop session after restoring these dotfiles.
set -eu
config=${XDG_CONFIG_HOME:-"$HOME/.config"}
palette="$config/qt5ct/colors/Catppuccin-Macchiato.conf"
test -r "$palette"
command -v nwg-look >/dev/null

# Both Qt versions store the absolute palette path in their settings.
for file in "$config/qt5ct/qt5ct.conf" "$config/qt6ct/qt6ct.conf"; do
    if ! grep -Fxq "color_scheme_path=$palette" "$file"; then
        escaped=$(printf '%s' "$palette" | sed 's/[\\&|]/\\&/g')
        sed -i "s|^color_scheme_path=.*|color_scheme_path=$escaped|" "$file"
    fi
done

schema=org.gnome.desktop.interface
gsettings set "$schema" gtk-theme 'catppuccin-macchiato-lavender-standard+default'
gsettings set "$schema" color-scheme 'prefer-dark'
gsettings set "$schema" icon-theme 'Adwaita'
gsettings set "$schema" font-name 'Noto Sans 10'
gsettings set "$schema" monospace-font-name 'NotoSansM Nerd Font Mono 10'
gsettings set "$schema" cursor-size 24
gsettings set "$schema" cursor-theme 'Adwaita'

# Regenerate GTK and XSettings files from the same desktop preferences.
nwg-look -x

# nwg-look -x resets these GTK 2/3 choices and drops extra GTK 3 keys.
sed -i -e 's/^gtk-toolbar-style=.*/gtk-toolbar-style=GTK_TOOLBAR_BOTH_HORIZ/' \
       -e 's/^gtk-button-images=.*/gtk-button-images=1/' \
       -e 's/^gtk-menu-images=.*/gtk-menu-images=1/' \
       "$HOME/.gtkrc-2.0" "$config/gtk-3.0/settings.ini"
gtk3="$config/gtk-3.0/settings.ini"
for setting in gtk-decoration-layout=icon:minimize,maximize,close \
               gtk-enable-animations=true gtk-primary-button-warps-slider=false \
               gtk-xft-dpi=98304; do
    grep -q "^${setting%%=*}=" "$gtk3" || printf '%s\n' "$setting" >> "$gtk3"
done
