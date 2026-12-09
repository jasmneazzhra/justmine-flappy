-- Power-up: perisai, magnet koin, dan gerak lambat.

Power = { active = {}, invuln = 0 }

Power.TYPES = { "shield", "magnet", "slow" }
Power.INFO = {
	shield = { name = "PERISAI", color = { 0.290, 0.659, 1 } },          -- tahan 1x tabrakan pipa
	magnet = { name = "MAGNET",  color = { 0.910, 0.200, 0.373 }, dur = 7 }, -- tarik koin
	slow   = { name = "LAMBAT",  color = { 0.604, 0.420, 1 }, dur = 5 },     -- pipa melambat
}

-- Gelembung 10x10 + simbol 6x6 (K garis, C warna gelembung, W putih, G abu, Y kuning)
local BUBBLE = {
	"..KKKKKK..", ".KCCCCCCK.", "KCCCCCCCCK", "KCCCCCCCCK", "KCCCCCCCCK",
	"KCCCCCCCCK", "KCCCCCCCCK", "KCCCCCCCCK", ".KCCCCCCK.", "..KKKKKK..",
}
local SYMBOL = {
	shield = { "WWWWWW", "WWWWWW", "WWWWWW", ".WWWW.", ".WWWW.", "..WW.." },
	magnet = { "GG..GG", "WW..WW", "WW..WW", "WW..WW", "WWWWWW", ".WWWW." },
	slow   = { "WWWWWW", ".WYYW.", "..WW..", "..WW..", ".WYYW.", "WWWWWW" },
}

function Power.reset()
	Power.active = {}
	Power.invuln = 0
end


function Power.activate(kind)
	if kind == "shield" then
		Power.active.shield = true
	else
		Power.active[kind] = Power.INFO[kind].dur
	end
end


function Power.update(dt)
	for _, k in ipairs({ "magnet", "slow" }) do
		if Power.active[k] then
			Power.active[k] = Power.active[k] - dt
			if Power.active[k] <= 0 then Power.active[k] = nil end
		end
	end
	Power.invuln = math.max(0, Power.invuln - dt)
end


-- Kecepatan dunia (pipa & latar). Lebih pelan saat power-up LAMBAT aktif.
function Power.speedMul()
	return Power.active.slow and 0.55 or 1
end


local function grid(rows, x, y, s, colors)
	for r, line in ipairs(rows) do
		for c = 1, #line do
			local col = colors[line:sub(c, c)]
			if col then
				love.graphics.setColor(col)
				love.graphics.rectangle("fill", x + (c - 1) * s, y + (r - 1) * s, s, s)
			end
		end
	end
end

-- Gambar ikon power-up dengan titik tengah (cx, cy); s = ukuran 1 pixel
function Power.drawIcon(kind, cx, cy, s)
	local x, y = math.floor(cx - 5 * s), math.floor(cy - 5 * s)
	local colors = { K = UI.INK, C = Power.INFO[kind].color, W = UI.WHITE, G = { 0.79, 0.80, 0.94 }, Y = UI.YELLOW }
	grid(BUBBLE, x, y, s, colors)
	grid(SYMBOL[kind], x + 2 * s, y + 2 * s, s, colors)
	love.graphics.setColor(1, 1, 1)
end


-- Ikon power-up aktif di kanan atas (di bawah jumlah koin)
function Power.drawHud(rightX, topY)
	local x = rightX
	for _, kind in ipairs(Power.TYPES) do
		local v = Power.active[kind]
		if v then
			x = x - 34
			Power.drawIcon(kind, x + 15, topY + 15, 3)
			if kind ~= "shield" then -- sisa waktu
				local frac = v / Power.INFO[kind].dur
				love.graphics.setColor(UI.INK)
				love.graphics.rectangle("fill", x, topY + 33, 30, 6)
				love.graphics.setColor(Power.INFO[kind].color)
				love.graphics.rectangle("fill", x + 1, topY + 34, math.floor(28 * frac), 4)
			end
		end
	end
	love.graphics.setColor(1, 1, 1)
end
