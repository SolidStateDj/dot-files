require("hyprland.variables")

-- Hyprland moves workspaces to the remaining output on disconnect and
-- restores them on reconnect. These rules define the initial layout.
for id = 1, 10 do
	hl.workspace_rule({
		workspace = tostring(id),
		monitor = id % 2 == 1 and monitor_1 or monitor_2,
		persistent = true,
		default = id <= 2,
	})
end

local programs = {
	["1"] = BROWSER,
	["2"] = DISCORD_CLIENT,
	["9"] = EMAIL_CLIENT,
	["10"] = "steam -silent",
}

hl.on("workspace.created", function(ws)
	local name = ws.addressable_name
	local command = programs[name]
	if command and ws.is_empty then
		hl.exec_cmd(command, { workspace = name .. " silent" })
	end
end)
