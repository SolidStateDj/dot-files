------------------
---- MONITORS ----
------------------

-- Monitors
monitor_1 = "DP-3"
monitor_2 = "DP-2"

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
	output = monitor_1,
	mode = "2560x1440@180",
	position = "0x0",
	scale = "auto",
	vrr = true,
})
hl.monitor({
	output = monitor_2,
	mode = "1920x1080@144",
	position = "-1920x0",
	scale = "auto",
	vrr = 2,
})

-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
	general = {
		gaps_in = 2,
		gaps_out = 5,

		border_size = 2,

		-- col = {
		-- 	active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
		-- 	inactive_border = "rgba(595959aa)",
		-- },

		-- Set to true to enable resizing windows by clicking and dragging on borders and gaps
		resize_on_border = false,

		-- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
		allow_tearing = true,

		layout = "dwindle",
	},

	decoration = {
		rounding = 10,
		rounding_power = 2,

		-- Change transparency of focused and unfocused windows
		active_opacity = 1.0,
		inactive_opacity = 1.0,

		shadow = {
			enabled = true,
			range = 4,
			render_power = 3,
			color = 0xee1a1a1a,
		},

		blur = {
			enabled = true,
			size = 3,
			passes = 1,
			vibrancy = 0.1696,
		},
	},

	animations = {
		enabled = true,
	},

	dwindle = { preserve_split = true },

	misc = {
		key_press_enables_dpms = true,
		mouse_move_enables_dpms = true,
	},

	input = {
		kb_layout = "us",
		kb_options = "ctrl:nocaps",
		numlock_by_default = true,
		follow_mouse = 1,
		sensitivity = -0.1,
		force_no_accel = true,
	},
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})
