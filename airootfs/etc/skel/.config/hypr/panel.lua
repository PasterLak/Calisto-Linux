local M = {}

function M.scale(edid)
	if #edid < 72 then return end
	local b = function(i) return edid:byte(i + 1) end
	local w, h = b(56) + (b(58) >> 4) * 256, b(59) + (b(61) >> 4) * 256
	local mw, mh = b(66) + (b(68) >> 4) * 256, b(67) + (b(68) & 15) * 256
	if w == 0 or mw == 0 or mh == 0 then return end
	local ppi = math.sqrt(w * w + h * h) / math.sqrt(mw * mw + mh * mh) * 25.4
	if ppi > 140 and ppi <= 200 and w % 6 == 0 and h % 6 == 0 then return 1.2 end
end

for card = 0, 3 do
	for n = 1, 2 do
		local name = "eDP-" .. n
		local f = io.open("/sys/class/drm/card" .. card .. "-" .. name .. "/edid", "rb")
		if f then
			local s = M.scale(f:read("a") or "")
			f:close()
			if s then hl.monitor({ output = name, mode = "preferred", position = "auto", scale = s }) end
		end
	end
end

return M
