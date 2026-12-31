require("hyprland.variables")
-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

local function set_wallpaper()
	hl.exec_cmd([[
		current="$HOME/.cache/hyprpaper-current.png"
		image=$(shuf -n 1 -e "$HOME"/.config/hypr/Wallpapers/*.png)
		if [ -f "$image" ]; then
			ln -sfnT "$image" "$current" || exit 1
		fi
		[ -f "$current" ] && exec hyprpaper
	]])
end

hl.on("hyprland.start", function()
	hl.exec_cmd(
		"dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP QT_QPA_PLATFORMTHEME XCURSOR_THEME XCURSOR_SIZE HYPRCURSOR_SIZE"
	)
	hl.exec_cmd("systemctl --user start hyprpolkitagent")
	hl.exec_cmd("waybar")
	hl.exec_cmd("hypridle")
	set_wallpaper()
end)
