if not hl then
	if arg[1] == "mic-state" then
		local source = assert(io.popen("wpctl get-volume @DEFAULT_AUDIO_SOURCE@"))
		local volume = source:read("a")
		source:close()
		print(volume:find("[MUTED]", 1, true) ~= nil)
	elseif arg[1] == "dnd-state" then
		local client = assert(io.popen("swaync-client -D -sw"))
		local state = client:read("a")
		if not client:close() then
			os.exit(1)
		end
		print(state:match("^true%s*$") ~= nil)
	else
		os.exit(2)
	end
	return
end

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
		.. " | "
		.. LAUNCHER
		.. " --dmenu --only-match --index --width=32 --lines="
		.. #items
		.. " --prompt="
		.. quote(prompt .. "  ")
		.. ") || exit 0; "
		.. [[case "$choice" in ''|*[!0-9]*) exit 0;; esac; ]]
		.. 'hyprctl dispatch "quick_actions.'
		.. name
		.. '[$choice]"'
	return launch_app(command)
end

local cancel = { "Cancel", function() end }
local function confirm(name, label, command)
	return { label, menu(name, label .. "?", { cancel, { label, launch_app(command) } }) }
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
actions.dnd_external = launch_app([[
	swaync-client -d -sw || exit 1
	if busctl --user call org.erikreider.swaync.cc /org/erikreider/swaync/cc org.erikreider.swaync.cc GetVisibility | grep -qx 'b true'; then
		swaync-client -cp -op -sw
	fi
]])

-- Appearance Menus
actions.appearance = after_panel_closes(menu("themes", "Appearance", {
	{
		"Hyprland · " .. EDITOR,
		launch_app(
			TERMINAL
				.. " --class swaync-hyprland-appearance -e "
				.. EDITOR
				.. " "
				.. CONFIG_PATH
				.. "/hypr/hyprland/general.lua"
		),
	},
	{ "GTK · nwg-look", launch_app("nwg-look") },
	{ "Qt 5 · qt5ct", launch_app("qt5ct") },
	{ "Qt 6 · qt6ct", launch_app("qt6ct") },
}))

-- Session Management
actions.session = after_panel_closes(menu("power", "Session", {
	cancel,
	confirm("logout", "Logout", "hyprshutdown -t 'Logging out…'"),
	confirm("suspend", "Suspend", "systemctl suspend"),
	confirm("restart", "Restart", "systemctl reboot"),
	confirm("shutdown", "Shutdown", "systemctl poweroff"),
}))

return actions
