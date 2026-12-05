--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- hl.workspace_rule({ workspace = "2", layout = "scrolling" })
-- hl.workspace_rule({ workspace = "3", layout = "dwindle" })

local function apply_monitor_workspaces()
	local laptop_mon, ext_mon = nil, nil
	local ok, mons = pcall(hl.get_monitors)
	if ok and type(mons) == "table" then
		for _, m in ipairs(mons) do
			if m.enabled and m.name then
				if m.name:match("^eDP%-") then
					laptop_mon = laptop_mon or m.name
				elseif not m.is_mirror then
					ext_mon = ext_mon or m.name
				end
			end
		end
	end

	if laptop_mon and ext_mon then
		for i = 1, 5 do
			hl.workspace_rule({ workspace = tostring(i), monitor = laptop_mon, default = (i == 1) })
		end
		for i = 6, 10 do
			hl.workspace_rule({ workspace = tostring(i), monitor = ext_mon, default = (i == 6) })
		end
	elseif laptop_mon or ext_mon then
		local solo = laptop_mon or ext_mon
		for i = 1, 10 do
			hl.workspace_rule({ workspace = tostring(i), monitor = solo, default = (i == 1) })
		end
	end

	local special_mon = ext_mon or laptop_mon
	if special_mon then
		for _, sp in ipairs({ "special:spotify", "special:scratch" }) do
			hl.workspace_rule({
				workspace = sp,
				gaps_in = 10,
				gaps_out = 30,
				monitor = special_mon,
			})
		end
	end
end

local reload_pending = false
local function on_monitor_topology_change()
	apply_monitor_workspaces()
	if reload_pending then
		return
	end
	reload_pending = true
	-- Debounce burst hotplug/layout events before syncing Quickshell PanelWindow widths
	hl.timer(function()
		reload_pending = false
		hl.exec_cmd("jalpari daemon reload")
	end, { timeout = 600, type = "oneshot" })
end

apply_monitor_workspaces()
hl.on("monitor.added", on_monitor_topology_change)
hl.on("monitor.removed", on_monitor_topology_change)
hl.on("monitor.layout_changed", on_monitor_topology_change)

hl.window_rule({
	name = "nmgui-floater",
	match = { class = "^(nm-connection-editor)$" },
	float = true,
})

hl.window_rule({
	name = "clipse-floater",
	match = { class = "^(clipse)$", title = "^(clipse-floating)$" },
	float = true,
	move = { 10, 10 },
	size = { 600, 400 },
})

hl.window_rule({
	name = "browsing",
	match = { class = "^(zen)$" },
	fullscreen = true,
	workspace = "1 silent",
})

hl.window_rule({
	name = "vesktop-workspace",
	match = { class = "^(vesktop)$" },
	workspace = "5 silent",
})

hl.window_rule({
	name = "music rule",
	match = {
		class = "^([sS]potify)$",
	},
	float = true,
	center = true,

	size = { "(monitor_w*0.95)", "(monitor_h*0.95)" },
	workspace = "special:spotify silent",
	suppress_event = "activate activatefocus",
	no_initial_focus = true,
})

hl.window_rule({
	name = "beeper rule",
	match = {
		class = "^([bB]eeper)$",
	},
	float = true,
	center = true,

	size = { "(monitor_w*0.95)", "(monitor_h*0.95)" },
	workspace = "special:scratch silent",
	suppress_event = "activate activatefocus",
	no_initial_focus = true,
})

hl.window_rule({
	name = "dialogs",
	match = {
		title = "^(Open|Save|Choose File|Preferences|Properties)$",
	},
	float = true,
	center = true,
})

hl.window_rule({
	name = "PiP",
	match = {
		title = "Picture in Picture",
	},
	float = true,
	pin = true,
	move = { "100%-500", "100%-320" },
	size = { 480, 270 },
})

hl.layer_rule({
	name = "tofi",
	match = { namespace = "tofi" },
	ignore_alpha = 0.5,
	-- animation = "popin 100%",
})

hl.layer_rule({
	name = "mako",
	match = { namespace = "notifications" },
	blur = true,
	ignore_alpha = 0,
	no_screen_share = true,
	animation = "slide right",
})

hl.layer_rule({
	name = "noanim-selection",
	match = { namespace = "selection" },
	no_anim = true,
})

hl.layer_rule({
	name = "noanim-hyprpicker",
	match = { namespace = "hyprpicker" },
	no_anim = true,
})

hl.layer_rule({
	name = "noanim-bongocat",
	match = { namespace = "bongocat-overlay" },
	no_anim = true,
	order = -1,
	above_lock = 0,
})

hl.layer_rule({
	name = "noanim-cava-hud",
	match = { namespace = "^(cava-hud)$" },
	no_anim = true,
})

hl.window_rule({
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

local suppressMaximizeRule = hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

hl.window_rule({
	name = "Floating windows",
	match = {
		class = "sensors|bluetui|thunar|nwg-look|org.kde.kdeconnect.sms|aichat|nmtui|battery|pulsemixer|org.gnome.Nautilus|org.kde.kdeconnect.app|localsend",
	},
	float = true,
	no_initial_focus = false,
	border_size = 2,
	opacity = "1.0",
	dim_around = true,
	focus_on_activate = true,
	pin = true,
	decorate = false,
	size = { "(monitor_w*0.55)", "(monitor_h*0.60)" },
})

hl.window_rule({
	name = "showmethekey-overlay",
	match = {
		class = "^(one\\.alynx\\.showmethekey)$",
		title = "^(Floating Window - Show Me The Key)$",
	},
	float = true,
	pin = true,
	border_size = 0,
	no_initial_focus = true,
	no_focus = true,
	suppress_event = "activate activatefocus",
	move = { "(monitor_w-500)/2", "monitor_h-110" },
	size = { 500, 80 },
})

hl.window_rule({
	name = "showmethekey-settings",
	match = {
		class = "^(one\\.alynx\\.showmethekey)$",
		title = "^(Show Me The Key)$",
	},
	float = true,
	center = true,
	size = { 700, 600 },
})
