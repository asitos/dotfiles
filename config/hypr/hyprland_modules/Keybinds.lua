---------------------
---- KEYBINDINGS ----
---------------------

-- hl.config({
-- 	input = {
-- 		kb_options = "caps:swapescape",
-- 	},
-- })

local mainMod = "SUPER"
local terminal = "kitty"
local menu = "tofi-drun --drun-launch=true"

hl.bind("ALT + SHIFT + C", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/Scripts/college-mode.sh"))
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd("zen-browser"))
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd("obsidian"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("~/.config/Scripts/beeper-toggle.sh"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("zapfast"))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("vesktop"))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("~/.config/Scripts/spotify-toggle.sh"))
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C", hl.dsp.window.close(), { repeating = true })
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.exec_cmd("remotegamepad &"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("~/.config/Scripts/toggle-speaker.sh"))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + ESCAPE", hl.dsp.exec_cmd("killall tofi tofi-drun hints hintsd"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("kitty -e yazi"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("jalpari msg bar autohide"))
-- hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("~/.config/Scripts/cava-hud.sh"))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("kitty --class clipse --title 'clipse-floating' -e clipse"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("hyprshot -s -m region --clipboard-only --freeze"))
hl.bind(mainMod .. " + SHIFT + c", hl.dsp.exec_cmd("hyprshot -s -m region --freeze -o $HOME/Pictures/screenshots"))
hl.bind("Print", hl.dsp.exec_cmd("hyprshot -m window"))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd("~/.config/Scripts/ocr.sh"))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("~/.config/Scripts/power_toggle.sh"))
-- hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("hyprshutdown"), { description = "reload hyprland" })
hl.bind(mainMod .. " + BackSpace", hl.dsp.exec_cmd("~/.config/Scripts/powermenu.sh"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("nm-connection-editor"))
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.exec_cmd("~/.config/Scripts/hotspot-toggle.sh"))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("systemctl poweroff"))
hl.bind(mainMod .. " + SHIFT + O", hl.dsp.exec_cmd("systemctl reboot"))
hl.bind(
	mainMod .. " + B",
	hl.dsp.exec_cmd(
		"bluetoothctl connect 10:E4:C2:5F:84:6E && killall galaxybudsclient; sleep 2; galaxybudsclient /StartMinimized &"
	)
)
-- hl.bind(mainMod .. " + SHIFT + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.exec_cmd("~/.config/qylock/lock.sh"))
hl.bind("ALT + SHIFT + L", hl.dsp.exec_cmd("lutris"))

hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

hl.bind("ALT + mouse:274", hl.dsp.exec_cmd([[hyprctl eval 'hl.config({ cursor = { zoom_factor = 1.0 } })']]))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd(
		"wpctl set-volume -l 1.2 @DEFAULT_AUDIO_SINK@ 10%+ && paplay /usr/share/sounds/freedesktop/stereo/audio-volume-change.oga"
	),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd(
		"wpctl set-volume @DEFAULT_AUDIO_SINK@ 10%- && paplay /usr/share/sounds/freedesktop/stereo/audio-volume-change.oga"
	),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = false }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = false }
)
hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd("~/.config/Scripts/monitor-brightness.sh step +10"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86MonBrightnessDown",
	hl.dsp.exec_cmd("~/.config/Scripts/monitor-brightness.sh step -10"),
	{ locked = true, repeating = true }
)

hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

hl.bind(
	"ALT + BracketRight",
	hl.dsp.exec_cmd(
		"wpctl set-volume -l 1.2 @DEFAULT_AUDIO_SINK@ 10%+ && paplay /usr/share/sounds/freedesktop/stereo/audio-volume-change.oga"
	),
	{ locked = true, repeating = true }
)
hl.bind(
	"ALT + BracketLeft",
	hl.dsp.exec_cmd(
		"wpctl set-volume @DEFAULT_AUDIO_SINK@ 10%- && paplay /usr/share/sounds/freedesktop/stereo/audio-volume-change.oga"
	),
	{ locked = true, repeating = true }
)
hl.bind(
	"ALT + slash",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = false }
)
hl.bind(
	"ALT + backslash",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = false }
)
hl.bind(
	"ALT + apostrophe",
	hl.dsp.exec_cmd("~/.config/Scripts/monitor-brightness.sh step +10"),
	{ locked = true, repeating = true }
)
hl.bind(
	"ALT + semicolon",
	hl.dsp.exec_cmd("~/.config/Scripts/monitor-brightness.sh step -10"),
	{ locked = true, repeating = true }
)

hl.bind("ALT + C", hl.dsp.exec_cmd("hyprpicker -a"))

hl.bind("ALT + S", hl.dsp.exec_cmd("bash ~/.config/Scripts/full_screenshot.sh"), { locked = true, repeating = false })
hl.bind("ALT + SHIFT + S", hl.dsp.exec_cmd("bash ~/.config/Scripts/full_screenshot.sh --all"), { locked = true, repeating = false })
hl.bind("ALT + R", hl.dsp.exec_cmd("bash ~/.config/Scripts/screen_recorder.sh"), { locked = true, repeating = false })
hl.bind(
	"SUPER + SHIFT + R",
	hl.dsp.exec_cmd("bash ~/.config/Scripts/screen_recorder.sh"),
	{ locked = true, repeating = false }
)
hl.bind(
	"SUPER + ALT + R",
	hl.dsp.exec_cmd("bash ~/.config/Scripts/screen_recorder.sh --toggle-audio"),
	{ locked = true, repeating = false }
)
for i = 1, 10 do
	local key = i % 10
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Multi-monitor focus, move, and swap (laptop panel toggle SUPER+CTRL+SHIFT+K lives in Monitors.lua)
hl.bind(mainMod .. " + comma", hl.dsp.focus({ monitor = "-1" }), { description = "Focus previous monitor" })
hl.bind(mainMod .. " + period", hl.dsp.focus({ monitor = "+1" }), { description = "Focus next monitor" })
hl.bind(
	mainMod .. " + SHIFT + comma",
	hl.dsp.window.move({ monitor = "-1" }),
	{ description = "Move window to previous monitor" }
)
hl.bind(
	mainMod .. " + SHIFT + period",
	hl.dsp.window.move({ monitor = "+1" }),
	{ description = "Move window to next monitor" }
)
hl.bind(
	mainMod .. " + CTRL + comma",
	hl.dsp.workspace.move({ monitor = "-1" }),
	{ description = "Move workspace to previous monitor" }
)
hl.bind(
	mainMod .. " + CTRL + period",
	hl.dsp.workspace.move({ monitor = "+1" }),
	{ description = "Move workspace to next monitor" }
)
hl.bind(
	mainMod .. " + ALT + period",
	hl.dsp.workspace.swap_monitors({ monitor1 = "current", monitor2 = "+1" }),
	{ description = "Swap workspaces across monitors" }
)

hl.bind("SUPER + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind("SUPER + SHIFT + K", hl.dsp.exec_cmd("pkill kdeconnect-app || kdeconnect-app"), { repeating = false })

hl.bind("SUPER + S", hl.dsp.layout("swapsplit"))
hl.bind("SUPER + X", hl.dsp.layout("splitratio +0.1"))
hl.bind("SUPER + Z", hl.dsp.layout("splitratio -0.1"))
hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))

local monitors = require("hyprland_modules/Monitors")

hl.bind("SUPER + SPACE", function()
	monitors.toggle_special("spotify")
end, { description = "Toggle spotify special workspace" })
hl.bind("ALT + SPACE", function()
	monitors.toggle_special("scratch")
end, { description = "Toggle scratch special workspace" })
hl.bind(mainMod .. " + SHIFT + Space", hl.dsp.window.move({ workspace = "special:spotify" }))
hl.bind("ALT + SHIFT + Space", hl.dsp.window.move({ workspace = "special:scratch" }))

-- ScrollOverview.lua
if hl.plugin.scrolloverview then
	hl.bind("SUPER + G", function()
		hl.plugin.scrolloverview.overview("toggle all")
	end)

	hl.define_submap("scrolloverview", function()
		hl.bind("H", hl.plugin.scrolloverview.navigate("left"))
		hl.bind("L", hl.plugin.scrolloverview.navigate("right"))
		hl.bind("K", hl.plugin.scrolloverview.navigate("up"))
		hl.bind("J", hl.plugin.scrolloverview.navigate("down"))
		hl.bind("return", hl.plugin.scrolloverview.overview("select"))
		hl.bind("escape", hl.plugin.scrolloverview.overview("off"))
		hl.bind("mouse:272", function()
			hl.plugin.scrolloverview.overview("select")
			hl.plugin.scrolloverview.window("select")
			hl.plugin.scrolloverview.overview("off")
		end, { mouse = true })
		hl.bind("mouse:274", hl.plugin.scrolloverview.window("close"), { mouse = true })
	end)
end

hl.bind(mainMod .. " + A", hl.dsp.group.toggle())
hl.bind(mainMod .. " + TAB", hl.dsp.group.next())
hl.bind(mainMod .. " + SHIFT + TAB", hl.dsp.group.prev())
hl.bind(mainMod .. " + CTRL + H", hl.dsp.window.move({ into_or_create_group = "left" }))
hl.bind(mainMod .. " + CTRL + L", hl.dsp.window.move({ into_or_create_group = "right" }))
hl.bind(mainMod .. " + CTRL + K", hl.dsp.window.move({ into_or_create_group = "up" }))
hl.bind(mainMod .. " + CTRL + J", hl.dsp.window.move({ into_or_create_group = "down" }))
hl.bind(mainMod .. " + CTRL + U", hl.dsp.window.move({ out_of_group = true }))

hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("wayhint"))

-- ----------------------------------------------------
-- ---- JALPARI SHELL & QUICKACTIONS (SUPER + ALT) ----
-- ----------------------------------------------------

-- QuickActions Drawer & Vim Tab Navigation (H = Prev Tool, L = Next Tool)
hl.bind(mainMod .. " + ALT + A", hl.dsp.exec_cmd("jalpari msg toggle quickactions"))
hl.bind(mainMod .. " + ALT + H", hl.dsp.exec_cmd("jalpari msg toggle quickactions prev"))
hl.bind(mainMod .. " + ALT + L", hl.dsp.exec_cmd("jalpari msg toggle quickactions next"))

-- QuickActions Tools
hl.bind(mainMod .. " + ALT + D", hl.dsp.exec_cmd("jalpari msg toggle quickactions draw"))
hl.bind(mainMod .. " + ALT + E", hl.dsp.exec_cmd("jalpari msg toggle quickactions timer"))
hl.bind(mainMod .. " + ALT + T", hl.dsp.exec_cmd("jalpari msg toggle quickactions translate"))
hl.bind(mainMod .. " + ALT + K", hl.dsp.exec_cmd("jalpari msg toggle quickactions calc"))
hl.bind(mainMod .. " + ALT + equal", hl.dsp.exec_cmd("jalpari msg toggle quickactions calc"))
hl.bind(mainMod .. " + ALT + J", hl.dsp.exec_cmd("jalpari msg toggle quickactions notes"))
hl.bind(mainMod .. " + ALT + SHIFT + N", hl.dsp.exec_cmd("jalpari msg toggle quickactions notes"))
hl.bind(mainMod .. " + ALT + I", hl.dsp.exec_cmd("jalpari msg toggle quickactions sysinfo"))
hl.bind(mainMod .. " + ALT + U", hl.dsp.exec_cmd("jalpari msg toggle quickactions wellbeing"))
hl.bind(mainMod .. " + ALT + Y", hl.dsp.exec_cmd("jalpari msg toggle quickactions spotify"))

-- Directional Workspaces
hl.bind(mainMod .. " + ALT + SHIFT + H", hl.dsp.window.move({ workspace = "e-1" }))
hl.bind(mainMod .. " + ALT + SHIFT + L", hl.dsp.window.move({ workspace = "e+1" }))

-- Vim Dismiss / Quit (Q / Escape closes active Jalpari overlay)
hl.bind(mainMod .. " + ALT + Q", hl.dsp.exec_cmd("jalpari msg close"))
hl.bind(mainMod .. " + ALT + ESCAPE", hl.dsp.exec_cmd("jalpari msg close"))

-- Mnemonic Feature Toggles
hl.bind(mainMod .. " + ALT + W", hl.dsp.exec_cmd("jalpari msg toggle wallpaper"))
hl.bind(mainMod .. " + ALT + B", hl.dsp.exec_cmd("jalpari msg toggle network bt"))
hl.bind(mainMod .. " + ALT + M", hl.dsp.exec_cmd("jalpari msg toggle music"))
hl.bind(mainMod .. " + ALT + C", hl.dsp.exec_cmd("jalpari msg toggle calendar"))
hl.bind(mainMod .. " + ALT + N", hl.dsp.exec_cmd("jalpari msg toggle network"))
hl.bind(mainMod .. " + ALT + V", hl.dsp.exec_cmd("jalpari msg toggle volume"))
hl.bind(mainMod .. " + ALT + S", hl.dsp.exec_cmd("jalpari settings"))
hl.bind(mainMod .. " + ALT + BackSpace", hl.dsp.exec_cmd("jalpari restart"))
