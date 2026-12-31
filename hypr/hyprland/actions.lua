if not hl then
	if arg[1] == "mic-state" then
		local source = assert(io.popen("wpctl get-volume @DEFAULT_AUDIO_SOURCE@"))
		local volume = source:read("a")
		source:close()
		print(volume:find("[MUTED]", 1, true) ~= nil)
	elseif arg[1] == "dnd-state" then
		os.exit(os.execute("swaync-client -D"))
	else
		os.exit(2)
	end
	return
end

local actions = {}

local function launch(command)
	return function()
		hl.exec_cmd(command)
	end
end

local function after_panel(callback, delay)
	return function()
		hl.exec_cmd("swaync-client -cp")
		hl.timer(callback, { timeout = delay or 250, type = "oneshot" })
	end
end

local function quote(value)
	return "'" .. value:gsub("'", "'\\''") .. "'"
end

local function menu(name, prompt, items)
	local labels, callbacks = {}, {}
	for i, item in ipairs(items) do
		labels[i] = quote(item[1])
		callbacks[i - 1] = item[2]
	end
	actions[name] = callbacks
	local command = "choice=$(printf '%s\\n' "
		.. table.concat(labels, " ")
		.. " | fuzzel --dmenu --only-match --index --width=32 --lines="
		.. #items
		.. " --prompt="
		.. quote(prompt .. "  ")
		.. ") || exit 0; "
		.. [[case "$choice" in ''|*[!0-9]*) exit 0;; esac; ]]
		.. 'hyprctl dispatch "quick_actions.'
		.. name
		.. '[$choice]"'
	return launch(command)
end

local cancel = { "Cancel", function() end }
local function confirm(name, label, command)
	return { label, menu(name, label .. "?", { cancel, { label, launch(command) } }) }
end

-- ===============
--  Quick Actions
-- ===============

-- Colour Picker
actions.pick = after_panel(launch("hyprpicker --format=hex --autocopy --notify"), 300)

-- Sleep Monitors
actions.displays = after_panel(function()
	hl.dispatch(hl.dsp.dpms({ action = "disable" }))
end, 3000)

-- Toggle Mic Mute
actions.mic = launch("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")

-- System Monitor (Btop)
actions.monitor = after_panel(launch("kitty --class swaync-btop -e btop"))

-- Do Not Disturb
actions.dnd = launch("swaync-client -d")

-- Appearance Menus
actions.appearance = after_panel(menu("themes", "Appearance", {
	{ "GTK · nwg-look", launch("nwg-look") },
	{ "Qt 5 · qt5ct", launch("qt5ct") },
	{ "Qt 6 · qt6ct", launch("qt6ct") },
}))

-- Session Management
actions.session = after_panel(menu("power", "Session", {
	cancel,
	confirm("logout", "Log out", "hyprshutdown -t 'Logging out…'"),
	confirm("suspend", "Suspend", "systemctl suspend"),
	confirm("restart", "Restart", "systemctl reboot"),
	confirm("shutdown", "Shut down", "systemctl poweroff"),
}))

return actions
