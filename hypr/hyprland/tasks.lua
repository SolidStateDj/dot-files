-- Run blocking commands outside Hyprland's event loop.
local dir = arg[0]:match("^(.*/)") or "./"
dofile(dir .. "variables.lua")

local tasks = {}

local function quote(value)
	return "'" .. value:gsub("'", "'\\''") .. "'"
end

local function capture(command)
	local pipe = assert(io.popen(command))
	local output = pipe:read("a")
	if pipe:close() then
		return output
	end
end

function tasks.wallpaper()
	local current = HOME_PATH .. "/.cache/hyprpaper-current.png"
	local images = {}
	local files =
		capture("find -L " .. quote(CONFIG_PATH .. "/hypr/Wallpapers") .. " -maxdepth 1 -type f -name '*.png' -print0")
	for path in (files or ""):gmatch("[^%z]+") do
		table.insert(images, path)
	end
	if #images > 0 then
		local image = images[math.random(#images)]
		assert(os.execute("ln -sfnT -- " .. quote(image) .. " " .. quote(current)))
	end

	-- Keep the last working wallpaper if the collection is unavailable.
	local file = io.open(current, "r")
	if file then
		file:close()
		assert(os.execute("hyprpaper &"))
	end
end

function tasks.screenshot()
	local region = capture("slurp -d")
	if region and region:find("%S") then
		assert(os.execute("grim -g " .. quote(region:gsub("%s+$", "")) .. " - | wl-copy"))
	end
end

function tasks.logout()
	if not os.execute("hyprshutdown --vt 2") then
		assert(os.execute("hyprctl dispatch 'hl.dsp.exit()'"))
	end
end

tasks["mic-state"] = function()
	local volume = assert(capture("wpctl get-volume @DEFAULT_AUDIO_SOURCE@"))
	print(volume:find("[MUTED]", 1, true) ~= nil)
end

tasks["dnd-state"] = function()
	local state = assert(capture("swaync-client -D -sw"))
	print(state:match("^true%s*$") ~= nil)
end

tasks["dnd-external"] = function()
	assert(os.execute("swaync-client -d -sw"))
	-- Refresh the SwayNC button only when the panel is already visible.
	local visibility = capture(
		"busctl --user call org.erikreider.swaync.cc /org/erikreider/swaync/cc org.erikreider.swaync.cc GetVisibility"
	)
	if visibility and visibility:match("^b true%s*$") then
		assert(os.execute("swaync-client -cp -op -sw"))
	end
end

local function choose(prompt, items)
	local labels = {}
	for i, item in ipairs(items) do
		labels[i] = quote(item[1])
	end
	local choice = capture(
		("printf '%%s\\n' %s | %s --dmenu --only-match --index --width=32 --lines=%d --prompt=%s"):format(
			table.concat(labels, " "),
			LAUNCHER,
			#items,
			quote(prompt .. "  ")
		)
	)
	if choice and choice:match("^%d+%s*$") then
		return items[tonumber(choice) + 1]
	end
end

function tasks.appearance()
	local item = choose("Appearance", {
		{
			"Hyprland · " .. EDITOR,
			TERMINAL .. " --class swaync-hyprland-appearance -e " .. EDITOR .. " " .. quote(
				CONFIG_PATH .. "/hypr/hyprland/general.lua"
			),
		},
		{ "GTK · nwg-look", "nwg-look" },
		{ "Qt 5 · qt5ct", "qt5ct" },
		{ "Qt 6 · qt6ct", "qt6ct" },
	})
	if item then
		assert(os.execute(item[2]))
	end
end

function tasks.session()
	local cancel = { "Cancel" }
	local item = choose("Session", {
		cancel,
		{ "Logout", "hyprshutdown -t 'Logging out…'" },
		{ "Suspend", "systemctl suspend" },
		{ "Restart", "systemctl reboot" },
		{ "Shutdown", "systemctl poweroff" },
	})
	if item and item ~= cancel and choose(item[1] .. "?", { cancel, item }) == item then
		assert(os.execute(item[2]))
	end
end

local task = tasks[arg[1]]
if not task then
	os.exit(2)
end

task()
