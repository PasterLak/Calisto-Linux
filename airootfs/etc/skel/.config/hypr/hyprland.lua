-- Calisto: главный файл Hyprland. Описание всего: /usr/share/calisto/GUIDE.md
-- Свои правки пиши в user.lua, он подключается последним и обновлениями не трогается.

-- Язык, выбранный в окне приветствия
local lang = io.open(os.getenv("HOME") .. "/.config/calisto/lang")
if lang then
	local code = lang:read("l"); lang:close()
	hl.env("LANG", code)
	hl.env("LC_TIME", code:sub(1, 2) == "en" and "en_GB.UTF-8" or code) -- даты на том же языке
end

hl.env("XCURSOR_THEME", "capitaine-cursors")
hl.env("XCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("XDG_MENU_PREFIX", "lxqt-")

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.on("hyprland.start", function()
	hl.exec_cmd("/usr/local/bin/calisto-session")
end)

local T = require("theme") -- цвета темы, пишет calisto-theme
local full, fx = T.effects == 2, T.effects > 0 -- эффекты: полные, лёгкие, выключены

hl.config({
	input = {
		kb_layout = "de,ru",
		kb_options = "grp:alt_shift_toggle",
		numlock_by_default = true,
		follow_mouse = 2, -- окно под мышкой прокручивается, но фокус меняется только кликом
		touchpad = { tap_to_click = true, natural_scroll = true, disable_while_typing = true, clickfinger_behavior = true, drag_lock = 0 },
	},
	general = {
		gaps_in = 6,
		gaps_out = { top = 0, right = 11, bottom = 11, left = 11 }, -- сверху зазор даёт панель (bottomGap в dms/settings.json): 11 точек, как над её значками
		border_size = T.border,
		layout = "dwindle",
		resize_on_border = true, -- размер окна меняется мышкой за край
		extend_border_grab_area = 12,
		col = { active_border = T.border == 1 and "rgba(" .. T.text .. "40)" or { colors = { "rgb(" .. T.accent .. ")", "rgb(" .. T.accent2 .. ")" }, angle = 45 }, inactive_border = "rgba(" .. T.text .. "1c)" },
	},
	decoration = {
		rounding = T.rounding,
		active_opacity = 1.0,
		inactive_opacity = full and 0.94 or 1.0,
		shadow = { enabled = full, range = 40, render_power = 3, offset = "0 10", color = "rgba(00000088)" },
		-- много проходов при малом размере: гладко, без полос и квадратов; шум прячет ступеньки цвета
		blur = { enabled = fx, size = 5, passes = full and 4 or 2, vibrancy = 0.32, vibrancy_darkness = 0.2, noise = 0.018, contrast = 1.08, brightness = 0.82, popups = true, xray = true },
	},
	cursor = { no_warps = true }, -- мышь не прыгает к окну, когда фокус меняется с клавиатуры или сам
	misc = {
		enable_anr_dialog = false, -- иначе окно, занятое работой, остаётся затемнённым
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		focus_on_activate = true,
	},
	dwindle = { preserve_split = true },
	ecosystem = { no_update_news = true, no_donation_nag = true },
})

hl.config({ animations = { enabled = fx } })
hl.curve("calisto", { type = "bezier", points = { { 0.2, 0.9 }, { 0.2, 1 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 3.5, bezier = "calisto", style = "popin 90%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "calisto", style = "popin 90%" })
hl.animation({ leaf = "fade", enabled = true, speed = 2.5, bezier = "calisto" })
hl.animation({ leaf = "border", enabled = true, speed = 4, bezier = "calisto" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.5, bezier = "calisto", style = "slide" })

-- Три рабочих стола, они есть всегда, даже пустые
for i = 1, 3 do hl.workspace_rule({ workspace = tostring(i), persistent = true, default = i == 1 }) end
hl.config({ gestures = { workspace_swipe_create_new = false } })

local calisto = require("calisto")
-- Жесты тачпада как на макбуке. Два пальца (прокрутка, правая кнопка, масштаб щипком, назад и вперёд) понимают сами программы
for _, n in ipairs({ 3, 4 }) do
	hl.gesture({ fingers = n, direction = "horizontal", action = "workspace" }) -- между столами
	hl.gesture({ fingers = n, direction = "up", action = function() hl.exec_cmd("dms ipc call hypr openOverview") end }) -- обзор всех окон
	hl.gesture({ fingers = n, direction = "down", action = function() hl.exec_cmd("dms ipc call hypr closeOverview") end })
end
hl.gesture({ fingers = 4, direction = "pinchout", action = function() hl.exec_cmd("calisto-apps") end }) -- свести пальцы: меню программ (в Hyprland имена наоборот: pinchin это развести)
hl.gesture({ fingers = 4, direction = "pinchin", action = calisto.show_desktop }) -- развести: показать стол, ещё раз вернуть окна
require("plugins")
require("dms.outputs")
require("dms.cursor")
require("dms.input")
require("dms.binds")
require("dms.binds-user")
require("dms.windowrules")
require("user")
