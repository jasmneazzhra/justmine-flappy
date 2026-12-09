-- Membuat gambar karakter dari pola pixel di characters.lua,
-- dengan warna dan aksesoris pilihan pemain.

Skin = {}
Skin.PAD = 4     -- ruang kosong di atas karakter untuk topi/mahkota
Skin.SCALE = 4   -- 1 pixel art = 4x4 pixel layar

-- Daftar warna: utama, gelap, terang
Colors = {
	{ name = "Kuning",  main = "ffd23f", dark = "e0a800", light = "fff3b0" },
	{ name = "Merah",   main = "e8335f", dark = "a81f45", light = "ff9fb5" },
	{ name = "Oranye",  main = "ff8a3d", dark = "d0601a", light = "ffc9a0" },
	{ name = "Pink",    main = "ff8fc8", dark = "e05a9a", light = "ffd6ea" },
	{ name = "Ungu",    main = "9a6bff", dark = "5b3a8c", light = "d8c8ff" },
	{ name = "Biru",    main = "4aa8ff", dark = "2b59c3", light = "bfe3ff" },
	{ name = "Hijau",   main = "6fd65a", dark = "2f7a3a", light = "c8f5b8" },
	{ name = "Cokelat", main = "a8743f", dark = "6b4423", light = "e8c89a" },
	{ name = "Abu-abu", main = "9aa0b8", dark = "5c6280", light = "d4d8e6" },
	{ name = "Hitam",   main = "4a4f6c", dark = "2e3250", light = "8a8fb0" },
	{ name = "Putih",   main = "f4f4f8", dark = "c9cdf0", light = "ffffff" },
}

-- Warna gratis; warna lain harganya 10 koin
local FREE_COLORS = { [1] = true, [2] = true, [6] = true, [7] = true, [11] = true }
for i, col in ipairs(Colors) do col.price = FREE_COLORS[i] and 0 or 10 end

Accessories = { "Tidak ada", "Mahkota", "Topi", "Kacamata", "Pita" }

local FIXED = {
	K = "1b1f3b", E = "ffffff", P = "1b1f3b", O = "ff8a3d", R = "e8335f",
	C = "ff8fae", Y = "ffd23f", H = "ffffff", F = "ffffff",
}

-- Aksesoris di kepala (baris paling bawah menempel di atas kepala)
local HATS = {
	["Mahkota"] = { "Y.Y.Y", "YYYYY", "OOOOO" },
	["Topi"]    = { ".KKK.", ".KKK.", ".KRK.", "KKKKK" },
	["Pita"]    = { "RR.RR", "RRKRR", "RR.RR" },
}

Skin.current = { char = 1, body = 1, wing = 11, acc = 1 }

local function hex(h)
	return { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 }
end

local function newGrid(w, h)
	local g = {}
	for y = 0, h - 1 do
		g[y] = {}
		for x = 0, w - 1 do g[y][x] = "." end
	end
	return g
end

local function put(g, w, h, x, y, ch)
	if x >= 0 and x < w and y >= 0 and y < h then g[y][x] = ch end
end

local function stampRow(g, w, h, str, ox, y)
	for i = 1, #str do
		local ch = str:sub(i, i)
		if ch ~= "." then put(g, w, h, ox + i - 1, y, ch) end
	end
end

local function addAccessory(g, w, h, c, acc)
	local pad = Skin.PAD
	if HATS[acc] then
		local hat = HATS[acc]
		local top = c.head[2] + pad - #hat + 1
		for i, row in ipairs(hat) do
			stampRow(g, w, h, row, c.head[1] - math.floor(#row / 2), top + i - 1)
		end
	elseif acc == "Kacamata" then
		for _, e in ipairs(c.eyes) do
			local ex, ey, ew = e[1], e[2] + pad, e[3]
			for x = ex, ex + ew - 1 do
				put(g, w, h, x, ey, "K")
				put(g, w, h, x, ey + 1, "K")
			end
			put(g, w, h, ex, ey, "E") -- kilau kacamata
		end
		if #c.eyes == 2 then
			local a, b = c.eyes[1], c.eyes[2]
			for x = a[1] + a[3], b[1] - 1 do put(g, w, h, x, a[2] + pad, "K") end
		else
			local e = c.eyes[1]
			put(g, w, h, e[1] - 1, e[2] + pad, "K")
			put(g, w, h, e[1] - 2, e[2] + pad, "K")
		end
	end
end

-- Membuat 3 gambar (sayap up/mid/down) + kotak tabrakan untuk pilihan s
function Skin.build(s)
	local c = Characters[s.char]
	local bw, bh = #c.body[1], #c.body
	local W, H = bw, bh + Skin.PAD

	local pal = {}
	for k, v in pairs(FIXED) do pal[k] = hex(v) end
	local body, wing = Colors[s.body], Colors[s.wing]
	pal.B, pal.D, pal.L = hex(body.main), hex(body.dark), hex(body.light)
	pal.W, pal.V = hex(wing.main), hex(wing.dark)

	local frames = {}
	for _, fname in ipairs({ "up", "mid", "down" }) do
		local g = newGrid(W, H)
		for y, row in ipairs(c.body) do stampRow(g, W, H, row, 0, y - 1 + Skin.PAD) end
		for y, row in pairs(c.wings[fname]) do stampRow(g, W, H, row, 0, y + Skin.PAD) end
		addAccessory(g, W, H, c, Accessories[s.acc])

		local data = love.image.newImageData(W, H)
		for y = 0, H - 1 do
			for x = 0, W - 1 do
				local col = pal[g[y][x]]
				if col then data:setPixel(x, y, col[1], col[2], col[3], 1) end
			end
		end
		local img = love.graphics.newImage(data)
		img:setFilter("nearest", "nearest")
		frames[fname] = img
	end

	-- Kotak tabrakan = badan saja (tanpa sayap), dikecilkan 1 pixel tiap sisi
	local x0, y0, x1, y1 = bw, bh, 0, 0
	for y, row in ipairs(c.body) do
		for x = 1, #row do
			if row:sub(x, x) ~= "." then
				x0, x1 = math.min(x0, x - 1), math.max(x1, x - 1)
				y0, y1 = math.min(y0, y - 1), math.max(y1, y - 1)
			end
		end
	end
	local S = Skin.SCALE
	return {
		frames = frames, w = bw, h = bh,
		hit = { x = (x0 + 1) * S, y = (y0 + 1) * S, w = (x1 - x0 - 1) * S, h = (y1 - y0 - 1) * S },
	}
end

-- Simpan / muat pilihan pemain
function Skin.save()
	local s = Skin.current
	love.filesystem.write("skin.txt", string.format("%d %d %d %d", s.char, s.body, s.wing, s.acc))
end

function Skin.load()
	if not love.filesystem.getInfo("skin.txt") then return end
	local text = love.filesystem.read("skin.txt") or ""
	local a, b, c, d = text:match("(%d+) (%d+) (%d+) (%d+)")
	if not a then return end
	local t = { char = tonumber(a), body = tonumber(b), wing = tonumber(c), acc = tonumber(d) }
	if Characters[t.char] and Colors[t.body] and Colors[t.wing] and Accessories[t.acc] then
		Skin.current = t
	end
end


-- Pastikan semua pilihan sudah dimiliki
function Skin.allOwned()
	local s = Skin.current
	return Save.isOwned("char", s.char) and Save.isOwned("color", s.body)
		and Save.isOwned("color", s.wing) and Save.isOwned("acc", s.acc)
end


-- Ganti pilihan yang belum dibeli dengan yang gratis/bawaan
function Skin.ensureOwned()
	local s = Skin.current
	if not Save.isOwned("char", s.char) then
		s.char = 1
		s.body, s.wing = Characters[1].defaultBody, Characters[1].defaultWing
	end
	if not Save.isOwned("color", s.body) then s.body = Characters[s.char].defaultBody end
	if not Save.isOwned("color", s.wing) then s.wing = Characters[s.char].defaultWing end
	if not Save.isOwned("acc", s.acc) then s.acc = 1 end
end
