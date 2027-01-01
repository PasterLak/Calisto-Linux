-- hyprbars: полоса с кнопками над окнами. Если плагин не подошёл к новой версии Hyprland,
-- система просто запускается без полос (починка: calisto-plugins).
local SO = "/usr/lib/calisto/hyprbars.so"
local T = require("theme")
local MINIMIZE = "/usr/lib/calisto/minimize.so"
local m = io.open(MINIMIZE)
if m then
	m:close()
	pcall(function() hl.plugin.load(MINIMIZE) end)
end
local f = io.open(SO)
if not f then return end
f:close()
pcall(function() hl.plugin.load(SO) end)
if not (hl.plugin and hl.plugin.hyprbars) then return end

pcall(function()
	hl.config({ plugin = { hyprbars = {
		bar_height = 36,
		bar_color = "rgba(" .. T.crust .. T.bar_alpha .. ")",
		bar_blur = T.effects > 0,
		["col.text"] = "rgb(" .. T.text .. ")",
		bar_text_size = 10,
		bar_text_font = "Adwaita Sans",
		bar_part_of_window = true,
		bar_precedence_over_border = true,
		bar_padding = 12,
		bar_button_padding = 9,
		icon_on_hover = false,
		on_double_click = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
	} } })
	local add = hl.plugin.hyprbars.add_button
	add({ bg_color = "rgb(" .. T.red .. ")", fg_color = "rgb(" .. T.crust .. ")", size = 20, icon = "✕", action = [[hyprctl dispatch 'hl.dsp.window.close()']] })
	add({ bg_color = "rgb(" .. T.green .. ")", fg_color = "rgb(" .. T.crust .. ")", size = 20, icon = "□", action = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']] })
	add({ bg_color = "rgb(" .. T.yellow .. ")", fg_color = "rgb(" .. T.crust .. ")", size = 20, icon = "–", action = [[hyprctl dispatch 'hl.dsp.window.move({ workspace = "special:minimized", follow = false })']] })
	-- У этих программ свои кнопки в заголовке, вторая полоса не нужна
	local own = {}
	for _, n in ipairs(require("calisto").own_title) do own[#own + 1] = (n:gsub("%.", "\\."):gsub("%*$", ".*")) end
	hl.window_rule({ match = { class = "^(" .. table.concat(own, "|") .. ")$" }, ["hyprbars:no_bar"] = true })
end)
