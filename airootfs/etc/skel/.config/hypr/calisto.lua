-- Гибрид: новые окна открываются свободными, Super+T раскладывает стол плиткой и обратно.
local MODE = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/hypr/" .. (os.getenv("HYPRLAND_INSTANCE_SIGNATURE") or "") .. "/calisto-tiling"
local saved = io.open(MODE)
local M = { floating = not saved }
if saved then saved:close() end

local rule = hl.window_rule({ name = "calisto-float", match = { class = ".*" }, float = true })
rule:set_enabled(M.floating)

local function language()
	local f = io.open((os.getenv("HOME") or "") .. "/.config/calisto/lang")
	local code = f and f:read("l")
	if f then f:close() end
	return (code and code ~= "" and code or os.getenv("LANG") or "en"):sub(1, 2)
end
local MODES = { de = { "Freie Fenster", "Kacheln" }, ru = { "Свободные окна", "Плитка" }, en = { "Floating windows", "Tiling" } }
local DIALOGS = { "org.calisto.welcome", "org.calisto.first", "org.calisto.apps", "org.calisto.desk", "calisto-tasks", "xdg-desktop-portal.*", "calamares", "io.calamares.calamares", "org.gnome.NautilusPreviewer" }
local function is_dialog(class)
	for _, n in ipairs(DIALOGS) do
		if n == class or (n:sub(-2) == ".*" and class:sub(1, #n - 2) == n:sub(1, -3)) then return true end
	end
	return false
end

function M.toggle_tiling()
	M.floating = not M.floating
	rule:set_enabled(M.floating)
	if M.floating then os.remove(MODE) else
		local f = io.open(MODE, "w")
		if f then f:close() end
	end
	local ws = hl.get_active_workspace()
	if ws then
		for _, w in ipairs(hl.get_workspace_windows(ws)) do
			if not w.pinned and not is_dialog(w.class or "") then
				hl.dispatch(hl.dsp.window.float({ action = M.floating and "enable" or "disable", window = "address:" .. w.address }))
			end
		end
	end
	hl.exec_cmd("notify-send -t 1500 -a Calisto '" .. (MODES[language()] or MODES.en)[M.floating and 1 or 2] .. "'")
end

-- Диалоги всегда свободные, даже в режиме плитки
for _, class in ipairs(DIALOGS) do
	hl.window_rule({ match = { class = "^(" .. class .. ")$" }, float = true, center = true })
end
hl.window_rule({ match = { title = "^(Picture-in-Picture|Bild-im-Bild|Картинка в картинке)$" }, float = true, pin = true })

hl.layer_rule({ match = { namespace = "^(dms|quickshell).*" }, blur = true, ignore_alpha = 0.3, no_anim = true })

-- Меню по правой кнопке на столе: размытие под прозрачным фоном
hl.layer_rule({ match = { namespace = "^desktop$" }, blur_popups = true, ignore_alpha = 0.3 })

-- Запрос пароля всегда сверху и держит ввод
hl.window_rule({ match = { class = "^dev\\.duxlabs\\.shell$", title = "^Authentication.*" }, float = true, center = true, stay_focused = true, pin = true })

-- Слой с иконками держит фокус после клика по столу, поэтому новое окно активируем сами
hl.on("window.open", function(w)
	if not (w and w.address) then return end
	local address = "address:" .. w.address -- окно может закрыться раньше, чем сработает таймер
	hl.timer(function()
		local now = hl.get_window(address)
		if now and now.mapped and now.workspace and now.workspace.active then
			hl.dispatch(hl.dsp.focus({ window = address }))
			hl.dispatch(hl.dsp.window.bring_to_top())
		end
	end, { timeout = 60, type = "oneshot" })
end)

-- Программы со своими кнопками в заголовке: полоса hyprbars им не нужна (правило в plugins.lua). Звёздочка: любое продолжение
M.own_title = { "firefox", "org.gnome.*", "io.github.kolunmi.Bazaar", "io.github.celluloid_player.Celluloid", "io.bassi.Amberol", "de.haeckerfelix.Fragments", "org.calisto.*" }

local function has_bar(class)
	for _, n in ipairs(M.own_title) do
		if n == class or (n:sub(-1) == "*" and class:sub(1, #n - 1) == n:sub(1, -2)) then return false end
	end
	return true
end

-- Окно никогда не заходит под верхнюю панель. whole: ещё и целиком помещается на экран (при открытии).
-- Свободные окна Hyprland сам не ограничивает, а программы просят размер больше ноутбучного экрана
local EDGE = require("theme").border -- зазор под панелью уже входит в её место (bottomGap)
local function fit(w, whole)
	if not (w and w.mapped and w.floating and w.monitor) or (w.fullscreen or 0) ~= 0 or w.pinned then return end
	local m, r = w.monitor, w.monitor.reserved
	local mw, mh = m.width / m.scale, m.height / m.scale
	local x, y, sw, sh = w.at.x, w.at.y, w.size.x, w.size.y
	local top = m.y + r.top + EDGE + (has_bar(w.class) and 36 or 0)
	local nx, ny, nw, nh = x, math.max(y, top), sw, sh
	if whole then
		local left, right, bottom = m.x + r.left + 11, m.x + mw - r.right - 11, m.y + mh - r.bottom - 11
		nw, nh = math.min(sw, right - left), math.min(sh, bottom - top)
		nx = math.max(left, math.min(x + (sw - nw) / 2, right - nw))
		ny = math.max(top, math.min(ny, bottom - nh))
	end
	local address = "address:" .. w.address
	if nw < sw or nh < sh then hl.dispatch(hl.dsp.window.resize({ x = math.floor(nw), y = math.floor(nh), window = address })) end
	if nx ~= x or ny ~= y or nw < sw or nh < sh then hl.dispatch(hl.dsp.window.move({ x = math.floor(nx), y = math.floor(ny), window = address })) end
end

local function fit_later(address, ms, whole)
	hl.timer(function() fit(hl.get_window(address), whole) end, { timeout = ms, type = "oneshot" })
end
hl.on("window.open", function(w)
	if not (w and w.address) then return end
	-- Firefox при первом запуске открывается размером с ладонь. Дальше он помнит свой размер сам
	if w.class == "firefox" and w.floating and w.monitor and w.size.x < 700 and not (w.title or ""):find("Picture") then
		local m = w.monitor
		hl.dispatch(hl.dsp.window.resize({ x = math.floor(m.width / m.scale * 0.8), y = math.floor(m.height / m.scale * 0.8), window = "address:" .. w.address }))
		hl.dispatch(hl.dsp.window.center({ window = "address:" .. w.address }))
	end
	for _, ms in ipairs({ 30, 400, 1500 }) do fit_later("address:" .. w.address, ms, true) end -- некоторые меняют размер уже после открытия
end)
function M.fit_all(whole)
	local ws = hl.get_active_workspace()
	if ws then for _, w in ipairs(hl.get_workspace_windows(ws)) do fit(w, whole) end end
end
-- Панель появилась позже окна (вход в систему, перезапуск оболочки)
hl.on("layer.opened", function() hl.timer(function() M.fit_all(true) end, { timeout = 400, type = "oneshot" }) end)

-- Super+Shift+стрелки: свободное окно на левую или правую половину экрана, вверх во весь стол, вниз прежний размер.
-- В плитке те же клавиши меняют окна местами
local snapped = {} -- адрес: { before = место до прижатия, now = место после }
local function place(w) return { x = w.at.x, y = w.at.y, w = w.size.x, h = w.size.y } end
local function same(a, b) return a and b and a.x == b.x and a.y == b.y and a.w == b.w and a.h == b.h end
local function put(address, p)
	hl.dispatch(hl.dsp.window.resize({ x = math.floor(p.w), y = math.floor(p.h), window = address }))
	hl.dispatch(hl.dsp.window.move({ x = math.floor(p.x), y = math.floor(p.y), window = address }))
end
local function loosen(w, after)
	local address, p = "address:" .. w.address, place(w)
	hl.dispatch(hl.dsp.window.float({ action = "enable", window = address }))
	hl.timer(function()
		if not hl.get_window(address) then return end
		put(address, p)
		after()
	end, { timeout = 60, type = "oneshot" })
end
local OTHER = { l = "r", r = "l" }
local function next_cell(cell, d)
	if not cell then return ({ l = { h = "l" }, r = { h = "r" }, u = { h = "f" } })[d] or "minimize" end
	if cell.h == "f" then return d == "u" and "stay" or d == "d" and "restore" or { h = d } end
	if d == cell.h then return "stay" end
	if d == OTHER[cell.h] then return cell.v and { h = d, v = cell.v } or "restore" end
	if d == "u" then return cell.v == "t" and { h = "f" } or { h = cell.h, v = not cell.v and "t" or nil } end
	return cell.v == "b" and "minimize" or { h = cell.h, v = not cell.v and "b" or nil }
end

local function area(w)
	local m, r = w.monitor, w.monitor.reserved
	return m.x + r.left + 11, m.x + m.width / m.scale - r.right - 11, m.y + r.top + EDGE + (has_bar(w.class) and 36 or 0), m.y + m.height / m.scale - r.bottom - 11
end

local function occupy(w, cell)
	local address, s = "address:" .. w.address, snapped[w.address]
	if not (s and (not s.now or same(s.now, place(w)))) then s = { before = place(w) }; snapped[w.address] = s end
	local left, right, top, bottom = area(w)
	local half = math.floor((right - left - 11) / 2)
	local tall = math.floor((bottom - top - 11 - (has_bar(w.class) and 36 or 0)) / 2)
	s.cell, s.now = cell, nil
	put(address, { x = cell.h == "r" and right - half or left, y = cell.v == "b" and bottom - tall or top, w = cell.h == "f" and right - left or half, h = cell.v and tall or bottom - top })
	fit_later(address, 120, true)
	hl.timer(function() local now = hl.get_window(address); if now and snapped[w.address] == s and s.cell == cell then s.now = place(now) end end, { timeout = 250, type = "oneshot" })
end

function M.dropped(address)
	local w, c = hl.get_window(address), hl.get_cursor_pos()
	if not (w and c and w.monitor and w.floating) or w.pinned or not M.floating or (w.fullscreen or 0) ~= 0 then return end
	local m = w.monitor
	local x, y, mw, mh = c.x - m.x, c.y - m.y, m.width / m.scale, m.height / m.scale
	local side = x <= 4 and "l" or x >= mw - 5 and "r" or nil
	if side then
		return occupy(w, { h = side, v = y < mh * 0.15 and "t" or y > mh * 0.85 and "b" or nil })
	end
	if y <= 4 then return occupy(w, { h = "f" }) end
	local s, p = snapped[w.address], place(w)
	if s and s.now and s.now.w == p.w and s.now.h == p.h and math.abs(s.now.x - p.x) + math.abs(s.now.y - p.y) > 40 then
		snapped[w.address] = nil
		put(address, { x = c.x - s.before.w * (c.x - p.x) / p.w, y = p.y, w = s.before.w, h = s.before.h })
		fit_later(address, 120, true)
	end
end

function M.snap(direction, windows)
	local w = hl.get_active_window()
	if not (w and w.address and w.monitor) or w.pinned then return end
	if not w.floating then
		if M.floating and (w.fullscreen or 0) == 0 then return loosen(w, function() M.snap(direction, windows) end) end
		return hl.dispatch(hl.dsp.window.move({ direction = direction }))
	end
	local address = "address:" .. w.address
	if (w.fullscreen or 0) ~= 0 then
		if direction == "u" then return end
		hl.dispatch(hl.dsp.window.fullscreen({ mode = w.fullscreen == 1 and "maximized" or "fullscreen", action = "toggle" }))
		if direction == "d" then return end
		return hl.timer(function() M.snap(direction, windows) end, { timeout = 60, type = "oneshot" })
	end
	local s = snapped[w.address]
	local cell = { h = direction == "u" and "f" or direction }
	if windows then
		cell = next_cell(s and (not s.now or same(s.now, place(w))) and s.cell or nil, direction)
		if cell == "stay" then return end
		if cell == "minimize" then return M.minimize() end
	end
	if cell == "restore" or not windows and direction == "d" then
		if s then put(address, s.before); snapped[w.address] = nil; fit_later(address, 200, true) end
		return
	end
	occupy(w, cell)
end
hl.on("window.close", function(w) if w and w.address then snapped[w.address] = nil end end)

-- Кнопка «свернуть» в самих программах прячет окно туда же, куда Super+M
hl.on("window.minimize", function(w)
	if w and w.address then
		hl.dispatch(hl.dsp.window.move({ workspace = "special:minimized", follow = false, window = "address:" .. w.address }))
	end
end)

-- Пока сами прячем окна, обработчик ниже не должен их возвращать
local hiding = 0
local function hide(address)
	hiding = hiding + 1
	hl.dispatch(hl.dsp.window.move({ workspace = "special:minimized", follow = false, window = address }))
	hl.timer(function() hiding = hiding - 1 end, { timeout = 500, type = "oneshot" })
end

-- Показать стол: прячет все окна стола, повторный вызов на том же столе возвращает их и прежнее активное окно
local shown = {} -- номер стола: { адреса окон, focus = активное }
function M.show_desktop()
	local ws, back = hl.get_active_workspace(), false
	if not ws then return end
	local old = shown[ws.id] or {}
	shown[ws.id] = nil
	for _, a in ipairs(old) do
		local w = hl.get_window(a)
		if w and w.workspace and w.workspace.name == "special:minimized" then
			back = true
			hl.dispatch(hl.dsp.window.move({ workspace = tostring(ws.id), follow = false, window = a }))
		end
	end
	if back then
		local a = old.focus and hl.get_window(old.focus) and old.focus or old[#old]
		hl.timer(function() if hl.get_window(a) then hl.dispatch(hl.dsp.focus({ window = a })); hl.dispatch(hl.dsp.window.bring_to_top()) end end, { timeout = 60, type = "oneshot" })
		return
	end
	local now, list = hl.get_active_window(), {}
	for _, w in ipairs(hl.get_workspace_windows(ws)) do
		if w.class == "org.calisto.apps" then hl.exec_cmd("calisto-apps") -- меню программ просто закрываем
		elseif not w.pinned then list[#list + 1] = "address:" .. w.address end
	end
	if now and now.address then list.focus = "address:" .. now.address end
	if #list > 0 then shown[ws.id] = list end
	for _, a in ipairs(list) do hide(a) end
end

-- Второй монитор. С одним экраном клавиши ничего не делают: столов должно быть три
function M.second(action)
	if #hl.get_monitors() > 1 then hl.dispatch(action) end
end

local quiet_bind = hl.bind -- под другим именем, чтобы не попадало в шпаргалку Super+F1
M.inner = "^eDP"
M.lid_files = { "/proc/acpi/button/lid/LID/state", "/proc/acpi/button/lid/LID0/state", "/proc/acpi/button/lid/LID1/state" }
local inner_off = false
local function lid_closed()
	for _, n in ipairs(M.lid_files) do
		local f = io.open(n)
		if f then
			local s = f:read("a") or ""
			f:close()
			return s:find("closed") ~= nil
		end
	end
	return false
end

function M.lid()
	local inner, outer = nil, 0
	for _, m in ipairs(hl.get_monitors()) do
		if m.name:find(M.inner) then inner = m.name elseif m.name ~= "FALLBACK" then outer = outer + 1 end
	end
	if lid_closed() and outer > 0 then
		if inner then
			inner_off = true
			hl.monitor({ output = inner, disabled = true })
		end
	elseif inner_off then
		inner_off = false
		hl.exec_cmd("hyprctl reload")
	end
end

local away = {}
local function gather()
	local ws = hl.get_active_workspace()
	if #hl.get_monitors() ~= 1 or not ws then return end
	local target = ws.id >= 1 and ws.id <= 3 and ws.id or 1
	for _, w in ipairs(hl.get_windows()) do
		if w.address and w.workspace and w.workspace.id > 3 then
			local address = "address:" .. w.address
			away[address] = { to = target }
			hl.dispatch(hl.dsp.window.move({ workspace = tostring(target), follow = false, window = address }))
			fit_later(address, 300, true)
		end
	end
	if ws.id > 3 then hl.dispatch(hl.dsp.focus({ workspace = tostring(target) })) end
end
local function arrange()
	local list = hl.get_monitors()
	if #list < 2 then return end
	table.sort(list, function(a, b) return a.id < b.id end)
	local main, outer = list[1], nil
	for _, m in ipairs(list) do if m.name:find(M.inner) then main = m end end
	for _, m in ipairs(list) do if m.name ~= main.name then outer = outer or m end end
	local was, moved = hl.get_active_window(), false
	for i = 1, 4 do
		local ws, to = hl.get_workspace(tostring(i)), i < 4 and main.name or outer.name
		if ws and ws.monitor and ws.monitor.name ~= to then hl.dispatch(hl.dsp.workspace.move({ workspace = tostring(i), monitor = to })) end
	end
	local function show(name, ok, want)
		local ws = hl.get_active_workspace(name)
		if ws and ok(ws.id) then return end
		hl.dispatch(hl.dsp.focus({ monitor = name }))
		hl.dispatch(hl.dsp.focus({ workspace = want }))
		moved = true
	end
	show(outer.name, function(id) return id == 4 end, "4")
	show(main.name, function(id) return id >= 1 and id <= 3 end, "1")
	for address, a in pairs(away) do
		local w = hl.get_window(address)
		if w and w.workspace and w.workspace.id == a.to then
			hl.dispatch(hl.dsp.window.move({ workspace = "4", follow = false, window = address }))
			fit_later(address, 300, true)
		end
	end
	away = {}
	if moved and was and was.address and hl.get_window("address:" .. was.address) then hl.dispatch(hl.dsp.focus({ window = "address:" .. was.address })) end
end
local function monitors_changed(f)
	return function()
		hl.timer(M.lid, { timeout = 300, type = "oneshot" })
		hl.timer(f, { timeout = 1200, type = "oneshot" })
	end
end
hl.on("monitor.removed", monitors_changed(gather))
hl.on("monitor.added", monitors_changed(arrange))
for _, s in ipairs({ "on", "off" }) do
	quiet_bind("switch:" .. s .. ":Lid Switch", function() hl.timer(M.lid, { timeout = 300, type = "oneshot" }) end, { locked = true })
end

function M.minimize()
	local w = hl.get_active_window()
	if w and w.address then hide("address:" .. w.address) end
end

-- Свёрнутое окно, которое снова выбрали (клик в доке, Super+Shift+M), возвращается на рабочий стол
hl.on("window.active", function(w)
	if hiding > 0 or not (w and w.address and w.workspace and w.workspace.name == "special:minimized") then return end
	local address = "address:" .. w.address
	hl.timer(function()
		local now, ws = hl.get_window(address), hl.get_active_workspace()
		if now and ws and now.active and now.workspace and now.workspace.name == "special:minimized" then
			hl.dispatch(hl.dsp.window.move({ workspace = tostring(ws.id), window = address }))
			hl.dispatch(hl.dsp.focus({ window = address }))
		end
	end, { timeout = 80, type = "oneshot" })
end)

-- Super+Enter: в открытой папке терминал в этой папке, на столе и в других программах обычный.
-- Hyprland считает окно активным и после клика по пустому столу, поэтому запоминаем сам клик.
M.on_desktop = false

local function over_window()
	local c, ws = hl.get_cursor_pos(), hl.get_active_workspace()
	if not c or not ws then return true end
	for _, w in ipairs(hl.get_workspace_windows(ws)) do
		local x, y = w.at.x or w.at[1], w.at.y or w.at[2]
		local sw, sh = w.size.x or w.size[1], w.size.y or w.size[2]
		-- 38: полоса с кнопками над окном
		if c.x >= x and c.x <= x + sw and c.y >= y - 38 and c.y <= y + sh then return true end
	end
	return false
end

quiet_bind("mouse:272", function() M.on_desktop = not over_window() end, { non_consuming = true })
hl.on("window.active", function(w)
	if not w then return end
	M.on_desktop = false
	if not (w.address and w.workspace and w.mapped) or w.pinned then return end
	local others, full = {}, false
	for _, o in ipairs(hl.get_workspace_windows(w.workspace)) do
		if o.address ~= w.address and o.floating and not o.pinned then
			others[#others + 1] = o
			full = full or (o.fullscreen or 0) ~= 0
		end
	end
	if #others == 0 then return end
	if (w.fullscreen or 0) ~= 0 then
		table.sort(others, function(a, b) return (a.focus_history_id or 0) < (b.focus_history_id or 0) end)
		for _, o in ipairs(others) do hl.dispatch(hl.dsp.window.alter_zorder({ mode = "bottom", window = "address:" .. o.address })) end
	elseif not w.floating then
		if M.floating then loosen(w, function() hl.dispatch(hl.dsp.window.bring_to_top()) end) end
	elseif full then
		hl.dispatch(hl.dsp.window.bring_to_top())
	end
end)
-- Перетаскивание мышкой: hyprbars не отдаёт отпускание кнопки, поэтому смотрим на само окно.
-- Стоит под панелью две проверки подряд, значит его отпустили там, возвращаем
local last = {}
hl.timer(function()
	local w = hl.get_active_window()
	if not (w and w.address and w.at) then return end
	if last.address == w.address and last.x == w.at.x and last.y == w.at.y then fit(w, false) end
	last = { address = w.address, x = w.at.x, y = w.at.y }
end, { timeout = 300, type = "repeat" })

function M.terminal()
	local w = hl.get_active_window()
	if w and w.class == "org.gnome.Nautilus" and not M.on_desktop then
		hl.exec_cmd("calisto-terminal '" .. (w.title or ""):gsub("'", "'\\''") .. "'")
	else
		hl.exec_cmd("kitty --directory ~")
	end
end

function M.next_window()
	hl.dispatch(hl.dsp.window.cycle_next())
	hl.dispatch(hl.dsp.window.bring_to_top())
end

function M.swipe(up)
	local open = false
	for _, w in ipairs(hl.get_windows()) do open = open or w.class == "org.calisto.apps" end
	if up then hl.exec_cmd(open and "calisto-apps" or "dms ipc call calisto-windows open")
	elseif not open then hl.exec_cmd("dms ipc call calisto-windows down || calisto-apps") end
end

return M
