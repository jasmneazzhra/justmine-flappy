-- Alat gambar bersama: warna, font pixel, kotak, koin, gembok.

UI = {}
UI.INK    = { 0.106, 0.122, 0.231 }   -- #1b1f3b
UI.CREAM  = { 0.992, 0.965, 0.910 }   -- #fdf6e8
UI.YELLOW = { 1, 0.824, 0.247 }       -- #ffd23f
UI.RED    = { 0.910, 0.200, 0.373 }   -- #e8335f
UI.WHITE  = { 1, 1, 1 }
UI.MUTED  = { 0.42, 0.44, 0.55 }
UI.SKY    = { 0.886, 0.965, 1 }
UI.LOCKED = { 0.86, 0.86, 0.89 }

function UI.load()
	local f = 'assets/PressStart2P-Regular.ttf'
	UI.small = love.graphics.newFont(f, 8)
	UI.mid = love.graphics.newFont(f, 12)
	UI.big = love.graphics.newFont(f, 16)
	UI.huge = love.graphics.newFont(f, 32)
	for _, font in ipairs({ UI.small, UI.mid, UI.big, UI.huge }) do font:setFilter("nearest", "nearest") end
end


function UI.inside(mx, my, r)
	return mx >= r.x and mx < r.x + r.w and my >= r.y and my < r.y + r.h
end


-- Kotak bergaya pixel: bayangan, garis tebal, isi. Mengembalikan posisi kiri-atas.
function UI.box(r, fill, shadow, lift)
	local x, y = r.x, r.y - (lift or 0)
	if shadow and shadow > 0 then
		love.graphics.setColor(UI.INK)
		love.graphics.rectangle("fill", r.x + shadow, r.y + shadow, r.w, r.h)
	end
	love.graphics.setColor(UI.INK)
	love.graphics.rectangle("fill", x, y, r.w, r.h)
	love.graphics.setColor(fill)
	love.graphics.rectangle("fill", x + 3, y + 3, r.w - 6, r.h - 6)
	return x, y
end


-- Tulisan dengan bayangan
function UI.shadowText(text, font, x, y, w, color, shadowColor)
	love.graphics.setFont(font)
	love.graphics.setColor(shadowColor or UI.INK)
	love.graphics.printf(text, x + 2, y + 2, w, "center")
	love.graphics.setColor(color)
	love.graphics.printf(text, x, y, w, "center")
end


-- Koin pixel 8x8 di titik tengah (cx, cy). spin 0..1 = lebar (efek berputar).
local COIN = {
	{ 1, 1, 6, 6, "a86f00" }, { 0, 2, 8, 4, "a86f00" }, { 2, 0, 4, 8, "a86f00" },
	{ 2, 1, 4, 6, "ffd23f" }, { 1, 2, 6, 4, "ffd23f" }, { 3, 2, 2, 4, "e0a800" }, { 2, 2, 1, 1, "fff3b0" },
}
for _, r in ipairs(COIN) do
	local h = r[5]
	r[5] = { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 }
end

function UI.coin(cx, cy, scale, spin)
	love.graphics.push()
	love.graphics.translate(cx, cy)
	love.graphics.scale(scale * (spin or 1), scale)
	for _, r in ipairs(COIN) do
		love.graphics.setColor(r[5])
		love.graphics.rectangle("fill", r[1] - 4, r[2] - 4, r[3], r[4])
	end
	love.graphics.pop()
	love.graphics.setColor(1, 1, 1)
end


-- Gembok kecil (4x5 pixel) di kiri-atas (x, y)
local LOCK = { ".KK.", "K..K", "KKKK", "KYKK", "KKKK" }
function UI.lock(x, y, s)
	for row, line in ipairs(LOCK) do
		for col = 1, #line do
			local ch = line:sub(col, col)
			if ch ~= "." then
				love.graphics.setColor(ch == "Y" and UI.YELLOW or UI.INK)
				love.graphics.rectangle("fill", x + (col - 1) * s, y + (row - 1) * s, s, s)
			end
		end
	end
	love.graphics.setColor(1, 1, 1)
end


local function hexc(h)
	return { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 }
end

local function drawGrid(rows, x, y, s, colors)
	for r, line in ipairs(rows) do
		for c = 1, #line do
			local col = colors[line:sub(c, c)]
			if col then
				love.graphics.setColor(col)
				love.graphics.rectangle("fill", x + (c - 1) * s, y + (r - 1) * s, s, s)
			end
		end
	end
	love.graphics.setColor(1, 1, 1)
end


-- Ikon speaker (9x8 pixel) di kiri-atas (x, y). muted = pakai tanda silang.
local SPEAKER_ON  = { "...K.....", "..KK..K..", "KKKK...K.", "KKKK.K.K.", "KKKK.K.K.", "KKKK...K.", "..KK..K..", "...K....." }
local SPEAKER_OFF = { "...K.....", "..KK.....", "KKKK.R..R", "KKKK..RR.", "KKKK..RR.", "KKKK.R..R", "..KK.....", "...K....." }
function UI.speaker(x, y, s, muted)
	drawGrid(muted and SPEAKER_OFF or SPEAKER_ON, x, y, s, { K = UI.INK, R = UI.RED })
end


-- Medali (10x10 pixel) dengan titik tengah (cx, cy). kind 0 = belum dapat (abu-abu).
local MEDAL = {
	"...R..B...", "...RRBB...",
	"..KKKKKK..", ".KMMMMMMK.", "KMMLLMMMMK", "KMLMMMMMDK",
	"KMMMMMMMDK", "KMMMMMMDDK", ".KMMMDDDK.", "..KKKKKK..",
}
local MEDAL_COLORS = {
	[0] = { "d4d8e6", "eef0f6", "aeb3c8" }, -- belum
	{ "cd7f32", "e8a96b", "8a4f1d" },       -- perunggu
	{ "c9cdf0", "ffffff", "8a8fb0" },       -- perak
	{ "ffd23f", "fff3b0", "c79100" },       -- emas
}
function UI.medal(kind, cx, cy, s)
	local c = MEDAL_COLORS[kind]
	local colors = { K = UI.INK, R = UI.RED, B = hexc("4aa8ff"), M = hexc(c[1]), L = hexc(c[2]), D = hexc(c[3]) }
	if kind == 0 then colors.R, colors.B, colors.K = colors.D, colors.D, colors.D end
	drawGrid(MEDAL, math.floor(cx - 5 * s), math.floor(cy - 5 * s), s, colors)
end
