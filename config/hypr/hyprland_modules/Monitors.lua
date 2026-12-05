------------------
---- MONITORS ----
------------------

local SAMSUNG_DESC = "desc:Samsung Electric Company SMS16A100 H9LBC05015"

local function monitor_state()
	local laptop_enabled, laptop_any, ext_enabled = nil, nil, nil
	local ok, mons = pcall(hl.get_monitors, { all = true })
	if not ok or type(mons) ~= "table" then
		return nil, nil, nil
	end
	for _, m in ipairs(mons) do
		if m.name and m.name:match("^eDP%-") then
			laptop_any = laptop_any or m.name
			if m.enabled then
				laptop_enabled = laptop_enabled or m.name
			end
		elseif m.enabled and m.name and not m.is_mirror then
			ext_enabled = ext_enabled or m.name
		end
	end
	return laptop_enabled, laptop_any, ext_enabled
end

local function apply_laptop_monitor(output)
	hl.monitor({
		output = output,
		disabled = false,
		mode = "1920x1080@144",
		position = "0x0",
		scale = 1.20,
		vrr = 3,
	})
end

-- Generic catch-all for unfamiliar external displays / projectors
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = 1,
})

for _, out in ipairs({ "eDP-1", "eDP-2" }) do
	apply_laptop_monitor(out)
end

-- Known external Samsung monitor matched by EDID description (survives connector changes)
hl.monitor({
	output = SAMSUNG_DESC,
	mode = "preferred",
	position = "auto",
	scale = "0.80",
})

-- Clamshell mode: disable laptop panel on lid close only when an external monitor is active
local lid_closed = false

local function set_laptop_enabled(enable)
	local laptop_enabled, laptop_any, has_external = monitor_state()
	if enable then
		local target = laptop_any or laptop_enabled
		if target then
			apply_laptop_monitor(target)
		end
	elseif laptop_enabled and has_external then
		hl.monitor({ output = laptop_enabled, disabled = true })
	end
end

hl.bind("switch:on:Lid Switch", function()
	lid_closed = true
	set_laptop_enabled(false)
end, { locked = true })

hl.bind("switch:off:Lid Switch", function()
	lid_closed = false
	set_laptop_enabled(true)
end, { locked = true })

hl.on("monitor.added", function()
	if lid_closed then
		set_laptop_enabled(false)
	end
end)

hl.on("monitor.removed", function()
	-- Recover laptop panel if external display was unplugged while panel was disabled
	local laptop_enabled, laptop_any, has_external = monitor_state()
	if not laptop_enabled and not has_external and laptop_any then
		apply_laptop_monitor(laptop_any)
	end
end)

hl.bind("SUPER + CTRL + SHIFT + K", function()
	local laptop_enabled = monitor_state()
	set_laptop_enabled(laptop_enabled == nil)
end, { locked = true, desc = "Toggle laptop internal display" })

-- Route special workspaces to external monitor when connected, else focused laptop screen
local function toggle_special(name)
	local _, _, ext_mon = monitor_state()
	local target_sp = "special:" .. name
	local active_mon = hl.get_active_monitor()
	local prev_name = active_mon and active_mon.name or nil

	local ok, mons = pcall(hl.get_monitors)
	if ok and type(mons) == "table" then
		for _, m in ipairs(mons) do
			if m.enabled and m.active_special_workspace and m.active_special_workspace.name == target_sp then
				if ext_mon and m.name ~= ext_mon then
					hl.dispatch(hl.dsp.focus({ monitor = m.name }))
					hl.dispatch(hl.dsp.workspace.toggle_special(name))
				end
			end
		end
	end

	if not ext_mon then
		hl.dispatch(hl.dsp.workspace.toggle_special(name))
		return
	end

	local ext_obj = hl.get_monitor(ext_mon)
	local was_open_on_ext = ext_obj
		and ext_obj.active_special_workspace
		and ext_obj.active_special_workspace.name == target_sp

	if prev_name ~= ext_mon then
		hl.dispatch(hl.dsp.focus({ monitor = ext_mon }))
	end
	hl.dispatch(hl.dsp.workspace.toggle_special(name))
	if was_open_on_ext and prev_name and prev_name ~= ext_mon then
		hl.dispatch(hl.dsp.focus({ monitor = prev_name }))
	end
end

return {
	toggle_special = toggle_special,
}
