-- Waybar tray popup. Run with lua5.4 and lua54-lgi.
local lgi = require("lgi")
local Gtk = lgi.require("Gtk", "3.0")
local Layer = lgi.require("GtkLayerShell", "0.1")
local Gdk, Gio, GLib, cairo = lgi.Gdk, lgi.Gio, lgi.GLib, lgi.cairo

local function tray_items()
	-- Query the watcher directly so Waybar's hidden items are included.
	local bus = Gio.bus_get_sync(Gio.BusType.SESSION)
	if not bus then
		return {}
	end

	local function get(service, path, interface, key)
		local reply = bus:call_sync(
			service,
			path,
			"org.freedesktop.DBus.Properties",
			"Get",
			GLib.Variant("(ss)", { interface, key }),
			nil,
			Gio.DBusCallFlags.NO_AUTO_START,
			500
		)
		return reply and reply[1].value
	end

	local function process_name(service)
		-- Chromium-based apps can have a generic ID and an empty title.
		local reply = bus:call_sync(
			"org.freedesktop.DBus",
			"/org/freedesktop/DBus",
			"org.freedesktop.DBus",
			"GetConnectionUnixProcessID",
			GLib.Variant("(s)", { service }),
			nil,
			Gio.DBusCallFlags.NONE,
			500
		)
		local path = reply and GLib.file_read_link(("/proc/%d/exe"):format(reply[1]))
		return path and GLib.path_get_basename(path)
	end

	local watcher = "org.kde.StatusNotifierWatcher"
	local registered = get(watcher, "/StatusNotifierWatcher", watcher, "RegisteredStatusNotifierItems")
	local items = {}
	for _, item in ipairs(registered or {}) do
		local service, path = item:match("^([^/]+)(/.*)$")
		local function prop(key)
			return get(service, path, "org.kde.StatusNotifierItem", key)
		end
		local id = service and prop("Id")
		if id then
			local title = prop("Title")
			if not title or title == "" then
				title = process_name(service) or id
			end
			table.insert(items, { title, id, prop("Status") or "" })
		end
	end
	table.sort(items, function(a, b)
		return a[1] < b[1] or (a[1] == b[1] and a[2] < b[2])
	end)
	return items
end

local window = Gtk.Window({ name = "tray-popup" })
local panel = Gtk.Box({ name = "tray-options", orientation = "VERTICAL" })
window:add(panel)

local function close()
	Gtk.main_quit()
end

local function identify()
	for _, child in ipairs(panel:get_children()) do
		child:destroy()
	end
	local items = tray_items()
	panel:add(Gtk.Label({ label = #items > 0 and "Select to copy tray ID" or "No tray icons found" }))
	local columns = {}
	for i = 1, 3 do
		columns[i] = Gtk.SizeGroup({ mode = "HORIZONTAL" })
	end
	for _, item in ipairs(items) do
		local fields = Gtk.Box({ spacing = 14 })
		for i, text in ipairs(item) do
			local label = Gtk.Label({ label = text, xalign = 0 })
			columns[i]:add_widget(label)
			fields:add(label)
		end
		local row = Gtk.Button({ fields })
		function row:on_clicked()
			local clipboard = assert(io.popen("wl-copy", "w"))
			clipboard:write(item[2])
			clipboard:close()
			close()
		end
		panel:add(row)
	end
	window:show_all()
end

panel:add(Gtk.Button({ label = "Identify tray icons", on_clicked = identify }))

local screen = window:get_screen()
window:set_visual(screen:get_rgba_visual())
local css = Gtk.CssProvider()
assert(css:load_from_path(GLib.path_get_dirname(arg[0]) .. "/style.css"))
Gtk.StyleContext.add_provider_for_screen(screen, css, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)

Layer.init_for_window(window)
Layer.set_namespace(window, "waybar-tray-menu")
Layer.set_layer(window, Layer.Layer.OVERLAY)
Layer.set_keyboard_mode(window, Layer.KeyboardMode.EXCLUSIVE)
Layer.set_anchor(window, Layer.Edge.TOP, true)
Layer.set_anchor(window, Layer.Edge.RIGHT, true)
Layer.set_exclusive_zone(window, -1)

local function hyprctl(query)
	local output = GLib.spawn_command_line_sync("hyprctl -j " .. query)
	return assert(lgi.Json.from_string(output))
end

local monitors = hyprctl("monitors"):get_array()
local cursor = hyprctl("cursorpos"):get_object()
for i = 0, monitors:get_length() - 1 do
	local monitor = monitors:get_object_element(i)
	if monitor:get_boolean_member("focused") then
		local width = monitor:get_int_member("width") / monitor:get_double_member("scale")
		local right = monitor:get_int_member("x") + math.floor(width + 0.5) - cursor:get_int_member("x")
		local offset = math.min(right, 72)
		local bar = monitor:get_array_member("reserved"):get_int_element(1)
		Layer.set_margin(window, Layer.Edge.RIGHT, right - offset)
		panel.margin_top = bar

		-- Only the chevron and the visible menu should intercept pointer events.
		function window:on_size_allocate(size)
			local region = cairo.Region.create_rectangle(cairo.RectangleInt({
				x = 0,
				y = bar,
				width = size.width,
				height = size.height - bar,
			}))
			region:union_rectangle(
				cairo.RectangleInt({ x = size.width - offset - 12, y = 0, width = 24, height = bar })
			)
			self:input_shape_combine_region(region)
		end
		break
	end
end

window:add_events(Gdk.EventMask.LEAVE_NOTIFY_MASK + Gdk.EventMask.BUTTON_PRESS_MASK)
window.on_button_press_event = close
window.on_focus_out_event = close
window.on_destroy = close
function window:on_leave_notify_event(event)
	if event.crossing.detail ~= "INFERIOR" then
		close()
	end
end
function window:on_key_press_event(event)
	if event.key.keyval == Gdk.KEY_Escape then
		close()
	end
end

window:show_all()
-- The pointer may have left the bar before Wayland mapped the popup.
GLib.timeout_add(GLib.PRIORITY_DEFAULT, 250, function()
	local pointer = window:get_display():get_default_seat():get_pointer()
	local surface = pointer:get_window_at_position()
	if not surface or surface:get_toplevel() ~= window:get_window() then
		close()
	end
	return false
end)
Gtk.main()
