require("hyprland.variables")

local actions = {}

local function launch_app(command)
	return function()
		hl.exec_cmd(command)
	end
end

local function after_panel_closes(callback, delay)
	return function()
		hl.exec_cmd("swaync-client -cp")
		hl.timer(callback, { timeout = delay or 250, type = "oneshot" })
	end
end

-- ===============
--  Quick Actions
-- ===============

-- Colour Picker
actions.pick = after_panel_closes(launch_app("hyprpicker --format=hex --autocopy --notify"), 300)

-- Sleep Monitors
actions.displays = after_panel_closes(function()
	hl.dispatch(hl.dsp.dpms({ action = "disable" }))
end, 3000)

-- Toggle Mic Mute
actions.mic = launch_app("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")

-- System Monitor (Btop)
actions.monitor = after_panel_closes(launch_app(TERMINAL .. " --class swaync-btop -e btop"))

-- Do Not Disturb
actions.dnd = launch_app("swaync-client -d -sw")

-- Do Not Disturb (called from outside the SwayNC menu)
actions.dnd_external = launch_app(HYPR_TASK .. "dnd-external")

actions.appearance = after_panel_closes(launch_app(HYPR_TASK .. "appearance"))
actions.session = after_panel_closes(launch_app(HYPR_TASK .. "session"))

return actions
