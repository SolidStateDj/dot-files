require("hyprland.variables")

hl.window_rule({
	name = "terminal-border",
	match = { class = "^(kitty|Alacritty)$" },
	border_color = "rgb(73daca)",
})

-- Games
hl.window_rule({
	name = "cs2-tearing",
	match = { class = "cs2" },
	monitor = monitor_1,
	immediate = true,
	content = "game",
})

hl.window_rule({
	name = "sts-windows",
	match = { title = "Slay the Spire" },
	monitor = monitor_1,
	fullscreen = true,
	content = "game",
})
hl.window_rule({
	name = "MCDungeonsII",
	match = { class = "steam_app_1912410" },
	monitor = monitor_1,
	content = "game",
})
hl.window_rule({
	name = "Deadlock",
	match = { class = "steam_app_1422450" },
	monitor = monitor_1,
	content = "game",
	fullscreen = true,
	workspace = "5",
})

-- Workspaces

hl.window_rule({ match = { class = "^(steam)$" }, workspace = "10" })
hl.window_rule({ match = { class = "^org[.]mozilla[.]Thunderbird$" }, workspace = "9" })
hl.window_rule({ match = { class = DISCORD_CLASS }, workspace = "2" })

-- Floating

hl.window_rule({
	name = "swaync-system-monitor",
	match = { class = "^swaync-btop$" },
	float = true,
	center = true,
	size = { "(monitor_w*0.65)", "(monitor_h*0.65)" },
})

hl.window_rule({
	name = "floating-utilities",
	match = { class = "^(pavucontrol|org[.]pulseaudio[.]pavucontrol|org[.]gnome[.]FileRoller)$" },
	float = true,
	center = true,
	size = { "(monitor_w*0.45)", "(monitor_h*0.45)" },
})

hl.window_rule({
	name = "thunar",
	match = { class = "thunar" },
	center = true,
	size = { "(monitor_w*0.45)", "(monitor_h*0.45)" },
})

-- Layers
hl.layer_rule({
	name = "screenshots",
	match = { namespace = "selection" },
	no_anim = true,
})

hl.layer_rule({
	name = "desktop-blur",
	match = { namespace = "^(waybar|fuzzel)$" },
	blur = true,
})

hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },

	suppress_event = "maximize",
})

hl.window_rule({
	-- Fix some dragging issues with XWayland
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},

	no_focus = true,
})

-- Hyprland-run windowrule
hl.window_rule({
	name = "move-hyprland-run",
	match = { class = "hyprland-run" },

	move = "20 monitor_h-120",
	float = true,
})
